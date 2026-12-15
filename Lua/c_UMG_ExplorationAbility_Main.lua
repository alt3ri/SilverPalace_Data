local c_UMG_ExplorationAbility_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local PageSize = 6
local RefreshDelay = 0.25
local FieldAssetNames = {"Perceive", "Action"}
local FieldAssetRoot = "/Game/UI/Common/Atlas/Icon/ExplorationAbility/"

function c_UMG_ExplorationAbility_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    FieldAbilityItem02_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    FieldAbilityItem01_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabUp_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabDown_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.AbilitySystem = self:GetSubModuleSystem("ExplorationAbilityUI")
  self.GlobalEventSM = self:GetOtherSubModule("GlobalEvent")
  self.PopupSM = self:GetOtherSubModule("Popup")
  self.CommonTop = self.ViewModel:GetWidgetLuaObject("UMG_Common_Top")
  self.CommonTopInfoGroup = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  if self.CommonTop then
    self.CommonTop:SetCommonTitle(nil, nil, 1673000000)
    self.CommonTop:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  end
  self.FieldWidgets = {
    self.WidgetBP.FieldAbilityItem01,
    self.WidgetBP.FieldAbilityItem02
  }
  self.GameplayWidgets = {}
  for Slot = 1, PageSize do
    self.GameplayWidgets[Slot] = self.WidgetBP[string.format("GameplayAbilityItem%02d", Slot)]
  end
  self.CurrentPage = 1
  self.PageCount = 0
  self.GameplaySlotConfigs = {}
  self.ImageRequests = {}
  self.AbilityIconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PageEntryBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryInitialized, self, self.OnPageEntryInitialized)
  self.RedDotHandleIDs = {}
end

function c_UMG_ExplorationAbility_Main:OnUnInitialize()
  self.CommonTop = nil
  self.CommonTopInfoGroup = nil
  self:StopVisibleCallbacks()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PageEntryBindID)
  self.PageEntryBindID = nil
  self.AbilityIconLoader:UnInitializeIconLoader()
  self.AbilityIconLoader = nil
  self.FieldWidgets = nil
  self.GameplayWidgets = nil
  self.GameplaySlotConfigs = nil
  self.AbilitySystem = nil
  self.GlobalEventSM = nil
  for i = 1, #self.RedDotHandleIDs do
    local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
    if RedDotUIModule then
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandleIDs[i])
    end
  end
  self.RedDotHandleIDs = {}
end

function c_UMG_ExplorationAbility_Main:OnShow()
  if not self.AbilitySystem.bJumpBack then
    self.CurrentPage = 1
  end
  self.WidgetBP.Settings:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.CommonTopInfoGroup ~= nil then
    self.CommonTopInfoGroup:SetFeatureKey(nil)
  end
  self.WidgetBP.TabUp.WidgetSwitcher_Arrow:SetActiveWidgetIndex(1)
  self.WidgetBP.TabDown.WidgetSwitcher_Arrow:SetActiveWidgetIndex(0)
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  local bMale = PlayerInfo and PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
  self.WidgetBP.WidgetSwitcher_Protagonist:SetActiveWidgetIndex(bMale and 1 or 0)
  for Slot, Widget in ipairs(self.FieldWidgets) do
    local Config = self.AbilitySystem.FieldAbilities[Slot]
    Widget.Text_Title:SetText(Config and _SP.MultiLanguageManager:GetLanguageTransData(Config.AbilityName) or "")
    Widget.Btn_ClickArea:SetIsEnabled(nil ~= Config)
    local AssetSuffix = FieldAssetNames[Slot]
    local IconName = "T_ExplorationAbility_Icon_" .. AssetSuffix
    local BackgroundName = "T_ExplorationAbility_Bg_" .. AssetSuffix
    self:LoadAbilityImage(Widget.Img_Icon, FieldAssetRoot .. IconName .. "." .. IconName)
    self:LoadAbilityImage(Widget.Img_Bg, FieldAssetRoot .. BackgroundName .. "." .. BackgroundName)
  end
  self:RefreshGameplayPage()
  self:SetStaticLocalizedText()
end

function c_UMG_ExplorationAbility_Main:OnHidden()
  self:StopVisibleCallbacks()
end

function c_UMG_ExplorationAbility_Main:SetStaticLocalizedText()
  self:SetWidgetLuaBindingLocalizedText("FieldAbilityItem01_UMG_InputPrompt_WBPText", 1000001030)
  self:SetWidgetLuaBindingLocalizedText("FieldAbilityItem02_UMG_InputPrompt_WBPText", 1000001029)
  self:SetWidgetLuaBindingLocalizedText("TabUp_UMG_InputPrompt_WBPText", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("TabDown_UMG_InputPrompt_WBPText", 1000001006)
  self:SetWidgetLuaBindingLocalizedText("Text_InputPrompt_Text", 1673000018)
end

function c_UMG_ExplorationAbility_Main:StopVisibleCallbacks()
  if self.PageRefreshTimerID then
    self.ViewModel:ClearTimer(self.PageRefreshTimerID)
    self.PageRefreshTimerID = nil
  end
  local Requests = self.ImageRequests
  self.ImageRequests = {}
  for _, Request in pairs(Requests) do
    if Request.Handle then
      self.AbilityIconLoader:ReleaseHandle(Request.Handle)
    end
  end
end

function c_UMG_ExplorationAbility_Main:LoadAbilityImage(Image, Path)
  local PreviousRequest = self.ImageRequests[Image]
  if PreviousRequest and PreviousRequest.Path == Path then
    return
  end
  self.ImageRequests[Image] = nil
  if PreviousRequest and PreviousRequest.Handle then
    self.AbilityIconLoader:ReleaseHandle(PreviousRequest.Handle)
  end
  if not Path or "" == Path then
    return
  end
  local Request = {Path = Path}
  self.ImageRequests[Image] = Request
  Request.Handle = self.AbilityIconLoader:LoadIcon(Path, self, self.OnAbilityImageLoaded, Image, Request)
end

function c_UMG_ExplorationAbility_Main:OnAbilityImageLoaded(Texture, Image, Request)
  if not self.bIsShow or self.ImageRequests[Image] ~= Request or not Texture then
    return
  end
  Image:SetBrushFromTexture(Texture)
end

function c_UMG_ExplorationAbility_Main:RefreshGameplayPage()
  local Abilities = self.AbilitySystem.GameplayAbilities
  local WorldSkillTreeSM = self:GetOtherSubModule("WorldSkillTree")
  self.PageCount = math.ceil(#Abilities / PageSize)
  self.CurrentPage = math.max(1, math.min(self.CurrentPage, self.PageCount))
  for i = 1, #self.RedDotHandleIDs do
    local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
    if RedDotUIModule then
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandleIDs[i])
    end
  end
  self.RedDotHandleIDs = {}
  for Slot, Widget in ipairs(self.GameplayWidgets) do
    local Config = Abilities[(self.CurrentPage - 1) * PageSize + Slot]
    self.GameplaySlotConfigs[Slot] = Config
    local bUnlocked = nil ~= Config and self.GlobalEventSM:IsFeatureUnlocked(Config.UnlockID)
    local bShowCount = bUnlocked and Config.CanJump == true
    local ActivatedCount = 0
    if bShowCount and nil ~= WorldSkillTreeSM then
      ActivatedCount = WorldSkillTreeSM:GetTreeNodeCount(Config.TreeType)
    end
    Widget.WidgetSwitcher_State:SetActiveWidgetIndex(Config and 0 or 1)
    Widget.Btn_ClickArea:SetIsEnabled(nil ~= Config)
    Widget.Text_Name:SetText(Config and _SP.MultiLanguageManager:GetLanguageTransData(Config.AbilityName) or "")
    Widget.Text_Name:SetColorAndOpacity(Widget.TextColor[bUnlocked and 1 or 2])
    Widget.Img_Icon:SetColorAndOpacity(Widget.IconColor[bUnlocked and 1 or 2])
    Widget.Img_Lock:SetVisibility(not (not Config or bUnlocked) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.Text_Number:SetText(bShowCount and tostring(ActivatedCount) or "")
    Widget.Text_Number:SetVisibility(bShowCount and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    self:LoadAbilityImage(Widget.Img_Icon, Config and Config.AbilityIcon or nil)
    local InteractionVisibility = Config and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    Widget.CanvasPanel_Hover:SetVisibility(InteractionVisibility)
    Widget.CanvasPanel_Focus:SetVisibility(InteractionVisibility)
    local RedDotUIModule = self:GetOtherSubModule("RedDotUI")
    if RedDotUIModule and Config and Config.RedDotType then
      self.RedDotHandleIDs[#self.RedDotHandleIDs + 1] = RedDotUIModule:RegisterRedDotWidget(Config.RedDotType, Widget.UMG_Common_RedDot)
    end
    if RedDotUIModule and Config and Config.TreeType == _SP.DataManager.DataEnumTypeConfig.WorldSkillTreeType.HorseMountSkill then
      local VehicleModule = self:GetOtherSubModule("Vehicle")
      local RedDotInfos = VehicleModule and VehicleModule:GetHorseSkillRedDotInfos() or nil
      for _, Info in ipairs(RedDotInfos or {}) do
        local HandleID = RedDotUIModule:RegisterRedDotWidget(Info.RedDotConfigType, Widget.UMG_Common_RedDot, Info.DynamicID)
        if nil ~= HandleID then
          self.RedDotHandleIDs[#self.RedDotHandleIDs + 1] = HandleID
        end
      end
    end
  end
  local bMultiplePages = self.PageCount > 1
  local Visibility = bMultiplePages and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP.TabUp:SetVisibility(Visibility)
  self.WidgetBP.TabDown:SetVisibility(Visibility)
  self.WidgetBP.TabUp.Btn_ClickArea:SetIsEnabled(bMultiplePages)
  self.WidgetBP.TabDown.Btn_ClickArea:SetIsEnabled(bMultiplePages)
  self.WidgetBP.UniFallView_List:SetVisibility(bMultiplePages and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UniFallView_List:BP_SetListItems(bMultiplePages and self.PageCount or 0)
end

function c_UMG_ExplorationAbility_Main:OnPageEntryInitialized(DelegateID, Index, Widget)
  Widget.WidgetSwitcher_State:SetActiveWidgetIndex(Index + 1 == self.CurrentPage and 1 or 0)
  Widget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
end

function c_UMG_ExplorationAbility_Main:ChangePage(Offset)
  if not self.bIsShow or self.PageCount <= 1 then
    return
  end
  self.CurrentPage = (self.CurrentPage - 1 + Offset) % self.PageCount + 1
  self:PlayAnimation("SwitchAnim")
  if self.PageRefreshTimerID ~= nil then
    self.ViewModel:ClearTimer(self.PageRefreshTimerID)
  end
  self.PageRefreshTimerID = self.ViewModel:StartTimer_Callback(RefreshDelay, self, self.OnPageRefreshTimer)
end

function c_UMG_ExplorationAbility_Main:OnPageRefreshTimer()
  self.PageRefreshTimerID = nil
  if self.bIsShow then
    self:RefreshGameplayPage()
  end
end

function c_UMG_ExplorationAbility_Main:OnAbilityClicked(Config)
  if not self.bIsShow or not Config then
    return
  end
  if not self.GlobalEventSM:IsFeatureUnlocked(Config.UnlockID) then
    self.PopupSM:ShowToastWidgetByID(Config.UnlockTips)
    return
  end
  if Config.CanJump then
    local JumpID = Config.SystemJumpID
    if not JumpID or JumpID <= 0 or not _SP.SystemFunctionController:IsSystemJumpValid(JumpID) then
      _SP.Logger.LogCfgError("C_AbilityDataTable", Config.ID, "SystemJumpID", "Invalid exploration ability jump ID")
      return
    end
    _SP.SystemFunctionController:ExecuteSystemJump(JumpID)
  else
    self.AbilitySystem:OpenSkillDescription(Config)
  end
end

function c_UMG_ExplorationAbility_Main:BindEvent_FieldAbilityItem01_Btn_ClickArea_OnClicked()
  self:OnAbilityClicked(self.AbilitySystem.FieldAbilities[1])
end

function c_UMG_ExplorationAbility_Main:BindEvent_FieldAbilityItem02_Btn_ClickArea_OnClicked()
  self:OnAbilityClicked(self.AbilitySystem.FieldAbilities[2])
end

function c_UMG_ExplorationAbility_Main:BindEvent_GameplayAbilityItem01_Btn_ClickArea_OnClicked()
  self:OnAbilityClicked(self.GameplaySlotConfigs[1])
end

function c_UMG_ExplorationAbility_Main:BindEvent_GameplayAbilityItem02_Btn_ClickArea_OnClicked()
  self:OnAbilityClicked(self.GameplaySlotConfigs[2])
end

function c_UMG_ExplorationAbility_Main:BindEvent_GameplayAbilityItem03_Btn_ClickArea_OnClicked()
  self:OnAbilityClicked(self.GameplaySlotConfigs[3])
end

function c_UMG_ExplorationAbility_Main:BindEvent_GameplayAbilityItem04_Btn_ClickArea_OnClicked()
  self:OnAbilityClicked(self.GameplaySlotConfigs[4])
end

function c_UMG_ExplorationAbility_Main:BindEvent_GameplayAbilityItem05_Btn_ClickArea_OnClicked()
  self:OnAbilityClicked(self.GameplaySlotConfigs[5])
end

function c_UMG_ExplorationAbility_Main:BindEvent_GameplayAbilityItem06_Btn_ClickArea_OnClicked()
  self:OnAbilityClicked(self.GameplaySlotConfigs[6])
end

function c_UMG_ExplorationAbility_Main:BindEvent_TabUp_Btn_ClickArea_OnClicked()
  self:ChangePage(-1)
end

function c_UMG_ExplorationAbility_Main:BindEvent_TabDown_Btn_ClickArea_OnClicked()
  self:ChangePage(1)
end

function c_UMG_ExplorationAbility_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.bIsShow then
    self.AbilitySystem:TryExitSystem()
  end
end

return c_UMG_ExplorationAbility_Main

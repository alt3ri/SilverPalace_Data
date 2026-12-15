local c_UMG_Activity_UpCharacterTrial_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_UpCharacterTrial_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Pull_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Btn_Chest_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Btn_Chest_Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Pull_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Trial_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Reward_Text_Tilte_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Trial_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_View_Character_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_View_Character_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Role_Shadow_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.ActivityModule = self:GetOtherSubModule("Activity")
  if not self.ActivityModule then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Main:OnInitialize() ActivityModule is nil")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Main:OnInitialize() PlayerDetailDataModule is nil")
    return
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Main:OnInitialize() PopupModule is nil")
    return
  end
  self.CharacterInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_CharacterInfo)
  if not self.CharacterInfoController then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Main:OnInitialize() CharacterInfoController is nil")
    return
  end
  self.TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Activity_UpCharacterTrial_Title)
  if not self.TitleController then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Main:OnInitialize() TitleController is nil")
    return
  end
  self.RewardStateConfig = self.ParentSubModule.SubModuleConfig.RewardState
  self.PortraitSlotBasePosition = {}
  self:ResetParam()
  self.RewardListBindHandles = {}
  self.DataRefreshHandle = self.ParentSubModule:RegisterDataRefreshDelegate(self, self.OnCharacterTrialDataRefresh)
  self.RuleBtnClickHandle = self.PopupModule:RegisterOnCurrencyListRuleBtnClicked(self, self.OnCurrencyListRuleBtnClicked)
  self.RewardListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Reward.List_Reward.BP_OnEntryInitialized, self, self.OnRewardListEntryInitialized)
  self.RewardListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Reward.List_Reward.BP_OnEntryReleased, self, self.OnRewardListEntryReleased)
  self:SetWidgetLuaBindingLocalizedText("Btn_Pull_Text_Info_Text", 1030000408)
  self:SetWidgetLuaBindingLocalizedText("Btn_Pull_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Trial_Text_Info_Text", 1030000409)
  self:SetWidgetLuaBindingLocalizedText("Btn_Trial_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_View_Character_Text_Info_Text", 1971000005)
  self:SetWidgetLuaBindingLocalizedText("Btn_View_Character_UMG_InputPrompt_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("Reward_Btn_Chest_InputPrompt_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Reward_InputPrompt_WBPText", 1000001025)
end

function c_UMG_Activity_UpCharacterTrial_Main:OnUnInitialize()
  if self.RuleBtnClickHandle then
    self.PopupModule:UnRegisterOnCurrencyListRuleBtnClicked(self.RuleBtnClickHandle)
    self.RuleBtnClickHandle = nil
  end
  if self.DataRefreshHandle then
    self.ParentSubModule:UnRegisterDataRefreshDelegate(self.DataRefreshHandle)
    self.DataRefreshHandle = nil
  end
  if self.RewardListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListInitHandle)
    self.RewardListInitHandle = nil
  end
  if self.RewardListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListReleaseHandle)
    self.RewardListReleaseHandle = nil
  end
  for TableIndex in pairs(self.RewardListBindHandles) do
    self:ClearButtonEvent(TableIndex)
  end
  self.RewardListBindHandles = {}
  if self._RedDotHandle then
    self.ParentSubModule:UnRegisterTaskRewardRedDotWidget(self._RedDotHandle)
    self._RedDotHandle = nil
  end
end

function c_UMG_Activity_UpCharacterTrial_Main:OnShow()
  self.ActivityModule:OnOtherActivitySubSystemActive(0, self, true)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_View_Character, 2, false, false, false, true)
  if self.CharacterInfoController then
    self.CharacterInfoController:PlayCharacterInfoInAnim("AbyssGift_In")
  end
end

function c_UMG_Activity_UpCharacterTrial_Main:OnHidden()
  self:ResetParam()
end

function c_UMG_Activity_UpCharacterTrial_Main:ResetParam()
  self.SelectIndex = 1
  self.RewardState = self.RewardStateConfig.InProgress
  self.TaskID = 0
  self.RewardDatas = {}
  self.CurrentCharacterID = nil
  self.CurrentPortraitOffset = nil
end

function c_UMG_Activity_UpCharacterTrial_Main:UpdateUpCharacterTrialUIInfo()
  self.CharacterTrialList = self.ParentSubModule:GetCharacterTrialList()
  if not self.CharacterTrialList then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Main:UpdateUpCharacterTrialUIInfo() CharacterTrialList is nil")
    return
  end
  self.SelectIndex = self:_GetSelectIndexByTaskID(self.ParentSubModule:GetSelectedTaskID())
  self:UpdateCharacterUIInfo()
  self.TitleController:UpdateTitleUIInfo(self.CharacterTrialList, self.SelectIndex)
end

function c_UMG_Activity_UpCharacterTrial_Main:_GetSelectIndexByTaskID(TaskID)
  TaskID = tonumber(TaskID) or 0
  if TaskID > 0 then
    for Index, CharacterTrialData in ipairs(self.CharacterTrialList or {}) do
      if tonumber(CharacterTrialData.TaskID) == TaskID then
        return Index
      end
    end
  end
  return 1
end

function c_UMG_Activity_UpCharacterTrial_Main:SetSelectTableIndex(TableIndex)
  TableIndex = tonumber(TableIndex) or 1
  if self.CharacterTrialList and not self.CharacterTrialList[TableIndex] then
    TableIndex = 1
  end
  self.SelectIndex = TableIndex
  self:UpdateCharacterUIInfo()
end

function c_UMG_Activity_UpCharacterTrial_Main:UpdateCharacterUIInfo()
  local CharacterTrialData = self.CharacterTrialList and self.CharacterTrialList[self.SelectIndex] or nil
  if not CharacterTrialData then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Main:UpdateCharacterUIInfo() CharacterTrialData is nil")
    return
  end
  local CharacterID = CharacterTrialData.CharacterID
  self.TaskID = CharacterTrialData.TaskID
  _SP.Logger.Log("wjy c_UMG_Activity_UpCharacterTrial_Main:UpdateCharacterUIInfo(), TaskID: " .. self.TaskID)
  local PreviewCharacterIDList = {}
  for _, CharacterTrialData in ipairs(self.CharacterTrialList) do
    PreviewCharacterIDList[#PreviewCharacterIDList + 1] = CharacterTrialData.CharacterID
  end
  self.CharacterInfoController:DisPlayCharacter(CharacterID, PreviewCharacterIDList)
  self.CurrentPortraitOffset = CharacterTrialData.PortraitOffset
  local ShadowWidget = self.WidgetBP.Img_Role_Shadow
  local RoleWidget = self.WidgetBP.Img_Role
  if self.CurrentCharacterID ~= CharacterID then
    local bFirstShow = self.CurrentCharacterID == nil
    self.CurrentCharacterID = CharacterID
    _SP.UIManager.UIIconManager:SetPortraitSlotPosition(self.PortraitSlotBasePosition, ShadowWidget, RoleWidget, nil)
    _SP.UIManager.UIIconManager:LoadCharacterTrialImg(CharacterID, self, self.OnLoadCharacterTrialImg)
    if not bFirstShow then
      self:PlayAnimation("Switch_In")
    end
  else
    _SP.UIManager.UIIconManager:SetPortraitSlotPosition(self.PortraitSlotBasePosition, ShadowWidget, RoleWidget, self.CurrentPortraitOffset)
  end
  local CharacterName = self.PlayerDetailDataModule:GetCharacterNameFromTable(CharacterID)
  local RewardText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1030000407), CharacterName)
  self:SetWidgetLuaBindingValue("Reward_Text_Tilte_Text", RewardText)
  self.RewardState = CharacterTrialData.RewardState
  local RewardStateSwitcher = 1
  if self.RewardState == self.RewardStateConfig.Claimable then
    RewardStateSwitcher = 0
  elseif self.RewardState == self.RewardStateConfig.Claimed then
    RewardStateSwitcher = 2
  end
  self:SetWidgetLuaBindingValue("Reward_Btn_Chest_Switcher_State_ActiveWidgetIndex", RewardStateSwitcher)
  self.RewardDatas = CharacterTrialData.RewardDatas or {}
  self.WidgetBP.Reward.List_Reward:BP_ResetItems(#self.RewardDatas)
  if self.RewardState == self.RewardStateConfig.Claimable then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.Reward.Btn_Chest, 1, false, false, false, true)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.Reward.Btn_Chest, 0, false, false, false, true)
  end
  self:UpdateRewardRedDot()
end

function c_UMG_Activity_UpCharacterTrial_Main:UpdateRewardRedDot()
  if self._RedDotHandle then
    self.ParentSubModule:UnRegisterTaskRewardRedDotWidget(self._RedDotHandle)
    self._RedDotHandle = nil
  end
  local RedDotWidget = self.WidgetBP.Reward.Btn_Chest.UMG_Common_RedDot
  if RedDotWidget and self.TaskID then
    self._RedDotHandle = self.ParentSubModule:RegisterTaskRewardRedDotWidget(RedDotWidget, self.TaskID)
  end
end

function c_UMG_Activity_UpCharacterTrial_Main:OnLoadCharacterTrialImg(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("Img_Role_Shadow_SetBrushFromTexture", Texture)
  local ImgMaterial = self.WidgetBP.Img_Role and self.WidgetBP.Img_Role:GetDynamicMaterial()
  if ImgMaterial then
    ImgMaterial:SetTextureParameterValue("BaseColorTexture", Texture)
  end
  _SP.UIManager.UIIconManager:SetPortraitSlotPosition(self.PortraitSlotBasePosition, self.WidgetBP.Img_Role_Shadow, self.WidgetBP.Img_Role, self.CurrentPortraitOffset)
end

function c_UMG_Activity_UpCharacterTrial_Main:ClearButtonEvent(TableIndex)
  local DelegateID = self.RewardListBindHandles[TableIndex]
  if DelegateID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateID)
    self.RewardListBindHandles[TableIndex] = nil
  end
end

function c_UMG_Activity_UpCharacterTrial_Main:OnRewardListEntryReleased(delegateID, Index, Widget)
  self:ClearButtonEvent(Index + 1)
end

function c_UMG_Activity_UpCharacterTrial_Main:OnRewardListEntryInitialized(delegateID, Index, Widget)
  local TableIndex = Index + 1
  local RewardData = self.RewardDatas[TableIndex]
  if not RewardData then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Main:OnRewardListEntryInitialized() RewardData is nil")
    return
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardData.ItemID, RewardData.ItemCount, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  local ItemUIState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  if self.RewardState == self.RewardStateConfig.Claimed then
    ItemUIState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
  end
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, ItemUIState)
  self:ClearButtonEvent(TableIndex)
  self.RewardListBindHandles[TableIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedRewardItem, Index)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false, false, false, false)
end

function c_UMG_Activity_UpCharacterTrial_Main:OnCharacterTrialDataRefresh(ActivityID)
  if 0 == ActivityID then
    return
  end
  if ActivityID ~= self.ActivityID then
    self:ResetParam()
    if self.ActivityID ~= nil then
      self:PlayAnimation("Common_In")
    end
  end
  self.ActivityID = ActivityID
  self:UpdateUpCharacterTrialUIInfo()
end

function c_UMG_Activity_UpCharacterTrial_Main:_ReportButtonClick(ButtonName)
  if not self.bIsShow then
    return
  end
  local UISystem = self.ParentSubModule:GetActivityCharacterTrialUISystem()
  if UISystem then
    UISystem:TrackDataReport_Activity_ActivityClickUpcharacter({button_name = ButtonName})
  end
end

function c_UMG_Activity_UpCharacterTrial_Main:OnCurrencyListRuleBtnClicked(FeatureKey)
  if not self.bIsShow or _SP.SPUtil.IsNullOrEmpty(FeatureKey) then
    return
  end
  local ActivityInfo = self.ParentSubModule:GetActivityInfo()
  if not ActivityInfo or ActivityInfo.ActivityID ~= self.ActivityID or ActivityInfo.FeatureKey ~= FeatureKey then
    return
  end
  self:_ReportButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.Rule)
end

function c_UMG_Activity_UpCharacterTrial_Main:OnClickedRewardItem(DelegateID, Index)
  local TableIndex = Index + 1
  local RewardIDList = {}
  for _, AwardInfo in ipairs(self.RewardDatas) do
    table.insert(RewardIDList, AwardInfo.ItemID)
  end
  self.PopupModule:OnShowPropsTips({ItemListIds = RewardIDList, CurClickIndex = TableIndex})
end

function c_UMG_Activity_UpCharacterTrial_Main:BindEvent_Btn_Trial_ButtonClickedEvent()
  self:_ReportButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.Trial)
  self.ParentSubModule:StartCharacterTrial(self.TaskID)
end

function c_UMG_Activity_UpCharacterTrial_Main:BindEvent_Btn_Pull_ButtonClickedEvent()
  self:_ReportButtonClick(self.ParentSubModule.SubModuleConfig.TrackButtonName.Gacha)
  self.ParentSubModule:GoToGacha(self.TaskID)
end

function c_UMG_Activity_UpCharacterTrial_Main:BindEvent_Reward_Btn_Chest_Btn_ClickArea_OnClicked()
  if self.RewardState ~= self.RewardStateConfig.Claimable then
    return
  end
  self.ParentSubModule:RequestActivityTaskReward(self.TaskID)
end

function c_UMG_Activity_UpCharacterTrial_Main:BindEvent_Btn_View_Character_ButtonClickedEvent()
  if not self.CharacterInfoController then
    _SP.Logger.LogWarn("c_UMG_Activity_UpCharacterTrial_Main:BindEvent_Btn_View_Character_ButtonClickedEvent() CharacterInfoController is nil")
    return
  end
  self.CharacterInfoController:BindEvent_Btn_View_Character_ButtonClickedEvent()
end

return c_UMG_Activity_UpCharacterTrial_Main

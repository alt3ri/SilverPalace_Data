local c_UMG_Team_Main_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local WidgetName_Main = "UMG_TeamMain"
local WidgetName_TeamShow = "UMG_TeamShow"
local WidgetName_TeamList = "UMG_TeamList"
local WidgetName_SelectList = "UMG_SelectList"

function c_UMG_Team_Main_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_StartFight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_StartFight_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_StartFight_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Enable_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_FastFormation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_FastFormation_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_FastFormation_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CheckLevel_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_CheckLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.RefreshPanelHandle = self.TeamUISystem.OnEventRefreshPanel:Register(self, self.RefreshTeamInfo)
  self.RefreshTeamLayerHandle = self.TeamUISystem.OnEventTeamLayerChange:Register(self, self.RefreshTeamLayerInfo)
  self.TeamUISystem.OnEventButtonStateChange:Bind(self, self.RefreshButtonState)
end

function c_UMG_Team_Main_V2:OnUnInitialize()
  if self.TeamUISystem then
    if self.RefreshPanelHandle then
      self.TeamUISystem.OnEventRefreshPanel:UnRegister(self.RefreshPanelHandle)
      self.RefreshPanelHandle = nil
    end
    if self.RefreshTeamLayerHandle then
      self.TeamUISystem.OnEventTeamLayerChange:UnRegister(self.RefreshTeamLayerHandle)
      self.RefreshTeamLayerHandle = nil
    end
  end
end

function c_UMG_Team_Main_V2:OnShow()
  self:BindDynamicController()
  self:InitStaticTrans()
  self:InitDynamicPanels()
  self:RefreshTeamInfo()
  self:RefreshTeamLayerInfo()
  if self.TeamUISystem:IsTmpTeam() then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false, false, true)
  else
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, false, false, true)
  end
end

function c_UMG_Team_Main_V2:OnHidden()
  self:UnBindDynamicController()
end

function c_UMG_Team_Main_V2:BindDynamicController()
  self.CurrencyController = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  if not self.CurrencyController then
    _SP.Logger.LogWarn("c_UMG_Team_Main_V2:BindDynamicController CurrencyController is nil")
    return
  end
  local ElementWidgetBP = self.CurrencyController:SetTag_SPNamedSlot_Custom1("Element_Cell", "/Game/UI/Common/Atlas/Icon/Title/icon_title_ElementAbnormal.icon_title_ElementAbnormal", "", self)
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    self.ElementEntranceController = PlatformUIModule:GetWidgetController("WantedPoster_ElementEntrance", ElementWidgetBP, nil, 1000001026)
  end
end

function c_UMG_Team_Main_V2:UnBindDynamicController()
  if self.ElementEntranceController then
    self.ElementEntranceController:Release()
    self.ElementEntranceController = nil
  end
end

function c_UMG_Team_Main_V2:InitStaticTrans()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1010800001)
  self:SetWidgetLuaBindingLocalizedText("Btn_FastFormation_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Enable_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_StartFight_Key_Console_WBPText", 1000001004)
end

function c_UMG_Team_Main_V2:InitDynamicPanels()
  local MainName = "UMG_TeamShow"
  local MainLuaObject = self.ViewModel:GetWidgetLuaObject(MainName)
  local OverlaySlot = _SP.UIUtil.AddChildToPanel(self.WidgetBP.Panel_Content, self.WidgetBP, self.ControllerID, MainLuaObject.WidgetBP, MainLuaObject.ControllerID)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  MainName = "UMG_SelectList"
  MainLuaObject = self.ViewModel:GetWidgetLuaObject(MainName)
  OverlaySlot = _SP.UIUtil.AddChildToPanel(self.WidgetBP.Panel_Select, self.WidgetBP, self.ControllerID, MainLuaObject.WidgetBP, MainLuaObject.ControllerID)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  MainName = "UMG_TeamList"
  MainLuaObject = self.ViewModel:GetWidgetLuaObject(MainName)
  OverlaySlot = _SP.UIUtil.AddChildToPanel(self.WidgetBP.Panel_Team, self.WidgetBP, self.ControllerID, MainLuaObject.WidgetBP, MainLuaObject.ControllerID)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
end

function c_UMG_Team_Main_V2:RefreshButtonState()
  self:RefreshTeamLevelTips()
  local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
  if not TeamData then
    return
  end
  if self.TeamUISystem:IsTmpTeam() then
    if self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.SelectList then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, false, false, false, true)
      if not self.TeamUISystem.bIsSingle then
        self:SetWidgetLuaBindingValue("Btn_FastFormation_Visibility", UE.ESlateVisibility.Collapsed)
        self.Btn_FastFormation_Func = nil
        self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self.WidgetBP.Btn_Enable:WBPSetDisableNotHit(false)
        self:SetWidgetLuaBindingLocalizedText("Btn_Enable_WBPText", 1700000029)
        self.Btn_Enable_Func = self.Btn_OK_OnButtonClicked
        self:SetWidgetLuaBindingValue("Btn_StartFight_Visibility", UE.ESlateVisibility.Collapsed)
        self.Btn_StartFight_Func = nil
      elseif self.TeamUISystem.TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Null then
        self:SetWidgetLuaBindingValue("Btn_FastFormation_Visibility", UE.ESlateVisibility.Collapsed)
        self.Btn_FastFormation_Func = nil
        self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.Collapsed)
        self.Btn_Enable_Func = nil
        self:SetWidgetLuaBindingValue("Btn_StartFight_Visibility", UE.ESlateVisibility.Collapsed)
        self.Btn_StartFight_Func = nil
      else
        if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
          self:SetWidgetLuaBindingValue("Btn_FastFormation_Visibility", UE.ESlateVisibility.Visible)
          self:SetWidgetLuaBindingLocalizedText("Btn_FastFormation_WBPText", 1010800006)
          self.Btn_FastFormation_Func = self.Btn_Details_OnButtonClicked
        else
          self:SetWidgetLuaBindingValue("Btn_FastFormation_Visibility", UE.ESlateVisibility.Collapsed)
          self.Btn_FastFormation_Func = nil
        end
        if self.TeamUISystem.TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Join then
          self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
          self.WidgetBP.Btn_Enable:WBPSetDisableNotHit(false)
          self:SetWidgetLuaBindingLocalizedText("Btn_Enable_WBPText", 1010800007)
          self.Btn_Enable_Func = self.Btn_Join_OnButtonClicked
        elseif self.TeamUISystem.TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Change then
          self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
          self.WidgetBP.Btn_Enable:WBPSetDisableNotHit(false)
          self:SetWidgetLuaBindingLocalizedText("Btn_Enable_WBPText", 1010800008)
          self.Btn_Enable_Func = self.Btn_Join_OnButtonClicked
        elseif self.TeamUISystem.TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Quite then
          self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
          self.WidgetBP.Btn_Enable:WBPSetDisableNotHit(false)
          self:SetWidgetLuaBindingLocalizedText("Btn_Enable_WBPText", 1010800009)
          self.Btn_Enable_Func = self.Btn_Join_OnButtonClicked
        end
        self:SetWidgetLuaBindingValue("Btn_StartFight_Visibility", UE.ESlateVisibility.Collapsed)
        self.Btn_StartFight_Func = nil
      end
    elseif self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamShow then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false, false, true)
      self:SetWidgetLuaBindingValue("Btn_FastFormation_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self:SetWidgetLuaBindingLocalizedText("Btn_FastFormation_WBPText", 1010800002)
      self.Btn_FastFormation_Func = self.Btn_FastFormation_OnButtonClicked
      self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.Collapsed)
      self.Btn_Enable_Func = nil
      local isNull = true
      if TeamData then
        for i = 1, 4 do
          if TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
            isNull = false
            break
          end
        end
      end
      if not isNull then
        self:SetWidgetLuaBindingValue("Btn_StartFight_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self:SetWidgetLuaBindingLocalizedText("Btn_StartFight_WBPText", 1010800022)
        self.Btn_StartFight_Func = self.Btn_StartFight_OnButtonClicked
      else
        self:SetWidgetLuaBindingValue("Btn_StartFight_Visibility", UE.ESlateVisibility.Collapsed)
        self.Btn_StartFight_Func = nil
      end
    end
  elseif self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.SelectList or self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamList_SelectList then
    if not self.TeamUISystem.bIsSingle then
      self:SetWidgetLuaBindingValue("Btn_FastFormation_Visibility", UE.ESlateVisibility.Collapsed)
      self.Btn_FastFormation_Func = nil
      self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Btn_Enable:WBPSetDisableNotHit(false)
      self:SetWidgetLuaBindingLocalizedText("Btn_Enable_WBPText", 1700000029)
      self.Btn_Enable_Func = self.Btn_OK_OnButtonClicked
      self:SetWidgetLuaBindingValue("Btn_StartFight_Visibility", UE.ESlateVisibility.Collapsed)
      self.Btn_StartFight_Func = nil
    elseif self.TeamUISystem.TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Null then
      self:SetWidgetLuaBindingValue("Btn_FastFormation_Visibility", UE.ESlateVisibility.Collapsed)
      self.Btn_FastFormation_Func = nil
      self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.Collapsed)
      self.Btn_Enable_Func = nil
      self:SetWidgetLuaBindingValue("Btn_StartFight_Visibility", UE.ESlateVisibility.Collapsed)
      self.Btn_StartFight_Func = nil
    else
      if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
        self:SetWidgetLuaBindingValue("Btn_FastFormation_Visibility", UE.ESlateVisibility.Visible)
        self:SetWidgetLuaBindingLocalizedText("Btn_FastFormation_WBPText", 1010800006)
        self.Btn_FastFormation_Func = self.Btn_Details_OnButtonClicked
      else
        self:SetWidgetLuaBindingValue("Btn_FastFormation_Visibility", UE.ESlateVisibility.Collapsed)
        self.Btn_FastFormation_Func = nil
      end
      if self.TeamUISystem.TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Join then
        self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self.WidgetBP.Btn_Enable:WBPSetDisableNotHit(false)
        self:SetWidgetLuaBindingLocalizedText("Btn_Enable_WBPText", 1010800007)
        self.Btn_Enable_Func = self.Btn_Join_OnButtonClicked
      elseif self.TeamUISystem.TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Change then
        self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self.WidgetBP.Btn_Enable:WBPSetDisableNotHit(false)
        self:SetWidgetLuaBindingLocalizedText("Btn_Enable_WBPText", 1010800008)
        self.Btn_Enable_Func = self.Btn_Join_OnButtonClicked
      elseif self.TeamUISystem.TextType == self.ParentSubModule.SubModuleConfig.TextEnum.Quite then
        self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self.WidgetBP.Btn_Enable:WBPSetDisableNotHit(false)
        self:SetWidgetLuaBindingLocalizedText("Btn_Enable_WBPText", 1010800009)
        self.Btn_Enable_Func = self.Btn_Join_OnButtonClicked
      end
      self:SetWidgetLuaBindingValue("Btn_StartFight_Visibility", UE.ESlateVisibility.Collapsed)
      self.Btn_StartFight_Func = nil
    end
  elseif self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamShow or self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamList then
    self:SetWidgetLuaBindingValue("Btn_FastFormation_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Btn_FastFormation_WBPText", 1010800002)
    self.Btn_FastFormation_Func = self.Btn_FastFormation_OnButtonClicked
    local isNull = true
    if TeamData then
      for i = 1, 4 do
        if TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
          isNull = false
          break
        end
      end
    end
    if not isNull then
      self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      if TeamData.TeamID == self.TeamUISystem:GetCurrentTeamID() then
        self.WidgetBP.Btn_Enable:WBPSetDisableNotHit(true)
        self:SetWidgetLuaBindingLocalizedText("Btn_Enable_WBPText", 1010800004)
        self.Btn_Enable_Func = nil
      else
        self.WidgetBP.Btn_Enable:WBPSetDisableNotHit(false)
        self:SetWidgetLuaBindingLocalizedText("Btn_Enable_WBPText", 1010800003)
        self.Btn_Enable_Func = self.Btn_Enable_OnButtonClicked
      end
    else
      self:SetWidgetLuaBindingValue("Btn_Enable_Visibility", UE.ESlateVisibility.Collapsed)
      self.Btn_Enable_Func = nil
    end
    self:SetWidgetLuaBindingValue("Btn_StartFight_Visibility", UE.ESlateVisibility.Collapsed)
    self.Btn_StartFight_Func = nil
  end
end

function c_UMG_Team_Main_V2:RefreshTeamLevelTips()
  if self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamShow and self.TeamUISystem:IsTmpTeam() then
    local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
    local isNull = true
    if TeamData then
      for i = 1, 4 do
        if TeamData.Characters[i] and 0 ~= TeamData.Characters[i] then
          isNull = false
          break
        end
      end
    end
    if isNull then
      self:SetWidgetLuaBindingValue("Panel_CheckLevel_Visibility", UE.ESlateVisibility.Collapsed)
    elseif self.TeamUISystem.TmpTeamData and self.TeamUISystem.TmpTeamData.RecommendLevel and self.TeamUISystem:GetAverageTeamLevel() < self.TeamUISystem.TmpTeamData.RecommendLevel then
      self:SetWidgetLuaBindingLocalizedText("CheckLevel_Tips_Text", 1010800017)
      self:SetWidgetLuaBindingValue("Panel_CheckLevel_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("Panel_CheckLevel_Visibility", UE.ESlateVisibility.Collapsed)
    end
  else
    self:SetWidgetLuaBindingValue("Panel_CheckLevel_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Team_Main_V2:RefreshTeamInfo()
  local TeamData = self.TeamUISystem:GetPreviewTeamInfo()
  if TeamData and TeamData.Characters and self.ElementEntranceController then
    self.ElementEntranceController:OnTeamDataChanged(TeamData.Characters)
  end
  self:RefreshButtonState()
end

function c_UMG_Team_Main_V2:RefreshTeamLayerInfo(preTeamLayer)
  if preTeamLayer then
    if preTeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamList_SelectList then
      self.ViewModel:CloseWidget(WidgetName_SelectList)
    elseif preTeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamList then
      self.ViewModel:CloseWidget(WidgetName_TeamList)
    elseif preTeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.SelectList then
      self.ViewModel:CloseWidget(WidgetName_SelectList)
    elseif preTeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamShow then
      self.ViewModel:CloseWidget(WidgetName_TeamShow)
      self:SetWidgetLuaBindingValue("Btn_Close_Visibility", UE.ESlateVisibility.Visible)
    end
  end
  if self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamList_SelectList then
    _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, self.WidgetBP.Panel_Select, true)
    self.ViewModel:OpenWidget(WidgetName_SelectList)
  elseif self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamList then
    _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, self.WidgetBP.Panel_Team, true)
    self.ViewModel:OpenWidget(WidgetName_TeamList)
  elseif self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.SelectList then
    _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, self.WidgetBP.Panel_Select, true)
    self.ViewModel:OpenWidget(WidgetName_SelectList)
  elseif self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamShow then
    _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, self.WidgetBP.Panel_Content, true)
    self.ViewModel:OpenWidget(WidgetName_TeamShow)
    self:SetWidgetLuaBindingValue("Btn_Close_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Team_Main_V2:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger or not self.ElementEntranceController then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RS then
    self.ElementEntranceController:Btn_OnClicked()
    return true
  end
  return false
end

function c_UMG_Team_Main_V2:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_Team_Main_V2:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamShow then
    self.ParentSubModule:TryExitSystem()
  else
    local TeamLayerEnum = self.ParentSubModule.SubModuleConfig.TeamLayerEnum
    if self.TeamUISystem.TeamLayer == TeamLayerEnum.SelectList or self.TeamUISystem.TeamLayer == TeamLayerEnum.TeamList_SelectList then
      if self.TeamUISystem.bIsSingle then
        self.TeamUISystem:OnClickSingleClose()
      else
        self.TeamUISystem:OnClickMultiClose()
      end
    end
    self.TeamUISystem:ReturnToPreLayer()
  end
end

function c_UMG_Team_Main_V2:Btn_Details_OnButtonClicked()
  if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
    self.TeamUISystem:ActiveCharacterShow()
  end
end

function c_UMG_Team_Main_V2:Btn_FastFormation_OnButtonClicked()
  self.TeamUISystem:SetIsSingle(false)
  if self.TeamUISystem.TeamLayer == self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamList then
    self.TeamUISystem:ChangeTeamLayer(self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamList_SelectList)
  else
    self.TeamUISystem:ChangeTeamLayer(self.ParentSubModule.SubModuleConfig.TeamLayerEnum.SelectList)
  end
end

function c_UMG_Team_Main_V2:BindEvent_Btn_FastFormation_ButtonClickedEvent()
  if self.Btn_FastFormation_Func then
    self:Btn_FastFormation_Func()
  end
end

function c_UMG_Team_Main_V2:Btn_Join_OnButtonClicked()
  local GemIsInvalidList = self.TeamUISystem:GetGemIsInvalidList()
  if #GemIsInvalidList > 0 and #GemIsInvalidList <= 3 then
    self:PopGemLimitTips(GemIsInvalidList, function()
      self.TeamUISystem:OnClickSingleSave()
      self.TeamUISystem:ReturnToPreLayer()
    end)
  else
    self.TeamUISystem:OnClickSingleSave()
  end
end

function c_UMG_Team_Main_V2:Btn_OK_OnButtonClicked()
  local GemIsInvalidList = self.TeamUISystem:GetGemIsInvalidList()
  if #GemIsInvalidList > 0 and #GemIsInvalidList <= 3 then
    self:PopGemLimitTips(GemIsInvalidList, function()
      if self.TeamUISystem:OnClickMultiSave() then
        self.TeamUISystem:ReturnToPreLayer()
      end
    end)
  elseif self.TeamUISystem:OnClickMultiSave() then
    self.TeamUISystem:ReturnToPreLayer()
  end
end

function c_UMG_Team_Main_V2:Btn_Enable_OnButtonClicked()
  self.TeamUISystem:EnableTeam()
end

function c_UMG_Team_Main_V2:BindEvent_Btn_Enable_ButtonClickedEvent()
  if self.Btn_Enable_Func then
    self:Btn_Enable_Func()
  end
end

function c_UMG_Team_Main_V2:Btn_StartFight_OnButtonClicked()
  if not self.TeamUISystem:CheckTmpTeamCanEnter() then
    return
  end
  if self.TeamUISystem.TmpTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_DUNGEON then
    local RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
    if RepeatableDungeonSystemModule then
      self.TeamUISystem:SetInBattle()
      RepeatableDungeonSystemModule:ReqEnterDungeon(self.TeamUISystem.TmpTeamData.DungeonID)
    end
  elseif self.TeamUISystem.TmpTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED then
    local WantedPosterEnter = self:GetOtherSubModule("WantedPosterEnter")
    if WantedPosterEnter then
      self.TeamUISystem:SetInBattle()
      WantedPosterEnter:RequestEnterWP(self.TeamUISystem.TmpTeamData.WantedPosterID)
    end
  end
end

function c_UMG_Team_Main_V2:BindEvent_Btn_StartFight_ButtonClickedEvent()
  if self.Btn_StartFight_Func then
    self:Btn_StartFight_Func()
  end
end

function c_UMG_Team_Main_V2:BindEvent_Btn_Close_OnClicked()
  local TeamLayerEnum = self.ParentSubModule.SubModuleConfig.TeamLayerEnum
  if self.TeamUISystem.TeamLayer == TeamLayerEnum.SelectList or self.TeamUISystem.TeamLayer == TeamLayerEnum.TeamList_SelectList then
    if self.TeamUISystem.bIsSingle then
      self.TeamUISystem:OnClickSingleClose()
    else
      self.TeamUISystem:OnClickMultiClose()
    end
  end
  self.TeamUISystem:ReturnToPreLayer()
end

return c_UMG_Team_Main_V2

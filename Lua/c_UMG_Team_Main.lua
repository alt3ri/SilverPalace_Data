local c_UMG_Team_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PCOrMobile = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TeamMain_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamMain_GemBtn = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamMain_InListBtnVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_NotTmpInfoVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_BtnJeweledVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TeamMain_PresetTeamDataVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GamepadVisi1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GamepadVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:BindingKey2TargetKey()
  self:SetWidgetLuaBindingValue("TeamMain_PresetTeamDataVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("TeamMain_NotTmpInfoVisi", UE.ESlateVisibility.Collapsed)
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.RefreshPanelHandle = self.TeamUISystem.OnEventRefreshPanel:Register(self, self.RefreshTeamInfo)
  self.ExitTeamHandle = self.TeamUISystem.OnExitTeamMultiple:Register(self, self.OnExitTeam)
  self.PlayExitTeamAimationHandle = self.TeamUISystem.OnPlayExitTeamAimation:Register(self, self.PlayExitTeamAnimation)
end

function c_UMG_Team_Main:BindingKey2TargetKey()
end

function c_UMG_Team_Main:OnUnInitialize()
  if self.TeamUISystem then
    if self.TeamUISystem.OnExitTeamMultiple then
      self.TeamUISystem.OnExitTeamMultiple:UnRegister(self.ExitTeamHandle)
    end
    if self.TeamUISystem.OnPlayExitTeamAimation then
      self.TeamUISystem.OnPlayExitTeamAimation:UnRegister(self.PlayExitTeamAimationHandle)
    end
    if self.TeamUISystem.OnEventRefreshPanel then
      self.TeamUISystem.OnEventRefreshPanel:UnRegister(self.RefreshPanelHandle)
    end
  end
end

function c_UMG_Team_Main:OnShow()
  self:InitTitle()
  self:SetWidgetLuaBindingLocalizedText("TeamMain_GemBtn", 1700000031)
  local ElementEntrance = "UMG_ElementEntrance"
  local ChildLuaObject = self.ViewModel:GetWidgetLuaObject(ElementEntrance)
  local ChildWidget = ChildLuaObject.WidgetBP
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, ChildWidget, ChildLuaObject.ControllerID)
  local Slot = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(ChildWidget)
  Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Center)
  Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Center)
  local Padding = UE.FMargin()
  Padding.Left = 0
  Padding.Right = 0
  Padding.Top = 12
  Padding.Bottom = 0
  Slot:SetPadding(Padding)
  self.ViewModel:OpenWidget(ElementEntrance)
  local MainName = "UMG_Team_MainPanel"
  local MainLuaObject = self.ViewModel:GetWidgetLuaObject(MainName)
  self:SetWidgetLuaBindingValue("PCOrMobile", 0)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP[MainName], self.WidgetBP, self.ControllerID, MainLuaObject.WidgetBP, MainLuaObject.ControllerID)
  _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP[MainName], ChildWidget)
  self.ViewModel:OpenWidget(MainName)
  self:RefreshTeamInfo()
end

function c_UMG_Team_Main:InitTitle()
  self:SetWidgetLuaBindingLocalizedText("TeamMain_Title", 1010800001)
end

function c_UMG_Team_Main:OnHidden()
end

function c_UMG_Team_Main:RefreshTeamInfo()
  local teamData = self.TeamUISystem:GetPreviewTeamInfo()
  if not teamData then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamMain_BtnJeweledVisi", UE.ESlateVisibility.Collapsed)
  else
    local GemUIUnlock = _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GemUI)
    if GemUIUnlock then
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamMain_BtnJeweledVisi", UE.ESlateVisibility.Visible)
    else
      self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamMain_BtnJeweledVisi", UE.ESlateVisibility.Collapsed)
    end
    self.WidgetBP.Text_TeamName:SetText(teamData.TeamName)
  end
end

function c_UMG_Team_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:Btn_Close_OnButtonClicked()
  return true
end

function c_UMG_Team_Main:Btn_Close_OnButtonClicked()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_Team_Main:PlayExitTeamAnimation()
end

function c_UMG_Team_Main:OnExitTeam()
end

function c_UMG_Team_Main:Btn_Rename_OnButtonClicked()
  self.ViewModel:OpenWidget("UMG_Team_Rename")
end

function c_UMG_Team_Main:Button_Gem_OnButtonClicked()
  self:OpenGemUI()
  self.ParentSubModule:OnGuideAction("GemGuide_Step2")
end

function c_UMG_Team_Main:OpenGemUI()
  local SwitchParamTable = {
    TmpTeamType = self.TeamUISystem.TmpTeamType,
    TmpTeamID = {
      self.TeamUISystem.TmpTeamID
    },
    PreviewTeamID = self.TeamUISystem.PreviewTeamID,
    Orginal = self:_GetGemEnterOrginal()
  }
  _SP.SystemFunctionController:SwitchMutexGroup("GemUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "TmpTeamShow", SwitchParamTable, false)
end

function c_UMG_Team_Main:_GetGemEnterOrginal()
  local E = _SP.MsgEnum.EnmTmpTeamType
  local TT = self.TeamUISystem.TmpTeamType
  if TT == E.ENM_TMP_TEAM_TYPE_WORLD or TT == E.ENM_TMP_TEAM_TYPE_MAP then
    return "1"
  end
  if TT == E.ENM_TMP_TEAM_TYPE_DUNGEON then
    return "2"
  end
  if TT == E.ENM_TMP_TEAM_TYPE_WANTED then
    return "3"
  end
  return "0"
end

function c_UMG_Team_Main:OnOutMain()
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamMain_InListBtnVis", UE.ESlateVisibility.Hidden)
end

function c_UMG_Team_Main:OnBackToMain()
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("TeamMain_InListBtnVis", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Team_Main:OnGamepadXKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_MainPanel")
  if not PanelLuaObject then
    return
  end
  PanelLuaObject:OnGamepadXKey()
end

function c_UMG_Team_Main:OnGamepadYKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_MainPanel")
  if not PanelLuaObject then
    return
  end
  PanelLuaObject:OnGamepadYKey()
end

return c_UMG_Team_Main

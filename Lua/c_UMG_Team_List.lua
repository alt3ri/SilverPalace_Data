local c_UMG_Team_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PCOrMobile = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
end

function c_UMG_Team_List:OnUnInitialize()
end

function c_UMG_Team_List:OnShow()
  local WidgetName = "UMG_Team_ListPanel"
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  self:SetWidgetLuaBindingValue("PCOrMobile", 0)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP[WidgetName], self.WidgetBP, self.ControllerID, PanelLuaObject.WidgetBP, PanelLuaObject.ControllerID)
  self.ViewModel:OpenWidget(WidgetName)
  self:PlayAnimation("Panel_In")
end

function c_UMG_Team_List:OnHidden()
  local WidgetName = "UMG_Team_ListPanel"
  self.ViewModel:CloseWidget(WidgetName)
end

function c_UMG_Team_List:OnExitKeyExecute()
  self.bExitFromKey = true
  self:OnClose()
  return true
end

function c_UMG_Team_List:Btn_Close_OnButtonClicked()
  self:OnClose()
end

function c_UMG_Team_List:Btn_Close_1_OnButtonClicked()
  self:OnClose()
end

function c_UMG_Team_List:OnClose()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.TeamUISystem:OnBackToMain()
end

function c_UMG_Team_List:OnGamepadBKey()
  self:OnClose()
end

function c_UMG_Team_List:OnGamepadXKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_ListPanel")
  if not PanelLuaObject then
    return
  end
  PanelLuaObject:Btn_FastFormation_OnButtonClicked()
end

function c_UMG_Team_List:OnGamepadYKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_ListPanel")
  if not PanelLuaObject then
    return
  end
  PanelLuaObject:OnGamepadYKey()
end

function c_UMG_Team_List:OnGamepadViewKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_ListPanel")
  if not PanelLuaObject or self.TeamUISystem == nil then
    return
  end
  local PreviewTeamId = self.TeamUISystem.PreviewTeamID
  if not PreviewTeamId then
    return
  end
  PanelLuaObject:OnClickChangeName(PreviewTeamId)
end

return c_UMG_Team_List

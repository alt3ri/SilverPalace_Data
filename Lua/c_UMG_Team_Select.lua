local c_UMG_Team_Select = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_Select:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PCOrMobile = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.TeamUISystem = self.ParentSubModule.SubSystems.TeamUISystem
  self.OnCloseSingleUI = self.TeamUISystem.OnCloseSingleUI:Register(self, self.CloseUI)
  self.IsBeforeMain = true
end

function c_UMG_Team_Select:OnUnInitialize()
  if self.OnCloseSingleUI and self.TeamUISystem.OnCloseSingleUI then
    self.TeamUISystem.OnCloseSingleUI:UnRegister(self.OnCloseSingleUI)
    self.OnCloseSingleUI = nil
  end
end

function c_UMG_Team_Select:OnShow()
  local WidgetName = "UMG_Team_SelectPanel"
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject(WidgetName)
  self:SetWidgetLuaBindingValue("PCOrMobile", 0)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP[WidgetName], self.WidgetBP, self.ControllerID, PanelLuaObject.WidgetBP, PanelLuaObject.ControllerID)
  self.ViewModel:OpenWidget(WidgetName)
end

function c_UMG_Team_Select:OnHidden()
  self.ViewModel:CloseWidget("UMG_Team_SelectPanel")
  self.ViewModel:OpenWidget("UMG_Team_Main")
  if not self.IsBeforeMain then
    self.ViewModel:OpenWidget("UMG_Team_List")
  end
  self.IsBeforeMain = true
  self:RemoveOperation()
end

function c_UMG_Team_Select:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if false == bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    self:OnGamepadBKey()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X then
    self:OnGamepadXKey()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
    self:OnGamepadYKey()
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_D_Down then
    self:OnGamepadDownKey()
    return true
  end
  return false
end

function c_UMG_Team_Select:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_Team_Select:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.OverlayAll:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1000012120},
    {DescID = 1000012121},
    {DescID = 1000012122}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_Team_Select:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_Team_Select:SetNotBeforeMain()
  self.IsBeforeMain = false
end

function c_UMG_Team_Select:OnExitKeyExecute()
  self.bExitFromKey = true
  self:OnClose()
  return true
end

function c_UMG_Team_Select:Btn_Close_OnButtonClicked()
  self:OnClose()
end

function c_UMG_Team_Select:Btn_Close_1_OnButtonClicked()
  self:OnClose()
end

function c_UMG_Team_Select:OnClose()
  if self.TeamUISystem.bIsSingle then
    self.TeamUISystem:OnClickSingleClose()
  else
    self.TeamUISystem:OnClickMultiClose()
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Team_Select:CloseUI()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Team_Select:OnGamepadBKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_SelectPanel")
  if not PanelLuaObject then
    self:OnClose()
    return
  end
  if not PanelLuaObject:OnGamepadBKey() then
    self:OnClose()
    return
  end
end

function c_UMG_Team_Select:OnGamepadXKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_SelectPanel")
  if not PanelLuaObject then
    return
  end
  PanelLuaObject:OnGamepadXKey()
end

function c_UMG_Team_Select:OnGamepadYKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_SelectPanel")
  if not PanelLuaObject then
    return
  end
  PanelLuaObject:OnGamepadYKey()
end

function c_UMG_Team_Select:OnGamepadDownKey()
  local PanelLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Team_SelectPanel")
  if not PanelLuaObject then
    return
  end
  PanelLuaObject:OnGamepadDownKey()
end

return c_UMG_Team_Select

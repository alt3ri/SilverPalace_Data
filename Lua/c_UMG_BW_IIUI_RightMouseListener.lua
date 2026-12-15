local c_UMG_BW_IIUI_RightMouseListener = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_RightMouseListener:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.bPressRightMouse = false
  self.ViewModel:OpenWidget(self.WidgetName)
  self.InspectItemUISystem = self:GetSubModuleSystem("InspectItemUISystem")
  self.CaseInspectInputSystem = self:GetSubModuleSystem("CaseInspectInput")
  self.OnRightMousePressHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnRightMousePress, self, self.OnRightMousePress)
  self.OnRightMouseReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnRightMouseRelease, self, self.OnRightMouseRelease)
end

function c_UMG_BW_IIUI_RightMouseListener:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnRightMousePressHandle)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnRightMouseReleaseHandle)
end

function c_UMG_BW_IIUI_RightMouseListener:OnShow()
end

function c_UMG_BW_IIUI_RightMouseListener:OnHidden()
end

function c_UMG_BW_IIUI_RightMouseListener:OnRightMousePress()
  if not self.bPressRightMouse then
    self.bPressRightMouse = true
    self.CaseInspectInputSystem:TryPressZoomButton()
  end
end

function c_UMG_BW_IIUI_RightMouseListener:OnRightMouseRelease()
  if self.bPressRightMouse then
    self.bPressRightMouse = false
    self.CaseInspectInputSystem:TryReleaseZoomButton()
  end
end

function c_UMG_BW_IIUI_RightMouseListener:BindEvent_Button_Focus_OnReleased()
  self.InspectItemUISystem:ShowUI()
end

return c_UMG_BW_IIUI_RightMouseListener

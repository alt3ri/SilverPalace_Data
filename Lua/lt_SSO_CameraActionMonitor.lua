local lt_SSO_CameraActionMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_CameraActionMonitor:GetName()
  return "CameraAction"
end

function lt_SSO_CameraActionMonitor:OnConstruct_Derived()
  self.CameraActionInstanceSubModule = self.ParentSubModule:GetOtherSubModule("CameraActionInstanceSubModule")
  if self.CameraActionInstanceSubModule ~= nil then
    self.BindID = self.CameraActionInstanceSubModule:RegisterCameraActionDisableOpenUIKeyDelegate(self, self.OnCameraAction)
  end
end

function lt_SSO_CameraActionMonitor:OnCameraAction(state)
  self:OnStateChanged(state)
end

function lt_SSO_CameraActionMonitor:OnUnInitialize_Derived()
  if self.CameraActionInstanceSubModule ~= nil and nil ~= self.BindID then
    self.CameraActionInstanceSubModule:UnRegisterCameraActionDisableOpenUIKeyDelegate(self.BindID)
    self.BindID = nil
  end
end

return _SP.LuaClass(lt_SSO_CameraActionMonitor)

local lt_SSO_VehicleInteractStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_VehicleInteractStateMonitor:OnConstruct_Derived()
  self.InteractStatusHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnVehicleInteractStatusChanged, self, self.OnVehicleInteractStatusChanged)
  if not self.InteractStatusHandle then
    _SP.Logger.LogError("lt_SSO_VehicleInteractStateMonitor:OnConstruct_Derived RegisterCppEvent OnVehicleInteractStatusChanged Failed")
  end
end

function lt_SSO_VehicleInteractStateMonitor:OnVehicleInteractStatusChanged(Packed)
  local InteractState, VehicleState, VehicleSubstate = UE.USPVehicleSubsystem.UnpackInteractPayload(Packed)
  local bSuppressFailureToast = UE.USPVehicleSubsystem.IsInteractFailureToastSuppressed(Packed)
  _SP.Logger.LogWithGFrameNumber("[SystemStateObserver] %s InteractState = %s", self:GetName(), tostring(InteractState))
  self.OnMoitorAwakeDelegate:Broadcast(InteractState, self.Type, bSuppressFailureToast)
end

function lt_SSO_VehicleInteractStateMonitor:OnUnInitialize_Derived()
  if self.InteractStatusHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.InteractStatusHandle)
    self.InteractStatusHandle = nil
  end
end

function lt_SSO_VehicleInteractStateMonitor:GetName()
  return "VehicleInteractState"
end

return _SP.LuaClass(lt_SSO_VehicleInteractStateMonitor)

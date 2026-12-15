local lt_SSO_VehicleStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_VehicleStateMonitor:OnConstruct_Derived()
  self.CurrentTargetState = UE.EVehicleState.None
  self.InteractStatusHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnVehicleInteractStatusChanged, self, self.OnVehicleInteractStatusChanged)
  if not self.InteractStatusHandle then
    _SP.Logger.LogError("lt_SSO_VehicleStateMonitor:OnConstruct_Derived RegisterCppEvent OnVehicleInteractStatusChanged Failed")
  end
end

function lt_SSO_VehicleStateMonitor:OnVehicleInteractStatusChanged(Packed)
  local InteractState, VehicleState, VehicleSubstate = UE.USPVehicleSubsystem.UnpackInteractPayload(Packed)
  self:OnStateChanged(VehicleState)
end

function lt_SSO_VehicleStateMonitor:OnStateChanged(NewState)
  if self.CurrentTargetState ~= NewState then
    _SP.Logger.LogWithGFrameNumber("[SystemStateObserver] %s VehicleState = %s", self:GetName(), tostring(NewState))
    self.CurrentTargetState = NewState
    self.OnMoitorAwakeDelegate:Broadcast(NewState, self.Type)
  end
end

function lt_SSO_VehicleStateMonitor:OnUnInitialize_Derived()
  if self.InteractStatusHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.InteractStatusHandle)
    self.InteractStatusHandle = nil
  end
end

function lt_SSO_VehicleStateMonitor:GetName()
  return "VehicleState"
end

return _SP.LuaClass(lt_SSO_VehicleStateMonitor)

local lt_SSO_VehicleSubstateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_VehicleSubstateMonitor:OnConstruct_Derived()
  self.CurrentTargetState = UE.EVehicleSubstate.None
  self.InteractStatusHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnVehicleInteractStatusChanged, self, self.OnVehicleInteractStatusChanged)
  if not self.InteractStatusHandle then
    _SP.Logger.LogError("lt_SSO_VehicleSubstateMonitor:OnConstruct_Derived RegisterCppEvent OnVehicleInteractStatusChanged Failed")
  end
end

function lt_SSO_VehicleSubstateMonitor:OnVehicleInteractStatusChanged(Packed)
  local InteractState, VehicleState, VehicleSubstate = UE.USPVehicleSubsystem.UnpackInteractPayload(Packed)
  self:OnStateChanged(VehicleSubstate)
end

function lt_SSO_VehicleSubstateMonitor:OnStateChanged(NewState)
  if self.CurrentTargetState ~= NewState then
    _SP.Logger.LogWithGFrameNumber("[SystemStateObserver] %s VehicleSubstate = %s", self:GetName(), tostring(NewState))
    self.CurrentTargetState = NewState
    self.OnMoitorAwakeDelegate:Broadcast(NewState, self.Type)
  end
end

function lt_SSO_VehicleSubstateMonitor:OnUnInitialize_Derived()
  if self.InteractStatusHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.InteractStatusHandle)
    self.InteractStatusHandle = nil
  end
end

function lt_SSO_VehicleSubstateMonitor:GetName()
  return "VehicleSubstate"
end

return _SP.LuaClass(lt_SSO_VehicleSubstateMonitor)

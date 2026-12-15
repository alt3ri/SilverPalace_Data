local lt_SSO_RidingStateMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/lt_Monitors/lt_SSO_MonitorBase")

function lt_SSO_RidingStateMonitor:OnConstruct_Derived()
  self.RidingStateChangedDelay = self.ParentSubModule.SubModuleConfig.RidingStateChangedDelay or 1.0
  self.TimerEvent_StateChanged = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_StateChanged:Bind(self, self.OnDelayTimerTriggered)
  self.RoleManagerModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  self.CacheState = false
end

function lt_SSO_RidingStateMonitor:TryBindEvents()
  return self:TryBindVehicleEvents()
end

function lt_SSO_RidingStateMonitor:OnCoreTick_Derived(dt, CharacterInfoFacade)
  local _, IsRiding = CharacterInfoFacade:GetRidingMode()
  if self.RoleManagerModule then
    local IsTransioning = self.RoleManagerModule:IsTransitingRidingState()
    IsRiding = IsRiding or IsTransioning
  end
  self:OnStateChanged(IsRiding)
end

function lt_SSO_RidingStateMonitor:OnUnInitialize_Derived()
  if self.TimerEvent_StateChanged ~= nil then
    self.TimerEvent_StateChanged:UnBind()
    self.TimerEvent_StateChanged = nil
  end
end

function lt_SSO_RidingStateMonitor:StartTriggerTimer(newState)
  if self.CacheState ~= newState then
    self.CacheState = newState
    self.TimerEvent_StateChanged:Reset()
    self.TimerEvent_StateChanged:Start(false, self.RidingStateChangedDelay)
  end
end

function lt_SSO_RidingStateMonitor:GM_ChangeState(newState)
  self.CacheState = newState
  self.CurrentTargetState = newState
  self.OnMoitorAwakeDelegate:Broadcast(newState, self.Type)
end

function lt_SSO_RidingStateMonitor:OnDelayTimerTriggered()
  self:OnStateChanged(self.CacheState)
end

function lt_SSO_RidingStateMonitor:GetName()
  return "RidingState"
end

return _SP.LuaClass(lt_SSO_RidingStateMonitor)

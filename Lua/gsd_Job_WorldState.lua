local gsd_Job_WorldState = _SP.MakeClass("Module/CommonSubModule/SubModule_GameplaySystemDispatcher/Jobs/gsd_Job_Base")

function gsd_Job_WorldState:OnConstruct(targetWorldState, bEnter)
  self.TargetWorldState = targetWorldState
  local sfc_module = _SP.SystemFunctionController:GetModule(true)
  if sfc_module then
    self._switch_controller = sfc_module:GetSubModuleSystem("SystemFunctionSwitchController")
  end
  local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if bEnter then
    if CurrentWorldState == targetWorldState then
      self.IsJobFinished = true
    else
      self.IsJobFinished = false
      self.TimeOutDuration = 2
      self.OnWorldStateEnterBindID = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateChanged)
      self.OnWorldStateLeaveBindID = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnWorldStateChanged)
      self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
    end
    self:EnterWorldState()
  else
    self.IsJobFinished = true
    self:LeaveWorldState()
  end
end

function gsd_Job_WorldState:OnCoreTick(DeltaTime)
  if self.TimeOutDuration > 0 then
    self.TimeOutDuration = self.TimeOutDuration - DeltaTime
  else
    local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
    _SP.Logger.LogError("[GameplaySystemDispatcher] gsd_Job_WorldState ChangeWorldState TimeOut, target: %s, current: %s", self.TargetWorldState, CurrentWorldState)
    self.IsJobFinished = true
    self:ClearTimer()
  end
end

function gsd_Job_WorldState:ClearTimer()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function gsd_Job_WorldState:OnUnInitialize()
  if self.OnWorldStateEnterBindID then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterBindID)
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnWorldStateLeaveBindID)
  end
  self:ClearTimer()
end

function gsd_Job_WorldState:OnWorldStateChanged(FromWorldState, ToWorldState)
  local CurrentWorldState = ToWorldState.EWS
  if not self.IsJobFinished and self.TargetWorldState then
    self.IsJobFinished = self.TargetWorldState == CurrentWorldState
    if self.IsJobFinished then
      self:ClearTimer()
    end
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] gsd_Job_WorldState OnWorldStateChanged Success Current WS is %s", tostring(CurrentWorldState))
  end
end

function gsd_Job_WorldState:EnterWorldState()
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] EnterWorldState %s", tostring(self.TargetWorldState))
  if self._switch_controller then
    self._switch_controller:EnterWorldState(self.TargetWorldState)
  else
    _SP.WorldStateSystem:EnterState(self.TargetWorldState)
  end
end

function gsd_Job_WorldState:LeaveWorldState()
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] LeaveWorldState %s", tostring(self.TargetWorldState))
  if self._switch_controller then
    self._switch_controller:LeaveWorldState(self.TargetWorldState)
  else
    _SP.WorldStateSystem:LeaveState(self.TargetWorldState)
  end
end

function gsd_Job_WorldState:IsFinished()
  return self.IsJobFinished
end

function gsd_Job_WorldState:GetShowString()
  return string.format("WorldState %s", self.TargetWorldState ~= nil and tostring(self.TargetWorldState) or "")
end

return gsd_Job_WorldState

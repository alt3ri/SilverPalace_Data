local s_BW_PT_StationPuzzle_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local EventTypeMultiplier = 100
local LogicEventKeys = {
  Approaching = "Approaching",
  Arrived = "Arrived",
  Departing = "Departing",
  Idle = "Idle"
}
local CountdownSentinel = {
  BrakePause = {
    MinVal = -1.9,
    MaxVal = -1.1,
    Value = -1.5
  }
}

function s_BW_PT_StationPuzzle_Manager:OnConstruct()
  self.StationLogicState = {}
  self.StationPuzzleMap = {}
  self.PendingActivation = {}
  self.DirtyPuzzles = {}
  self.BrakePausedStations = {}
  self.bFightPaused = false
  self.bPrintLog = false
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnLeaveWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.StationPuzzleEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnStationPuzzleEvent, self, self.OnStationPuzzleEvent)
end

function s_BW_PT_StationPuzzle_Manager:OnInitialize()
end

function s_BW_PT_StationPuzzle_Manager:OnCoreTick(DeltaTime)
  if self.bFightPaused then
    return
  end
  if next(self.DirtyPuzzles) then
    local dirtyList = self.DirtyPuzzles
    self.DirtyPuzzles = {}
    for puzzleID, _ in pairs(dirtyList) do
      self:RefreshPuzzleVisibility(puzzleID)
    end
  end
end

function s_BW_PT_StationPuzzle_Manager:OnUnInitialize()
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnLeaveWorldStateHandle)
  local PuzzleModule = self:GetPuzzleModule()
  if PuzzleModule then
    for puzzleID, _ in pairs(self.StationPuzzleMap) do
      PuzzleModule:UnRegisterPuzzleCreateFinish(puzzleID)
      PuzzleModule:DestroyPuzzleInstance(puzzleID)
    end
  end
  self.StationLogicState = {}
  self.StationPuzzleMap = {}
  self.PendingActivation = {}
  self.DirtyPuzzles = {}
  self.BrakePausedStations = {}
  if self.StationPuzzleEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.StationPuzzleEventID)
    self.StationPuzzleEventID = nil
  end
end

function s_BW_PT_StationPuzzle_Manager:GetPuzzleModule()
  return _SP.ModuleManager:GetSubModule("PuzzleModule")
end

function s_BW_PT_StationPuzzle_Manager:GetTramSystem()
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UTramSystem.StaticClass())
end

function s_BW_PT_StationPuzzle_Manager:GetCableCarSystem()
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UCableCarSystem.StaticClass())
end

function s_BW_PT_StationPuzzle_Manager:QueryStationCountdown(puzzleID)
  local TramSystem = self:GetTramSystem()
  if TramSystem then
    local countdown = TramSystem:GetStationCountdown(puzzleID)
    if countdown >= 0 then
      return countdown
    end
  end
  local CableCarSystem = self:GetCableCarSystem()
  if CableCarSystem then
    local countdown = CableCarSystem:GetStationCountdown(puzzleID)
    if countdown >= 0 then
      return countdown
    end
  end
  return -1
end

function s_BW_PT_StationPuzzle_Manager:OnStationPuzzleEvent(param)
  local puzzleID = math.floor(param / EventTypeMultiplier)
  local eventType = param % EventTypeMultiplier
  if 0 == puzzleID then
    return
  end
  if eventType == UE.ETransitStationPuzzleEventType.DecelerateStart then
    self:OnVehicleEvent(puzzleID, LogicEventKeys.Approaching)
  elseif eventType == UE.ETransitStationPuzzleEventType.Arrive then
    self:OnVehicleEvent(puzzleID, LogicEventKeys.Arrived)
  elseif eventType == UE.ETransitStationPuzzleEventType.Depart then
    self:OnVehicleEvent(puzzleID, LogicEventKeys.Departing)
  elseif eventType == UE.ETransitStationPuzzleEventType.AccelerateEnd then
    self:OnVehicleEvent(puzzleID, LogicEventKeys.Idle)
  elseif eventType == UE.ETransitStationPuzzleEventType.Create then
    self:OnPuzzleCreate(puzzleID)
  elseif eventType == UE.ETransitStationPuzzleEventType.Activate then
    self:OnPuzzleActivate(puzzleID)
  elseif eventType == UE.ETransitStationPuzzleEventType.Deactivate then
    self:OnPuzzleDeactivate(puzzleID)
  elseif eventType == UE.ETransitStationPuzzleEventType.Delete then
    self:OnPuzzleDelete(puzzleID)
  elseif eventType == UE.ETransitStationPuzzleEventType.Resync then
    self:OnResync(puzzleID)
  elseif eventType == UE.ETransitStationPuzzleEventType.RouteRemoved then
    self:OnRouteRemoved(puzzleID)
  elseif eventType == UE.ETransitStationPuzzleEventType.BrakePause then
    self:OnBrakePause(puzzleID)
  elseif eventType == UE.ETransitStationPuzzleEventType.BrakeResume then
    self:OnBrakeResume(puzzleID)
  end
end

function s_BW_PT_StationPuzzle_Manager:GetOrCreateLogicState(puzzleID)
  local state = self.StationLogicState[puzzleID]
  if not state then
    state = {CurrentEventKey = nil, Countdown = -1}
    self.StationLogicState[puzzleID] = state
  end
  return state
end

function s_BW_PT_StationPuzzle_Manager:IsBrakePauseCountdown(countdown)
  local brakePause = CountdownSentinel.BrakePause
  return countdown > brakePause.MinVal and countdown < brakePause.MaxVal
end

function s_BW_PT_StationPuzzle_Manager:OnVehicleEvent(puzzleID, logicEventKey)
  local logicState = self:GetOrCreateLogicState(puzzleID)
  logicState.CurrentEventKey = logicEventKey
  self:TryDispatchToPuzzle(puzzleID)
end

function s_BW_PT_StationPuzzle_Manager:OnResync(puzzleID)
  if self.BrakePausedStations[puzzleID] then
    return
  end
  local logicState = self:GetOrCreateLogicState(puzzleID)
  local countdown = self:QueryStationCountdown(puzzleID)
  logicState.Countdown = countdown
  local bLog
  local lastLogged = logicState.LastLoggedCountdown
  if nil == lastLogged or math.abs(countdown - lastLogged) >= 1.0 then
    bLog = true
    logicState.LastLoggedCountdown = countdown
  else
    bLog = false
  end
  local entry = self.StationPuzzleMap[puzzleID]
  if entry and entry.bCurrentlyShowing then
    local PuzzleModule = self:GetPuzzleModule()
    if PuzzleModule then
      local PuzzleInstance = PuzzleModule:GetPuzzleInstance(puzzleID)
      if PuzzleInstance then
        self:DispatchCountdown(puzzleID, PuzzleInstance, countdown, bLog)
      end
    end
  end
end

function s_BW_PT_StationPuzzle_Manager:OnBrakePause(puzzleID)
  local logicState = self:GetOrCreateLogicState(puzzleID)
  logicState.Countdown = CountdownSentinel.BrakePause.Value
  self.BrakePausedStations[puzzleID] = true
  local entry = self.StationPuzzleMap[puzzleID]
  if entry and entry.bCurrentlyShowing then
    local PuzzleModule = self:GetPuzzleModule()
    if PuzzleModule then
      local PuzzleInstance = PuzzleModule:GetPuzzleInstance(puzzleID)
      if PuzzleInstance then
        self:DispatchCountdown(puzzleID, PuzzleInstance, CountdownSentinel.BrakePause.Value)
      end
    end
  end
end

function s_BW_PT_StationPuzzle_Manager:OnBrakeResume(puzzleID)
  self.BrakePausedStations[puzzleID] = nil
  self:OnResync(puzzleID)
end

function s_BW_PT_StationPuzzle_Manager:TryDispatchToPuzzle(puzzleID)
  local logicState = self.StationLogicState[puzzleID]
  if not logicState then
    return
  end
  local entry = self.StationPuzzleMap[puzzleID]
  if not entry or not entry.bCurrentlyShowing then
    if logicState.CurrentEventKey == LogicEventKeys.Idle then
      logicState.CurrentEventKey = nil
    end
    return
  end
  local PuzzleModule = self:GetPuzzleModule()
  if not PuzzleModule then
    return
  end
  local PuzzleInstance = PuzzleModule:GetPuzzleInstance(puzzleID)
  if not PuzzleInstance or not PuzzleInstance:IsPuzzleObjectsReady() then
    return
  end
  if logicState.CurrentEventKey and logicState.CurrentEventKey ~= entry.LastSentEventKey then
    self:DispatchLogicEvent(puzzleID, PuzzleInstance, logicState.CurrentEventKey)
    entry.LastSentEventKey = logicState.CurrentEventKey
  end
  if entry.LastSentEventKey == LogicEventKeys.Arrived or entry.LastSentEventKey == LogicEventKeys.Departing or entry.LastSentEventKey == LogicEventKeys.Idle then
    if self.BrakePausedStations[puzzleID] then
      logicState.Countdown = CountdownSentinel.BrakePause.Value
      self:DispatchCountdown(puzzleID, PuzzleInstance, CountdownSentinel.BrakePause.Value)
    else
      local countdown = self:QueryStationCountdown(puzzleID)
      logicState.Countdown = countdown
      self:DispatchCountdown(puzzleID, PuzzleInstance, countdown)
    end
  end
  if entry.LastSentEventKey == LogicEventKeys.Idle then
    logicState.CurrentEventKey = nil
    entry.LastSentEventKey = nil
  end
end

function s_BW_PT_StationPuzzle_Manager:OnPuzzleCreate(puzzleID)
  if self.StationPuzzleMap[puzzleID] then
    _SP.Logger.LogFormat("[StationPuzzle] Create skipped, already exists: PuzzleID=%d", puzzleID)
    return
  end
  local PuzzleModule = self:GetPuzzleModule()
  if not PuzzleModule then
    _SP.Logger.LogWarn("[StationPuzzle] PuzzleModule not found")
    return
  end
  PuzzleModule:CreatePuzzleInstance(puzzleID)
  local pendingActivated = self.PendingActivation[puzzleID] or false
  self.PendingActivation[puzzleID] = nil
  self.StationPuzzleMap[puzzleID] = {
    bReady = false,
    bActivated = pendingActivated,
    bCurrentlyShowing = false,
    LastSentEventKey = nil
  }
  PuzzleModule:RegisterPuzzleCreateFinish(puzzleID, self, function()
    local entry = self.StationPuzzleMap[puzzleID]
    if entry then
      entry.bReady = true
      self.DirtyPuzzles[puzzleID] = true
      _SP.Logger.LogFormat("[StationPuzzle]ReadyCallback fired: PuzzleID=%d, bActivated=%s", puzzleID, tostring(entry.bActivated))
    else
      _SP.Logger.LogWarn("[StationPuzzle]ReadyCallback fired but entry gone: PuzzleID=%d", puzzleID)
    end
  end)
  local PuzzleInstance = PuzzleModule:GetPuzzleInstance(puzzleID)
  local bSyncReady = PuzzleInstance and PuzzleInstance:IsPuzzleObjectsReady() or false
  if bSyncReady then
    local entry = self.StationPuzzleMap[puzzleID]
    if entry then
      entry.bReady = true
      self.DirtyPuzzles[puzzleID] = true
    end
  end
  _SP.Logger.LogFormat("[StationPuzzle]Puzzle Create: PuzzleID=%d, pendingActivated=%s, bSyncReady=%s, hasInstance=%s", puzzleID, tostring(pendingActivated), tostring(bSyncReady), tostring(nil ~= PuzzleInstance))
end

function s_BW_PT_StationPuzzle_Manager:OnPuzzleActivate(puzzleID)
  local entry = self.StationPuzzleMap[puzzleID]
  if not entry then
    self.PendingActivation[puzzleID] = true
    return
  end
  entry.bActivated = true
  self.DirtyPuzzles[puzzleID] = true
  _SP.Logger.LogFormat("[StationPuzzle]Puzzle Activate: PuzzleID=%d, bReady=%s", puzzleID, tostring(entry.bReady))
end

function s_BW_PT_StationPuzzle_Manager:OnPuzzleDeactivate(puzzleID)
  local entry = self.StationPuzzleMap[puzzleID]
  if not entry then
    self.PendingActivation[puzzleID] = false
    return
  end
  entry.bActivated = false
  self.DirtyPuzzles[puzzleID] = true
  _SP.Logger.LogFormat("[StationPuzzle]Puzzle Deactivate: PuzzleID=%d", puzzleID)
end

function s_BW_PT_StationPuzzle_Manager:OnPuzzleDelete(puzzleID)
  local entry = self.StationPuzzleMap[puzzleID]
  if not entry then
    self.PendingActivation[puzzleID] = nil
    self.DirtyPuzzles[puzzleID] = nil
    self.BrakePausedStations[puzzleID] = nil
    return
  end
  local PuzzleModule = self:GetPuzzleModule()
  if PuzzleModule then
    PuzzleModule:UnRegisterPuzzleCreateFinish(puzzleID)
    PuzzleModule:DestroyPuzzleInstance(puzzleID)
  end
  self.StationPuzzleMap[puzzleID] = nil
  self.PendingActivation[puzzleID] = nil
  self.DirtyPuzzles[puzzleID] = nil
  self.BrakePausedStations[puzzleID] = nil
  _SP.Logger.LogFormat("[StationPuzzle]Puzzle Delete: PuzzleID=%d, wasShowing=%s, wasReady=%s, wasActivated=%s", puzzleID, tostring(entry.bCurrentlyShowing), tostring(entry.bReady), tostring(entry.bActivated))
end

function s_BW_PT_StationPuzzle_Manager:OnRouteRemoved(puzzleID)
  self:OnPuzzleDelete(puzzleID)
  self.StationLogicState[puzzleID] = nil
  self.BrakePausedStations[puzzleID] = nil
  _SP.Logger.LogFormat("[StationPuzzle]RouteRemoved: PuzzleID=%d", puzzleID)
end

function s_BW_PT_StationPuzzle_Manager:RefreshPuzzleVisibility(puzzleID)
  local entry = self.StationPuzzleMap[puzzleID]
  if not entry then
    _SP.Logger.LogWarn("[StationPuzzle]RefreshVisibility BAIL: no entry, PuzzleID=%d", puzzleID)
    return
  end
  local bShouldShow = entry.bReady and entry.bActivated
  local PuzzleModule = self:GetPuzzleModule()
  if not PuzzleModule then
    _SP.Logger.LogWarn("[StationPuzzle]RefreshVisibility BAIL: no PuzzleModule, PuzzleID=%d, bReady=%s, bActivated=%s", puzzleID, tostring(entry.bReady), tostring(entry.bActivated))
    return
  end
  local PuzzleInstance = PuzzleModule:GetPuzzleInstance(puzzleID)
  if not PuzzleInstance then
    _SP.Logger.LogWarn("[StationPuzzle]RefreshVisibility BAIL: no PuzzleInstance, PuzzleID=%d, bReady=%s, bActivated=%s", puzzleID, tostring(entry.bReady), tostring(entry.bActivated))
    return
  end
  if bShouldShow and not entry.bCurrentlyShowing then
    if not PuzzleInstance:IsPuzzleObjectsReady() then
      _SP.Logger.LogWarn("[StationPuzzle]RefreshVisibility BAIL: bAllReady=false, PuzzleID=%d, bReady=%s, bActivated=%s, PuzzleState=%s", puzzleID, tostring(entry.bReady), tostring(entry.bActivated), tostring(PuzzleInstance.PuzzleState))
      return
    end
    for _, PuzzleObject in pairs(PuzzleInstance.PuzzleObjects) do
      local Handle = PuzzleObject:GetHandle()
      if nil ~= Handle then
        Handle.StateFlowItem:ResetToStartState()
        Handle.StateFlowItem:ResetAllParam()
      end
    end
    PuzzleInstance:SetAllInteractingObjectActive()
    entry.bCurrentlyShowing = true
    self:SyncStateToPuzzle(puzzleID)
  elseif not bShouldShow and entry.bCurrentlyShowing then
    if PuzzleInstance:IsPuzzleObjectsReady() then
      PuzzleInstance:SetAllInteractingObjectDeActive()
    end
    entry.bCurrentlyShowing = false
    entry.LastSentEventKey = nil
  else
    _SP.Logger.LogFormat("[StationPuzzle]RefreshVisibility NOP: PuzzleID=%d, bReady=%s, bActivated=%s, bCurrentlyShowing=%s", puzzleID, tostring(entry.bReady), tostring(entry.bActivated), tostring(entry.bCurrentlyShowing))
  end
end

function s_BW_PT_StationPuzzle_Manager:SyncStateToPuzzle(puzzleID)
  local entry = self.StationPuzzleMap[puzzleID]
  if not entry or not entry.bCurrentlyShowing then
    return
  end
  local PuzzleModule = self:GetPuzzleModule()
  if not PuzzleModule then
    return
  end
  local PuzzleInstance = PuzzleModule:GetPuzzleInstance(puzzleID)
  if not PuzzleInstance or not PuzzleInstance:IsPuzzleObjectsReady() then
    return
  end
  local logicState = self.StationLogicState[puzzleID]
  local countdown
  if self.BrakePausedStations[puzzleID] then
    countdown = CountdownSentinel.BrakePause.Value
    if logicState then
      logicState.Countdown = countdown
    end
    self:DispatchCountdown(puzzleID, PuzzleInstance, countdown)
  else
    countdown = self:QueryStationCountdown(puzzleID)
    if logicState then
      logicState.Countdown = countdown
    end
    self:DispatchCountdown(puzzleID, PuzzleInstance, countdown)
  end
  local eventKey = logicState and logicState.CurrentEventKey or "nil"
  if self.bPrintLog then
    _SP.Logger.LogFormat("[StationPuzzle]SyncState: PuzzleID=%d, Countdown=%.2fs, CurrentEventKey=%s, hasLogicState=%s", puzzleID, countdown, tostring(eventKey), tostring(nil ~= logicState))
  end
  if logicState and logicState.CurrentEventKey then
    self:DispatchLogicEvent(puzzleID, PuzzleInstance, logicState.CurrentEventKey)
    entry.LastSentEventKey = logicState.CurrentEventKey
    if logicState.CurrentEventKey == LogicEventKeys.Idle then
      logicState.CurrentEventKey = nil
      entry.LastSentEventKey = nil
    end
  end
end

function s_BW_PT_StationPuzzle_Manager:OnEnterWorldState(fromState, toState)
  if toState.EWS == UE.EWorldState.EWS_PreFight then
    self.bFightPaused = true
    local PuzzleModule = self:GetPuzzleModule()
    for puzzleID, entry in pairs(self.StationPuzzleMap) do
      if entry.bCurrentlyShowing then
        if PuzzleModule then
          local PuzzleInstance = PuzzleModule:GetPuzzleInstance(puzzleID)
          if PuzzleInstance and PuzzleInstance:IsPuzzleObjectsReady() then
            PuzzleInstance:SetAllInteractingObjectDeActive()
          end
        end
        entry.bCurrentlyShowing = false
        entry.LastSentEventKey = nil
      end
    end
    _SP.Logger.Log("[StationPuzzle] OnEnterWorldState: PreFight - All puzzles hidden")
  end
end

function s_BW_PT_StationPuzzle_Manager:OnLeaveWorldState(fromState, toState)
  if fromState.EWS == UE.EWorldState.EWS_PostFight then
    self.bFightPaused = false
    for puzzleID, entry in pairs(self.StationPuzzleMap) do
      if entry.bReady and entry.bActivated then
        self.DirtyPuzzles[puzzleID] = true
      end
    end
    _SP.Logger.Log("[StationPuzzle] OnLeaveWorldState: PostFight - Dirty puzzles marked for re-show")
  end
end

function s_BW_PT_StationPuzzle_Manager:DispatchCountdown(puzzleID, PuzzleInstance, countdown, bLog)
  if not PuzzleInstance:IsPuzzleObjectsReady() then
    return
  end
  if self.BrakePausedStations[puzzleID] and not self:IsBrakePauseCountdown(countdown) then
    return
  end
  if countdown < 0 and not self:IsBrakePauseCountdown(countdown) then
    countdown = -1
  end
  local floatCountdown = self:IsBrakePauseCountdown(countdown) and countdown or countdown + 1.0E-4
  for ObjectKey, PuzzleObject in pairs(PuzzleInstance.PuzzleObjects) do
    local Handle = PuzzleObject:GetHandle()
    if nil ~= Handle then
      Handle:SetParamValue(floatCountdown)
    end
  end
  if false ~= bLog and self.bPrintLog then
    _SP.Logger.LogFormat("[StationPuzzle] DispatchCountdown: PuzzleID=%d, Countdown=%.2fs", puzzleID, countdown)
  end
end

function s_BW_PT_StationPuzzle_Manager:DispatchLogicEvent(puzzleID, PuzzleInstance, logicEventKey)
  if not PuzzleInstance:IsPuzzleObjectsReady() then
    return
  end
  for ObjectKey, PuzzleObject in pairs(PuzzleInstance.PuzzleObjects) do
    local Handle = PuzzleObject:GetHandle()
    if nil ~= Handle then
      Handle:SendLogicEvent(logicEventKey)
    end
  end
  if self.bPrintLog then
    _SP.Logger.LogFormat("[StationPuzzle] SendLogicEvent Done: PuzzleID=%d, Key=%s", puzzleID, logicEventKey)
  end
end

function s_BW_PT_StationPuzzle_Manager:EnablePrintLog(bEnable)
  self.bPrintLog = bEnable
end

return s_BW_PT_StationPuzzle_Manager

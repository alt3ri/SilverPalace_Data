local lc_B_ScorePlayer = {}
local PLAYER_STATE = {
  Idle = "Idle",
  Playing = "Playing",
  Paused = "Paused",
  Finished = "Finished"
}
local STEP_STATE = {
  Pending = "Pending",
  Running = "Running",
  Done = "Done"
}
local SPY_PHASE = {
  Enter = "Enter",
  Leave = "Leave",
  PlayAll = "PlayAll"
}
local DEFAULT_HANDLER_TIMEOUT = 10
lc_B_ScorePlayer.PLAYER_STATE = PLAYER_STATE
lc_B_ScorePlayer.STEP_STATE = STEP_STATE
lc_B_ScorePlayer.SPY_PHASE = SPY_PHASE

function lc_B_ScorePlayer:OnConstruct(steps)
  self.Steps = steps or {}
  self.Handlers = {}
  self.Grouper = self._DefaultGrouper
  self.Groups = self.Grouper(self.Steps)
  self.GroupCursor = 0
  self.LiveChips = 0
  self.LiveMult = 0
  self.State = PLAYER_STATE.Idle
  self.GlobalSpy = nil
  self._completeFired = false
  self.OnCompleteCallback = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function lc_B_ScorePlayer._DefaultGrouper(steps)
  local groups = {}
  for i = 1, #steps do
    groups[i] = {
      steps = {
        steps[i]
      }
    }
  end
  return groups
end

function lc_B_ScorePlayer:SetStepGrouper(fn)
  self.Grouper = fn or self._DefaultGrouper
  self:_RebuildGroups()
end

function lc_B_ScorePlayer:_RebuildGroups()
  self.Groups = self.Grouper(self.Steps)
  self.GroupCursor = 0
end

function lc_B_ScorePlayer:RegisterHandler(stepType, handler)
  if type(stepType) ~= "string" then
    _SP.Logger.LogError("[ScorePlayer] stepType must be string")
    return
  end
  if type(handler) ~= "table" then
    _SP.Logger.LogError("[ScorePlayer] handler must be table")
    return
  end
  if type(handler.OnEnter) ~= "function" then
    _SP.Logger.LogError("[ScorePlayer] handler.OnEnter required")
    return
  end
  if "function" ~= type(handler.IsDone) then
    _SP.Logger.LogError("[ScorePlayer] handler.IsDone required")
    return
  end
  self.Handlers[stepType] = handler
end

function lc_B_ScorePlayer:UnregisterHandler(stepType)
  self.Handlers[stepType] = nil
end

function lc_B_ScorePlayer:SetGlobalSpy(fn)
  self.GlobalSpy = fn
end

function lc_B_ScorePlayer:BindCompleteCallBack(luaobject, onComplete, ...)
  return self.OnCompleteCallback:Register(luaobject, onComplete, ...)
end

function lc_B_ScorePlayer:Start()
  if self.State == PLAYER_STATE.Idle or self.State == PLAYER_STATE.Paused then
    self.State = PLAYER_STATE.Playing
  end
end

function lc_B_ScorePlayer:Pause()
  if self.State == PLAYER_STATE.Playing then
    self.State = PLAYER_STATE.Paused
  end
end

function lc_B_ScorePlayer:Resume()
  if self.State == PLAYER_STATE.Paused then
    self.State = PLAYER_STATE.Playing
  end
end

function lc_B_ScorePlayer:Tick(dt)
  if self.State ~= PLAYER_STATE.Playing then
    return
  end
  while self:HasNext() do
    local group = self:_PeekFrontGroup()
    if nil == group then
      break
    end
    local advanced = self:_TickGroup(group, dt)
    if not advanced then
      break
    end
  end
  self:_TryFireComplete()
end

function lc_B_ScorePlayer:_TickGroup(group, dt)
  local allDone = true
  for _, step in ipairs(group.steps) do
    if step._state == nil or step._state == STEP_STATE.Pending then
      self:_ApplyStepDelta(step)
      local h = self.Handlers[step.Type]
      if nil == h then
        step._state = STEP_STATE.Done
      else
        step._handler = h
        step._timer = 0
        if self.GlobalSpy then
          self.GlobalSpy(SPY_PHASE.Enter, step)
        end
        h:OnEnter(step)
        step._state = STEP_STATE.Running
      end
    end
    if step._state == STEP_STATE.Running then
      step._timer = (step._timer or 0) + (dt or 0)
      local h = step._handler
      local done = h:IsDone(step)
      local timeout = h.Timeout or DEFAULT_HANDLER_TIMEOUT
      if not done and timeout <= step._timer then
        _SP.Logger.LogWarn(string.format("[ScorePlayer] step timeout, force done. type=%s timer=%.2f timeout=%.2f", tostring(step.Type), step._timer, timeout))
        done = true
      end
      if done then
        if h.OnLeave then
          h:OnLeave(step)
        end
        if self.GlobalSpy then
          self.GlobalSpy(SPY_PHASE.Leave, step)
        end
        step._state = STEP_STATE.Done
      else
        allDone = false
      end
    end
  end
  if allDone then
    self:_PopGroup()
    return true
  end
  return false
end

function lc_B_ScorePlayer:Advance()
  local group = self:_PeekFrontGroup()
  if nil == group then
    self:_TryFireComplete()
    return
  end
  for _, step in ipairs(group.steps) do
    if nil == step._state or step._state == STEP_STATE.Pending then
      self:_ApplyStepDelta(step)
      local h = self.Handlers[step.Type]
      if nil ~= h then
        step._handler = h
        step._timer = 0
        if self.GlobalSpy then
          self.GlobalSpy(SPY_PHASE.Enter, step)
        end
        h:OnEnter(step)
        if h.OnLeave then
          h:OnLeave(step)
        end
        if self.GlobalSpy then
          self.GlobalSpy(SPY_PHASE.Leave, step)
        end
      end
      step._state = STEP_STATE.Done
    elseif step._state == STEP_STATE.Running then
      local h = step._handler
      if h and h.OnLeave then
        h:OnLeave(step)
      end
      if self.GlobalSpy then
        self.GlobalSpy(SPY_PHASE.Leave, step)
      end
      step._state = STEP_STATE.Done
    end
  end
  self:_PopGroup()
  self:_TryFireComplete()
end

function lc_B_ScorePlayer:SkipAll()
  while self:HasNext() do
    self:Advance()
  end
end

function lc_B_ScorePlayer:_ApplyStepDelta(step)
  self.LiveChips = self.LiveChips + (step.ChipsDelta or 0)
  self.LiveMult = self.LiveMult + (step.MultDelta or 0)
  self.LiveMult = self.LiveMult * (step.MultFactor or 1.0)
  step.LiveChips = self.LiveChips
  step.LiveMult = self.LiveMult
end

function lc_B_ScorePlayer:_PeekFrontGroup()
  return self.Groups[self.GroupCursor + 1]
end

function lc_B_ScorePlayer:_PopGroup()
  self.GroupCursor = self.GroupCursor + 1
end

function lc_B_ScorePlayer:_TryFireComplete()
  if self:IsFinished() and not self._completeFired then
    self._completeFired = true
    self.State = PLAYER_STATE.Finished
    if self.OnCompleteCallback then
      local finalScore = self:_ComputeFinalScore()
      self.OnCompleteCallback:Broadcast(finalScore)
    end
  end
end

function lc_B_ScorePlayer:_ComputeFinalScore()
  local last = self.Steps[#self.Steps]
  if last and last.FinalScore then
    return last.FinalScore
  end
  return self.LiveChips * self.LiveMult
end

function lc_B_ScorePlayer:HasNext()
  return self.GroupCursor < #self.Groups
end

function lc_B_ScorePlayer:IsFinished()
  return self.GroupCursor >= #self.Groups
end

function lc_B_ScorePlayer:Reset()
  self.GroupCursor = 0
  self.LiveChips = 0
  self.LiveMult = 0
  self.State = PLAYER_STATE.Idle
  self._completeFired = false
  for _, step in ipairs(self.Steps) do
    step._state = nil
    step._timer = nil
    step._handler = nil
    step.LiveChips = nil
    step.LiveMult = nil
  end
end

function lc_B_ScorePlayer:PlayAll()
  while self:HasNext() do
    local group = self:_PeekFrontGroup()
    for _, step in ipairs(group.steps) do
      self:_ApplyStepDelta(step)
      if self.GlobalSpy then
        self.GlobalSpy(SPY_PHASE.PlayAll, step)
      end
      step._state = STEP_STATE.Done
    end
    self:_PopGroup()
  end
  self:_TryFireComplete()
end

function lc_B_ScorePlayer:PrintReplay()
  self:Reset()
  local total = #self.Steps
  local idx = 0
  self:SetGlobalSpy(function(_, step)
    idx = idx + 1
    local chips_str = ""
    if 0 ~= (step.ChipsDelta or 0) then
      chips_str = string.format("  Chips +%d \226\134\146 %d", step.ChipsDelta, step.LiveChips or 0)
    end
    local mult_str = ""
    if 0 ~= (step.MultDelta or 0) then
      mult_str = string.format("  Mult +%.4g \226\134\146 %.4g", step.MultDelta, step.LiveMult or 0)
    elseif 1.0 ~= (step.MultFactor or 1.0) then
      mult_str = string.format("  Mult \195\151%.4g \226\134\146 %.4g", step.MultFactor, step.LiveMult or 0)
    end
    local phase_tag = string.format("[%s]", tostring(step.Phase or "?"))
    _SP.Logger.LogFormat("[Balatro_Visual] [%02d/%02d]%s  %s%s%s%s", idx, total, phase_tag, step.Type or "?", step.Label or "", chips_str, mult_str)
  end)
  self:BindCompleteCallBack(self, function(_, finalScore)
    _SP.Logger.LogFormat("[Balatro_Visual] \226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144")
    _SP.Logger.LogFormat("[Balatro_Visual]  \230\156\128\231\187\136\229\190\151\229\136\134 = %s", tostring(finalScore))
    _SP.Logger.LogFormat("[Balatro_Visual] \226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144\226\149\144")
  end)
  _SP.Logger.LogFormat("[Balatro_Visual] \226\149\144\226\149\144 \232\174\161\229\136\134\229\155\158\230\148\190\229\188\128\229\167\139\239\188\136\229\133\177 %d \230\173\165\239\188\137\226\149\144\226\149\144", total)
  self:PlayAll()
  self:SetGlobalSpy(nil)
end

return lc_B_ScorePlayer

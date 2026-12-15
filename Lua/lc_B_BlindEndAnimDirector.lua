local lc_B_BlindEndAnimDirector = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_AnimDirector")
local AnimDirectorBase = require("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_AnimDirector")
local STATE = AnimDirectorBase.STATE
local STEP_STATE = {
  Pending = "Pending",
  Running = "Running",
  Done = "Done"
}

function lc_B_BlindEndAnimDirector:OnConstruct()
  self:_InitDirectorBase()
  self._logPrefix = "[Balatro_BlindEnd] "
  self._items = {}
  self._itemCursor = 0
end

function lc_B_BlindEndAnimDirector:Play(events, luaobject, onComplete)
  if type(luaobject) == "function" and nil == onComplete then
    onComplete = luaobject
    luaobject = nil
  end
  self:Reset()
  self._completeLuaObject = luaobject
  self._completeCallback = onComplete
  if onComplete then
    self.OnCompleteCallback:Register(luaobject, onComplete)
  end
  events = self:MergeItems(events or {})
  local total = events and #events or 0
  self:_Log("Play start, eventCount=%d, hasOnComplete=%s, wbBound=%s", total, tostring(nil ~= onComplete), tostring(nil ~= self.WidgetBinding))
  if 0 == total then
    self:_Log("Play empty/nil events, fire onComplete immediately")
    self.State = STATE.Finished
    if onComplete and type(onComplete) == "function" then
      if luaobject then
        onComplete(luaobject)
      else
        onComplete()
      end
    end
    if self.OnCompleteCallback then
      self.OnCompleteCallback:Broadcast()
    end
    return
  end
  self._items = events
  self._itemCursor = 0
  self.State = STATE.Playing
  self:_Log("Play state -> Playing")
end

function lc_B_BlindEndAnimDirector:Tick(dt)
  if self.State ~= STATE.Playing then
    return
  end
  dt = dt or 0
  if self._itemCursor < #self._items then
    local step = self._items[self._itemCursor + 1]
    self:_TickStep(step, dt)
  end
  if self._itemCursor >= #self._items then
    self.State = STATE.Finished
    self:_Log("All events done, totalSteps=%d", self._stepIndex or 0)
    if self.OnCompleteCallback then
      self.OnCompleteCallback:Broadcast()
    end
  end
end

function lc_B_BlindEndAnimDirector:_TickStep(step, dt)
  if step._state == nil or step._state == STEP_STATE.Pending then
    if type(step.Type) ~= "string" then
      _SP.Logger.LogWarn(string.format("[Balatro_BlindEnd] skip event without .Type field, idx=%d", self._itemCursor + 1))
      step._state = STEP_STATE.Done
      self._itemCursor = self._itemCursor + 1
      return true
    end
    self._stepIndex = (self._stepIndex or 0) + 1
    step._timer = 0
    local rd = self.StepRenderers[step.Type]
    local dur
    if rd then
      self:_Log("event[%d/%d] OnEnter type=%s renderer=custom", self._stepIndex, #self._items, tostring(step.Type))
      dur = self:_DispatchRenderer(step)
    else
      local source = step.Source and step.Source.Kind or "?"
      local delta = step.Delta or step.NewValue or "-"
      self:_Log("event[%d/%d] type=%s source=%s attr=%s delta=%s reason=%s", self._stepIndex, #self._items, tostring(step.Type), tostring(source), tostring(step.AttributeName), tostring(delta), tostring(step.Reason))
    end
    self:_RecordStepDuration(step, dur)
    step._state = STEP_STATE.Running
  end
  if step._state == STEP_STATE.Running then
    step._timer = (step._timer or 0) + dt
    local done
    local rd = self.StepRenderers[step.Type]
    if rd then
      done = step._timer >= self:_GetStepDuration(step)
    else
      done = step._timer > 0
    end
    if done then
      self:_OnStepLeave(step)
      step._state = STEP_STATE.Done
      self._itemCursor = self._itemCursor + 1
      return true
    end
  end
  return false
end

function lc_B_BlindEndAnimDirector:SkipAll()
  self:_Log("SkipAll called, state=%s", tostring(self.State))
  if self.State ~= STATE.Playing then
    return
  end
  while self._itemCursor < #self._items do
    local step = self._items[self._itemCursor + 1]
    if step._state == STEP_STATE.Running or step._state == STEP_STATE.Pending then
      self:_OnStepLeave(step)
      step._state = STEP_STATE.Done
    end
    self._itemCursor = self._itemCursor + 1
  end
  self.State = STATE.Finished
  if self.OnCompleteCallback then
    self.OnCompleteCallback:Broadcast()
  end
end

function lc_B_BlindEndAnimDirector:Reset()
  self:_ResetDirectorBase()
  self._items = {}
  self._itemCursor = 0
end

return _SP.LuaClass(lc_B_BlindEndAnimDirector)

local lc_B_AnimDirector = {}
local STATE = {
  Idle = "Idle",
  Playing = "Playing",
  Finished = "Finished"
}
local DEFAULT_STEP_DURATION = 0.1
local DEFAULT_HANDLER_TIMEOUT = 5
lc_B_AnimDirector.STATE = STATE
lc_B_AnimDirector.DEFAULT_STEP_DURATION = DEFAULT_STEP_DURATION
lc_B_AnimDirector.DEFAULT_HANDLER_TIMEOUT = DEFAULT_HANDLER_TIMEOUT

function lc_B_AnimDirector:_InitDirectorBase()
  self.WidgetBinding = nil
  self.SlotMap = {}
  self.StepRenderers = {}
  self.StepDurations = {}
  self._stepDurationOverrides = {}
  self.State = STATE.Idle
  self.DefaultStepDuration = DEFAULT_STEP_DURATION
  self.bEnableLog = true
  self._stepIndex = 0
  self.OnCompleteCallback = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._logPrefix = "[Balatro_AnimDirector] "
end

function lc_B_AnimDirector:_Log(fmt, ...)
  if not self.bEnableLog then
    return
  end
  _SP.Logger.LogFormat(self._logPrefix .. fmt, ...)
end

function lc_B_AnimDirector:SetEnableLog(bEnable)
  self.bEnableLog = bEnable and true or false
end

function lc_B_AnimDirector:BindWidgetBinding(widgetBinding, slotMap)
  self.WidgetBinding = widgetBinding
  self.SlotMap = {}
  local slotCount = 0
  if slotMap then
    for slot, field in pairs(slotMap) do
      self.SlotMap[slot] = field
      slotCount = slotCount + 1
    end
  end
  self:_Log("BindWidgetBinding done, wb=%s, slotCount=%d", tostring(widgetBinding), slotCount)
end

function lc_B_AnimDirector:_WriteSlot(slotKey, value)
  if not self.WidgetBinding then
    return
  end
  local fieldName = self.SlotMap[slotKey]
  if not fieldName then
    return
  end
  self.WidgetBinding[fieldName] = self:_NumberFormat(value)
end

function lc_B_AnimDirector:_NumberFormat(inVal)
  if math.type(inVal) == "integer" or inVal == math.floor(inVal) then
    return string.format("%d", inVal)
  else
    return tostring(inVal)
  end
end

function lc_B_AnimDirector:SetStepDuration(stepType, duration)
  self.StepDurations[stepType] = duration
end

function lc_B_AnimDirector:_GetStepDuration(step)
  return self._stepDurationOverrides[step] or self.StepDurations[step.Type] or self.DefaultStepDuration
end

function lc_B_AnimDirector:RegisterStepRenderer(stepType, rendererOrSelf, rendererFn)
  if rendererFn then
    self.StepRenderers[stepType] = {obj = rendererOrSelf, fn = rendererFn}
  else
    self.StepRenderers[stepType] = {obj = nil, fn = rendererOrSelf}
  end
end

function lc_B_AnimDirector:_DispatchRenderer(step)
  local rd = self.StepRenderers[step.Type]
  if not rd then
    return nil
  end
  if rd.obj then
    return rd.fn(rd.obj, self, step, self.SlotMap)
  else
    return rd.fn(self, step, self.SlotMap)
  end
end

function lc_B_AnimDirector:_OnStepLeave(step)
  self._stepDurationOverrides[step] = nil
end

function lc_B_AnimDirector:_RecordStepDuration(step, dur)
  if dur then
    self._stepDurationOverrides[step] = dur
  end
end

function lc_B_AnimDirector:MergeItems(items)
  return items
end

function lc_B_AnimDirector:BindCompleteCallback(luaobject, onComplete)
  self.OnCompleteCallback:Register(luaobject, onComplete)
end

function lc_B_AnimDirector:SkipAll()
end

function lc_B_AnimDirector:_ResetDirectorBase()
  self:_Log("Reset, prevState=%s, prevStepIndex=%d", tostring(self.State), self._stepIndex or 0)
  self.State = STATE.Idle
  self._stepIndex = 0
  self._completeLuaObject = nil
  self._completeCallback = nil
  self._stepDurationOverrides = {}
  self.OnCompleteCallback:RemoveAll()
end

function lc_B_AnimDirector:Reset()
  self:_ResetDirectorBase()
end

function lc_B_AnimDirector:Unbind()
  if self.State == STATE.Playing then
    self:SkipAll()
  end
  self:Reset()
  self.WidgetBinding = nil
  self.SlotMap = {}
  self.StepRenderers = {}
  self:_Log("Unbind done")
end

return lc_B_AnimDirector

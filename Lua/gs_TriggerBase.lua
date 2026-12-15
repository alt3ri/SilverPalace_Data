local gs_TriggerBase = {}

function gs_TriggerBase:OnConstruct(trigger_type)
  self._step_trigger = _SP.DeclarationUtil.LuaDelegate()
  self._triggered = false
  self._trigger_type = trigger_type
  self._bOccupation = false
end

function gs_TriggerBase:OnInitialize(...)
  self._bOccupation = true
  self:Initialize(...)
end

function gs_TriggerBase:GetTriggerType()
  return self._trigger_type
end

function gs_TriggerBase:OnUnInitialize()
  if not self._step_trigger then
    return
  end
  self._step_trigger:UnBind()
  self._step_trigger = nil
  self._bOccupation = false
  self:Reset()
end

function gs_TriggerBase:OnCoreTick(delta_time)
  self:OnCoreTick_Derived(delta_time)
end

function gs_TriggerBase:OnCoreTick_Derived(delta_time)
end

function gs_TriggerBase:OnMinDurationSatisfied()
end

function gs_TriggerBase:Initialize(...)
end

function gs_TriggerBase:UnInitialize(...)
end

function gs_TriggerBase:Reset()
  self._triggered = false
  self:UnInitialize()
end

function gs_TriggerBase:OnTriggered(...)
  if self._triggered then
    return
  end
  self._triggered = true
  self._step_trigger:ExecuteIfBind(self._trigger_type, ...)
end

function gs_TriggerBase:RegisterOnStepTrigger(luaobject, callback, ...)
  return self._step_trigger:Bind(luaobject, callback, ...)
end

return gs_TriggerBase

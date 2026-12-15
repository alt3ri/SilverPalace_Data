local gs_Trigger_Timeout = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepTriggers/gs_TriggerBase")

function gs_Trigger_Timeout:Initialize(timeout_duration)
  self._timeout_duration = timeout_duration or 5.0
  self._elapsed_time = 0
  self._is_triggered = false
  self._paused = false
  _SP.Logger.LogFormat("[Guide] gs_Trigger_Timeout:OnInitialize: timeout_duration = %.2f seconds", self._timeout_duration)
end

function gs_Trigger_Timeout:UnInitialize()
  self._timeout_duration = 0
  self._elapsed_time = 0
  self._is_triggered = false
end

function gs_Trigger_Timeout:Pause()
  self._paused = true
end

function gs_Trigger_Timeout:GetElapsed()
  return self._elapsed_time
end

function gs_Trigger_Timeout:GetTimerPercent()
  if self._elapsed_time > 0 then
    local timer = self._elapsed_time
    if timer > 0 then
      return timer / self._timeout_duration
    else
      return 0
    end
  end
  return 0
end

function gs_Trigger_Timeout:OnCoreTick_Derived(delta_time)
  if self._is_triggered then
    return
  end
  if not self._timeout_duration or self._timeout_duration <= 0 then
    return
  end
  self._elapsed_time = self._elapsed_time + delta_time
  if self._elapsed_time >= self._timeout_duration then
    _SP.Logger.LogFormat("[Guide] gs_Trigger_Timeout:OnCoreTick_Derived: Timeout! elapsed_time = %.2f", self._elapsed_time)
    self._is_triggered = true
    self:OnTriggered()
  end
end

return gs_Trigger_Timeout

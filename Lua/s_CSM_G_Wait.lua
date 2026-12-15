local s_CSM_G_Wait = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepObjects/s_CSM_G_StepBase")
local SubModuleConfig = require("Module/CommonSubModule/SubModule_Guide/SMC_Common_Guide")
local GuideStepBlockReason = SubModuleConfig.GuideStepBlockReason

function s_CSM_G_Wait:OnConstruct(parent_group_obj, step_id, guide_cfg)
  self.Super.Super:OnConstruct(guide_cfg)
  self._step_id = step_id
  self._guide_step_cfg = guide_cfg
  self._parent_group_obj = parent_group_obj
  self._guide_step_start_delegate = parent_group_obj._OnCurrentGuideStepStart
  self._guide_step_stop_delegate = parent_group_obj._OnCurrentGuideStepStop
  self._elapsed = 0
  self._max_duration = nil
end

function s_CSM_G_Wait:OnUnInitialize()
  self:MarkStepState(SubModuleConfig.StepState.Destroyed)
  self._elapsed = 0
  self._max_duration = nil
  self._step_id = -1
  self._guide_step_cfg = nil
end

function s_CSM_G_Wait:_CallGuideStartDelegate(entry_id, guide_cfg)
  self._guide_step_start_delegate(self._parent_group_obj, entry_id, guide_cfg, _SP.DataManager.DataEnumTypeConfig.GuideStepType.Wait)
end

function s_CSM_G_Wait:_CallGuideStopDelegate(entry_id, guide_cfg, reason, reason_param)
  self._guide_step_stop_delegate(self._parent_group_obj, entry_id, guide_cfg, reason, reason_param, _SP.DataManager.DataEnumTypeConfig.GuideStepType.Wait)
end

function s_CSM_G_Wait:_ResolveMaxDuration()
  self._max_duration = nil
  local constant_id = SubModuleConfig.GuideConstants and SubModuleConfig.GuideConstants.WaitStepDefaultMaxDuration or nil
  if type(constant_id) ~= "number" then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Wait:_ResolveMaxDuration: WaitStepDefaultMaxDuration is missing, entry_id=%s", tostring(self._step_id))
    return
  end
  local dispatcher_system = self._parent_group_obj and self._parent_group_obj._dispatcher_system or nil
  local constants_parser = dispatcher_system and dispatcher_system:GetSubModuleOtherSystem("ConstansParser") or nil
  local max_duration = constants_parser and constants_parser:GetGuideConstant(constant_id) or nil
  if type(max_duration) ~= "number" or max_duration <= 0 then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Wait:_ResolveMaxDuration: constant is not a positive number, entry_id=%s, constant_id=%s, value=%s", tostring(self._step_id), tostring(constant_id), tostring(max_duration))
    return
  end
  self._max_duration = max_duration
end

function s_CSM_G_Wait:_HasPositiveMaxDuration()
  return type(self._max_duration) == "number" and self._max_duration > 0
end

function s_CSM_G_Wait:_GetNextStep()
  if self._parent_group_obj and self._parent_group_obj.GetNextStep then
    return self._parent_group_obj:GetNextStep()
  end
  return nil
end

function s_CSM_G_Wait:_FinishWait()
  if not self:IsGuiding() then
    return
  end
  self:_MarkTriggerFinished()
  self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal)
end

function s_CSM_G_Wait:StartGuide()
  if self._guide_step_cfg == nil then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Wait:StartGuide: C_GuideStepTable row not found, entry_id=%s", tostring(self._step_id))
    self:MarkStepState(SubModuleConfig.StepState.Finished)
    return false
  end
  self._elapsed = 0
  self:_ResolveMaxDuration()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Wait:StartGuide: entry_id=%s, MaxDuration=%s", tostring(self._step_id), tostring(self._max_duration))
  self:MarkStepState(SubModuleConfig.StepState.Running)
  self:_CallGuideStartDelegate(self._step_id, self._guide_step_cfg)
  if nil == self:_GetNextStep() and not self:_HasPositiveMaxDuration() then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Wait:StartGuide: no next step and MaxDuration is not positive, finish immediately, entry_id=%s", tostring(self._step_id))
    self:_FinishWait()
  end
  return true
end

function s_CSM_G_Wait:CheckGuideStepExecute(WidgetFinder)
  return true, GuideStepBlockReason.None
end

function s_CSM_G_Wait:CheckGuideStepRuntimeValid(WidgetFinder)
  return true, GuideStepBlockReason.None
end

function s_CSM_G_Wait:OnCoreTick_Derived(DeltaTime, FrameDeltaTime)
  if not self:IsGuiding() then
    return
  end
  self._elapsed = self._elapsed + (DeltaTime or 0)
  local next_step = self:_GetNextStep()
  if nil ~= next_step then
    local widget_finder = self._parent_group_obj and self._parent_group_obj._widget_finder or nil
    local can_execute = next_step:CheckGuideStepExecute(widget_finder)
    if can_execute then
      self:_FinishWait()
      return
    end
  end
  if self:_HasPositiveMaxDuration() and self._elapsed >= self._max_duration then
    self:_FinishWait()
  end
end

function s_CSM_G_Wait:IsForced()
  return self._guide_step_cfg ~= nil and 1 == self._guide_step_cfg.IsForce
end

function s_CSM_G_Wait:_GetTransitionInputLockAction(state)
  if state == SubModuleConfig.StepState.Running then
    return "Hold"
  end
  return nil
end

function s_CSM_G_Wait:IsGuiding(in_step_id)
  if self:IsFinished() or self._step_id < 0 or self._guide_step_cfg == nil then
    return false
  end
  return type(in_step_id) ~= "number" or self._step_id == in_step_id or self._guide_step_cfg.ID == in_step_id
end

function s_CSM_G_Wait:GetEntryID()
  return self._step_id
end

function s_CSM_G_Wait:StopGuide(reason, reason_param)
  if not self:IsGuiding() then
    return false
  end
  local entry_id, guide_cfg = self._step_id, self._guide_step_cfg
  self:MarkStepState(SubModuleConfig.StepState.Finished, {reason = reason})
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Wait:StopGuide: entry_id=%s, elapsed=%s, MaxDuration=%s, reason=%s", tostring(entry_id), tostring(self._elapsed), tostring(self._max_duration), tostring(reason))
  self:_CallGuideStopDelegate(entry_id, guide_cfg, reason, reason_param)
  return true
end

function s_CSM_G_Wait:GM_ForceFinishStep()
  if not self:IsGuiding() then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Wait:GM_ForceFinishStep failed: entry_id=%s", tostring(self._step_id))
    return false
  end
  self:_FinishWait()
  return true
end

function s_CSM_G_Wait:GM_GetStepStatus()
  return {
    entry_id = self._step_id,
    is_guiding = self:IsGuiding(),
    elapsed = self._elapsed,
    max_duration = self._max_duration or 0,
    is_forced = self:IsForced()
  }
end

return s_CSM_G_Wait

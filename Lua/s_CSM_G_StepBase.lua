local s_CSM_G_StepBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local SubModuleConfig = require("Module/CommonSubModule/SubModule_Guide/SMC_Common_Guide")

function s_CSM_G_StepBase:OnConstruct(guide_cfg)
  self._guide_step_cfg = guide_cfg
  self._is_key_guide = false
  self._is_step_after_key_stop = false
  self._step_state = SubModuleConfig.StepState.Queued
  self._max_step_state = SubModuleConfig.StepState.Queued
  self._state_before_pending = nil
end

function s_CSM_G_StepBase:GetStepState()
  return self._step_state or SubModuleConfig.StepState.Queued
end

function s_CSM_G_StepBase:GetMaxStepState()
  return self._max_step_state or SubModuleConfig.StepState.Queued
end

function s_CSM_G_StepBase:_GetStepStateName(state)
  for name, value in pairs(SubModuleConfig.StepState) do
    if value == state then
      return name
    end
  end
  return tostring(state)
end

local function IsReversibleEdge(from_state, to_state)
  local StepState = SubModuleConfig.StepState
  return from_state == StepState.Running and to_state == StepState.Pending or from_state == StepState.Pending and to_state == StepState.StartCheck
end

local EnterHandlerName = {
  [SubModuleConfig.StepState.Handoff] = "OnHandoffState",
  [SubModuleConfig.StepState.StartCheck] = "OnStartCheckState",
  [SubModuleConfig.StepState.Pending] = "OnPendingState",
  [SubModuleConfig.StepState.Running] = "OnRunningState",
  [SubModuleConfig.StepState.Finished] = "OnFinishedState",
  [SubModuleConfig.StepState.Destroyed] = "OnDestroyedState"
}
local TransitionInputLockActions = {
  [SubModuleConfig.StepState.Handoff] = "Hold",
  [SubModuleConfig.StepState.StartCheck] = "Hold",
  [SubModuleConfig.StepState.Running] = "Release",
  [SubModuleConfig.StepState.Pending] = "Release",
  [SubModuleConfig.StepState.Finished] = "Hold",
  [SubModuleConfig.StepState.Destroyed] = "Release"
}

function s_CSM_G_StepBase:MarkStepState(new_state, context)
  local is_valid_state = false
  for _, value in pairs(SubModuleConfig.StepState) do
    if value == new_state then
      is_valid_state = true
      break
    end
  end
  if not is_valid_state then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_StepBase:MarkStepState: invalid state=%s, entry_id=%s", tostring(new_state), tostring(self:GetEntryID()))
    return
  end
  local from_state = self:GetStepState()
  if new_state == from_state then
    return
  end
  if new_state < from_state and not IsReversibleEdge(from_state, new_state) then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_StepBase:MarkStepState: non-forward transition %s -> %s rejected, entry_id=%s", self:_GetStepStateName(from_state), self:_GetStepStateName(new_state), tostring(self:GetEntryID()))
    return
  end
  self._step_state = new_state
  if new_state > self:GetMaxStepState() then
    self._max_step_state = new_state
  end
  _SP.Logger.LogWithGFrameNumber("[Guide][StepState] entry_id=%s: %s -> %s%s", tostring(self:GetEntryID()), self:_GetStepStateName(from_state), self:_GetStepStateName(new_state), self:_DumpStateContext(context))
  self:_RouteTransitionInputLock(new_state)
  local handler_name = EnterHandlerName[new_state]
  if nil ~= handler_name and self:GetStepState() == new_state then
    self[handler_name](self, from_state, context)
  end
end

function s_CSM_G_StepBase:_DumpStateContext(context)
  if type(context) ~= "table" then
    return ""
  end
  local parts = {}
  if context.reason ~= nil then
    parts[#parts + 1] = "reason=" .. tostring(context.reason)
  end
  if nil ~= context.block_reason then
    parts[#parts + 1] = "block_reason=" .. tostring(context.block_reason)
  end
  if nil ~= context.recovered then
    parts[#parts + 1] = "recovered=" .. tostring(context.recovered)
  end
  if nil ~= context.prev_entry_id then
    parts[#parts + 1] = "prev_entry_id=" .. tostring(context.prev_entry_id)
  end
  if 0 == #parts then
    return ""
  end
  return " (" .. table.concat(parts, ", ") .. ")"
end

function s_CSM_G_StepBase:_GetTransitionInputLockAction(state)
  return nil
end

function s_CSM_G_StepBase:_RouteTransitionInputLock(new_state)
  local action = self:_GetTransitionInputLockAction(new_state)
  if nil == action then
    action = TransitionInputLockActions[new_state]
  end
  if nil == action then
    return
  end
  if "Hold" == action and not self:IsForced() then
    return
  end
  local input_lock_mgr = self:_GetInputLockMgr()
  if nil == input_lock_mgr then
    return
  end
  if "Hold" == action then
    input_lock_mgr:HoldGuideInputLock(self:GetEntryID(), self:_GetStepStateName(new_state))
  else
    input_lock_mgr:ReleaseGuideInputLock(self:GetEntryID())
  end
end

function s_CSM_G_StepBase:_GetInputLockMgr()
  local dispatcher = self._parent_group_obj and self._parent_group_obj._dispatcher_system or nil
  if not dispatcher then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_StepBase:_GetInputLockMgr: dispatcher not found, entry_id=%s", tostring(self:GetEntryID()))
    return nil
  end
  return dispatcher:GetSubModuleOtherSystem("InputLockMgr")
end

function s_CSM_G_StepBase:OnHandoffState(from_state, context)
end

function s_CSM_G_StepBase:OnStartCheckState(from_state, context)
end

function s_CSM_G_StepBase:OnPendingState(from_state, context)
end

function s_CSM_G_StepBase:OnRunningState(from_state, context)
end

function s_CSM_G_StepBase:OnFinishedState(from_state, context)
end

function s_CSM_G_StepBase:OnDestroyedState(from_state, context)
end

function s_CSM_G_StepBase:NotifyHandoff(reason, prev_step_cfg, prev_entry_id)
  if self:GetStepState() ~= SubModuleConfig.StepState.Queued then
    return
  end
  self:MarkStepState(SubModuleConfig.StepState.Handoff, {
    reason = reason,
    prev_step_cfg = prev_step_cfg,
    prev_entry_id = prev_entry_id
  })
end

function s_CSM_G_StepBase:NotifyStartCheck()
  local state = self:GetStepState()
  if state ~= SubModuleConfig.StepState.Queued and state ~= SubModuleConfig.StepState.Handoff and state ~= SubModuleConfig.StepState.Pending then
    return
  end
  self:MarkStepState(SubModuleConfig.StepState.StartCheck)
end

function s_CSM_G_StepBase:NotifyPendingEnter(block_reason)
  local state = self:GetStepState()
  if state ~= SubModuleConfig.StepState.StartCheck and state ~= SubModuleConfig.StepState.Running and state ~= SubModuleConfig.StepState.Handoff then
    return
  end
  if state == SubModuleConfig.StepState.Handoff then
    self._state_before_pending = SubModuleConfig.StepState.StartCheck
  else
    self._state_before_pending = state
  end
  self:MarkStepState(SubModuleConfig.StepState.Pending, {block_reason = block_reason})
end

function s_CSM_G_StepBase:NotifyPendingExit()
  if self:GetStepState() ~= SubModuleConfig.StepState.Pending then
    return
  end
  local restore_state = self._state_before_pending or SubModuleConfig.StepState.Running
  if restore_state == SubModuleConfig.StepState.Handoff then
    restore_state = SubModuleConfig.StepState.StartCheck
  end
  self:MarkStepState(restore_state, {recovered = true})
end

function s_CSM_G_StepBase:IsStarted()
  return self:GetMaxStepState() >= SubModuleConfig.StepState.Running
end

function s_CSM_G_StepBase:SetIsKeyGuide(IsKeyGuide)
  self._is_key_guide = IsKeyGuide
end

function s_CSM_G_StepBase:SetIsStepAfterKeyStop(IsStepAfterKeyStop)
  self._is_step_after_key_stop = IsStepAfterKeyStop
end

function s_CSM_G_StepBase:StartGuide()
end

function s_CSM_G_StepBase:IsForced()
  return false
end

function s_CSM_G_StepBase:_RequestFreezePlayControl()
  if self._play_control_frozen or not self:IsForced() then
    return
  end
  local InputSystem = _SP.ModuleManager.CurrentModule:GetSubModule("InputSystem")
  if nil ~= InputSystem then
    InputSystem:FreezePlayControlState(_SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NewPlayerGuide)
  else
    _SP.Logger.LogWarn("[Guide] s_CSM_G_StepBase:_RequestFreezePlayControl: Module \"InputSystem\" not found, entry_id=%s", tostring(self:GetEntryID()))
  end
  local riding_system = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Ride
  local disable_source = "Guiding"
  if not _SP.SystemFunctionController:IsSystemFunctionDisableByReason(riding_system, disable_source) then
    _SP.SystemFunctionController:SetSystemFunctionDisable(riding_system, disable_source, {})
    self._ride_disabled_by_step = true
  end
  self._play_control_frozen = true
end

function s_CSM_G_StepBase:_CancelFreezePlayControl()
  if not self._play_control_frozen then
    return
  end
  local InputSystem = _SP.ModuleManager.CurrentModule:GetSubModule("InputSystem")
  if nil ~= InputSystem then
    InputSystem:ResetPlayControlKeyConfigWithInputState(_SP.DataManager.DataEnumTypeConfig.InputStateForPlayControl.NewPlayerGuide)
  else
    _SP.Logger.LogWarn("[Guide] s_CSM_G_StepBase:_CancelFreezePlayControl: Module \"InputSystem\" not found, entry_id=%s", tostring(self:GetEntryID()))
  end
  if self._ride_disabled_by_step then
    local riding_system = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Ride
    local disable_source = "Guiding"
    if _SP.SystemFunctionController:IsSystemFunctionDisableByReason(riding_system, disable_source) then
      _SP.SystemFunctionController:StopSystemFunctionDisable(riding_system, disable_source)
    end
    self._ride_disabled_by_step = false
  end
  self._play_control_frozen = false
end

function s_CSM_G_StepBase:_MarkTriggerFinished()
  if self._trigger_finished then
    return
  end
  self._trigger_finished = true
  if self._parent_group_obj and self._parent_group_obj.HandoffNext then
    self._parent_group_obj:HandoffNext(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal)
  end
end

function s_CSM_G_StepBase:GetEntryID()
  return 0
end

function s_CSM_G_StepBase:IsKeyStopStep()
  return self._guide_step_cfg and self._guide_step_cfg.KeyStopStep or false
end

function s_CSM_G_StepBase:GetStepCfg()
  return self._guide_step_cfg
end

function s_CSM_G_StepBase:IsStepAfterKeyStopStep()
  return self._is_step_after_key_stop
end

function s_CSM_G_StepBase:SetBlockReason(block_reason)
  self._block_reason = block_reason
end

function s_CSM_G_StepBase:GetBlockReason()
  return self._block_reason
end

function s_CSM_G_StepBase:CheckGuideStepExecute(WidgetFinder)
  return true, 0
end

function s_CSM_G_StepBase:CheckGuideStepRuntimeValid(WidgetFinder)
  return true, 0
end

function s_CSM_G_StepBase:CanGuideStepExecute(WidgetFinder)
  local can_execute = self:CheckGuideStepExecute(WidgetFinder)
  return can_execute
end

function s_CSM_G_StepBase:IsFinished()
  return self:GetStepState() >= SubModuleConfig.StepState.Finished
end

function s_CSM_G_StepBase:OnUnInitialize()
  self:MarkStepState(SubModuleConfig.StepState.Destroyed)
end

function s_CSM_G_StepBase:GetTimeElapsedPercent()
  return 0
end

function s_CSM_G_StepBase:_ResetMinDuration()
  self._min_duration_inited = nil
  self._min_duration = nil
  self._min_elapsed = nil
  self._min_duration_elapsed = nil
end

function s_CSM_G_StepBase:_InitMinDuration()
  if self._min_duration_inited then
    return
  end
  self._min_duration_inited = true
  self._min_elapsed = 0
  local min_duration = self._guide_step_cfg and self._guide_step_cfg.MinDuration or nil
  if type(min_duration) == "number" and min_duration > 0 then
    self._min_duration = min_duration
    self._min_duration_elapsed = false
  else
    self._min_duration = 0
    self._min_duration_elapsed = true
  end
end

function s_CSM_G_StepBase:HasMinDuration()
  self:_InitMinDuration()
  return self._min_duration > 0
end

function s_CSM_G_StepBase:GetMinDuration()
  self:_InitMinDuration()
  return self._min_duration or 0
end

function s_CSM_G_StepBase:GetMinDurationElapsed()
  self:_InitMinDuration()
  return self._min_elapsed or 0
end

function s_CSM_G_StepBase:IsMinDurationElapsed()
  self:_InitMinDuration()
  return self._min_duration_elapsed == true
end

function s_CSM_G_StepBase:OnMinDurationElapsed()
end

function s_CSM_G_StepBase:_TickMinDuration(delta_time)
  self:_InitMinDuration()
  if self._min_duration_elapsed then
    return false
  end
  self._min_elapsed = (self._min_elapsed or 0) + (delta_time or 0)
  if self._min_elapsed < self._min_duration then
    return false
  end
  self._min_duration_elapsed = true
  self:OnMinDurationElapsed()
  return true
end

function s_CSM_G_StepBase:GetStopTransitionDuration()
  return 0
end

function s_CSM_G_StepBase:OnCoreTick_Derived(DeltaTime, FrameDeltaTime)
  return {}
end

function s_CSM_G_StepBase:GM_ForceFinishStep()
end

function s_CSM_G_StepBase:GM_GetStepStatus()
  return {}
end

function s_CSM_G_StepBase:StopGuide(reason, reason_param)
end

return s_CSM_G_StepBase

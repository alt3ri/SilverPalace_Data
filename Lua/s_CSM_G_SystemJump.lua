local s_CSM_G_SystemJump = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepObjects/s_CSM_G_StepBase")
local SubModuleConfig = require("Module/CommonSubModule/SubModule_Guide/SMC_Common_Guide")
local GuideStepBlockReason = SubModuleConfig.GuideStepBlockReason
local GuideSystemJumpStage = {
  Parse = "Parse",
  Controller = "Controller",
  Validate = "Validate",
  CanExecute = "CanExecute",
  Execute = "Execute",
  BindFinish = "BindFinish",
  Finish = "Finish"
}

function s_CSM_G_SystemJump:OnConstruct(parent_group_obj, step_id, guide_cfg)
  self.Super.Super:OnConstruct(guide_cfg)
  self._step_id = step_id
  self._guide_step_cfg = guide_cfg
  self._parent_group_obj = parent_group_obj
  self._guide_step_start_delegate = parent_group_obj._OnCurrentGuideStepStart
  self._guide_step_stop_delegate = parent_group_obj._OnCurrentGuideStepStop
  self._jump_id = nil
  self._switch_handle = nil
  self._finish_bind_id = -1
  self._awaiting_jump_execute = false
end

function s_CSM_G_SystemJump:OnUnInitialize()
  self:_CancelFreezePlayControl()
  self:MarkStepState(SubModuleConfig.StepState.Destroyed)
  if self._switch_handle ~= nil and type(self._finish_bind_id) == "number" and self._finish_bind_id >= 0 then
    self._switch_handle:UnRegisterSwitchFinish(self._finish_bind_id)
  end
  self._finish_bind_id = -1
  self._switch_handle = nil
  self._jump_id = nil
  self._awaiting_jump_execute = false
  self._step_id = -1
  self._guide_step_cfg = nil
end

function s_CSM_G_SystemJump:_CallGuideStartDelegate(entry_id, guide_cfg)
  self._guide_step_start_delegate(self._parent_group_obj, entry_id, guide_cfg, _SP.DataManager.DataEnumTypeConfig.GuideStepType.SystemJump)
end

function s_CSM_G_SystemJump:_CallGuideStopDelegate(entry_id, guide_cfg, reason, reason_param)
  self._guide_step_stop_delegate(self._parent_group_obj, entry_id, guide_cfg, reason, reason_param, _SP.DataManager.DataEnumTypeConfig.GuideStepType.SystemJump)
end

function s_CSM_G_SystemJump:_AbortStart(stage, message, cannot_execute_system_type)
  local guide_cfg = self._guide_step_cfg
  local reason_param = {
    JumpID = self._jump_id,
    StepParams = guide_cfg and guide_cfg.StepParams or nil,
    Stage = stage,
    Message = message,
    CannotExecuteSystemType = cannot_execute_system_type
  }
  _SP.Logger.LogWarn("[Guide] s_CSM_G_SystemJump:StartGuide failed: entry_id=%s, StepParams=%s, JumpID=%s, stage=%s, message=%s, CannotExecuteSystemType=%s", tostring(self._step_id), tostring(reason_param.StepParams), tostring(self._jump_id), tostring(stage), tostring(message), tostring(cannot_execute_system_type))
  if not self:IsStarted() then
    self:MarkStepState(SubModuleConfig.StepState.Running)
    self:_CallGuideStartDelegate(self._step_id, guide_cfg)
  end
  self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort, reason_param)
  return true
end

function s_CSM_G_SystemJump:_OnSwitchFinish(system_function_group_from, system_function_group_to, result)
  if not self:IsGuiding() then
    return
  end
  if result == _SP.SystemFunctionController.Config.SwitchResult.Success then
    _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_SystemJump:_OnSwitchFinish: System jump completed, entry_id=%s, JumpID=%s", tostring(self._step_id), tostring(self._jump_id))
    self:_MarkTriggerFinished()
    self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal)
    return
  end
  local reason_param = {
    JumpID = self._jump_id,
    Stage = GuideSystemJumpStage.Finish,
    SwitchResult = result,
    SystemFunctionGroupFrom = system_function_group_from,
    SystemFunctionGroupTo = system_function_group_to
  }
  _SP.Logger.LogWarn("[Guide] s_CSM_G_SystemJump:_OnSwitchFinish: System jump failed: entry_id=%s, JumpID=%s, result=%s, group_from=%s, group_to=%s", tostring(self._step_id), tostring(self._jump_id), tostring(result), tostring(system_function_group_from), tostring(system_function_group_to))
  self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort, reason_param)
end

function s_CSM_G_SystemJump:StartGuide()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_SystemJump:StartGuide: entry_id=%s, StepParams=%s", tostring(self._step_id), tostring(self._guide_step_cfg and self._guide_step_cfg.StepParams))
  if self._guide_step_cfg == nil then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_SystemJump:StartGuide: C_GuideStepTable row not found, entry_id=%s", tostring(self._step_id))
    self:MarkStepState(SubModuleConfig.StepState.Finished)
    return false
  end
  local jump_id = tonumber(self._guide_step_cfg.StepParams)
  if type(jump_id) ~= "number" or jump_id <= 0 or 0 ~= jump_id % 1 then
    return self:_AbortStart(GuideSystemJumpStage.Parse, "StepParams must be a positive integer JumpID")
  end
  self._jump_id = jump_id
  local system_function_controller = _SP.SystemFunctionController
  if nil == system_function_controller then
    return self:_AbortStart(GuideSystemJumpStage.Controller, "SystemFunctionController is nil")
  end
  if not system_function_controller:IsSystemJumpValid(jump_id) then
    return self:_AbortStart(GuideSystemJumpStage.Validate, "SystemJump config is invalid")
  end
  local can_execute, message, cannot_execute_system_type = system_function_controller:CanExecuteSystemJump(jump_id)
  if not can_execute then
    return self:_AbortStart(GuideSystemJumpStage.CanExecute, message, cannot_execute_system_type)
  end
  self:MarkStepState(SubModuleConfig.StepState.Running)
  self:_CallGuideStartDelegate(self._step_id, self._guide_step_cfg)
  self:_RequestFreezePlayControl()
  local switch_handle = system_function_controller:ExecuteSystemJump(jump_id, system_function_controller.Config.SwitchReason.UserOperation)
  if nil == switch_handle then
    self._awaiting_jump_execute = true
    return true
  end
  if not self:_BindSwitchFinish(switch_handle) then
    return self:_AbortStart(GuideSystemJumpStage.BindFinish, "RegisterSwitchFinish failed")
  end
  return true
end

function s_CSM_G_SystemJump:_BindSwitchFinish(switch_handle)
  self._switch_handle = switch_handle
  self._finish_bind_id = switch_handle:RegisterSwitchFinish(self, self._OnSwitchFinish)
  return type(self._finish_bind_id) == "number" and self._finish_bind_id >= 0
end

function s_CSM_G_SystemJump:CheckGuideStepRuntimeValid(WidgetFinder)
  if not self._awaiting_jump_execute then
    return true, GuideStepBlockReason.None
  end
  local system_function_controller = _SP.SystemFunctionController
  if nil == system_function_controller or nil == self._jump_id then
    self._awaiting_jump_execute = false
    return false, GuideStepBlockReason.InvalidSetup
  end
  if system_function_controller:IsMutexOrBackgroundSwitching() then
    return false, GuideStepBlockReason.SystemSwitching
  end
  local can_execute = system_function_controller:CanExecuteSystemJump(self._jump_id)
  if not can_execute then
    return false, GuideStepBlockReason.JumpNotExecutable
  end
  local switch_handle = system_function_controller:ExecuteSystemJump(self._jump_id, system_function_controller.Config.SwitchReason.UserOperation)
  if nil == switch_handle then
    return false, GuideStepBlockReason.JumpHandleMissing
  end
  if not self:_BindSwitchFinish(switch_handle) then
    self._awaiting_jump_execute = false
    return false, GuideStepBlockReason.InvalidSetup
  end
  self._awaiting_jump_execute = false
  return true, GuideStepBlockReason.None
end

function s_CSM_G_SystemJump:IsGuiding(in_step_id)
  if self:IsFinished() or self._step_id < 0 or self._guide_step_cfg == nil then
    return false
  end
  return type(in_step_id) ~= "number" or self._step_id == in_step_id or self._guide_step_cfg.ID == in_step_id
end

function s_CSM_G_SystemJump:GetEntryID()
  return self._step_id
end

function s_CSM_G_SystemJump:IsForced()
  return self._guide_step_cfg ~= nil and 1 == self._guide_step_cfg.IsForce
end

function s_CSM_G_SystemJump:_GetTransitionInputLockAction(state)
  if state == SubModuleConfig.StepState.Running then
    return "Hold"
  end
  if state == SubModuleConfig.StepState.Pending and self._awaiting_jump_execute then
    return "Hold"
  end
  return nil
end

function s_CSM_G_SystemJump:StopGuide(reason, reason_param)
  if not self:IsGuiding() then
    return false
  end
  local entry_id, guide_cfg = self._step_id, self._guide_step_cfg
  self:MarkStepState(SubModuleConfig.StepState.Finished)
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_SystemJump:StopGuide: entry_id=%s, JumpID=%s, reason=%s, reason_param=%s", tostring(entry_id), tostring(self._jump_id), tostring(reason), type(reason_param) == "table" and _SP.TableToString(reason_param, 3) or tostring(reason_param))
  self:_CallGuideStopDelegate(entry_id, guide_cfg, reason, reason_param)
  return true
end

function s_CSM_G_SystemJump:CheckGuideStepExecute(WidgetFinder)
  if not self._guide_step_cfg or not WidgetFinder then
    return false, GuideStepBlockReason.InvalidSetup
  end
  if _SP.UIManager and _SP.UIManager:IsTransitioning() or _SP.SceneManager and _SP.SceneManager:IsLoading() then
    return false, GuideStepBlockReason.Transitioning
  end
  if not self._guide_step_cfg.UMG_Widget or 0 == #self._guide_step_cfg.UMG_Widget then
    return true, GuideStepBlockReason.None
  end
  local bValid, InvalidReason = WidgetFinder:IsUMGValid(self._guide_step_cfg)
  if not bValid then
    return false, InvalidReason
  end
  return true, GuideStepBlockReason.None
end

function s_CSM_G_SystemJump:GM_ForceFinishStep()
  if not self:IsGuiding() then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_SystemJump:GM_ForceFinishStep failed: entry_id=%s", tostring(self._step_id))
    return false
  end
  return self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal)
end

function s_CSM_G_SystemJump:GM_GetStepStatus()
  return {
    entry_id = self._step_id,
    is_guiding = self:IsGuiding(),
    jump_id = self._jump_id,
    has_switch_handle = self._switch_handle ~= nil
  }
end

return s_CSM_G_SystemJump

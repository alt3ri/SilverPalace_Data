local s_CSM_G_GuideGroup = {}
local Default_Platform_Column = "GuideID_PC"
local PendingKind = {CurrentStep = 1, NextStep = 2}

function s_CSM_G_GuideGroup:OnConstruct(_dispatcher_system, guide_id, submodule_config)
  self._guide_id = guide_id
  self._guide_platform_cfg = nil
  self._guide_step_list = {}
  self._current_guide_step = nil
  self._dispatcher_system = _dispatcher_system
  self._guide_step_start_delegate = _dispatcher_system._OnCurrentGuideStepStart
  self._guide_step_stop_delegate = _dispatcher_system._OnCurrentGuideStepStop
  self._guide_group_stop_delegate = _dispatcher_system._OnGuideGroupStop
  self._platform_column_name = nil
  self._widget_finder = _dispatcher_system:GetSubModuleOtherSystem("WidgetFinder")
  self._submodule_config = submodule_config
  self._sniffer_cache_map = {}
  self._interval_duration = 0
  self._interval_timer = 0
  self._is_waiting_interval = false
  self._pendingContext = nil
  self._external_reasons = {}
  self._startCheckWindow = nil
  self._startCheckBypassedStepId = nil
  self._total_step_count = 0
  self._started_step_ids = {}
  self:LoadGuideGroupCfg(guide_id)
  self:_CreateStartSniffer()
  self._timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._timer:Bind(self, self._OnTimeout)
  self._bPaused = true
  self._input_switch_blocked = false
end

function s_CSM_G_GuideGroup:OnUnInitialize()
  for _, step in ipairs(self._guide_step_list) do
    step:OnUnInitialize()
  end
  self._guide_step_list = {}
  if self._current_guide_step then
    self._current_guide_step:OnUnInitialize()
    self._current_guide_step = nil
  end
  if self._dispatcher_system then
    local input_lock_mgr = self._dispatcher_system:GetSubModuleOtherSystem("InputLockMgr")
    if input_lock_mgr then
      input_lock_mgr:ForceClearGuideInputLock()
    end
  end
  self._sniffer_cache_map = {}
  if self._timer then
    self._timer:Reset()
  end
  self._interval_duration = 0
  self._interval_timer = 0
  self._is_waiting_interval = false
  self._pendingContext = nil
  self._external_reasons = {}
  self:_CloseStartCheckWindow("uninit")
  self._startCheckBypassedStepId = nil
  self._started_step_ids = {}
  local ui_system = self:_GetGuideUISystem()
  if ui_system then
    ui_system:HideAllGuideUI(false)
  end
  self._dispatcher_system = nil
  self._guide_step_start_delegate = nil
  self._guide_step_stop_delegate = nil
  self._guide_group_stop_delegate = nil
  self._bPaused = true
  self._input_switch_blocked = false
  self._total_step_count = 0
end

function s_CSM_G_GuideGroup:_GetNextStepCfg(step_cfg, current_id)
  if step_cfg[current_id] then
    local _trigger_manager = self._dispatcher_system:GetSubModuleOtherSystem("TriggerManager")
    local _step_class_path = self._submodule_config.GuideStepObj[step_cfg[current_id].GuideStepType]
    local _StepObj = _SP.MakeClass(_step_class_path).New(self, current_id, step_cfg[current_id], _trigger_manager)
    local _isImportant = self._guide_platform_cfg and self._guide_platform_cfg.IsKeyGuide or false
    local _isStepAfterKeyStop = false
    local _is_key_stop_step = false
    local _pre_step = self._guide_step_list[#self._guide_step_list]
    if _pre_step then
      _isStepAfterKeyStop = _pre_step:IsStepAfterKeyStopStep()
      _is_key_stop_step = _pre_step:IsKeyStopStep()
    end
    _StepObj:SetIsKeyGuide(_isImportant)
    if _is_key_stop_step or _isStepAfterKeyStop then
      _StepObj:SetIsStepAfterKeyStop(true)
    end
    table.insert(self._guide_step_list, _StepObj)
    return step_cfg[current_id].GuideInstanceID
  end
  return 0
end

function s_CSM_G_GuideGroup:IsImportantGuide()
  return self._guide_platform_cfg and self._guide_platform_cfg.IsKeyGuide or false
end

function s_CSM_G_GuideGroup:IsSaveLocal()
  return self._guide_platform_cfg and 1 == self._guide_platform_cfg.IsSaveLocal or false
end

function s_CSM_G_GuideGroup:LoadGuideGroupCfg(config_id)
  local guide_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, config_id)
  if nil == guide_cfg then
    _SP.Logger.LogCfgError("P_GuidePlatformTable", config_id, nil, "[Guide] s_CSM_G_GuideGroup:LoadGuideCfg: P_GuidePlatformTable row not found, id = %q", config_id)
    return false
  end
  self._guide_platform_cfg = guide_cfg
  return true
end

function s_CSM_G_GuideGroup:_CreateStartSniffer()
  local _platforms = {
    "GuideID_Gamepad",
    "GuideID_Mobile",
    "GuideID_PC"
  }
  local step_cfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GuideStepTable)
  for _, platform_column in ipairs(_platforms) do
    local _current_id = self._guide_platform_cfg[platform_column]
    if step_cfg and step_cfg[_current_id] then
      local _step_class_path = self._submodule_config.StepSniffer
      local _sniffer = _SP.MakeClass(_step_class_path).New(step_cfg[_current_id])
      self._sniffer_cache_map[platform_column] = _sniffer
    end
  end
end

function s_CSM_G_GuideGroup:LoadGuideStepsCfg(platform_column)
  local guide_cfg = self._guide_platform_cfg
  local target_platform_column = platform_column
  if not guide_cfg[target_platform_column] then
    target_platform_column = Default_Platform_Column
  end
  if not guide_cfg[target_platform_column] then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_GuideGroup:LoadGuideCfg: No guide step for platform column %s", target_platform_column)
    return false
  end
  local _start_step_id = guide_cfg[target_platform_column]
  local step_cfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GuideStepTable)
  if nil == step_cfg then
    _SP.Logger.LogCfgError("C_GuideStepTable", nil, nil, "[Guide] s_CSM_G_GuideGroup:LoadGuideCfg: C_GuideStepTable not exist")
    return false
  end
  local step_count = 0
  while _start_step_id and 0 ~= _start_step_id do
    _start_step_id = self:_GetNextStepCfg(step_cfg, _start_step_id)
    step_count = step_count + 1
  end
  self._platform_column_name = target_platform_column
  self._requested_platform_column_name = platform_column
  self._total_step_count = step_count
  _SP.Logger.LogFormat("[Guide] GuideGroup loaded: guide_id=%s, steps=%d", tostring(self._guide_id), step_count)
  return true
end

function s_CSM_G_GuideGroup:GetGuidePlatformConfig()
  return self._guide_platform_cfg
end

function s_CSM_G_GuideGroup:GetGuidePlatformName()
  return self._platform_column_name
end

function s_CSM_G_GuideGroup:_OnCurrentGuideStepStart(guide_step_id, sub_guide_cfg, guide_step_type)
  if self._started_step_ids ~= nil and nil ~= guide_step_id then
    self._started_step_ids[guide_step_id] = true
  end
  self._guide_step_start_delegate(self._dispatcher_system, guide_step_id, sub_guide_cfg, guide_step_type, self._guide_id)
  self:_SyncWithServerOnGuideStart(guide_step_id)
end

function s_CSM_G_GuideGroup:HasStepStarted(step_id)
  return self._started_step_ids ~= nil and self._started_step_ids[step_id] == true
end

function s_CSM_G_GuideGroup:CanGuideStepExecute(platform_column)
  if self._sniffer_cache_map and platform_column then
    local sniffer = self._sniffer_cache_map[platform_column]
    if not sniffer then
      platform_column = Default_Platform_Column
    end
    sniffer = self._sniffer_cache_map[platform_column]
    if sniffer and sniffer:CanGuideStepExecute(self._widget_finder) then
      _SP.Logger.LogFormat("[Guide] Sniffer allows guide execution: platform_column=%s", platform_column)
      return true
    end
    return false
  end
  if not self:GetNextStep() then
    return false
  end
  return self:_CheckNextStepCanExecute()
end

function s_CSM_G_GuideGroup:_SyncWithServerOnGuideStart(guide_step_id)
  if self:IsSaveLocal() then
    return
  end
  local NetWorkSystem = self._dispatcher_system:GetSubModuleOtherSystem("NetWork")
  if not NetWorkSystem then
    return
  end
  local IsImportant = self:IsImportantGuide()
  local isFirstStep = #self._guide_step_list == self._total_step_count - 1
  if IsImportant then
    if isFirstStep then
      NetWorkSystem:ReqGuideStepStart(self._guide_id, guide_step_id)
    end
  else
    NetWorkSystem:ReqGuideStepComplete(self._guide_id)
    local Launcher = self._dispatcher_system:GetSubModuleOtherSystem("Launcher")
    if Launcher then
      Launcher:OnSequenceMemberStepCompleteSent(self._guide_id)
    end
  end
end

function s_CSM_G_GuideGroup:_SyncWithServerOnGuideStop(guide_step_id, reason)
  if self:IsSaveLocal() then
    return
  end
  local NetWorkSystem = self._dispatcher_system:GetSubModuleOtherSystem("NetWork")
  if not NetWorkSystem then
    return
  end
  local IsImportant = self:IsImportantGuide()
  local step_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GuideStepTable, guide_step_id)
  local isKeyStopStep = step_cfg and step_cfg.KeyStopStep or false
  if IsImportant and isKeyStopStep and reason ~= _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort and reason ~= _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Timeout and reason ~= _SP.DataManager.DataEnumTypeConfig.GuideStopReason.TemporaryTimeout then
    NetWorkSystem:ReqGuideStepComplete(self._guide_id)
  end
end

function s_CSM_G_GuideGroup:_OnCurrentGuideStepStop(guide_step_id, sub_guide_cfg, reason, reason_param, guide_step_type)
  self._guide_step_stop_delegate(self._dispatcher_system, guide_step_id, sub_guide_cfg, reason, reason_param, guide_step_type, self._guide_id)
  self:_SyncWithServerOnGuideStop(guide_step_id, reason)
  if self._current_guide_step then
    self._interval_duration = self._current_guide_step:GetStopTransitionDuration()
    self._is_waiting_interval = self._interval_duration > 0
  end
  if reason == _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort or reason == _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Timeout or reason == _SP.DataManager.DataEnumTypeConfig.GuideStopReason.TemporaryTimeout then
    if self._current_guide_step then
      self._current_guide_step:OnUnInitialize()
      self._current_guide_step = nil
    end
    return self:_StopGuideGroup(reason, reason_param)
  end
end

function s_CSM_G_GuideGroup:_GetStartCheckMaxDuration()
  local guide_constants = self._submodule_config and self._submodule_config.GuideConstants or nil
  local constant_id = guide_constants and guide_constants.StartCheckMaxDuration or nil
  if type(constant_id) ~= "number" then
    return nil
  end
  local constants_parser = self._dispatcher_system and self._dispatcher_system:GetSubModuleOtherSystem("ConstansParser") or nil
  if not constants_parser then
    return nil
  end
  local max_duration = constants_parser:GetGuideConstant(constant_id)
  if type(max_duration) ~= "number" or max_duration <= 0 then
    return nil
  end
  return max_duration
end

function s_CSM_G_GuideGroup:_DoesStartCheckActionCount(action)
  local GuideStepBlockAction = self._submodule_config.GuideStepBlockAction
  return action == GuideStepBlockAction.TimedPending or action == GuideStepBlockAction.PermanentPending or action == GuideStepBlockAction.Abort
end

function s_CSM_G_GuideGroup:_CloseStartCheckWindow(reason)
  local window = self._startCheckWindow
  if not window then
    return
  end
  _SP.Logger.LogFormat("[Guide] GuideGroup start check window closed: guide_id=%s, step_id=%s, elapsed=%s, max_duration=%s, reason=%s", tostring(self._guide_id), tostring(window.step_id), tostring(window.elapsed), tostring(window.max_duration), tostring(reason))
  self._startCheckWindow = nil
end

function s_CSM_G_GuideGroup:_HoldStartCheck(DeltaTime, step, block_reason)
  local step_id = step:GetEntryID()
  if self._startCheckBypassedStepId == step_id then
    self:_CloseStartCheckWindow("bypassed")
    return false
  end
  local action = self:_GetBlockAction(block_reason)
  local window = self._startCheckWindow
  if window and window.step_id ~= step_id then
    self:_CloseStartCheckWindow("step_changed")
    window = nil
  end
  local GuideStepBlockAction = self._submodule_config.GuideStepBlockAction
  if action == GuideStepBlockAction.Wait then
    return true
  end
  if not self:_DoesStartCheckActionCount(action) then
    return false
  end
  local max_duration = self:_GetStartCheckMaxDuration()
  if nil == max_duration then
    return false
  end
  if not window then
    self._startCheckWindow = {
      step_id = step_id,
      elapsed = 0,
      max_duration = max_duration
    }
    _SP.Logger.LogFormat("[Guide] GuideGroup start check window opened: guide_id=%s, step_id=%s, max_duration=%s", tostring(self._guide_id), tostring(step_id), tostring(max_duration))
    return true
  end
  window.elapsed = window.elapsed + (DeltaTime or 0)
  if window.elapsed < window.max_duration then
    return true
  end
  self:_CloseStartCheckWindow("expired")
  return false
end

function s_CSM_G_GuideGroup:_StartNext(DeltaTime)
  local next_step = self:GetNextStep()
  if not next_step then
    return
  end
  if next_step.NotifyStartCheck then
    next_step:NotifyStartCheck()
  end
  local can_execute, block_reason = self:_CheckNextStepCanExecute()
  self:_SetStepBlockReason(next_step, block_reason)
  if not can_execute then
    if self:_HoldStartCheck(DeltaTime, next_step, block_reason) then
      return
    end
    self:_HandleBlockAction(block_reason, PendingKind.NextStep, next_step, false)
    return
  end
  self:_CloseStartCheckWindow("started")
  self._current_guide_step = table.remove(self._guide_step_list, 1)
  if not self._current_guide_step:StartGuide() then
    _SP.Logger.LogWarn("[Guide] _StartNext: StartGuide failed, skipping step, entry_id=%s", tostring(self._current_guide_step:GetEntryID()))
    if self._current_guide_step.GetStepState and self._current_guide_step:GetStepState() < self._submodule_config.StepState.Finished then
      _SP.Logger.LogWarn("[Guide] _StartNext: skipped step not marked Finished, entry_id=%s", tostring(self._current_guide_step:GetEntryID()))
    end
  end
end

function s_CSM_G_GuideGroup:_GetGuideUISystem()
  if not self._dispatcher_system then
    return nil
  end
  local guide_ui_module = self._dispatcher_system:GetOtherSubModule("GuideUIModule")
  if not guide_ui_module then
    return nil
  end
  return guide_ui_module:GetSubModuleSystem("UISystem")
end

function s_CSM_G_GuideGroup:HandoffNext(reason)
  local next_step = self:GetNextStep()
  if not next_step or not next_step.NotifyHandoff then
    return
  end
  local prev_step = self._current_guide_step
  if not prev_step then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_GuideGroup:HandoffNext: current step missing, handoff context carries no prev info, guide_id=%s", tostring(self._guide_id))
  end
  local prev_cfg = prev_step and prev_step:GetStepCfg() or nil
  local prev_entry_id = prev_step and prev_step:GetEntryID() or nil
  next_step:NotifyHandoff(reason, prev_cfg, prev_entry_id)
end

function s_CSM_G_GuideGroup:_CheckNextStepCanExecute()
  local next_step = self:GetNextStep()
  if not next_step then
    return false, self._submodule_config.GuideStepBlockReason.InvalidSetup
  end
  if next_step.CheckGuideStepExecute then
    return next_step:CheckGuideStepExecute(self._widget_finder)
  end
  local can_execute = next_step:CanGuideStepExecute(self._widget_finder)
  if can_execute then
    return true, self._submodule_config.GuideStepBlockReason.None
  end
  return false, self._submodule_config.GuideStepBlockReason.InvalidSetup
end

function s_CSM_G_GuideGroup:_SetStepBlockReason(step, block_reason)
  if nil ~= step and nil ~= step.SetBlockReason then
    step:SetBlockReason(block_reason)
  end
end

function s_CSM_G_GuideGroup:_GetBlockAction(block_reason)
  if self._submodule_config.GuideStepBlockReasonAction[block_reason] == nil then
    _SP.Logger.LogWarn("[Guide] _GetBlockAction: missing action, reason=%s", tostring(block_reason))
    return self._submodule_config.GuideStepBlockAction.Abort
  end
  return self._submodule_config.GuideStepBlockReasonAction[block_reason]
end

function s_CSM_G_GuideGroup:_AbortGuideForBlock(source, step, block_reason)
  local step_id = step and step.GetEntryID and step:GetEntryID() or nil
  local reason_param = {
    source = source,
    step_id = step_id,
    block_reason = block_reason
  }
  _SP.Logger.LogWarn("[Guide] GuideGroup abort for block: guide_id=%s, source=%s, step_id=%s, block_reason=%s", tostring(self._guide_id), tostring(source), tostring(step_id), tostring(block_reason))
  if step and step.IsStarted and step:IsStarted() and step.StopGuide then
    step:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort, reason_param)
    return
  end
  self:_StopGuideGroup(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort, reason_param)
end

function s_CSM_G_GuideGroup:_HandleBlockAction(block_reason, pending_kind, step, already_pending)
  local action = self:_GetBlockAction(block_reason)
  local GuideStepBlockAction = self._submodule_config.GuideStepBlockAction
  if action == GuideStepBlockAction.Wait then
    return true
  end
  if action == GuideStepBlockAction.Abort then
    local source = pending_kind == PendingKind.CurrentStep and "GuideStepRuntimeCheck" or "GuideStepExecuteCheck"
    self:_AbortGuideForBlock(source, step, block_reason)
    return true
  end
  if action ~= GuideStepBlockAction.TimedPending and action ~= GuideStepBlockAction.PermanentPending then
    return false
  end
  if already_pending then
    self:_AlignPendingType(block_reason)
    return false
  end
  self:_EnterPending(pending_kind, block_reason)
  return true
end

function s_CSM_G_GuideGroup:_IsPermanentPendingReason(block_reason)
  return self:_GetBlockAction(block_reason) == self._submodule_config.GuideStepBlockAction.PermanentPending
end

function s_CSM_G_GuideGroup:_GetTemporaryStateMaxDuration()
  local guide_constants = self._submodule_config and self._submodule_config.GuideConstants or nil
  local constant_id = guide_constants and guide_constants.TemporaryStateMaxDuration or nil
  if type(constant_id) ~= "number" then
    return nil
  end
  local constants_parser = self._dispatcher_system:GetSubModuleOtherSystem("ConstansParser")
  if not constants_parser then
    return nil
  end
  local wait_max_duration = constants_parser:GetGuideConstant(constant_id)
  if type(wait_max_duration) ~= "number" or wait_max_duration <= 0 then
    return nil
  end
  return wait_max_duration
end

function s_CSM_G_GuideGroup:_EnterPending(kind, block_reason)
  if self._pendingContext then
    return
  end
  local step = kind == PendingKind.CurrentStep and self._current_guide_step or self:GetNextStep()
  if not step then
    return
  end
  if kind == PendingKind.NextStep then
    self._startCheckBypassedStepId = step:GetEntryID()
    self:_CloseStartCheckWindow("enter_pending")
  end
  local is_permanent = self:_IsPermanentPendingReason(block_reason)
  self._pendingContext = {
    kind = kind,
    reason = block_reason,
    step_id = step:GetEntryID(),
    is_permanent = is_permanent,
    elapsed = 0,
    max_duration = not is_permanent and self:_GetTemporaryStateMaxDuration() or nil
  }
  _SP.Logger.LogWarn("[Guide] GuideGroup enter pending state: guide_id=%s, kind=%s, step_id=%s, reason=%s, is_permanent=%s, max_duration=%s", tostring(self._guide_id), self:_GetPendingKindName(kind), tostring(self._pendingContext.step_id), tostring(block_reason), tostring(is_permanent), tostring(self._pendingContext.max_duration))
  local notified_step = kind == PendingKind.CurrentStep and self._current_guide_step or self:GetNextStep()
  if notified_step and notified_step.NotifyPendingEnter then
    notified_step:NotifyPendingEnter(block_reason)
  end
  if self._dispatcher_system then
    self._dispatcher_system:OnGuidePendingEnter(self._guide_id, self:_DumpPending())
  end
end

function s_CSM_G_GuideGroup:_AlignPendingType(block_reason)
  local pending = self._pendingContext
  local is_permanent_now = self:_IsPermanentPendingReason(block_reason)
  if is_permanent_now ~= pending.is_permanent then
    pending.is_permanent = is_permanent_now
    pending.elapsed = 0
    pending.max_duration = not is_permanent_now and self:_GetTemporaryStateMaxDuration() or nil
    _SP.Logger.LogWarn("[Guide] GuideGroup pending state type switched: guide_id=%s, step_id=%s, is_permanent=%s, max_duration=%s", tostring(self._guide_id), tostring(pending.step_id), tostring(is_permanent_now), tostring(pending.max_duration))
  end
  pending.reason = block_reason
end

function s_CSM_G_GuideGroup:_TickPending(DeltaTime)
  local pendingCtx = self._pendingContext
  if pendingCtx.kind == PendingKind.CurrentStep then
    if not self._current_guide_step then
      self:_ExitPending("current step lost")
      return
    end
    local is_valid, block_reason = self._current_guide_step:CheckGuideStepRuntimeValid(self._widget_finder)
    self:_SetStepBlockReason(self._current_guide_step, block_reason)
    if is_valid then
      self:_ExitPending(" Current Step recovered")
      self._current_guide_step:NotifyPendingExit()
      return
    end
    if self:_HandleBlockAction(block_reason, PendingKind.CurrentStep, self._current_guide_step, true) then
      return
    end
  else
    local next_step = self:GetNextStep()
    if not next_step then
      self:_ExitPending("next step lost")
      return
    end
    local can_execute, block_reason = self:_CheckNextStepCanExecute()
    self:_SetStepBlockReason(next_step, block_reason)
    if can_execute then
      self:_ExitPending("recovered")
      self:_StartNext(DeltaTime)
      return
    end
    if self:_HandleBlockAction(block_reason, PendingKind.NextStep, next_step, true) then
      return
    end
  end
  if pendingCtx.is_permanent or not pendingCtx.max_duration then
    return
  end
  pendingCtx.elapsed = pendingCtx.elapsed + DeltaTime
  if pendingCtx.elapsed < pendingCtx.max_duration then
    return
  end
  local reason_param = {
    pending_step_id = pendingCtx.step_id,
    waited_duration = pendingCtx.elapsed,
    max_duration = pendingCtx.max_duration
  }
  local stop_reason = self:HasUnfinishedKeyStopStep() and _SP.DataManager.DataEnumTypeConfig.GuideStopReason.TemporaryTimeout or _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Timeout
  _SP.Logger.LogWarn("[Guide] GuideGroup pending state timed out: guide_id=%s, kind=%s, step_id=%s, stop_reason=%s, waited=%.2f", tostring(self._guide_id), self:_GetPendingKindName(pendingCtx.kind), tostring(pendingCtx.step_id), tostring(stop_reason), pendingCtx.elapsed)
  self:_ExitPending("timeout")
  if pendingCtx.kind == PendingKind.CurrentStep and self._current_guide_step then
    self._current_guide_step:StopGuide(stop_reason, reason_param)
  else
    self:_StopGuideGroup(stop_reason, reason_param)
  end
end

function s_CSM_G_GuideGroup:_ExitPending(exit_note)
  local context = self:_DumpPending(exit_note)
  if not context then
    return
  end
  self._pendingContext = nil
  _SP.Logger.LogFormat("[Guide] GuideGroup exit pending state: guide_id=%s, kind=%s, step_id=%s, note=%s, waited=%.2f", tostring(self._guide_id), context.Kind, tostring(context.StepID), tostring(exit_note), context.Elapsed)
  if self._dispatcher_system then
    self._dispatcher_system:OnGuidePendingExit(self._guide_id, context)
  end
end

function s_CSM_G_GuideGroup:_GetPendingKindName(kind)
  if kind == PendingKind.CurrentStep then
    return "CurrentStep"
  end
  return "NextStep"
end

function s_CSM_G_GuideGroup:_DumpPending(exit_note)
  local pending = self._pendingContext
  if not pending then
    return nil
  end
  local context = {
    Kind = self:_GetPendingKindName(pending.kind),
    StepID = pending.step_id,
    Reason = pending.reason,
    IsPermanent = pending.is_permanent,
    Elapsed = pending.elapsed,
    MaxDuration = pending.max_duration,
    ExternalReasons = self:_ListExternalReasons()
  }
  if exit_note then
    context.ExitNote = exit_note
  end
  return context
end

function s_CSM_G_GuideGroup:GetNextStep()
  if self._guide_step_list and #self._guide_step_list > 0 then
    return self._guide_step_list[1]
  end
  return nil
end

function s_CSM_G_GuideGroup:GetGuideStep(entry_id)
  if self._current_guide_step and self._current_guide_step:GetEntryID() == entry_id then
    return self._current_guide_step
  end
  for _, step in ipairs(self._guide_step_list) do
    if step:GetEntryID() == entry_id then
      return step
    end
  end
  return nil
end

function s_CSM_G_GuideGroup:GetGuideStepIndex(entry_id)
  for index, step in ipairs(self._guide_step_list) do
    if step:GetEntryID() == entry_id then
      return index
    end
  end
  return nil
end

function s_CSM_G_GuideGroup:Start(platform_column_name)
  self._sniffer_cache_map = {}
  if not self._guide_platform_cfg then
    _SP.Logger.LogWarn("[Guide] GuideGroup start failed: No platform config, guide_id=%s", tostring(self._guide_id))
    return false
  end
  if not self:LoadGuideStepsCfg(platform_column_name) then
    _SP.Logger.LogWarn("[Guide] GuideGroup start failed: No config, guide_id=%s", tostring(self._guide_id))
    return false
  end
  if 0 == #self._guide_step_list then
    _SP.Logger.LogWarn("[Guide] GuideGroup start failed: Empty step list, guide_id=%s", tostring(self._guide_id))
    return false
  end
  if self._guide_platform_cfg.DelayTime and self._guide_platform_cfg.DelayTime > 0 then
    _SP.Logger.LogFormat("[Guide] GuideGroup timer started: guide_id=%s, delay=%.1fs", tostring(self._guide_id), self._guide_platform_cfg.DelayTime)
    self._timer:Start(false, self._guide_platform_cfg.DelayTime)
  else
    self._bPaused = false
    _SP.Logger.LogFormat("[Guide] GuideGroup starting immediately: guide_id=%s", tostring(self._guide_id))
  end
  return true
end

function s_CSM_G_GuideGroup:IsPaused()
  return self._bPaused
end

function s_CSM_G_GuideGroup:Priority()
  return self._guide_platform_cfg and self._guide_platform_cfg.GuideActiveSequence or 0
end

function s_CSM_G_GuideGroup:_StopGuideGroup(reason, reason_param)
  self._guide_group_stop_delegate(self._dispatcher_system, self._guide_id, reason, reason_param)
end

function s_CSM_G_GuideGroup:_OnTimeout()
  self._bPaused = false
end

function s_CSM_G_GuideGroup:GetDependentGroups()
  if self._guide_platform_cfg == nil then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_GuideGroup:GetDependentGroups: P_GuidePlatformTable row not found by id = %q", self._guide_id)
    return {}
  end
  return self._guide_platform_cfg.DependentGroup
end

function s_CSM_G_GuideGroup:GetEnableSystemFuncType()
  if self._guide_platform_cfg == nil then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_GuideGroup:GetEnableSystemFuncType: P_GuidePlatformTable row not found by id = %q", self._guide_id)
    return {}
  end
  return self._guide_platform_cfg.EnableSystemFunctionType
end

function s_CSM_G_GuideGroup:_TickCurrentStep(DeltaTime, FrameDeltaTime)
  if self._current_guide_step.GetStepState and self._current_guide_step:GetStepState() == self._submodule_config.StepState.Pending then
    self._current_guide_step:NotifyPendingExit()
  end
  local is_runtime_valid, block_reason = self._current_guide_step:CheckGuideStepRuntimeValid(self._widget_finder)
  self:_SetStepBlockReason(self._current_guide_step, block_reason)
  if not is_runtime_valid then
    self:_HandleBlockAction(block_reason, PendingKind.CurrentStep, self._current_guide_step, false)
    return
  end
  self._current_guide_step:OnCoreTick_Derived(DeltaTime, FrameDeltaTime)
end

function s_CSM_G_GuideGroup:OnCoreTick_Derived(DeltaTime, FrameDeltaTime)
  if self._input_switch_blocked then
    return
  end
  if self:_HasExternalReasons() then
    return
  end
  if self._bPaused then
    if self._timer:IsStart() then
      self._timer:TickEvent(DeltaTime)
    end
    return
  end
  if self._is_waiting_interval then
    self._interval_timer = self._interval_timer + DeltaTime
    if self._interval_timer >= self._interval_duration then
      self._is_waiting_interval = false
      self._interval_timer = 0
    else
      return
    end
  end
  if self._current_guide_step and self._current_guide_step.GetStepState and self._current_guide_step:GetStepState() >= self._submodule_config.StepState.Finished then
    self._current_guide_step:OnUnInitialize()
    self._current_guide_step = nil
  end
  if self._pendingContext then
    return self:_TickPending(DeltaTime)
  end
  if self._current_guide_step then
    return self:_TickCurrentStep(DeltaTime, FrameDeltaTime)
  end
  if #self._guide_step_list > 0 then
    self:_StartNext(DeltaTime)
  else
    _SP.Logger.LogFormat("[Guide] GuideGroup completed: guide_id=%s", tostring(self._guide_id))
    return self:_StopGuideGroup(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal, nil)
  end
end

function s_CSM_G_GuideGroup:GetTimeElapsedPercent()
  return self._current_guide_step ~= nil and self._current_guide_step:GetTimeElapsedPercent() or 0
end

function s_CSM_G_GuideGroup:IsForced()
  return self._current_guide_step ~= nil and self._current_guide_step:IsForced()
end

function s_CSM_G_GuideGroup:IsPending()
  return self._pendingContext ~= nil
end

function s_CSM_G_GuideGroup:GetCurrentStep()
  return self._current_guide_step
end

function s_CSM_G_GuideGroup:GetGuideStepIDByPlatformColumn(platform_column)
  if not self._guide_platform_cfg then
    return nil
  end
  return self._guide_platform_cfg[platform_column]
end

function s_CSM_G_GuideGroup:HasUnfinishedKeyStopStep()
  if self._current_guide_step and self._current_guide_step:IsKeyStopStep() then
    return true
  end
  for _, step in ipairs(self._guide_step_list) do
    if step:IsKeyStopStep() then
      return true
    end
  end
  return false
end

function s_CSM_G_GuideGroup:SetInputSwitchBlocked(is_blocked)
  self._input_switch_blocked = is_blocked
end

function s_CSM_G_GuideGroup:IsInputSwitchBlocked()
  return self._input_switch_blocked
end

function s_CSM_G_GuideGroup:_HasExternalReasons()
  return self._external_reasons ~= nil and nil ~= next(self._external_reasons)
end

function s_CSM_G_GuideGroup:_ListExternalReasons()
  local reasons = {}
  if self._external_reasons == nil then
    return reasons
  end
  for reason, _ in pairs(self._external_reasons) do
    reasons[#reasons + 1] = reason
  end
  table.sort(reasons)
  return reasons
end

function s_CSM_G_GuideGroup:_IsValidExternalReason(reason)
  return type(reason) == "string" and "" ~= reason
end

function s_CSM_G_GuideGroup:_ClearStopInterval()
  self._is_waiting_interval = false
  self._interval_timer = 0
  self._interval_duration = 0
end

function s_CSM_G_GuideGroup:_DestroyCurrentStepForExternalPause()
  self:_ClearStopInterval()
  if self._current_guide_step then
    self._current_guide_step:OnUnInitialize()
    self._current_guide_step = nil
  end
end

function s_CSM_G_GuideGroup:_ForcePendingExternalHold()
  local pending = self._pendingContext
  if not pending then
    return
  end
  local external_hold = self._submodule_config.GuideStepBlockReason.ExternalHold
  pending.reason = external_hold
  pending.is_permanent = true
  pending.elapsed = 0
  pending.max_duration = nil
  local step = pending.kind == PendingKind.CurrentStep and self._current_guide_step or self:GetNextStep()
  self:_SetStepBlockReason(step, external_hold)
end

function s_CSM_G_GuideGroup:_ApplyExternalPauseEnter()
  if self._pendingContext then
    self:_ForcePendingExternalHold()
    return
  end
  local StepState = self._submodule_config.StepState
  local external_hold = self._submodule_config.GuideStepBlockReason.ExternalHold
  local next_step = self:GetNextStep()
  local current = self._current_guide_step
  local next_state = next_step and next_step.GetStepState and next_step:GetStepState() or nil
  local current_state = current and current.GetStepState and current:GetStepState() or nil
  if nil ~= current and nil ~= current_state and current_state >= StepState.Finished then
    self:_DestroyCurrentStepForExternalPause()
    current = nil
    current_state = nil
  end
  if next_state == StepState.Handoff then
    if current_state == StepState.Running and current.StopGuide then
      current:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Skip)
    end
    self:_DestroyCurrentStepForExternalPause()
    self:_SetStepBlockReason(self:GetNextStep(), external_hold)
    self:_EnterPending(PendingKind.NextStep, external_hold)
    return
  end
  if current_state == StepState.Running then
    self:_SetStepBlockReason(current, external_hold)
    self:_EnterPending(PendingKind.CurrentStep, external_hold)
    return
  end
  if next_state == StepState.StartCheck then
    self:_SetStepBlockReason(next_step, external_hold)
    self:_EnterPending(PendingKind.NextStep, external_hold)
    return
  end
end

function s_CSM_G_GuideGroup:RequestPermanentPending(reason)
  if not self:_IsValidExternalReason(reason) then
    _SP.Logger.LogWarn("[Guide] RequestPermanentPending: invalid reason, guide_id=%s, reason=%s", tostring(self._guide_id), tostring(reason))
    return
  end
  if self._external_reasons[reason] then
    return
  end
  local is_first = not self:_HasExternalReasons()
  if is_first and self._current_guide_step == nil and nil == self:GetNextStep() then
    _SP.Logger.LogWarn("[Guide] RequestPermanentPending: no current or next step, guide_id=%s, reason=%s", tostring(self._guide_id), reason)
    return
  end
  self._external_reasons[reason] = true
  if is_first then
    self:_ApplyExternalPauseEnter()
  end
  _SP.Logger.LogFormat("[Guide] RequestPermanentPending: guide_id=%s, reason=%s, holders=%d", tostring(self._guide_id), reason, #self:_ListExternalReasons())
end

function s_CSM_G_GuideGroup:ReleasePermanentPending(reason)
  if not self:_IsValidExternalReason(reason) then
    _SP.Logger.LogWarn("[Guide] ReleasePermanentPending: invalid reason, guide_id=%s, reason=%s", tostring(self._guide_id), tostring(reason))
    return
  end
  if self._external_reasons[reason] == nil then
    _SP.Logger.LogWarn("[Guide] ReleasePermanentPending: reason not held, guide_id=%s, reason=%s", tostring(self._guide_id), reason)
    return
  end
  self._external_reasons[reason] = nil
  _SP.Logger.LogFormat("[Guide] ReleasePermanentPending: guide_id=%s, reason=%s, holders=%d", tostring(self._guide_id), reason, #self:_ListExternalReasons())
end

function s_CSM_G_GuideGroup:StopGuide(reason, reason_param)
  _SP.Logger.LogFormat("[Guide] StopGuide: guide_id=%s", tostring(self._guide_id))
  for _, step in ipairs(self._guide_step_list) do
    step:OnUnInitialize()
  end
  self._guide_step_list = {}
  self._pendingContext = nil
  self._external_reasons = {}
  self:_CloseStartCheckWindow("stop")
  self._startCheckBypassedStepId = nil
  if self._current_guide_step then
    return self._current_guide_step:StopGuide(reason, reason_param)
  else
    self:_StopGuideGroup(reason, reason_param)
    return true
  end
end

function s_CSM_G_GuideGroup:GM_ForceFinishCurrentStep()
  if not self._current_guide_step then
    _SP.Logger.LogWarn("[Guide] GM_ForceFinishCurrentStep failed: No current step, guide_id=%s", tostring(self._guide_id))
    return false
  end
  _SP.Logger.LogFormat("[Guide] GM_ForceFinishCurrentStep: guide_id=%s", tostring(self._guide_id))
  return self._current_guide_step:GM_ForceFinishStep()
end

function s_CSM_G_GuideGroup:OnStepFinished(guide_step_id)
  if self._input_switch_blocked then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_GuideGroup:OnStepFinished: blocked by input switch, ignoring step_id=%q", guide_step_id)
    return
  end
  if not self._current_guide_step then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_GuideGroup:OnStepFinished: failed[%q] current_active_groups is nil", guide_step_id)
    return
  end
  if self._current_guide_step:GetEntryID() == guide_step_id then
    return self._current_guide_step:GM_ForceFinishStep()
  else
    _SP.Logger.LogWarn("[Guide] s_CSM_G_GuideGroup:OnStepFinished: failed[%q] current step id is %q", guide_step_id, tostring(self._current_guide_step:GetEntryID()))
  end
end

function s_CSM_G_GuideGroup:GM_ForceAbortGroup()
  _SP.Logger.LogFormat("[Guide] GM_ForceAbortGroup: guide_id=%s", tostring(self._guide_id))
  self:_StopGuideGroup(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort, "GM_ForceAbort")
  return true
end

function s_CSM_G_GuideGroup:GM_GetGroupStatus()
  local pending_context = self:_DumpPending()
  local external_reasons = self:_ListExternalReasons()
  local status = {
    guide_id = self._guide_id,
    is_paused = self._bPaused,
    has_current_step = self._current_guide_step ~= nil,
    is_pending = nil ~= pending_context,
    pending = pending_context and _SP.TableToString(pending_context, 3) or "none",
    is_external_paused = self:_HasExternalReasons(),
    external_reasons = #external_reasons > 0 and table.concat(external_reasons, ",") or "none",
    remaining_steps = #self._guide_step_list,
    timer_elapsed_percent = self:GetTimeElapsedPercent(),
    priority = self:Priority()
  }
  if self._current_guide_step then
    local section_list = {}
    for key, value in pairs(self._current_guide_step:GM_GetStepStatus()) do
      section_list[#section_list + 1] = string.format("%s: %s\n", tostring(key), tostring(value))
    end
    status.current_step_status = table.concat(section_list)
  end
  return status
end

return s_CSM_G_GuideGroup

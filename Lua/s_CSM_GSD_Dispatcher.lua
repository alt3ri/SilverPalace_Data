local s_CSM_GSD_Dispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GSD_Dispatcher:OnConstruct()
  self._waiting_active_system = nil
  self._current_system = nil
  self._waiting_deactive_system = nil
  self._gamesystem_pipeline_cache = {}
  self._is_black_enabled = false
  self._active_fade_job = nil
  self._pending_dynamic_release_frame = nil
  self._pending_dynamic_fade_out_duration = nil
  self._pending_fade_out_transition_id = nil
  self._current_black_block_show = false
  self._is_first_dispatch = false
  self._current_exclusivity = _SP.SystemFunctionController.Config.GameplayExclusivity.None
  self._game_pause_reason_count_map = {}
  self._system_dispatch_begin_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._system_active_prepare_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._system_active_start_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._system_active_finish_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._system_deactive_prepare_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._system_deactive_start_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._system_deactive_finish_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._system_dispatch_end_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._latest_system_dispatch_start_prepare_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._latest_system_dispatch_stop_prepare_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._active_prepare_params_cache = {}
  self._deactive_prepare_params_cache = {}
  self._gameplay_system_params_cache = {}
  self._empty_param_placeholder = _SP.SPUtil.MakeConst({})
end

function s_CSM_GSD_Dispatcher:OnInitialize()
  self.SubModuleConfig = self.ParentSubModule.SubModuleConfig
  self.TimeDilationModule = self:GetOtherSubModule("TimeDilation")
  self.SystemController = self:GetOtherSubModule("SystemFunctionController")
  self.ControllerSystem = self.SystemController:GetSubModuleSystem("SystemFunctionSwitchController")
end

function s_CSM_GSD_Dispatcher:OnUnInitialize()
  self:_EndActiveFadeJob(0, "OnUnInitialize")
  self:_ClearPendingFadeOutTransition("OnUnInitialize")
  if self.TimeDilationModule ~= nil then
    for Reason, Count in pairs(self._game_pause_reason_count_map) do
      for i = 1, Count do
        self.TimeDilationModule:CancelGamePause(Reason)
      end
    end
  end
  _SP.SPUtil.ResetTable(self._game_pause_reason_count_map)
end

function s_CSM_GSD_Dispatcher:OnCoreTick(dt)
  self:_TryReleasePendingDynamicFade()
  self:TryStartActive()
  self:TryStartDeActive()
end

function s_CSM_GSD_Dispatcher:_TryReleasePendingDynamicFade()
  if self._pending_dynamic_release_frame ~= nil and self._pending_dynamic_release_frame < _SP.GEnv.GameFrameNumber and nil == self._waiting_deactive_system then
    local fadeOutDuration = self._pending_dynamic_fade_out_duration or 0.2
    self:_EndActiveFadeJob(fadeOutDuration, "ActiveStayed")
  end
end

function s_CSM_GSD_Dispatcher:_RequestGamePause(PauseGameReason)
  if nil == PauseGameReason then
    return
  end
  if nil == self.TimeDilationModule then
    return
  end
  self._game_pause_reason_count_map[PauseGameReason] = (self._game_pause_reason_count_map[PauseGameReason] or 0) + 1
  self.TimeDilationModule:RequestGamePause(PauseGameReason)
end

function s_CSM_GSD_Dispatcher:_CancelGamePause(PauseGameReason)
  if nil == PauseGameReason then
    return
  end
  if nil == self.TimeDilationModule then
    return
  end
  local Count = (self._game_pause_reason_count_map[PauseGameReason] or 0) - 1
  if Count > 0 then
    self._game_pause_reason_count_map[PauseGameReason] = Count
  else
    self._game_pause_reason_count_map[PauseGameReason] = nil
  end
  self.TimeDilationModule:CancelGamePause(PauseGameReason)
end

function s_CSM_GSD_Dispatcher:_ApplyExclusivity(Exclusivity)
  if Exclusivity ~= _SP.SystemFunctionController.Config.GameplayExclusivity.Strong then
    return
  end
  local SM_Common_SystemFunctionController = _SP.SystemFunctionController:GetModule(true)
  if nil == SM_Common_SystemFunctionController then
    return
  end
  local SystemFunctionSwitchController = SM_Common_SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    return
  end
  SystemFunctionSwitchController:ClearPastMutexStack()
  local _, SwitcherObject = SystemFunctionSwitchController:GetGroupStateAndContext("GameplaySystemDispatcher")
  if SwitcherObject then
    SwitcherObject:Set("IsExclusive", true)
  end
end

function s_CSM_GSD_Dispatcher:RequestSystemPipeline(SystemFunctionType)
  if not self._gamesystem_pipeline_cache[SystemFunctionType] then
    self._gamesystem_pipeline_cache[SystemFunctionType] = _SP.MakeClass(self.SubModuleConfig.HandleObj).New(self, SystemFunctionType)
  end
  return self._gamesystem_pipeline_cache[SystemFunctionType]
end

function s_CSM_GSD_Dispatcher:ReleaseSystemPipeline(SystemFunctionType)
  if self._gamesystem_pipeline_cache[SystemFunctionType] then
    self._gamesystem_pipeline_cache[SystemFunctionType]:OnUnInitialize()
    self._gamesystem_pipeline_cache[SystemFunctionType] = nil
  else
    _SP.Logger.LogWarn("SM_Common_GameplaySystemDispatcher:ReleaseSystemPipeline SystemFunctionType %s pipeline not exist", _SP.SystemFunctionController:GetSystemFunctionName(SystemFunctionType))
  end
end

function s_CSM_GSD_Dispatcher:IsValidHandle(handle)
  if nil == handle then
    return false
  end
  if not handle._on_active_start:IsBinded() then
    return false
  end
  if not handle._on_deactive_start:IsBinded() then
    return false
  end
  return true
end

function s_CSM_GSD_Dispatcher:IsActivatingSystem(SystemFunctionType)
  return self._waiting_active_system ~= nil and self._waiting_active_system.SystemType == SystemFunctionType
end

function s_CSM_GSD_Dispatcher:IsCurrentSystem(SystemFunctionType)
  return self._current_system ~= nil and self._current_system.SystemType == SystemFunctionType
end

function s_CSM_GSD_Dispatcher:IsDeactivatingSystem(SystemFunctionType)
  return self._waiting_deactive_system ~= nil and self._waiting_deactive_system.SystemType == SystemFunctionType
end

function s_CSM_GSD_Dispatcher:GetCurrentExclusivity()
  return self._current_exclusivity
end

function s_CSM_GSD_Dispatcher:SetCurrentExclusivity(exclusivity)
  self._current_exclusivity = exclusivity
end

function s_CSM_GSD_Dispatcher:Start()
  self._is_first_dispatch = true
  self:_startNext()
end

function s_CSM_GSD_Dispatcher:StartActivePrepare()
  if not self._waiting_active_system then
    return
  end
  if self.ParentSubModule:IsDebug() then
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] StartActivePrepare system %s", _SP.SystemFunctionController:GetSystemFunctionName(self._waiting_active_system.SystemType))
  end
  local active_prepare_params = self._active_prepare_params_cache
  _SP.SPUtil.ResetTable(active_prepare_params)
  self._waiting_active_system:CallSystemActivePrepare(active_prepare_params)
  local execute_params = self._waiting_active_system:GetExecuteParams()
  if nil == execute_params then
    return
  end
  if active_prepare_params.ExecuteAll then
    self.ParentSubModule:DequeueNextBatch(self._waiting_active_system.SystemType)
  else
    if #execute_params > 1 then
      for i = #execute_params, 2, -1 do
        execute_params[i] = nil
      end
    end
    self.ParentSubModule:DequeueNext(self._waiting_active_system.SystemType)
  end
  if self._is_first_dispatch then
    self._is_first_dispatch = false
    self._system_dispatch_begin_delegate:Broadcast(self._waiting_active_system.SystemType, execute_params, active_prepare_params)
  end
  self._system_active_prepare_delegate:Broadcast(self._waiting_active_system.SystemType, execute_params, active_prepare_params)
  if nil ~= active_prepare_params.LoadSubModules then
    self._waiting_active_system:AddSwitchJob(_SP.MakeClass(self.SubModuleConfig.Jobs.LoadSubModules).New(active_prepare_params.LoadSubModules, string.format("GameplaySystem(%s)", _SP.SystemFunctionController:GetSystemFunctionName(self._waiting_active_system.SystemType))))
  end
  if active_prepare_params.PlayFadeIn then
    self:_AddFadeInJob(self._waiting_active_system, active_prepare_params.TransitionStyleID, active_prepare_params.FadeInType, active_prepare_params.FadeInDuration)
  end
  if active_prepare_params.EnterWorldState then
    self._waiting_active_system:AddSwitchJob(_SP.MakeClass(self.SubModuleConfig.Jobs.WorldState).New(active_prepare_params.EnterWorldState, true))
  end
  self:_RequestGamePause(active_prepare_params.RequestGamePause)
  if self.ParentSubModule:IsWaitingQueueEmpty() then
    self._latest_system_dispatch_start_prepare_delegate:Broadcast(self._waiting_active_system.SystemType, execute_params, active_prepare_params)
  end
  self:TryStartActive()
end

function s_CSM_GSD_Dispatcher:_AddFadeInJob(handle, transitionStyleID, fadeInType, fadeInDuration)
  if self._active_fade_job == nil then
    self:_ClearPendingFadeOutTransition("AddFadeInPendingReplace")
    if self._is_black_enabled then
      _SP.Logger.LogWarn("[GameplaySystemDispatcher] _AddFadeInJob _is_black_enabled without _active_fade_job, reset flag")
      self._is_black_enabled = false
    end
  end
  local style = _SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle
  local tableType = _SP.DataManager.DBConfig.TableType.C_TransitionWidgetStyleTable
  local rowID = transitionStyleID
  local config = type(rowID) == "number" and rowID > 0 and _SP.DataManager:GetTableRowByID(tableType, rowID) or nil
  if nil == config then
    if nil ~= rowID then
      _SP.Logger.LogWarn("[GameplaySystemDispatcher] invalid TransitionStyleID=%s", tostring(rowID))
    end
    rowID = fadeInType
    config = type(rowID) == "number" and rowID > 0 and _SP.DataManager:GetTableRowByID(tableType, rowID) or nil
    if nil == config and nil ~= rowID then
      _SP.Logger.LogWarn("[GameplaySystemDispatcher] invalid FadeInType=%s", tostring(rowID))
    end
  end
  local isDynamic = nil ~= config and nil ~= style.Dynamic and config.StyleID == style.Dynamic
  local isBird = nil ~= config and nil ~= style.Bird and config.StyleID == style.Bird
  if nil ~= config and not isDynamic and not isBird and config.StyleID ~= style.BlackBoard then
    _SP.Logger.LogWarn("[GameplaySystemDispatcher] unsupported transition style row=%s category=%s, use black", tostring(rowID), tostring(config.StyleID))
  end
  local previous = self._active_fade_job
  local previousDynamic = nil ~= previous and nil ~= previous.TransitionStyleID and nil ~= previous.TransitionID and _SP.UIManager:HasTransition(previous.TransitionID)
  if isDynamic and previousDynamic and previous.TransitionStyleID == rowID then
    self._pending_dynamic_release_frame = nil
    handle:AddSwitchJob(previous)
    return
  end
  local fadeJob
  if isDynamic then
    fadeJob = _SP.MakeClass(self.SubModuleConfig.Jobs.DynamicTransitionBlock).New(rowID)
    if nil == fadeJob.TransitionID then
      _SP.Logger.LogWarn("[GameplaySystemDispatcher] dynamic transition row=%s failed, use black", tostring(rowID))
      isDynamic = false
    end
  elseif isBird then
    fadeJob = _SP.MakeClass(self.SubModuleConfig.Jobs.BirdBlock).New(true)
  end
  if not isDynamic and not isBird then
    fadeJob = _SP.MakeClass(self.SubModuleConfig.Jobs.BlackBlock).New(previousDynamic and 0 or fadeInDuration or 0.2, true)
    if previousDynamic and nil == fadeJob.TransitionID then
      _SP.Logger.LogError("[GameplaySystemDispatcher] black handoff failed; retaining dynamic row=%s", tostring(previous.TransitionStyleID))
      self._pending_dynamic_release_frame = nil
      handle:AddSwitchJob(previous)
      return
    end
  end
  if nil ~= previous then
    self:_EndActiveFadeJob(previousDynamic and 0 or 0.2, "AddFadeInReplace")
  end
  self._pending_dynamic_release_frame = nil
  self._active_fade_job = fadeJob
  handle:AddSwitchJob(fadeJob)
  self._is_black_enabled = true
end

function s_CSM_GSD_Dispatcher:_ClearPendingFadeOutTransition(reason)
  if self._pending_fade_out_transition_id == nil then
    return
  end
  if _SP.UIManager:HasTransition(self._pending_fade_out_transition_id) then
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] _ClearPendingFadeOutTransition, transition_id=%s, reason=%s", tostring(self._pending_fade_out_transition_id), tostring(reason))
    _SP.UIManager:EndTransition(self._pending_fade_out_transition_id, 0, "gsd_Dispatcher:" .. reason)
  end
  self._pending_fade_out_transition_id = nil
end

function s_CSM_GSD_Dispatcher:_EndActiveFadeJob(fadeOutDuration, reason)
  self._pending_dynamic_release_frame = nil
  self._pending_dynamic_fade_out_duration = nil
  fadeOutDuration = fadeOutDuration or 0.2
  local currentTransitionID = nil ~= self._active_fade_job and self._active_fade_job.TransitionID or nil
  if nil ~= self._pending_fade_out_transition_id and self._pending_fade_out_transition_id ~= currentTransitionID then
    self:_ClearPendingFadeOutTransition(reason or "EndActiveFadeJobStalePending")
  end
  if nil == self._active_fade_job then
    if self._is_black_enabled then
      _SP.Logger.LogWarn("[GameplaySystemDispatcher] _EndActiveFadeJob reason=%s _is_black_enabled but _active_fade_job is nil", tostring(reason))
    end
    self._is_black_enabled = false
    return
  end
  if nil == self._active_fade_job.TransitionID then
    _SP.Logger.LogWarn("[GameplaySystemDispatcher] _EndActiveFadeJob reason=%s _active_fade_job has no TransitionID", tostring(reason))
  else
    self._active_fade_job:StartBlackFadeOut(fadeOutDuration)
    if fadeOutDuration > 0.01 then
      self._pending_fade_out_transition_id = self._active_fade_job.TransitionID
    else
      self._pending_fade_out_transition_id = nil
    end
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] _EndActiveFadeJob fade out, transition_id=%s, pending_id=%s, reason=%s", tostring(self._active_fade_job.TransitionID), tostring(self._pending_fade_out_transition_id), tostring(reason))
  end
  self._active_fade_job = nil
  self._is_black_enabled = false
end

function s_CSM_GSD_Dispatcher:_StartActiveFadeOut(fadeOutDuration)
  if not self._is_black_enabled and self._active_fade_job == nil then
    return
  end
  self:_EndActiveFadeJob(fadeOutDuration, "ActiveFinish")
end

function s_CSM_GSD_Dispatcher:_StartDeActiveFadeOut(deactive_finish_param)
  if not self._is_black_enabled and self._active_fade_job == nil then
    return
  end
  local fadeOutDuration = 0.2
  if nil ~= deactive_finish_param then
    if deactive_finish_param.BlinkBlackOut then
      fadeOutDuration = 0.01
    elseif nil ~= deactive_finish_param.FadeOutDuration then
      fadeOutDuration = deactive_finish_param.FadeOutDuration
    end
  end
  self:_EndActiveFadeJob(fadeOutDuration, "DeActiveFinish")
end

function s_CSM_GSD_Dispatcher:StartDeActivePrepare()
  if not self._waiting_deactive_system then
    return
  end
  if self.ParentSubModule:IsDebug() then
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] StartDeActivePrepare system %s", _SP.SystemFunctionController:GetSystemFunctionName(self._waiting_deactive_system.SystemType))
  end
  local deactive_prepare_params = self._deactive_prepare_params_cache
  _SP.SPUtil.ResetTable(deactive_prepare_params)
  self._waiting_deactive_system:CallSystemDeActivePrepare(deactive_prepare_params)
  self._system_deactive_prepare_delegate:Broadcast(self._waiting_deactive_system.SystemType, self._waiting_deactive_system.ExecuteParams, deactive_prepare_params)
  if deactive_prepare_params.UnLoadSubModules ~= nil then
    self._waiting_deactive_system:AddSwitchJob(_SP.MakeClass(self.SubModuleConfig.Jobs.UnLoadSubModules).New(deactive_prepare_params.UnLoadSubModules, string.format("GameplaySystem(%s)", _SP.SystemFunctionController:GetSystemFunctionName(self._waiting_deactive_system.SystemType))))
  end
  if deactive_prepare_params.PlayFadeIn then
    self:_AddFadeInJob(self._waiting_deactive_system, deactive_prepare_params.TransitionStyleID, deactive_prepare_params.FadeInType, deactive_prepare_params.FadeInDuration)
  end
  if self.ParentSubModule:IsWaitingQueueEmpty() then
    self._latest_system_dispatch_stop_prepare_delegate:Broadcast(self._waiting_deactive_system.SystemType, self._waiting_deactive_system.ExecuteParams, deactive_prepare_params)
  end
  self:TryStartDeActive()
end

function s_CSM_GSD_Dispatcher:TryStartActive()
  if self._waiting_active_system == nil then
    return
  end
  if not self._waiting_active_system:IsActivePrepared() then
    return
  end
  if self.ParentSubModule.HandleProxy then
    self.ParentSubModule.HandleProxy:OnSystemFunctionActiveFinish()
  end
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Start activate system %s", _SP.SystemFunctionController:GetSystemFunctionName(self._waiting_active_system.SystemType))
  self._system_active_start_delegate:Broadcast(self._waiting_active_system.SystemType, self._waiting_active_system.ExecuteParams)
  self._waiting_active_system:CallSystemActiveStart()
end

function s_CSM_GSD_Dispatcher:TryStartDeActive()
  if self._waiting_deactive_system == nil then
    return
  end
  if not self._waiting_deactive_system:IsDeActivePrepared() then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Start deactivate system %s", _SP.SystemFunctionController:GetSystemFunctionName(self._waiting_deactive_system.SystemType))
  self._system_deactive_start_delegate:Broadcast(self._waiting_deactive_system.SystemType, self._waiting_deactive_system.ExecuteParams)
  self._waiting_deactive_system:CallSystemDeActiveStart()
end

function s_CSM_GSD_Dispatcher:OnSystemExit(deactive_handle)
  self._pending_dynamic_release_frame = nil
  self._pending_dynamic_fade_out_duration = nil
  self._waiting_deactive_system = deactive_handle
  self:StartDeActivePrepare()
end

function s_CSM_GSD_Dispatcher:OnActiveFinished(activated_handle, active_finish_params)
  if self._waiting_active_system == nil then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] OnActiveFinished system %s", _SP.SystemFunctionController:GetSystemFunctionName(self._waiting_active_system.SystemType))
  if self._waiting_active_system ~= activated_handle then
    _SP.Logger.LogError("[GameplaySystemDispatcher] OnActiveFinished activated_handle mismatch waiting_active_system")
  end
  if nil ~= active_finish_params and active_finish_params.BlinkBlackOut then
    self:_StartActiveFadeOut(0.01)
  elseif not self._active_prepare_params_cache.PlayFadeIn and nil ~= self._active_fade_job then
    self:_StartActiveFadeOut(active_finish_params and active_finish_params.FadeOutDuration or 0.2)
  elseif nil ~= self._active_fade_job and nil ~= self._active_fade_job.TransitionStyleID and nil ~= self._active_fade_job.TransitionID and _SP.UIManager:HasTransition(self._active_fade_job.TransitionID) then
    self._pending_dynamic_release_frame = _SP.GEnv.GameFrameNumber
    self._pending_dynamic_fade_out_duration = active_finish_params and active_finish_params.FadeOutDuration or 0.2
  elseif self._is_black_enabled or nil ~= self._active_fade_job then
    self:_StartActiveFadeOut(active_finish_params and active_finish_params.FadeOutDuration or 0.2)
  end
  self._current_system = self._waiting_active_system
  self._waiting_active_system = nil
  if nil ~= self._current_system then
    self._current_system:CallSystemUpdateWithCache()
  end
  self._system_active_finish_delegate:Broadcast(activated_handle.SystemType, activated_handle.ExecuteParams, active_finish_params)
end

function s_CSM_GSD_Dispatcher:OnDeActiveFinished(deactivated_handle, deactive_finish_param)
  if self._waiting_deactive_system == nil then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] OnDeActiveFinished system %s", _SP.SystemFunctionController:GetSystemFunctionName(self._waiting_deactive_system.SystemType))
  if self._waiting_deactive_system ~= deactivated_handle then
    _SP.Logger.LogError("[GameplaySystemDispatcher] OnDeActiveFinished deactivated_handle mismatch waiting_deactive_system")
  end
  local deactive_prepare_params = self._deactive_prepare_params_cache
  if deactive_prepare_params.LeaveWorldState then
    self.ControllerSystem:LeaveWorldState(deactive_prepare_params.LeaveWorldState)
  end
  self:_CancelGamePause(deactive_prepare_params.CancelGamePause)
  local bHasNextBatch = self:_HasNextBatch()
  if bHasNextBatch then
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] OnDeActiveFinished chain handoff, skip DeActiveFadeOut, TransitionID=%s", tostring(self._pending_fade_out_transition_id))
    self:_ClearPendingFadeOutTransition("DeActiveChainHandoff")
  else
    self:_StartDeActiveFadeOut(deactive_finish_param)
  end
  _SP.SPUtil.ResetTable(self._waiting_deactive_system.ExecuteParams)
  self:_ApplyExclusivity(self._waiting_deactive_system.Exclusivity)
  self._waiting_deactive_system.Exclusivity = _SP.SystemFunctionController.Config.GameplayExclusivity.None
  self._waiting_deactive_system = nil
  self._current_system = nil
  self._system_deactive_finish_delegate:Broadcast(deactivated_handle.SystemType, deactivated_handle.ExecuteParams, deactive_finish_param)
  if not self:_startNext() then
    self:_exitSystem()
    self._system_dispatch_end_delegate:Broadcast(deactivated_handle.SystemType, deactivated_handle.ExecuteParams, deactive_finish_param)
  end
end

function s_CSM_GSD_Dispatcher:_exitSystem()
  local bHadActiveFade = self._is_black_enabled or self._active_fade_job ~= nil and nil ~= self._active_fade_job.TransitionID
  local SM_Common_SystemFunctionController = _SP.SystemFunctionController:GetModule(true)
  if SM_Common_SystemFunctionController then
    local SystemFunctionSwitchController = SM_Common_SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
    local _, _context_object = SystemFunctionSwitchController:GetGroupStateAndContext("GameplaySystemDispatcher")
    if _context_object then
      _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] _exitSystem set context PlayFade=%s", tostring(bHadActiveFade))
      _context_object:Set("PlayFade", bHadActiveFade)
    end
  end
  if self._active_fade_job ~= nil then
    self:_EndActiveFadeJob(0, "ExitSystem")
  else
    self._is_black_enabled = false
  end
  self._current_exclusivity = _SP.SystemFunctionController.Config.GameplayExclusivity.None
  self.ParentSubModule:OnSystemExit()
end

function s_CSM_GSD_Dispatcher:IsSystemAcceptUpdate(SystemFunctionType)
  local waiting_active_system = self:RequestSystemPipeline(SystemFunctionType)
  return waiting_active_system._on_update:IsBinded()
end

function s_CSM_GSD_Dispatcher:CacheUpdateParamForCurrentSystem(Params, Exclusivity)
  if self._waiting_active_system == nil then
    _SP.Logger.LogError("[GameplaySystemDispatcher] CacheUpdateParamForCurrentSystem _waiting_active_system is nil")
    return
  end
  if self.ParentSubModule:IsDebug() then
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Cache update params for system %s", _SP.SystemFunctionController:GetSystemFunctionName(self._waiting_active_system.SystemType))
  end
  self:_ApplyExclusivity(Exclusivity)
  self._waiting_active_system:CacheUpdateParamWhenNoActived(Params)
end

function s_CSM_GSD_Dispatcher:UpdateCurrentSystem(Param, Exclusivity)
  if self._current_system == nil then
    _SP.Logger.LogError("[GameplaySystemDispatcher] UpdateCurrentSystem _current_system and _waiting_active_system both nil")
    return
  end
  if self.ParentSubModule:IsDebug() then
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] UpdateCurrentSystem system %s", _SP.SystemFunctionController:GetSystemFunctionName(self._current_system.SystemType))
  end
  self:_ApplyExclusivity(Exclusivity)
  self._current_system:CallSystemUpdate(Param)
end

function s_CSM_GSD_Dispatcher:_HasNextBatch()
  local gameplay_system_params = self._gameplay_system_params_cache
  _SP.SPUtil.ResetTable(gameplay_system_params)
  self.ParentSubModule:PeekNextBatch(gameplay_system_params)
  return #gameplay_system_params > 0
end

function s_CSM_GSD_Dispatcher:_startNext()
  local is_debug = self.ParentSubModule:IsDebug()
  if is_debug then
    _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Try start next ...")
  end
  local gameplay_system_params = self._gameplay_system_params_cache
  _SP.SPUtil.ResetTable(gameplay_system_params)
  self.ParentSubModule:PeekNextBatch(gameplay_system_params)
  if 0 == #gameplay_system_params then
    return false
  end
  local waiting_active_system = self:RequestSystemPipeline(gameplay_system_params[1].SystemType)
  if not self:IsValidHandle(waiting_active_system) then
    _SP.Logger.LogError("[GameplaySystemDispatcher] IsValidHandle returns false because system(%s) handle's RegistSystemActiveStart/RegistSystemDeActiveStart not called !", _SP.SystemFunctionController:GetSystemFunctionName(waiting_active_system.SystemType))
    self.ParentSubModule:DequeueNextBatch(gameplay_system_params[1].SystemType)
    return self:_startNext()
  end
  local execute_params = waiting_active_system.ExecuteParams
  _SP.SPUtil.ResetTable(execute_params)
  for _, gameplay_system_param in ipairs(gameplay_system_params) do
    if is_debug then
      _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] Peek system %s with %s", _SP.SystemFunctionController:GetSystemFunctionName(gameplay_system_param.SystemType), gameplay_system_param.Params ~= nil and "params" or "no param")
    end
    if gameplay_system_param.Params ~= nil then
      execute_params[#execute_params + 1] = gameplay_system_param.Params
    else
      execute_params[#execute_params + 1] = self._empty_param_placeholder
    end
    if waiting_active_system.Exclusivity < gameplay_system_param.Exclusivity then
      waiting_active_system.Exclusivity = gameplay_system_param.Exclusivity
    end
  end
  _SP.SPUtil.ResetTable(gameplay_system_params)
  self._waiting_active_system = waiting_active_system
  self:StartActivePrepare()
  return true
end

function s_CSM_GSD_Dispatcher:RegisterSystemDispatchBeginDelegate(lua_object, callback, ...)
  return self._system_dispatch_begin_delegate:Register(lua_object, callback, ...)
end

function s_CSM_GSD_Dispatcher:UnRegisterSystemDispatchBeginDelegate(bind_id)
  self._system_dispatch_begin_delegate:UnRegister(bind_id)
end

function s_CSM_GSD_Dispatcher:RegisterSystemActivePrepareDelegate(lua_object, callback, ...)
  return self._system_active_prepare_delegate:Register(lua_object, callback, ...)
end

function s_CSM_GSD_Dispatcher:UnRegisterSystemActivePrepareDelegate(bind_id)
  self._system_active_prepare_delegate:UnRegister(bind_id)
end

function s_CSM_GSD_Dispatcher:RegisterSystemActiveStartDelegate(lua_object, callback, ...)
  return self._system_active_start_delegate:Register(lua_object, callback, ...)
end

function s_CSM_GSD_Dispatcher:UnRegisterSystemActiveStartDelegate(bind_id)
  self._system_active_start_delegate:UnRegister(bind_id)
end

function s_CSM_GSD_Dispatcher:RegisterSystemActiveFinishDelegate(lua_object, callback, ...)
  return self._system_active_finish_delegate:Register(lua_object, callback, ...)
end

function s_CSM_GSD_Dispatcher:UnRegisterSystemActiveFinishDelegate(bind_id)
  self._system_active_finish_delegate:UnRegister(bind_id)
end

function s_CSM_GSD_Dispatcher:RegisterSystemDeActivePrepareDelegate(lua_object, callback, ...)
  return self._system_deactive_prepare_delegate:Register(lua_object, callback, ...)
end

function s_CSM_GSD_Dispatcher:UnRegisterSystemDeActivePrepareDelegate(bind_id)
  self._system_deactive_prepare_delegate:UnRegister(bind_id)
end

function s_CSM_GSD_Dispatcher:RegisterSystemDeActiveStartDelegate(lua_object, callback, ...)
  return self._system_deactive_start_delegate:Register(lua_object, callback, ...)
end

function s_CSM_GSD_Dispatcher:UnRegisterSystemDeActiveStartDelegate(bind_id)
  self._system_deactive_start_delegate:UnRegister(bind_id)
end

function s_CSM_GSD_Dispatcher:RegisterSystemDeActiveFinishDelegate(lua_object, callback, ...)
  return self._system_deactive_finish_delegate:Register(lua_object, callback, ...)
end

function s_CSM_GSD_Dispatcher:UnRegisterSystemDeActiveFinishDelegate(bind_id)
  self._system_deactive_finish_delegate:UnRegister(bind_id)
end

function s_CSM_GSD_Dispatcher:RegisterSystemDispatchEndDelegate(lua_object, callback, ...)
  return self._system_dispatch_end_delegate:Register(lua_object, callback, ...)
end

function s_CSM_GSD_Dispatcher:UnRegisterSystemDispatchEndDelegate(bind_id)
  self._system_dispatch_end_delegate:UnRegister(bind_id)
end

function s_CSM_GSD_Dispatcher:RegisterLatestSystemStartPrepareDelegate(lua_object, callback, ...)
  local BindID = self._latest_system_dispatch_start_prepare_delegate:Register(lua_object, callback, ...)
  if not self:_HasNextBatch() then
    self._latest_system_dispatch_start_prepare_delegate:Broadcast()
  end
  return BindID
end

function s_CSM_GSD_Dispatcher:UnRegisterLatestSystemStartPrepareDelegate(bind_id)
  self._latest_system_dispatch_start_prepare_delegate:UnRegister(bind_id)
end

function s_CSM_GSD_Dispatcher:RegisterLatestSystemStopPrepareDelegate(lua_object, callback, ...)
  return self._latest_system_dispatch_stop_prepare_delegate:Register(lua_object, callback, ...)
end

function s_CSM_GSD_Dispatcher:UnRegisterLatestSystemStopPrepareDelegate(bind_id)
  self._latest_system_dispatch_stop_prepare_delegate:UnRegister(bind_id)
end

function s_CSM_GSD_Dispatcher:GetWaitOrCurrentSystemTypeName()
  if self._waiting_active_system then
    return string.format("%s(WaitActive)", _SP.SystemFunctionController:GetSystemNameByID(self._waiting_active_system.SystemType))
  end
  if self._current_system then
    return string.format("%s(Current)", _SP.SystemFunctionController:GetSystemNameByID(self._current_system.SystemType))
  end
  if self._waiting_deactive_system then
    return string.format("%s(WaitDeActive)", _SP.SystemFunctionController:GetSystemNameByID(self._waiting_deactive_system.SystemType))
  end
  return "None"
end

return s_CSM_GSD_Dispatcher

local s_CSM_G_Highlight = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepObjects/s_CSM_G_StepBase")
local SubModuleConfig = require("Module/CommonSubModule/SubModule_Guide/SMC_Common_Guide")
local GuideStepBlockReason = SubModuleConfig.GuideStepBlockReason
local FrozenGEState = {
  Disabled = 0,
  Preloading = 1,
  WaitingReady = 2,
  Playing = 3,
  Stopped = 4,
  Released = 5
}

function s_CSM_G_Highlight:OnConstruct(parent_group_obj, step_id, guide_cfg, _trigger_manager)
  self.Super.Super:OnConstruct(guide_cfg)
  self._step_id = step_id
  self._guide_step_cfg = guide_cfg
  self._desired_key_pressed = false
  self._system_active_bind_id = -1
  self._system_active_state = false
  self._trigger_manager = _trigger_manager
  self._parent_group_obj = parent_group_obj
  local dispatcher = parent_group_obj and parent_group_obj._dispatcher_system or nil
  if dispatcher and _trigger_manager and _trigger_manager.SetInputLockMgr then
    _trigger_manager:SetInputLockMgr(dispatcher:GetSubModuleOtherSystem("InputLockMgr"))
  end
  self._guide_step_start_delegate = parent_group_obj._OnCurrentGuideStepStart
  self._guide_step_stop_delegate = parent_group_obj._OnCurrentGuideStepStop
  self._trigger_finished = false
  self._latched_trigger_satisfied = false
  self._emit_latched_trigger_next_frame = false
  self._game_paused = false
  self._frozen_time_stop_timer_active = false
  self._frozen_time_stop_duration = 0
  self._frozen_time_stop_elapsed = 0
  self._frozen_ge_id = nil
  self._frozen_ge_handle = nil
  self._frozen_ge_state = FrozenGEState.Disabled
  self:_InitializeCallbacks()
  self._current_triggers = {}
  self:_PreloadFrozenGE()
end

function s_CSM_G_Highlight:_InitializeCallbacks()
  self._trigger_callbacks = {
    [SubModuleConfig.HighlightStepTrigger.PressKey] = self._OnDesiredKey,
    [SubModuleConfig.HighlightStepTrigger.AxisKey] = self._OnDesiredKey,
    [SubModuleConfig.HighlightStepTrigger.ReleaseKey] = self._OnDesiredKey,
    [SubModuleConfig.HighlightStepTrigger.HoldKey] = self._OnUIOpened,
    [SubModuleConfig.HighlightStepTrigger.ClickWidget] = self._OnHighlightButtonClicked,
    [SubModuleConfig.HighlightStepTrigger.ClickAllWidgets] = self._OnHighlightButtonClicked,
    [SubModuleConfig.HighlightStepTrigger.ClickDynWidget] = self._OnHighlightButtonClicked,
    [SubModuleConfig.HighlightStepTrigger.ClickAnywhere] = self._OnHighlightButtonClicked,
    [SubModuleConfig.HighlightStepTrigger.ClickAnyHighlightArea] = self._OnHighlightButtonClicked,
    [SubModuleConfig.HighlightStepTrigger.ClickAnySimulateButtons] = self._OnHighlightButtonClicked,
    [SubModuleConfig.HighlightStepTrigger.OnUIOpen] = self._OnUIOpened,
    [SubModuleConfig.HighlightStepTrigger.OnUIClose] = self._OnUIClose,
    [SubModuleConfig.HighlightStepTrigger.SystemActive] = self._OnSystemFunctionActive,
    [SubModuleConfig.HighlightStepTrigger.TimeOut] = self._OnTimeout,
    [SubModuleConfig.HighlightStepTrigger.CardDrag] = self._OnCardDragged,
    [SubModuleConfig.HighlightStepTrigger.DragWidget] = self._OnDragWidgetDropped,
    [SubModuleConfig.HighlightStepTrigger.DragWidgetMove] = self._OnDragWidgetMoved,
    [SubModuleConfig.HighlightStepTrigger.TouchEventPanelMove] = self._OnTouchEventPanelMoved,
    [SubModuleConfig.HighlightStepTrigger.OnDragSurfaceDrag] = self._OnDragSurfaceDragged,
    [SubModuleConfig.HighlightStepTrigger.ListViewScrolled] = self._OnListViewScrolled,
    [SubModuleConfig.HighlightStepTrigger.ActivePointMove] = self._OnActivePointMoved
  }
end

function s_CSM_G_Highlight:OnUnInitialize()
  self:_UnloadFrozenGE()
  self:_ResetFrozenTimeStopTimer()
  if not self:IsStarted() then
    self:_ResetTriggers()
    self:MarkStepState(SubModuleConfig.StepState.Destroyed)
    self._step_id = -1
    self._guide_step_cfg = nil
    return
  end
  self:_Reset()
end

function s_CSM_G_Highlight:OnCoreTick_Derived(DeltaTime, FrameDeltaTime)
  if self:IsGuiding() then
    if self._emit_latched_trigger_next_frame then
      self._emit_latched_trigger_next_frame = false
      _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:OnCoreTick_Derived: min duration elapsed, emit latched step condition, entry_id=%q", self._step_id)
      self:_MarkTriggerFinished()
    end
    if self._trigger_finished then
      self:_OnFinish()
    end
    if not self._trigger_finished and not self:IsFinished() then
      self:_TickFrozenGEReady()
      self:_TickFrozenTimeStopTimer(DeltaTime)
    end
    if not self:IsFinished() then
      self:_TickMinDuration(DeltaTime)
    end
  end
  local pending_triggers = {}
  for _, trigger_obj in pairs(self._current_triggers) do
    pending_triggers[#pending_triggers + 1] = trigger_obj
  end
  for _, trigger_obj in ipairs(pending_triggers) do
    if self:IsFinished() then
      return
    end
    trigger_obj:OnCoreTick(DeltaTime)
  end
end

function s_CSM_G_Highlight:_Reset()
  self:_CancelFreezePlayControllInput()
  self:_CancelGamePause()
  self:_ResetFrozenTimeStopTimer()
  self:_ResetTriggers()
  self:_HideMouse()
  self:MarkStepState(SubModuleConfig.StepState.Destroyed)
  self._step_id = -1
  self._guide_step_cfg = nil
  self._system_active_state = false
  self._trigger_finished = false
  self._latched_trigger_satisfied = false
  self._emit_latched_trigger_next_frame = false
  self:_ResetMinDuration()
end

function s_CSM_G_Highlight:_ResetTriggers()
  for _, trigger_obj in pairs(self._current_triggers) do
    self._trigger_manager:ReturnTrigger(trigger_obj)
  end
  self._current_triggers = {}
end

function s_CSM_G_Highlight:_ReleaseConditionTriggers()
  local timeout_type = SubModuleConfig.HighlightStepTrigger.TimeOut
  local kept_triggers = {}
  for trigger_type, trigger_obj in pairs(self._current_triggers) do
    if trigger_type == timeout_type then
      kept_triggers[trigger_type] = trigger_obj
    else
      self._trigger_manager:ReturnTrigger(trigger_obj)
    end
  end
  self._current_triggers = kept_triggers
end

function s_CSM_G_Highlight:_GetRoleManager()
  local RoleManager = _SP.ModuleManager.CurrentModule:GetSubModule("RoleManager")
  if nil == RoleManager then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Highlight:_GetRoleManager: Module \"RoleManager\" not found !")
  end
  return RoleManager
end

function s_CSM_G_Highlight:_IsFrozenGEEnabled()
  if self._guide_step_cfg == nil then
    return false
  end
  local time_dilation = self._guide_step_cfg.TimeDilation
  return 2 == time_dilation or 3 == time_dilation
end

function s_CSM_G_Highlight:_GetGuideFrozenGEID()
  local guide_constants = SubModuleConfig.GuideConstants
  if nil == guide_constants or nil == self._guide_step_cfg then
    return nil
  end
  local constant_id
  if 2 == self._guide_step_cfg.TimeDilation then
    constant_id = guide_constants.GuideFrozenGEID
  elseif 3 == self._guide_step_cfg.TimeDilation then
    constant_id = guide_constants.SpecialGuideFrozenGEID
  end
  if type(constant_id) ~= "number" then
    return nil
  end
  local dispatcher_system = self._parent_group_obj and self._parent_group_obj._dispatcher_system or nil
  if not dispatcher_system then
    return nil
  end
  local constants_parser = dispatcher_system:GetSubModuleOtherSystem("ConstansParser")
  if not constants_parser then
    return nil
  end
  local frozen_ge_id = constants_parser:GetGuideConstant(constant_id)
  if type(frozen_ge_id) ~= "number" then
    return nil
  end
  return math.floor(frozen_ge_id)
end

function s_CSM_G_Highlight:_PreloadFrozenGE()
  if not self:_IsFrozenGEEnabled() then
    return
  end
  if self._frozen_ge_state ~= FrozenGEState.Disabled then
    return
  end
  local frozen_ge_id = self:_GetGuideFrozenGEID()
  if nil == frozen_ge_id then
    return
  end
  local RoleManager = self:_GetRoleManager()
  if nil == RoleManager then
    return
  end
  local handles = RoleManager:PreloadGameEffects({frozen_ge_id})
  local handle = handles and handles[1] or nil
  if type(handle) ~= "number" or handle < 0 then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Highlight:_PreloadFrozenGE: Failed to preload frozen GE, entry_id=%q, GE_ID=%s, Handle=%s", self._step_id, tostring(frozen_ge_id), tostring(handle))
    return
  end
  self._frozen_ge_id = frozen_ge_id
  self._frozen_ge_handle = handle
  self._frozen_ge_state = FrozenGEState.Preloading
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_PreloadFrozenGE: Preload frozen GE, entry_id=%q, GE_ID=%s, Handle=%s", self._step_id, tostring(frozen_ge_id), tostring(handle))
end

function s_CSM_G_Highlight:_UnloadFrozenGE()
  if self._frozen_ge_state == FrozenGEState.Released then
    return
  end
  if self._frozen_ge_state == FrozenGEState.Playing then
    self:_StopFrozenGE()
  end
  local handle = self._frozen_ge_handle
  if nil == handle then
    self._frozen_ge_state = FrozenGEState.Released
    return
  end
  local RoleManager = self:_GetRoleManager()
  if nil ~= RoleManager then
    RoleManager:UnloadGameEffects({handle})
    _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_UnloadFrozenGE: Unload frozen GE, entry_id=%q, GE_ID=%s, Handle=%s", self._step_id, tostring(self._frozen_ge_id), tostring(handle))
  end
  self._frozen_ge_id = nil
  self._frozen_ge_handle = nil
  self._frozen_ge_state = FrozenGEState.Released
end

function s_CSM_G_Highlight:_TryPlayFrozenGE()
  if self._frozen_ge_state ~= FrozenGEState.Preloading and self._frozen_ge_state ~= FrozenGEState.WaitingReady then
    return false
  end
  local RoleManager = self:_GetRoleManager()
  if nil == RoleManager then
    self._frozen_ge_state = FrozenGEState.WaitingReady
    return false
  end
  if RoleManager:IsGameEffectReady(self._frozen_ge_id) ~= true then
    self._frozen_ge_state = FrozenGEState.WaitingReady
    return false
  end
  local played = RoleManager:PlayGameEffect(self._frozen_ge_handle)
  if not played then
    self._frozen_ge_state = FrozenGEState.WaitingReady
    return false
  end
  self._frozen_ge_state = FrozenGEState.Playing
  local duration = RoleManager:GetGameEffectDuration(self._frozen_ge_handle)
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_TryPlayFrozenGE: Play frozen GE, entry_id=%q, GE_ID=%s, Handle=%s, duration=%s", self._step_id, tostring(self._frozen_ge_id), tostring(self._frozen_ge_handle), tostring(duration))
  self:_StartFrozenTimeStopTimer(duration)
  return true
end

function s_CSM_G_Highlight:_TickFrozenGEReady()
  if self._frozen_ge_state ~= FrozenGEState.WaitingReady then
    return
  end
  self:_TryPlayFrozenGE()
end

function s_CSM_G_Highlight:_StopFrozenGE()
  if self._frozen_ge_state == FrozenGEState.Playing then
    local RoleManager = self:_GetRoleManager()
    if nil == RoleManager then
      self:_ResetFrozenTimeStopTimer()
      return
    end
    RoleManager:StopGameEffect(self._frozen_ge_handle)
    _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_StopFrozenGE: Stop frozen GE, entry_id=%q, GE_ID=%s, Handle=%s", self._step_id, tostring(self._frozen_ge_id), tostring(self._frozen_ge_handle))
    self._frozen_ge_state = FrozenGEState.Stopped
  elseif self._frozen_ge_state == FrozenGEState.Preloading or self._frozen_ge_state == FrozenGEState.WaitingReady then
    self._frozen_ge_state = FrozenGEState.Stopped
  end
  self:_ResetFrozenTimeStopTimer()
end

function s_CSM_G_Highlight:_StartFrozenTimeStopTimer(duration)
  self:_ResetFrozenTimeStopTimer()
  if type(duration) ~= "number" or duration <= 0 then
    _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_StartFrozenTimeStopTimer: Invalid duration, request game pause immediately, entry_id=%q, duration=%s", self._step_id, tostring(duration))
    self:_RequestGamePause(true)
    return
  end
  self._frozen_time_stop_duration = duration
  self._frozen_time_stop_elapsed = 0
  self._frozen_time_stop_timer_active = true
end

function s_CSM_G_Highlight:_ResetFrozenTimeStopTimer()
  self._frozen_time_stop_timer_active = false
  self._frozen_time_stop_duration = 0
  self._frozen_time_stop_elapsed = 0
end

function s_CSM_G_Highlight:_TickFrozenTimeStopTimer(delta_time)
  if not self._frozen_time_stop_timer_active then
    return
  end
  self._frozen_time_stop_elapsed = self._frozen_time_stop_elapsed + delta_time
  if self._frozen_time_stop_elapsed < self._frozen_time_stop_duration then
    return
  end
  self:_ResetFrozenTimeStopTimer()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_TickFrozenTimeStopTimer: GE duration elapsed, request game pause, entry_id=%q", self._step_id)
  self:_RequestGamePause(true)
end

function s_CSM_G_Highlight:_RequestFreezePlayControllInput()
  self:_RequestFreezePlayControl()
  if not self:IsForced() then
    return
  end
  local input_lock_mgr = self:_GetInputLockMgr()
  if nil ~= input_lock_mgr then
    input_lock_mgr:HoldGuideRunningInputLock(self._step_id, "StartGuide")
  end
end

function s_CSM_G_Highlight:_CancelFreezePlayControllInput()
  self:_CancelFreezePlayControl()
  if not self:IsForced() then
    return
  end
  local input_lock_mgr = self:_GetInputLockMgr()
  if nil ~= input_lock_mgr then
    input_lock_mgr:ReleaseGuideRunningInputLock(self._step_id)
  end
end

function s_CSM_G_Highlight:_RequestGamePause(is_from_frozen_ge)
  if self._guide_step_cfg == nil then
    return
  end
  local time_dilation = self._guide_step_cfg.TimeDilation
  if 1 ~= time_dilation and (2 ~= time_dilation and 3 ~= time_dilation or not is_from_frozen_ge) then
    return
  end
  local TimeDilation = _SP.ModuleManager.CurrentModule:GetSubModule("TimeDilation")
  if nil == TimeDilation then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Highlight:_RequestGamePause: Module \"TimeDilation\" not found !")
    return
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_RequestGamePause")
  if self._game_paused then
    return
  end
  TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.NewPlayerGuide)
  self._game_paused = true
  local ui_system = self:_GetGuideUISystem()
  if ui_system then
    ui_system:PlayMaskAudio(true)
  end
end

function s_CSM_G_Highlight:_CancelGamePause()
  if self._guide_step_cfg == nil or 1 ~= self._guide_step_cfg.TimeDilation and 2 ~= self._guide_step_cfg.TimeDilation and 3 ~= self._guide_step_cfg.TimeDilation then
    return
  end
  local TimeDilation = _SP.ModuleManager.CurrentModule:GetSubModule("TimeDilation")
  if nil == TimeDilation then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Highlight:_CancelGamePause: Module \"TimeDilation\" not found !")
    return
  end
  if not self._game_paused then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_CancelGamePause")
  TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.NewPlayerGuide)
  self._game_paused = false
  local ui_system = self:_GetGuideUISystem()
  if ui_system then
    ui_system:PlayMaskAudio(false)
  end
end

function s_CSM_G_Highlight:_GetGuideStepTrigger(trigger_type, cfg_params, luaobject, callback_func, ...)
  local result = self._trigger_manager:GetTrigger(self._guide_step_cfg, trigger_type, cfg_params, luaobject, callback_func, ...)
  self._current_triggers[trigger_type] = result
  return result
end

function s_CSM_G_Highlight:IsStepNeedTrigger(trigger_type)
  if not self._guide_step_cfg then
    return false, nil
  end
  for i = 1, 3 do
    if self._guide_step_cfg["condition" .. i] == trigger_type then
      return true, self._guide_step_cfg["param" .. i]
    end
  end
  return false, nil
end

function s_CSM_G_Highlight:_OnUIOpened()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnUIOpened")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnUIClose()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnUIClose")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnHighlightButtonClicked()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnHighlightButtonClicked")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnCardDragged()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnCardDragged")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnDragWidgetDropped()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnDragWidgetDropped")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnDragWidgetMoved()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnDragWidgetMoved")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnTouchEventPanelMoved()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnTouchEventPanelMoved")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnDragSurfaceDragged()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnDragSurfaceDragged")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnListViewScrolled()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnListViewScrolled")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnActivePointMoved()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnActivePointMoved")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnSystemFunctionActive()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnSystemFunctionActive")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_OnDesiredKey()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnDesiredKey")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_ShowMouse()
  if self:IsGuiding() and 1 == self._guide_step_cfg.ShowMouse then
    _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_ShowMouse")
    _SP.SPUtil.ShowMouseCursor(true, "Guide_Highlight")
  end
end

function s_CSM_G_Highlight:_HideMouse()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_HideMouse")
  _SP.SPUtil.ShowMouseCursor(false, "Guide_Highlight")
end

function s_CSM_G_Highlight:_IsNotNeedStart(guide_cfg)
  if not (nil ~= guide_cfg and _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType, guide_cfg.SystemFunctionType)) or nil ~= guide_cfg.SystemFunctionParams then
    return false
  end
  local SystemFunctionController = _SP.ModuleManager.CurrentModule:GetSubModule("SystemFunctionController")
  if nil == SystemFunctionController then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Highlight:_IsNotNeedStart: Module \"SystemFunctionController\" not found !")
    return false
  end
  return SystemFunctionController:CheckTargetSystemFunctionEnable(guide_cfg.SystemFunctionType) and SystemFunctionController:CheckTargetSystemFunctionActive(guide_cfg.SystemFunctionType)
end

function s_CSM_G_Highlight:_AcceptStepCondition()
  if not self:IsMinDurationElapsed() then
    self._latched_trigger_satisfied = true
    _SP.Logger.LogWithGFrameNumber("s_CSM_G_Highlight:_AcceptStepCondition Stepper trigger at minimum duration")
    return
  end
  self:_MarkTriggerFinished()
end

function s_CSM_G_Highlight:_OnFinish()
  if not self:IsMinDurationElapsed() then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnFinish: Guide step completed normally,  entry_id=%q", self._step_id)
  self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal)
end

function s_CSM_G_Highlight:_OnTimeout()
  _SP.Logger.LogWarn("[Guide] s_CSM_G_Highlight:_OnTimeout: Guide step timed out, entry_id=%q, MaxDuration=%q", self._step_id, self._guide_step_cfg and self._guide_step_cfg.MaxDuration or 0)
  self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Timeout)
end

function s_CSM_G_Highlight:_OnTimeoutValid()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_OnTimeoutValid")
  self:_AcceptStepCondition()
end

function s_CSM_G_Highlight:_CallGuideStartDelegate(entry_id, guide_cfg)
  self._guide_step_start_delegate(self._parent_group_obj, entry_id, guide_cfg, _SP.DataManager.DataEnumTypeConfig.GuideStepType.Highlight)
end

function s_CSM_G_Highlight:_CallGuideStepStopDelegate(entry_id, guide_cfg, reason, reason_param)
  self._guide_step_stop_delegate(self._parent_group_obj, entry_id, guide_cfg, reason, reason_param, _SP.DataManager.DataEnumTypeConfig.GuideStepType.Highlight)
end

function s_CSM_G_Highlight:StartGuide()
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:StartGuide: entry_id = %q", self._step_id)
  if self._guide_step_cfg == nil then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Highlight:StartGuide: C_GuideStepTable row not found by id = %q", self._step_id)
    self:MarkStepState(SubModuleConfig.StepState.Finished)
    return false
  end
  self:MarkStepState(SubModuleConfig.StepState.Running)
  self:_RequestGamePause()
  if self:_IsFrozenGEEnabled() then
    self:_TryPlayFrozenGE()
  end
  self:_ReportMinMaxDurationConfigError()
  if self:HasMinDuration() then
    self:_RequestFreezePlayControl()
    self:_HoldMinDurationInputLock()
    self:_InitializeTriggers()
  else
    self:_RequestFreezePlayControllInput()
    self:_InitializeTriggers()
    self:_NotifyMinDurationSatisfied()
  end
  self:_StartTimer()
  self:_ShowMouse()
  self:_CallGuideStartDelegate(self._step_id, self._guide_step_cfg)
  self:_ShowGuideUI()
  return true
end

function s_CSM_G_Highlight:CheckGuideStepExecute(WidgetFinder)
  if not self._guide_step_cfg then
    return false, GuideStepBlockReason.InvalidSetup
  end
  if not WidgetFinder then
    return false, GuideStepBlockReason.InvalidSetup
  end
  if _SP.UIManager and _SP.UIManager:IsTransitioning() or _SP.SceneManager and _SP.SceneManager:IsLoading() then
    return false, GuideStepBlockReason.Transitioning
  end
  local CurrentModule = _SP.ModuleManager.CurrentModule
  local GameplaySystemDispatcher = CurrentModule and CurrentModule:GetSubModule("GameplaySystemDispatcher") or nil
  if GameplaySystemDispatcher and GameplaySystemDispatcher:IsActivatingOrActived() and self._guide_step_cfg.ID ~= 21010701 then
    return false, GuideStepBlockReason.GameplayActivating
  end
  if not self._guide_step_cfg.UMG_Widget or 0 == #self._guide_step_cfg.UMG_Widget then
    return true, GuideStepBlockReason.None
  end
  local bValid, InvalidReason = WidgetFinder:IsUMGValid(self._guide_step_cfg)
  if not bValid then
    return false, InvalidReason
  end
  local HighlightValid, HighlightReason = WidgetFinder:IsHighlightWidgetRealVisible(self._guide_step_cfg)
  if not HighlightValid then
    return false, HighlightReason
  end
  return true, GuideStepBlockReason.None
end

function s_CSM_G_Highlight:CheckGuideStepRuntimeValid(WidgetFinder)
  if self._trigger_finished then
    return true, GuideStepBlockReason.None
  end
  if not self._guide_step_cfg or not WidgetFinder then
    return false, GuideStepBlockReason.InvalidSetup
  end
  if not self._guide_step_cfg.UMG_Widget or #self._guide_step_cfg.UMG_Widget <= 0 then
    return true, GuideStepBlockReason.None
  end
  local bValid, InvalidReason = WidgetFinder:IsUMGValid(self._guide_step_cfg)
  if not bValid then
    return false, InvalidReason
  end
  local HighlightValid, HighlightReason = WidgetFinder:IsHighlightWidgetRealVisible(self._guide_step_cfg)
  if not HighlightValid then
    return false, HighlightReason
  end
  return true, GuideStepBlockReason.None
end

function s_CSM_G_Highlight:_InitializeTriggers()
  if not self._guide_step_cfg then
    return
  end
  local duration_trigger = SubModuleConfig.HighlightStepTrigger
  for i = 1, 3 do
    local condition_index = string.format("condition%d", i)
    local param_index = string.format("param%d", i)
    local condition_type = self._guide_step_cfg[condition_index]
    if not condition_type or condition_type == duration_trigger.TimeOut or condition_type == duration_trigger.TimeToSkip then
    elseif not self._trigger_callbacks[condition_type] then
      _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_InitializeTriggers: Trigger type %q has no implementation, entry_id=%q", tostring(condition_type), self._step_id)
    else
      self:_GetGuideStepTrigger(condition_type, {
        self._guide_step_cfg[param_index]
      }, self, self._trigger_callbacks[condition_type])
      _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_InitializeTriggers: Bind trigger for guide step, entry_id=%q, condition_type=%q, param=%q", self._step_id, tostring(condition_type), tostring(self._guide_step_cfg[param_index]))
    end
  end
end

function s_CSM_G_Highlight:_ReportMinMaxDurationConfigError()
  local guide_cfg = self._guide_step_cfg
  local max_duration = guide_cfg and guide_cfg.MaxDuration or nil
  local min_duration = guide_cfg and guide_cfg.MinDuration or nil
  if type(max_duration) ~= "number" or max_duration <= 0 or type(min_duration) ~= "number" or min_duration <= 0 or max_duration > min_duration then
    return
  end
  _SP.Logger.LogError("[Guide] s_CSM_G_Highlight:_ReportMinMaxDurationConfigError: MaxDuration must be greater than MinDuration, entry_id=%q, MaxDuration=%q, MinDuration=%q", self._step_id, max_duration, min_duration)
end

function s_CSM_G_Highlight:_HoldMinDurationInputLock()
  if not self:IsForced() then
    return
  end
  local input_lock_mgr = self:_GetInputLockMgr()
  if nil ~= input_lock_mgr then
    input_lock_mgr:HoldGuideInputLock(self:GetEntryID(), "MinDuration")
  end
end

function s_CSM_G_Highlight:_SwitchToRunningInputLock()
  local input_lock_mgr = self:_GetInputLockMgr()
  if nil ~= input_lock_mgr then
    input_lock_mgr:ReleaseGuideInputLock(self:GetEntryID())
  end
  self:_RequestFreezePlayControllInput()
end

function s_CSM_G_Highlight:OnMinDurationElapsed()
  if not self:IsGuiding() or self:IsFinished() then
    return
  end
  if self:IsForced() then
    self:_SwitchToRunningInputLock()
  end
  self:_NotifyMinDurationSatisfied()
  if self._latched_trigger_satisfied then
    self._emit_latched_trigger_next_frame = true
    _SP.Logger.LogWithGFrameNumber("s_CSM_G_Highlight:OnMinDurationElapsed _latched_trigger_satisfied is true")
  end
end

function s_CSM_G_Highlight:_NotifyMinDurationSatisfied()
  local pending_triggers = {}
  for _, trigger_obj in pairs(self._current_triggers) do
    pending_triggers[#pending_triggers + 1] = trigger_obj
  end
  for _, trigger_obj in ipairs(pending_triggers) do
    if trigger_obj.OnMinDurationSatisfied then
      trigger_obj:OnMinDurationSatisfied()
    end
  end
end

function s_CSM_G_Highlight:_GetGuideUISystem()
  local dispatcher = self._parent_group_obj and self._parent_group_obj._dispatcher_system or nil
  if not dispatcher then
    return nil
  end
  local guide_ui_module = dispatcher:GetOtherSubModule("GuideUIModule")
  if not guide_ui_module then
    return nil
  end
  return guide_ui_module:GetSubModuleSystem("UISystem")
end

function s_CSM_G_Highlight:_ShowGuideUI()
  local ui_system = self:_GetGuideUISystem()
  if not ui_system then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Highlight:_ShowGuideUI: GuideUISystem not found, skip presentation, entry_id=%q", tostring(self._step_id))
    return
  end
  local widget_finder = self._parent_group_obj and self._parent_group_obj._widget_finder or nil
  local block_input = self:IsStepNeedTrigger(SubModuleConfig.HighlightStepTrigger.ClickAnywhere)
  ui_system:ShowGuideTextBox(self._guide_step_cfg)
  ui_system:ShowGuideHighlightBoxes(self._guide_step_cfg, widget_finder)
  ui_system:ShowGuideMask(self:GetEntryID(), self._guide_step_cfg, block_input)
  self:_ShowMotionUMG(ui_system)
end

function s_CSM_G_Highlight:_ShowMotionUMG(ui_system)
  local step_cfg = self._guide_step_cfg
  local umg_name = step_cfg and step_cfg.MotionUMG
  if not umg_name then
    return
  end
  if step_cfg.MotionType ~= _SP.DataManager.DataEnumTypeConfig.EMotionType.OpenUMG then
    return
  end
  ui_system:ShowGuideMotionUMG(umg_name, step_cfg)
end

function s_CSM_G_Highlight:_IsPlayTextBoxSuccessAnim()
  return false
end

function s_CSM_G_Highlight:_HideGuideUI(play_success)
  local ui_system = self:_GetGuideUISystem()
  if not ui_system then
    return 0
  end
  local text_duration = ui_system:HideGuideTextBox(play_success)
  local boxes_duration = ui_system:HideGuideHighlightBoxes()
  local mask_duration = ui_system:HideGuideMask(self:GetEntryID())
  local motion_duration = ui_system:HideGuideMotionUMG()
  return text_duration + boxes_duration + mask_duration + motion_duration
end

function s_CSM_G_Highlight:OnHandoffState(from_state, context)
  self:_OnHandoffHoldMask(context)
end

function s_CSM_G_Highlight:OnPendingState(from_state, context)
  if from_state == SubModuleConfig.StepState.Running then
    self:_ClearPresentationForPending()
  else
    self:_ReleaseMaskBeforeStart()
  end
end

function s_CSM_G_Highlight:OnRunningState(from_state, context)
  if from_state == SubModuleConfig.StepState.Pending then
    self:_RestorePresentationAfterPending()
  end
end

function s_CSM_G_Highlight:_OnHandoffHoldMask(context)
  local prev_step_cfg = context.prev_step_cfg
  local cur_Cfg = self:GetStepCfg()
  if not prev_step_cfg or not cur_Cfg then
    return
  end
  if 1 ~= prev_step_cfg.CoverType then
    return
  end
  local prev_UMG = prev_step_cfg.UMG_Widget
  local cur_UMG = cur_Cfg.UMG_Widget
  if prev_UMG and #prev_UMG > 0 and cur_UMG and #cur_UMG > 0 and prev_UMG[1] == cur_UMG[1] then
    local ui_system = self:_GetGuideUISystem()
    if ui_system then
      ui_system:HoldGuideMask(self:GetEntryID(), self._guide_step_cfg)
    end
  end
end

function s_CSM_G_Highlight:_ReleaseMaskBeforeStart()
  local ui_system = self:_GetGuideUISystem()
  if ui_system then
    ui_system:HideGuideMask(self:GetEntryID())
  end
end

function s_CSM_G_Highlight:_ClearPresentationForPending()
  self:_ReleaseConditionTriggers()
  self:_CancelFreezePlayControllInput()
  self:_HideGuideUI(false)
  self:_CancelGamePause()
  self:_HideMouse()
end

function s_CSM_G_Highlight:_RestorePresentationAfterPending()
  if not self:IsGuiding() then
    return
  end
  self:_ShowGuideUI()
  self:_RequestGamePause(self:_IsFrozenGEEnabled())
  self:_ShowMouse()
  if self:IsMinDurationElapsed() then
    if self:IsForced() then
      self:_RequestFreezePlayControllInput()
    end
    self:_InitializeTriggers()
    self:_NotifyMinDurationSatisfied()
  else
    if self:IsForced() then
      self:_HoldMinDurationInputLock()
    end
    self:_InitializeTriggers()
  end
end

function s_CSM_G_Highlight:GetStopTransitionDuration()
  return self._stop_transition_duration or 0
end

function s_CSM_G_Highlight:IsAnyStepMatchCurrentSystem(platform_guide_id)
  local guidegroup_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HighlightGroupGuideTable, platform_guide_id)
  if nil == guidegroup_cfg then
    _SP.Logger.LogCfgError("C_HighlightGroupGuideTable", platform_guide_id, nil, "[Guide] s_CSM_G_Highlight:StartGuide: C_HighlightGuideTable row not found by id = %q", platform_guide_id)
    return false
  end
  local Result = false
  for _, guide_id in ipairs(guidegroup_cfg.GuideSteps) do
    local guide_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HighlightGuideTable, guide_id)
    if guide_cfg and self:_IsNotNeedStart(guide_cfg) then
      _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_IsAnyStepNotNeedStart: guide_id = %q not need start", guide_id)
      Result = true
      break
    end
  end
  return Result
end

function s_CSM_G_Highlight:IsGuiding(id)
  if self._step_id < 0 or self._guide_step_cfg == nil then
    return false
  end
  return type(id) ~= "number" or self._step_id == id or self._guide_step_cfg.ID == id
end

function s_CSM_G_Highlight:IsForced()
  return self._guide_step_cfg ~= nil and 1 == self._guide_step_cfg.IsForce
end

function s_CSM_G_Highlight:GetEntryID()
  return self._step_id
end

function s_CSM_G_Highlight:GetGuideConfig()
  return self._guide_step_cfg
end

function s_CSM_G_Highlight:IsNeedTimer()
  return self._guide_step_cfg ~= nil and type(self._guide_step_cfg.MaxDuration) == "number" and self._guide_step_cfg.MaxDuration > 0 and (not self._is_key_guide or self:IsStepAfterKeyStopStep())
end

function s_CSM_G_Highlight:_StartTimer()
  if not self._guide_step_cfg.MaxDuration then
    _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:_StartTimer: Guide step has no MaxDuration, entry_id=%q", self._step_id)
  else
    local _event = self:IsStepNeedTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.TimeOutSkipStep)
    if _event then
      self:_GetGuideStepTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.TimeOut, {
        self:IsNeedTimer() and self._guide_step_cfg.MaxDuration or math.huge
      }, self, self._OnTimeoutValid)
    else
      self:_GetGuideStepTrigger(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.TimeOut, {
        self:IsNeedTimer() and self._guide_step_cfg.MaxDuration or math.huge
      }, self, self._OnTimeout)
    end
  end
  return true
end

function s_CSM_G_Highlight:_getTimer()
  return self._current_triggers[_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger.TimeOut]
end

function s_CSM_G_Highlight:GetTimeElapsed()
  if not self:_getTimer() then
    return 0
  end
  return self:IsNeedTimer() and self:_getTimer():GetElapsed() or 0
end

function s_CSM_G_Highlight:GetTimeElapsedPercent()
  if not self:_getTimer() then
    return 0
  end
  return self:IsNeedTimer() and self:_getTimer():GetTimerPercent() or 0
end

function s_CSM_G_Highlight:StopGuide(reason, reason_param)
  if not self:IsGuiding() then
    return false
  end
  local entry_id, guide_cfg = self._step_id, self._guide_step_cfg
  self._emit_latched_trigger_next_frame = false
  self._latched_trigger_satisfied = false
  _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:StopGuide: entry_id = %q, guide_id = %q, reason = %q(%q)", entry_id, guide_cfg.ID, reason, type(reason_param) == "table" and _SP.TableToString(reason_param, 3) or reason_param)
  self:_ResetTriggers()
  self:_StopFrozenGE()
  self:_CancelGamePause()
  self._stop_transition_duration = self:_HideGuideUI(self:_IsPlayTextBoxSuccessAnim())
  if type(reason_param) == "table" and reason_param.SkipTransition == true then
    self._stop_transition_duration = 0
    _SP.Logger.LogWithGFrameNumber("[Guide] s_CSM_G_Highlight:StopGuide: skip stop transition, entry_id = %q", entry_id)
  end
  self:MarkStepState(SubModuleConfig.StepState.Finished, {reason = reason})
  self:_CallGuideStepStopDelegate(entry_id, guide_cfg, reason, reason_param)
  return true
end

function s_CSM_G_Highlight:SkipGuide()
  return self:IsGuiding() and self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Skip)
end

function s_CSM_G_Highlight:GM_ForceFinishStep()
  if not self:IsGuiding() then
    _SP.Logger.LogWarn("[Guide] GM_ForceFinishStep failed: Not running, entry_id=%s", tostring(self._step_id))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("[Guide] GM_ForceFinishStep: entry_id=%s", tostring(self._step_id))
  self:_MarkTriggerFinished()
  return true
end

function s_CSM_G_Highlight:GM_GetStepStatus()
  local status = {
    entry_id = self._step_id,
    is_guiding = self:IsGuiding(),
    desired_key_pressed = self._desired_key_pressed,
    system_active_state = self._system_active_state
  }
  return status
end

return s_CSM_G_Highlight

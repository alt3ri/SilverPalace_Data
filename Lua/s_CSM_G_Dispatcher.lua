local s_CSM_G_Dispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local GUIDE_INPUT_SWITCH_BLOCK_SOURCE = "Guide.InputSwitchBlock"
local TEMP_GAMEPAD_FOCUS_GUIDE_IDS = {
  [11201] = true,
  [20015] = true,
  [10104] = true
}
local GUIDE_TRACK_ACTION_NAME = "User_Guide"
local GUIDE_TRACK_ID_TYPE = {Component = 1, Shortcut = 2}
local GUIDE_STEP_TYPE = _SP.DataManager.DataEnumTypeConfig.GuideStepType
local GUIDE_TRACK_STATE_TYPE = {
  Start = "1",
  End = "2",
  Duration = "3"
}
local GUIDE_TRACK_ROOT_STEP = 1

function s_CSM_G_Dispatcher:OnConstruct()
  self._guide_current = nil
  self._guide_waiting_list = {}
  self._guide_step_start_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._guide_step_stop_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._guide_group_stop_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._platform_column_name = self:_GetPlatformColumnName()
  self._gm_force_enable_gamepad_mode = false
  self._guide_tick_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._input_switch_block_context = nil
  self._guide_input_switch_blocked_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._guide_input_switch_recovered_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._guide_pending_enter_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._guide_pending_exit_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._launch_hold_reasons = {}
end

function s_CSM_G_Dispatcher:OnInitialize()
  self._input_device_changed_bind_id = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self._OnInputDeviceChanged)
end

function s_CSM_G_Dispatcher:OnUnInitialize()
  self:_ForceExitGuideInputSwitchBlocked()
  self:StopAllGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self._input_device_changed_bind_id)
end

function s_CSM_G_Dispatcher:OnCoreTick(delta_time)
  self:_TryStartWaitingGuide()
  local FrameDeltaTime = math.min(delta_time, 0.0166)
  if self._guide_tick_delegate then
    self._guide_tick_delegate:Broadcast(delta_time, FrameDeltaTime)
  end
  if self._guide_current and self._guide_current.Executor then
    self._guide_current.Executor:OnCoreTick_Derived(delta_time, FrameDeltaTime)
  end
end

function s_CSM_G_Dispatcher:_CheckGuideStopReason(reason)
  if type(reason) ~= "number" then
    return false
  end
  for _, v in pairs(_SP.DataManager.DataEnumTypeConfig.GuideStopReason) do
    if v == reason then
      return true
    end
  end
  return false
end

function s_CSM_G_Dispatcher:_CreateGuideGroup(guide_id)
  local GuideGroupObjPath = self.SubModuleConfig.GuideGroupObjPath
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_CreateGuideGroup: Creating guide group for guide_id: %s", tostring(guide_id))
  return _SP.MakeClass(GuideGroupObjPath).New(self, guide_id, self.SubModuleConfig)
end

function s_CSM_G_Dispatcher:_BuildGuideData(guide_cfg)
  return {
    ID = guide_cfg.ID,
    Config = guide_cfg,
    Executor = self:_CreateGuideGroup(guide_cfg.ID)
  }
end

function s_CSM_G_Dispatcher:_HasGuide(guide_cfg)
  if self._guide_current and guide_cfg.ID == self._guide_current.ID then
    _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_HasGuide: Guide ID=%q already exists in current", guide_cfg.ID)
    return true
  end
  for _, guide_data in pairs(self._guide_waiting_list) do
    if guide_cfg.ID == guide_data.ID then
      _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_HasGuide: Guide ID=%q already exists in waiting list", guide_cfg.ID)
      return true
    end
  end
  return false
end

function s_CSM_G_Dispatcher:_CanTryStartWaitingGuide()
  if next(self._launch_hold_reasons) ~= nil then
    return false
  end
  if self.ParentSubModule and self.ParentSubModule:GetGuideDisabled() then
    if #self._guide_waiting_list > 0 then
      self:StopAllGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
    end
    return false
  end
  if nil ~= self._guide_current then
    return false
  end
  return true
end

function s_CSM_G_Dispatcher:_CountLaunchHoldReasons()
  local count = 0
  for _ in pairs(self._launch_hold_reasons) do
    count = count + 1
  end
  return count
end

function s_CSM_G_Dispatcher:_CheckGuideGroupCanExecute(guide_data)
  local is_current_empty = self._guide_current == nil
  local guide_executor = guide_data.Executor
  if not self:_IsDependentGroupsValid(guide_executor:GetDependentGroups()) then
    return false
  end
  if not self:_IsSystemFunctionEnable(guide_executor:GetEnableSystemFuncType()) then
    return false
  end
  if not guide_executor:CanGuideStepExecute(self:_GetPlatformColumnName()) then
    return false
  end
  return is_current_empty
end

function s_CSM_G_Dispatcher:_IsDependentGroupsValid(SystemFuncGroups)
  if not SystemFuncGroups or 0 == #SystemFuncGroups then
    return true
  end
  local Controller = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  for _, v in pairs(SystemFuncGroups) do
    if Controller and Controller:IsGroupActivating(v) then
      _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_IsDependentGroupsValid: Group %q is activating in controller", tostring(v))
      return true
    end
  end
  return false
end

function s_CSM_G_Dispatcher:_IsSystemFunctionEnable(SystemFuncType)
  if nil == SystemFuncType or 0 == SystemFuncType then
    return true
  end
  if type(SystemFuncType) ~= "number" or not _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType, SystemFuncType) then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:_IsSystemFunctionEnable: invalid system function type = %q, ignore gate", tostring(SystemFuncType))
    return true
  end
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFuncType) and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFuncType)
end

function s_CSM_G_Dispatcher:_AddGuideToWaitingList(guide_data)
  self._guide_waiting_list[#self._guide_waiting_list + 1] = guide_data
  table.sort(self._guide_waiting_list, function(a, b)
    local priority_a = a.Executor:Priority()
    local priority_b = b.Executor:Priority()
    if priority_a ~= priority_b then
      return priority_a > priority_b
    end
    return a.ID < b.ID
  end)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_AddGuideToWaitingList: Guide added ID=%q, waiting list count=%d", guide_data.ID, #self._guide_waiting_list)
  return true
end

function s_CSM_G_Dispatcher:_TryStartWaitingGuide()
  if not self:_CanTryStartWaitingGuide() then
    return
  end
  if 0 == #self._guide_waiting_list then
    return
  end
  for i, guide_data in ipairs(self._guide_waiting_list) do
    local success, can_execute = pcall(function()
      return self:_CheckGuideGroupCanExecute(guide_data)
    end)
    if not success then
      _SP.Logger.LogError("[Guide] s_CSM_G_Dispatcher:_TryStartWaitingGuide: Error checking guide conditions, ID=%q, error=%s", guide_data.ID, tostring(can_execute))
    elseif can_execute then
      table.remove(self._guide_waiting_list, i)
      self._guide_current = guide_data
      _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_TryStartWaitingGuide: Starting guide ID=%q, priority=%s", guide_data.ID, tostring(guide_data.Executor:Priority()))
      local start_success, start_result = pcall(function()
        local platform_column_name = self:_GetPlatformColumnName()
        self._platform_column_name = platform_column_name
        return guide_data.Executor:Start(platform_column_name)
      end)
      if not start_success or not start_result then
        _SP.Logger.LogError("[Guide] s_CSM_G_Dispatcher:_TryStartWaitingGuide: Failed to start guide ID=%q, error=%s", guide_data.ID, tostring(start_result))
        if guide_data.Executor then
          guide_data.Executor:OnUnInitialize()
        end
        self._guide_current = nil
        local Launcher = self:GetSubModuleOtherSystem("Launcher")
        if Launcher then
          Launcher:OnSequenceOccupancyReleased(guide_data.ID)
        end
        return
      end
      if start_success then
        self.ParentSubModule:OnGuideStart_ForAutomationTest(function()
          self:StopAllGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
        end)
      end
      self:TrackDataReport_Guide(guide_data.ID, guide_data.Config.Type, guide_data.Config, true)
      return
    end
  end
end

function s_CSM_G_Dispatcher:_SafeStopCurrentGuide(reason, reason_param)
  local guide_data = self._guide_current
  if nil == guide_data then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:_SafeStopCurrentGuide: Guide not found")
    return nil
  end
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_SafeStopCurrentGuide: Removed guide ID=%q, reason=%s", guide_data.ID, tostring(reason))
  guide_data.Executor:StopGuide(reason, reason_param)
end

function s_CSM_G_Dispatcher:_RemoveCurrentGuide(guide_id, reason, reason_param)
  local guide_data = self._guide_current
  if nil == guide_data or guide_data.ID ~= guide_id then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:_RemoveCurrentGuide: Guide not found or ID mismatch, ID=%q", guide_id)
    return nil
  end
  self._guide_current = nil
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_RemoveCurrentGuide: Removed guide ID=%q, reason=%s", guide_id, tostring(reason))
  if guide_data.Executor then
    guide_data.Executor:OnUnInitialize()
  end
  local GuideStopReason = _SP.DataManager.DataEnumTypeConfig.GuideStopReason
  if reason == GuideStopReason.Abort then
    _SP.LogStack()
  end
  local Launcher = self:GetSubModuleOtherSystem("Launcher")
  if Launcher then
    Launcher:OnGuideFinished(guide_id)
  end
  self._guide_group_stop_delegate:Broadcast(guide_id, reason, reason_param)
  self:ReportGuideGroupStopEvent(guide_id)
  self:TrackDataReport_Guide(guide_data.ID, guide_data.Config.Type, guide_data.Config, false, reason)
end

function s_CSM_G_Dispatcher:_ClearCurrentGuide(reason, reason_param)
  if self._guide_current then
    _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_ClearCurrentGuide: reason=%s(%q), current_id=%d", tostring(reason), type(reason_param) == "table" and _SP.TableToString(reason_param, 3) or reason_param, self._guide_current.ID)
    self:_SafeStopCurrentGuide(reason, reason_param)
  else
    _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_ClearCurrentGuide: No current guide to clear")
  end
end

function s_CSM_G_Dispatcher:_RemoveWaitingGuide(guide_id)
  local guide_data
  for i = #self._guide_waiting_list, 1, -1 do
    if self._guide_waiting_list[i].ID == guide_id then
      guide_data = table.remove(self._guide_waiting_list, i)
      _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_RemoveWaitingGuide: Removed guide ID=%q", guide_data.ID)
      break
    end
  end
  return guide_data
end

function s_CSM_G_Dispatcher:_ClearWaitingGuide()
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_ClearWaitingGuide: Clearing %d waiting guides", #self._guide_waiting_list)
  local Launcher = self:GetSubModuleOtherSystem("Launcher")
  local current_id = self._guide_current and self._guide_current.ID
  for i = #self._guide_waiting_list, 1, -1 do
    local guide_data = table.remove(self._guide_waiting_list, i)
    if Launcher and guide_data and guide_data.ID ~= current_id then
      Launcher:OnSequenceOccupancyReleased(guide_data.ID)
    end
  end
end

function s_CSM_G_Dispatcher:_OnCurrentGuideStepStart(guide_step_id, sub_guide_cfg, step_type, guide_group_id)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_OnCurrentGuideStart: Guide %q started ...", guide_step_id)
  self:TrackDataReport_GuideStep(guide_group_id, step_type, guide_step_id, sub_guide_cfg, true)
  self:_CallGuideStartStepDelegate(guide_step_id, sub_guide_cfg, step_type, guide_group_id)
end

function s_CSM_G_Dispatcher:_OnCurrentGuideStepStop(guide_step_id, sub_guide_cfg, reason, reason_param, step_type, guide_group_id)
  if not self:_CheckGuideStopReason(reason) then
    _SP.Logger.LogWarn("[Guide] Guide step stopped with invalid reason: ID=%d, reason=%s", guide_step_id, tostring(reason))
  end
  self:TrackDataReport_GuideStep(guide_group_id, step_type, guide_step_id, sub_guide_cfg, false, reason)
  self:_CallGuideStepStopDelegate(guide_step_id, reason, reason_param, step_type, guide_group_id)
end

function s_CSM_G_Dispatcher:_OnGuideGroupStop(guide_id, reason, reason_param)
  _SP.Logger.LogFormat("[Guide] Guide completed: ID=%d, reason=%s", guide_id, tostring(reason))
  self:_ForceExitGuideInputSwitchBlocked()
  self:_RemoveCurrentGuide(guide_id, reason, reason_param)
  self:_TryStartWaitingGuide()
end

function s_CSM_G_Dispatcher:_CallGuideStartStepDelegate(guide_step_id, sub_guide_cfg, step_type, guide_group_id)
  self._guide_step_start_delegate:Broadcast(guide_step_id, sub_guide_cfg, step_type, guide_group_id)
end

function s_CSM_G_Dispatcher:OnGuidePendingEnter(guide_id, context)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:OnGuidePendingEnter: ID=%d, %s", guide_id, _SP.TableToString(context, 3))
  self._guide_pending_enter_delegate:Broadcast(guide_id, context)
end

function s_CSM_G_Dispatcher:OnGuidePendingExit(guide_id, context)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:OnGuidePendingExit: ID=%d, %s", guide_id, _SP.TableToString(context, 3))
  self._guide_pending_exit_delegate:Broadcast(guide_id, context)
end

function s_CSM_G_Dispatcher:_CallGuideStepStopDelegate(guide_step_id, reason, reason_param, step_type, guide_group_id)
  self._guide_step_stop_delegate:Broadcast(guide_step_id, reason, reason_param, step_type, guide_group_id)
  if reason == _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal then
    local row_list = _SP.ReporterUtil:GetReportRowByEventType(_SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_Guide)
    for _, row in ipairs(row_list) do
      if row.Args ~= nil then
        for _, arg in ipairs(row.Args) do
          if guide_step_id == tonumber(arg) then
            _SP.ReporterUtil:ReportEvent(row.SubType, row.Args)
            break
          end
        end
      end
    end
  end
end

function s_CSM_G_Dispatcher:GM_ForceChangeEnableGamePadMode()
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_OnForceEnableGamePadModeChanged: ForceEnableGamePadMode is %q", not self._gm_force_enable_gamepad_mode)
  self._gm_force_enable_gamepad_mode = not self._gm_force_enable_gamepad_mode
end

function s_CSM_G_Dispatcher:_GetPlatformColumnName()
  if self._gm_force_enable_gamepad_mode then
    return "GuideID_Gamepad"
  end
  if _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad then
    return "GuideID_Gamepad"
  end
  return "GuideID_PC"
end

function s_CSM_G_Dispatcher:_OnInputDeviceChanged(input_device)
  local new_platform_column = self:_GetPlatformColumnName()
  if self._input_switch_block_context then
    local ctx = self._input_switch_block_context
    if new_platform_column == ctx.OriginalPlatformColumn then
      self:_ExitGuideInputSwitchBlocked(new_platform_column, input_device, true)
      self:_RestoreTemporaryGamepadFocus(input_device)
    else
      local executor = self._guide_current and self._guide_current.Executor or nil
      ctx.BlockedTargetPlatformColumn = new_platform_column
      ctx.BlockedTargetInputDevice = input_device
      ctx.BlockedTargetGuideStepID = executor and executor:GetGuideStepIDByPlatformColumn(new_platform_column) or nil
    end
    return
  end
  if not self._guide_current then
    self._platform_column_name = new_platform_column
    return
  end
  local executor = self._guide_current.Executor
  local current_loaded_platform = executor:GetGuidePlatformName()
  local current_id = executor:GetGuideStepIDByPlatformColumn(current_loaded_platform)
  local tochanged_id = executor:GetGuideStepIDByPlatformColumn(new_platform_column)
  if nil == tochanged_id or tochanged_id == current_id then
    self._platform_column_name = new_platform_column
    self:_RestoreTemporaryGamepadFocus(input_device)
    return
  end
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_OnInputDeviceChanged: Branch switch detected, from=%q(id=%s) to=%q(id=%s)", tostring(current_loaded_platform), tostring(current_id), tostring(new_platform_column), tostring(tochanged_id))
  if not executor:HasUnfinishedKeyStopStep() then
    self:StopGuide(self._guide_current.ID, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.DeviceSwitch)
    self._platform_column_name = new_platform_column
  else
    self:_EnterGuideInputSwitchBlocked(input_device, current_loaded_platform, new_platform_column, current_id, tochanged_id)
  end
end

function s_CSM_G_Dispatcher:_RestoreTemporaryGamepadFocus(input_device)
  if not (input_device == UE.EHardwareDevicePrimaryType.Gamepad and not self._input_switch_block_context and self._guide_current) or not TEMP_GAMEPAD_FOCUS_GUIDE_IDS[self._guide_current.ID] then
    return
  end
  local step = self._guide_current.Executor:GetCurrentStep()
  if not (step and step:IsForced()) or step:GetStepState() ~= self.SubModuleConfig.StepState.Running then
    return
  end
  local widget_finder = self:GetSubModuleOtherSystem("WidgetFinder")
  local step_cfg = step:GetStepCfg()
  if widget_finder and widget_finder:IsUMGValid(step_cfg) then
    local root_widget = widget_finder:_GetUMGRoot(step_cfg.UMG_Widget)
    if root_widget then
      _SP.UIManager:SwitchFocus(root_widget)
    end
  end
end

function s_CSM_G_Dispatcher:_EnterGuideInputSwitchBlocked(input_device, original_platform_column, blocked_target_platform_column, current_id, tochanged_id)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_EnterGuideInputSwitchBlocked: original=%q, target=%q", tostring(original_platform_column), tostring(blocked_target_platform_column))
  self._input_switch_block_context = {
    OriginalPlatformColumn = original_platform_column,
    OriginalInputDevice = nil,
    OriginalGuideStepID = current_id,
    BlockedTargetPlatformColumn = blocked_target_platform_column,
    BlockedTargetInputDevice = input_device,
    BlockedTargetGuideStepID = tochanged_id
  }
  local executor = self._guide_current and self._guide_current.Executor or nil
  local current_step = executor and executor:GetCurrentStep() or nil
  if executor then
    executor:SetInputSwitchBlocked(true)
  end
  _SP.UIManager:DisableInput(GUIDE_INPUT_SWITCH_BLOCK_SOURCE)
  local ctx = self._input_switch_block_context
  self:_BroadcastGuideInputSwitchBlocked({
    GuideID = self._guide_current and self._guide_current.ID or nil,
    CurrentStepID = current_step and current_step:GetEntryID() or nil,
    OriginalPlatformColumn = ctx.OriginalPlatformColumn,
    BlockedTargetPlatformColumn = ctx.BlockedTargetPlatformColumn,
    CurrentGuideStartStepID = ctx.OriginalGuideStepID,
    BlockedTargetGuideStartStepID = ctx.BlockedTargetGuideStepID,
    OriginalInputDevice = ctx.OriginalInputDevice,
    CurrentInputDevice = input_device
  })
end

function s_CSM_G_Dispatcher:_ExitGuideInputSwitchBlocked(commit_platform_column, current_input_device, broadcast_recovered)
  local ctx = self._input_switch_block_context
  if not ctx then
    return
  end
  local executor = self._guide_current and self._guide_current.Executor or nil
  local current_step = executor and executor:GetCurrentStep() or nil
  if executor then
    executor:SetInputSwitchBlocked(false)
  end
  _SP.UIManager:EnableInput(GUIDE_INPUT_SWITCH_BLOCK_SOURCE)
  self._input_switch_block_context = nil
  self._platform_column_name = commit_platform_column
  if broadcast_recovered then
    self:_BroadcastGuideInputSwitchRecovered({
      GuideID = self._guide_current and self._guide_current.ID or nil,
      CurrentStepID = current_step and current_step:GetEntryID() or nil,
      OriginalPlatformColumn = ctx.OriginalPlatformColumn,
      BlockedTargetPlatformColumn = ctx.BlockedTargetPlatformColumn,
      CurrentGuideStartStepID = ctx.OriginalGuideStepID,
      BlockedTargetGuideStartStepID = ctx.BlockedTargetGuideStepID,
      OriginalInputDevice = ctx.OriginalInputDevice,
      CurrentInputDevice = current_input_device
    })
  end
end

function s_CSM_G_Dispatcher:_ForceExitGuideInputSwitchBlocked()
  if not self._input_switch_block_context then
    return
  end
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_ForceExitGuideInputSwitchBlocked: force clearing blocked state")
  self:_ExitGuideInputSwitchBlocked(self:_GetPlatformColumnName(), nil, false)
end

function s_CSM_G_Dispatcher:_BroadcastGuideInputSwitchBlocked(context)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_BroadcastGuideInputSwitchBlocked: %s", _SP.TableToString(context, 3))
  self._guide_input_switch_blocked_delegate:Broadcast(context)
end

function s_CSM_G_Dispatcher:_BroadcastGuideInputSwitchRecovered(context)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:_BroadcastGuideInputSwitchRecovered: %s", _SP.TableToString(context, 3))
  self._guide_input_switch_recovered_delegate:Broadcast(context)
end

function s_CSM_G_Dispatcher:StartGuide(guide_id)
  if self.NeedStopTriggerGuide == true then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:StartGuide: Trigger guide is stopped, rejecting guide ID=%q", guide_id)
    return false
  end
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:StartGuide: Requesting guide ID=%q", guide_id)
  return self:StartGuideInternal(guide_id)
end

function s_CSM_G_Dispatcher:StartGuideInternal(guide_id)
  if type(guide_id) ~= "number" then
    return false
  end
  local guide_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  if not guide_cfg then
    _SP.Logger.LogCfgError("P_GuidePlatformTable", guide_id, nil, "[Guide] s_CSM_G_Dispatcher:StartGuideInternal: Guide config not found for ID=%q", guide_id)
    return false
  end
  guide_cfg = _SP.CopyTable(guide_cfg, {})
  if self:_HasGuide(guide_cfg) then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:StartGuideInternal: Already has guide id=%q", guide_id)
    return false
  end
  local Launcher = self:GetSubModuleOtherSystem("Launcher")
  if Launcher and not Launcher:TryOccupySequenceOnWaiting(guide_id) then
    _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:StartGuideInternal: Sequence occupied, reject guide ID=%q", guide_id)
    return false
  end
  local guide_data = self:_BuildGuideData(guide_cfg)
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:StartGuideInternal: Guide ID=%q added to waiting list", guide_id)
  return self:_AddGuideToWaitingList(guide_data)
end

function s_CSM_G_Dispatcher:GetTimeElapsedPercent()
  if not self._guide_current then
    return 0
  end
  local guide_executor = self._guide_current.Executor
  return guide_executor and guide_executor:GetTimeElapsedPercent() or 0
end

function s_CSM_G_Dispatcher:IsGuiding(guide_id)
  if type(guide_id) ~= "number" then
    return self._guide_current ~= nil
  end
  return self._guide_current ~= nil and self._guide_current.ID == guide_id
end

function s_CSM_G_Dispatcher:HasGuideStepStarted(guide_id, step_id)
  if self._guide_current == nil or self._guide_current.ID ~= guide_id then
    return false
  end
  local executor = self._guide_current.Executor
  return nil ~= executor and nil ~= executor.HasStepStarted and executor:HasStepStarted(step_id)
end

function s_CSM_G_Dispatcher:IsWaiting(guide_id)
  if type(guide_id) ~= "number" then
    return #self._guide_waiting_list > 0
  end
  for _, guide_data in pairs(self._guide_waiting_list) do
    if guide_data.ID == guide_id then
      return true
    end
  end
  return false
end

function s_CSM_G_Dispatcher:IsForced()
  return self._guide_current ~= nil and self._guide_current.Executor:IsForced()
end

function s_CSM_G_Dispatcher:IsPending()
  return self._guide_current ~= nil and self._guide_current.Executor:IsPending()
end

function s_CSM_G_Dispatcher:IsAllGuideFinished()
  return 0 == #self._guide_waiting_list and self._guide_current == nil
end

function s_CSM_G_Dispatcher:StopGuide(guide_id, reason, reason_param)
  if type(guide_id) ~= "number" then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:StopGuide: Invalid guide_id = %q", guide_id)
    return false
  end
  if not self:_CheckGuideStopReason(reason) then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:StopGuide: Invalid reason = %q", reason)
    return false
  end
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:StopGuide: ID = %q, Reason = %q(%q)", guide_id, reason, type(reason_param) == "table" and _SP.TableToString(reason_param, 3) or reason_param)
  local removed_waiting = self:_RemoveWaitingGuide(guide_id)
  local is_current = self._guide_current and self._guide_current.ID == guide_id
  if is_current then
    self:_SafeStopCurrentGuide(reason, reason_param)
  elseif removed_waiting then
    local Launcher = self:GetSubModuleOtherSystem("Launcher")
    if Launcher then
      Launcher:OnSequenceOccupancyReleased(guide_id)
    end
  end
  return true
end

function s_CSM_G_Dispatcher:RequestGuidePermanentPending(guide_id, external_reason)
  if self._guide_current == nil or self._guide_current.ID ~= guide_id then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:RequestGuidePermanentPending: not current, guide_id=%s", tostring(guide_id))
    return
  end
  local executor = self._guide_current.Executor
  if nil == executor or nil == executor.RequestPermanentPending then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:RequestGuidePermanentPending: executor unavailable, guide_id=%s", tostring(guide_id))
    return
  end
  executor:RequestPermanentPending(external_reason)
end

function s_CSM_G_Dispatcher:ReleaseGuidePermanentPending(guide_id, external_reason)
  if self._guide_current == nil or self._guide_current.ID ~= guide_id then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:ReleaseGuidePermanentPending: not current, guide_id=%s", tostring(guide_id))
    return
  end
  local executor = self._guide_current.Executor
  if nil == executor or nil == executor.ReleasePermanentPending then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:ReleaseGuidePermanentPending: executor unavailable, guide_id=%s", tostring(guide_id))
    return
  end
  executor:ReleasePermanentPending(external_reason)
end

function s_CSM_G_Dispatcher:HoldGuideLaunch(reason)
  if type(reason) ~= "string" or "" == reason then
    _SP.Logger.LogError("[Guide] s_CSM_G_Dispatcher:HoldGuideLaunch: invalid reason = %s", tostring(reason))
    return
  end
  if self._launch_hold_reasons[reason] then
    return
  end
  self._launch_hold_reasons[reason] = true
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:HoldGuideLaunch: reason=%s, holders=%d, waiting=%d", reason, self:_CountLaunchHoldReasons(), #self._guide_waiting_list)
end

function s_CSM_G_Dispatcher:ReleaseGuideLaunch(reason)
  if type(reason) ~= "string" or "" == reason then
    _SP.Logger.LogError("[Guide] s_CSM_G_Dispatcher:ReleaseGuideLaunch: invalid reason = %s", tostring(reason))
    return
  end
  if self._launch_hold_reasons[reason] == nil then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:ReleaseGuideLaunch: reason not held, reason=%s", tostring(reason))
    return
  end
  self._launch_hold_reasons[reason] = nil
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:ReleaseGuideLaunch: reason=%s, holders=%d, waiting=%d", reason, self:_CountLaunchHoldReasons(), #self._guide_waiting_list)
end

function s_CSM_G_Dispatcher:OnStepFinished(guide_step_id)
  if not self._guide_current or not self._guide_current.Executor then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:OnStepFinished: failed[%q] current step id is %q", guide_step_id, tostring(self._guide_current and self._guide_current.ID or "none"))
    return
  end
  return self._guide_current.Executor:OnStepFinished(guide_step_id)
end

function s_CSM_G_Dispatcher:StopAllGuide(reason, reason_param)
  if not self:_CheckGuideStopReason(reason) then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:StopAllGuide: Invalid reason = %q", reason)
    return false
  end
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:StopAllGuide: Reason = %q(%q), waiting=%d, current=%s", reason, type(reason_param) == "table" and _SP.TableToString(reason_param, 3) or reason_param, #self._guide_waiting_list, self._guide_current ~= nil and tostring(self._guide_current.ID) or "none")
  self:_ForceExitGuideInputSwitchBlocked()
  self:_ClearWaitingGuide()
  self:_ClearCurrentGuide(reason, reason_param)
  return true
end

function s_CSM_G_Dispatcher:RegisterGuideStepStartDelegate(luaobject, callback, ...)
  return self._guide_step_start_delegate:Register(luaobject, callback, ...)
end

function s_CSM_G_Dispatcher:UnRegisterGuideStepStartDelegate(bind_id)
  self._guide_step_start_delegate:UnRegister(bind_id)
end

function s_CSM_G_Dispatcher:RegisterGuideStepStopDelegate(luaobject, callback, ...)
  return self._guide_step_stop_delegate:Register(luaobject, callback, ...)
end

function s_CSM_G_Dispatcher:UnRegisterGuideStepStopDelegate(bind_id)
  self._guide_step_stop_delegate:UnRegister(bind_id)
end

function s_CSM_G_Dispatcher:RegisterGuideGroupStopDelegate(luaobject, callback, ...)
  return self._guide_group_stop_delegate:Register(luaobject, callback, ...)
end

function s_CSM_G_Dispatcher:UnRegisterGuideGroupStopDelegate(bind_id)
  self._guide_group_stop_delegate:UnRegister(bind_id)
end

function s_CSM_G_Dispatcher:RegisterGuideTickDelegate(luaobject, callback, ...)
  return self._guide_tick_delegate:Register(luaobject, callback, ...)
end

function s_CSM_G_Dispatcher:UnRegisterGuideTickDelegate(bind_id)
  self._guide_tick_delegate:UnRegister(bind_id)
end

function s_CSM_G_Dispatcher:RegisterGuideInputSwitchBlockedDelegate(luaobject, callback, ...)
  return self._guide_input_switch_blocked_delegate:Register(luaobject, callback, ...)
end

function s_CSM_G_Dispatcher:UnRegisterGuideInputSwitchBlockedDelegate(bind_id)
  self._guide_input_switch_blocked_delegate:UnRegister(bind_id)
end

function s_CSM_G_Dispatcher:RegisterGuideInputSwitchRecoveredDelegate(luaobject, callback, ...)
  return self._guide_input_switch_recovered_delegate:Register(luaobject, callback, ...)
end

function s_CSM_G_Dispatcher:UnRegisterGuideInputSwitchRecoveredDelegate(bind_id)
  self._guide_input_switch_recovered_delegate:UnRegister(bind_id)
end

function s_CSM_G_Dispatcher:RegisterGuidePendingEnterDelegate(luaobject, callback, ...)
  return self._guide_pending_enter_delegate:Register(luaobject, callback, ...)
end

function s_CSM_G_Dispatcher:UnRegisterGuidePendingEnterDelegate(bind_id)
  self._guide_pending_enter_delegate:UnRegister(bind_id)
end

function s_CSM_G_Dispatcher:RegisterGuidePendingExitDelegate(luaobject, callback, ...)
  return self._guide_pending_exit_delegate:Register(luaobject, callback, ...)
end

function s_CSM_G_Dispatcher:UnRegisterGuidePendingExitDelegate(bind_id)
  self._guide_pending_exit_delegate:UnRegister(bind_id)
end

function s_CSM_G_Dispatcher:GetGuideStep(guide_id)
  return self._guide_current and self._guide_current.Executor:GetGuideStep(guide_id) or nil
end

function s_CSM_G_Dispatcher:FindNextStep()
  if not self._guide_current then
    return nil
  end
  return self._guide_current.Executor and self._guide_current.Executor:GetNextStep() or nil
end

function s_CSM_G_Dispatcher:CheckNextStepCanExecute()
  if not self._guide_current then
    return false
  end
  return self._guide_current.Executor and self._guide_current.Executor:_CheckNextStepCanExecute() or false
end

function s_CSM_G_Dispatcher:GetCurrentStepTriggerInfo(trigger_type)
  local executor = self._guide_current and self._guide_current.Executor or nil
  local current_step = executor and executor.GetCurrentStep and executor:GetCurrentStep() or nil
  if current_step and current_step.IsStepNeedTrigger then
    return current_step:IsStepNeedTrigger(trigger_type)
  end
  return false, nil
end

function s_CSM_G_Dispatcher:GM_DumpGuideData(guide_data)
  local guide_cfg = guide_data.Config
  local section_list = {
    string.format("ID: %d\n", guide_cfg.ID)
  }
  local executor = guide_data.Executor
  if nil ~= executor then
    local group_state = executor:GM_GetGroupStatus()
    for key, value in pairs(group_state) do
      section_list[#section_list + 1] = string.format("%s: %s\n", tostring(key), tostring(value))
    end
    local in_current = nil ~= self._guide_current and self._guide_current.ID == guide_data.ID
    local in_waiting = false
    for _, data in ipairs(self._guide_waiting_list) do
      if data.ID == guide_data.ID then
        in_waiting = true
        break
      end
    end
    if in_current then
      section_list[#section_list + 1] = "State: Running (current)\n"
    elseif in_waiting then
      section_list[#section_list + 1] = "State: Waiting (in waiting_list)\n"
    else
      section_list[#section_list + 1] = "State: Unknown\n"
    end
  else
    section_list[#section_list + 1] = "State: No Executor\n"
  end
  return table.concat(section_list)
end

function s_CSM_G_Dispatcher:GM_PrintCurrentGuide()
  if not self._guide_current then
    _SP.Logger.LogFormat("GM - Current guide not found !")
    return
  end
  local log_list = {
    "GM - Current guide\n"
  }
  log_list[#log_list + 1] = self:GM_DumpGuideData(self._guide_current)
  _SP.Logger.LogFormat(table.concat(log_list, "---------------------------\n"))
end

function s_CSM_G_Dispatcher:GM_PrintWaitingGuide()
  if #self._guide_waiting_list < 1 then
    _SP.Logger.LogFormat("GM - Waiting guide not found !")
    return
  end
  local log_list = {
    "GM - Waiting guide list\n"
  }
  for i = #self._guide_waiting_list, 1, -1 do
    log_list[#log_list + 1] = self:GM_DumpGuideData(self._guide_waiting_list[i])
  end
  _SP.Logger.LogFormat(table.concat(log_list, "---------------------------\n"))
end

function s_CSM_G_Dispatcher:GM_Toast(message)
  _SP.Logger.Log(message)
  local Popup = self:GetOtherSubModule("Popup")
  if nil ~= Popup then
    Popup:GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
  end
end

function s_CSM_G_Dispatcher:GM_StartGuide(guide_id)
  if type(guide_id) ~= "number" then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:GM_StartGuide: Param 1 is P_GuidePlatformTable ID !")
    return
  end
  self:StartGuide(guide_id)
end

function s_CSM_G_Dispatcher:GM_StopGuide(guide_id)
  if type(guide_id) ~= "number" then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:GM_StopGuide: Param 1 is P_GuidePlatformTable ID !")
    return
  end
  self:StopGuide(guide_id, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
end

function s_CSM_G_Dispatcher:GM_StopAllGuide()
  self:StopAllGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
end

function s_CSM_G_Dispatcher:GM_StopTriggerGuide()
  self.NeedStopTriggerGuide = true
end

function s_CSM_G_Dispatcher:GM_ForceFinishCurrentStep()
  if self._guide_current then
    if self._guide_current.Executor then
      return self._guide_current.Executor:GM_ForceFinishCurrentStep()
    else
      _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:GM_ForceFinishCurrentStep: CurrentGuide is invalid")
      return false
    end
  end
  _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:GM_ForceFinishCurrentStep: CurrentGuide is not exist")
  return false
end

function s_CSM_G_Dispatcher:ForceAbortGuide(guide_id)
  if type(guide_id) ~= "number" then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:ForceAbortGuide: Invalid guide_id parameter")
    return false
  end
  self:StopGuide(guide_id, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
  return false
end

function s_CSM_G_Dispatcher:GM_ForceAbortGuide(guide_id)
  if not self:ForceAbortGuide(guide_id) then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:GM_ForceAbortGuide: Guide not found, guide_id: %s", tostring(guide_id))
  end
  return false
end

function s_CSM_G_Dispatcher:GM_GetGuideStatus(guide_id)
  if type(guide_id) ~= "number" then
    _SP.Logger.LogWarn("[Guide] s_CSM_G_Dispatcher:GM_GetGuideStatus: Invalid guide_id parameter")
    return nil
  end
  local status = {
    guide_id = guide_id,
    found = false,
    state = "not_found"
  }
  if self._guide_current and self._guide_current.ID == guide_id then
    status.found = true
    status.state = "running"
    if self._guide_current.Executor then
      status.executor_status = self._guide_current.Executor:GM_GetGroupStatus()
    end
  end
  if not status.found then
    for _, guide_data in ipairs(self._guide_waiting_list) do
      if guide_data.ID == guide_id then
        status.found = true
        status.state = "waiting"
        if guide_data.Executor then
          status.executor_status = guide_data.Executor:GM_GetGroupStatus()
        end
        break
      end
    end
  end
  _SP.Logger.LogFormat("[Guide] s_CSM_G_Dispatcher:GM_GetGuideStatus: guide_id=%s, found=%s, state=%s", tostring(guide_id), tostring(status.found), tostring(status.state))
  return status
end

function s_CSM_G_Dispatcher:GetGuidesDebugInfo()
  local result_running = ""
  local result_waiting = ""
  local result_total = 0
  if self._guide_current then
    result_running = tostring(self._guide_current.ID)
    result_total = result_total + 1
  end
  for _, guide_data in pairs(self._guide_waiting_list) do
    result_waiting = result_waiting .. guide_data.ID .. ","
    result_total = result_total + 1
  end
  return result_running, result_waiting, result_total
end

function s_CSM_G_Dispatcher:_GetTrackGuideIDType(GuideType)
  if GuideType == GUIDE_STEP_TYPE.Shortcut then
    return GUIDE_TRACK_ID_TYPE.Shortcut
  end
  return GUIDE_TRACK_ID_TYPE.Component
end

function s_CSM_G_Dispatcher:_GetGuideTrackStepID(GuideType, GuideStep, GuideStepCfg)
  if GuideType == GUIDE_STEP_TYPE.Graphic and GuideStepCfg and type(GuideStepCfg.ID) == "number" then
    return GuideStepCfg.ID
  end
  if type(GuideStep) == "number" then
    return GuideStep
  end
  return GUIDE_TRACK_ROOT_STEP
end

function s_CSM_G_Dispatcher:_GetGraphicGuideGroupID(GuideCfg)
  local graphic_guide_group_id = GuideCfg and GuideCfg.StepParams or nil
  if type(graphic_guide_group_id) == "string" then
    graphic_guide_group_id = tonumber(graphic_guide_group_id)
  end
  if type(graphic_guide_group_id) ~= "number" then
    return nil
  end
  return math.floor(graphic_guide_group_id)
end

function s_CSM_G_Dispatcher:_GetGraphicGuideFirstPageID(GuideCfg)
  local graphic_guide_group_id = self:_GetGraphicGuideGroupID(GuideCfg)
  if not graphic_guide_group_id then
    return nil
  end
  local tableType = _SP.DataManager.DBConfig.TableType.C_GraphicGuideContentTable
  if not tableType then
    return nil
  end
  local graphicGuideTable = _SP.DataManager:GetTable(tableType)
  if not graphicGuideTable then
    return nil
  end
  local firstPageID, firstPageOrder
  for _, row in pairs(graphicGuideTable) do
    if tonumber(row.GraphicGuideGroupID) == graphic_guide_group_id then
      local pageOrder = tonumber(row.Page) or math.huge
      if nil == firstPageOrder or firstPageOrder > pageOrder then
        firstPageOrder = pageOrder
        firstPageID = tonumber(row.ID)
      end
    end
  end
  return firstPageID
end

function s_CSM_G_Dispatcher:_GetGuideTrackActionID(bIsStart)
  if bIsStart then
    return _SP.TrackSystem:UpdateActionID(GUIDE_TRACK_ACTION_NAME)
  end
  return _SP.TrackSystem:GetActionID(GUIDE_TRACK_ACTION_NAME) or -1
end

function s_CSM_G_Dispatcher:_MapGuideTrackEndType(EndReason)
  local GuideStopReason = _SP.DataManager.DataEnumTypeConfig.GuideStopReason
  if EndReason == GuideStopReason.Normal then
    return 1
  end
  if EndReason == GuideStopReason.Abort or EndReason == GuideStopReason.ServerClear then
    return 2
  end
  if EndReason == GuideStopReason.Timeout or EndReason == GuideStopReason.TemporaryTimeout then
    return 3
  end
  if EndReason == GuideStopReason.DeviceSwitch then
    return 4
  end
  if EndReason == GuideStopReason.Skip then
    return 5
  end
  return nil
end

function s_CSM_G_Dispatcher:ReportGuideGroupStopEvent(guide_group_id)
  local row_list = _SP.ReporterUtil:GetReportRowByEventType(_SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_GuideGroup)
  for _, row in ipairs(row_list) do
    if row.Args ~= nil then
      for _, arg in ipairs(row.Args) do
        if guide_group_id == tonumber(arg) then
          _SP.ReporterUtil:ReportEvent(row.SubType, row.Args)
          break
        end
      end
    end
  end
end

function s_CSM_G_Dispatcher:TrackDataReport_Guide(GuideID, GuideType, GuideCfg, bIsStart, EndReason)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:_GetGuideTrackActionID(bIsStart)
  event_data.guide_id = GuideID
  event_data.guide_state_type = bIsStart and GUIDE_TRACK_STATE_TYPE.Start or GUIDE_TRACK_STATE_TYPE.End
  event_data.guide_id_type = self:_GetTrackGuideIDType(GuideType)
  event_data.guide_step = 0
  event_data.guide_state_step_type = 0
  event_data.guide_node = 0
  event_data.guide_status = 0
  event_data.end_type = bIsStart and 0 or self:_MapGuideTrackEndType(EndReason)
  _SP.Logger.LogFormat("[Guide][Track] s_CSM_G_Dispatcher:TrackDataReport_Guide - action_id=%s, guide_id=%s, guide_id_type=%s, guide_state_type=%s, guide_step=%s, guide_state_step_type=%s, end_type=%s", tostring(event_data.action_id), tostring(event_data.guide_id), tostring(event_data.guide_id_type), tostring(event_data.guide_state_type), tostring(event_data.guide_step), tostring(event_data.guide_state_step_type), tostring(event_data.end_type))
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Guide, "None", "None", event_data)
  if not bIsStart and GuideType == GUIDE_STEP_TYPE.Graphic and self._guide_graphic_page_cache then
    self._guide_graphic_page_cache[GuideID] = nil
  end
end

function s_CSM_G_Dispatcher:TrackDataReport_GuideStep(GuideID, GuideType, GuideStep, GuideStepCfg, bIsStart, EndReason)
  if type(GuideID) ~= "number" or type(GuideStep) ~= "number" then
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:_GetGuideTrackActionID(false)
  event_data.guide_id = GuideID
  event_data.guide_state_type = GUIDE_TRACK_STATE_TYPE.Duration
  event_data.guide_id_type = self:_GetTrackGuideIDType(GuideType)
  event_data.guide_step = self:_GetGuideTrackStepID(GuideType, GuideStep, GuideStepCfg)
  event_data.guide_state_step_type = bIsStart and GUIDE_TRACK_STATE_TYPE.Start or GUIDE_TRACK_STATE_TYPE.End
  event_data.guide_node = 0
  event_data.guide_status = 0
  if not bIsStart then
    event_data.end_type = self:_MapGuideTrackEndType(EndReason)
  else
    event_data.end_type = 0
  end
  _SP.Logger.LogFormat("[Guide][Track] s_CSM_G_Dispatcher:TrackDataReport_GuideStep - action_id=%s, guide_id=%s, guide_id_type=%s, guide_state_type=%s, guide_step=%s, guide_state_step_type=%s, end_type=%s", tostring(event_data.action_id), tostring(event_data.guide_id), tostring(event_data.guide_id_type), tostring(event_data.guide_state_type), tostring(event_data.guide_step), tostring(event_data.guide_state_step_type), tostring(event_data.end_type))
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Guide, "None", "None", event_data)
end

function s_CSM_G_Dispatcher:TrackDataReport_GuideGraphicPage(GuideID, GuideBookID, GraphicGuidePageID, bIsStart)
  if type(GuideID) ~= "number" or type(GraphicGuidePageID) ~= "number" then
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:_GetGuideTrackActionID(false)
  event_data.guide_id = GuideID
  event_data.guide_state_type = GUIDE_TRACK_STATE_TYPE.Duration
  event_data.guide_id_type = GUIDE_TRACK_ID_TYPE.Component
  event_data.guide_step = GuideBookID
  event_data.guide_state_step_type = GUIDE_TRACK_STATE_TYPE.Duration
  event_data.guide_node = GraphicGuidePageID
  event_data.guide_status = bIsStart and GUIDE_TRACK_STATE_TYPE.Start or GUIDE_TRACK_STATE_TYPE.End
  event_data.end_type = 0
  _SP.Logger.LogFormat("[Guide][Track] s_CSM_G_Dispatcher:TrackDataReport_GuideGraphicPage - action_id=%s, guide_id=%s, guide_id_type=%s, guide_state_type=%s, guide_step=%s, guide_state_step_type=%s, guide_node=%s, guide_status=%s", tostring(event_data.action_id), tostring(event_data.guide_id), tostring(event_data.guide_id_type), tostring(event_data.guide_state_type), tostring(event_data.guide_step), tostring(event_data.guide_state_step_type), tostring(event_data.guide_node), tostring(event_data.guide_status))
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Guide, "None", "None", event_data)
end

function s_CSM_G_Dispatcher:UpdateGuideGraphicPage(GuideID, GuideStepID, GraphicGuidePageID)
  if type(GuideID) ~= "number" or type(GraphicGuidePageID) ~= "number" then
    return
  end
  self._guide_graphic_page_cache = self._guide_graphic_page_cache or {}
  self._guide_graphic_page_cache[GuideID] = GraphicGuidePageID
end

return s_CSM_G_Dispatcher

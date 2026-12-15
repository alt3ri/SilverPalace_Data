local s_CSM_G_GMCommand = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_G_GMCommand:OnConstruct()
  self._wait_frame_count = 0
  self._validation_timer = 0
  self._validation_delay = 5.0
end

function s_CSM_G_GMCommand:OnInitialize()
  if not self:IsEnableDebug() then
    return
  end
  self:InitDebugPanel()
end

function s_CSM_G_GMCommand:IsEnableDebug()
  return false
end

function s_CSM_G_GMCommand:InitDebugPanel()
  self._DebugPanelFrameNumber = {
    "Guide",
    "Frame ",
    _SP.GEnv.GameFrameNumber
  }
  self._DebugPanelRunningInfo = {
    "Guide",
    "Running:",
    "None"
  }
  self._DebugPanelWaitingInfo = {
    "Guide",
    "Waiting:",
    "None"
  }
  self._DebugPanelTickerListenerID = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_CSM_G_GMCommand:OnFastCoreTick(DeltaTime)
  self:UpdateDebugPanelGroupInfo()
  self:UpdateDebugPanelFrameNumber()
end

function s_CSM_G_GMCommand:PrintGuideSystemDetails()
  local dispatcher = self.ParentSubModule:GetSubModuleSystem("Dispatcher")
  if nil == dispatcher then
    return
  end
  dispatcher:GM_PrintCurrentGuide()
  dispatcher:GM_PrintWaitingGuide()
end

function s_CSM_G_GMCommand:UpdateDebugPanelFrameNumber()
  self._DebugPanelFrameNumber[3] = _SP.GEnv.GameFrameNumber
end

function s_CSM_G_GMCommand:UpdateDebugPanelGroupInfo()
  local dispatcher = self.ParentSubModule:GetSubModuleSystem("Dispatcher")
  if nil == dispatcher then
    return
  end
  local Running, Waiting = dispatcher:GetGuidesDebugInfo()
  self._DebugPanelRunningInfo[3] = "None" == Running and "None" or Running
  self._DebugPanelWaitingInfo[3] = "None" == Waiting and "None" or Waiting
end

function s_CSM_G_GMCommand:OnUnInitialize()
  if self._DebugPanelTickerListenerID then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self._DebugPanelTickerListenerID)
  end
end

function s_CSM_G_GMCommand:GM_ForceFinishCurrentStep()
  local dispatcher = self.ParentSubModule:GetSubModuleSystem("Dispatcher")
  if not dispatcher then
    _SP.Logger.LogWarn("[Guide] GM_ForceFinishCurrentStep failed: Dispatcher not found")
    return
  end
  dispatcher:GM_ForceFinishCurrentStep()
end

function s_CSM_G_GMCommand:GM_ForceAbortGuide()
  local dispatcher = self.ParentSubModule:GetSubModuleSystem("Dispatcher")
  if not dispatcher then
    _SP.Logger.LogWarn("[Guide] GM_ForceAbortGuide failed: Dispatcher not found")
    return
  end
  local running, _, _ = dispatcher:GetGuidesDebugInfo()
  if "" == running or "None" == running then
    _SP.Logger.LogWarn("[Guide] GM_ForceAbortGuide failed: No guide is running")
    return
  end
  local guide_id_str = string.match(running, "^(%d+)")
  if guide_id_str then
    local guide_id = tonumber(guide_id_str)
    if guide_id then
      dispatcher:GM_ForceAbortGuide(guide_id)
    end
  else
    _SP.Logger.LogWarn("[Guide] GM_ForceAbortGuide failed: Could not parse guide ID")
  end
end

function s_CSM_G_GMCommand:GM_StartGuide(guide_id)
  self.ParentSubModule:StartGuide(guide_id)
end

function s_CSM_G_GMCommand:GM_StopGuide(guide_id)
  self.ParentSubModule:StopGuide(guide_id, _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Normal)
end

function s_CSM_G_GMCommand:GM_GetGuideStatus(guide_id)
  local dispatcher = self.ParentSubModule:GetSubModuleSystem("Dispatcher")
  if not dispatcher then
    _SP.Logger.LogWarn("[Guide] GM_GetGuideStatus failed: Dispatcher not found")
    return
  end
  if type(guide_id) ~= "number" then
    _SP.Logger.LogWarn("[Guide] GM_GetGuideStatus failed: Invalid guide_id parameter")
    return
  end
  return dispatcher:GM_GetGuideStatus(guide_id)
end

function s_CSM_G_GMCommand:_BuildEnumReverseLookup(enum_table)
  local reverse = {}
  if enum_table then
    for name, value in pairs(enum_table) do
      reverse[value] = name
    end
  end
  return reverse
end

function s_CSM_G_GMCommand:_DumpExecutorInfo(guide_data, indent)
  local lines = {}
  local executor = guide_data.Executor
  if not executor then
    lines[#lines + 1] = indent .. "(No Executor)"
    return table.concat(lines, "\n")
  end
  local group_status = executor:GM_GetGroupStatus()
  for key, value in pairs(group_status) do
    if "current_step_status" == key then
      lines[#lines + 1] = indent .. "current_step_status:"
      for step_line in tostring(value):gmatch([[
[^
]+]]) do
        lines[#lines + 1] = indent .. "  " .. step_line
      end
    else
      lines[#lines + 1] = string.format("%s%s: %s", indent, tostring(key), tostring(value))
    end
  end
  return table.concat(lines, "\n")
end

function s_CSM_G_GMCommand:_DumpTriggerDetail(trigger_type, trigger_obj, trigger_name)
  if not trigger_obj then
    return trigger_name .. " (nil)"
  end
  local eType = _SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger
  local parts = {trigger_name}
  if trigger_type == eType.PressKey then
    parts[#parts + 1] = string.format("IsForced=%s, need_release=%s, desired_key=%s", tostring(trigger_obj.IsForced), tostring(trigger_obj._need_release), tostring(trigger_obj._input_logic_key))
  elseif trigger_type == eType.HoldKey then
    parts[#parts + 1] = string.format("hold_time=%.1f/%.1f, key_pressed=%s, triggered=%s, desired_key=%s", trigger_obj._current_hold_time or 0, trigger_obj._hold_time_required or 0, tostring(trigger_obj._desired_key_pressed), tostring(trigger_obj._has_triggered), tostring(trigger_obj._input_logic_key))
  elseif trigger_type == eType.ClickWidget then
    parts[#parts + 1] = string.format("target=%s", tostring(trigger_obj._target_widget))
  elseif trigger_type == eType.ClickAnywhere then
    parts[#parts + 1] = string.format("target=%s", tostring(trigger_obj._target_widget))
  elseif trigger_type == eType.OnUIOpen then
    parts[#parts + 1] = string.format("ui_pattern=%s, check_immediately=%s", tostring(trigger_obj._target_ui_name_pattern), tostring(trigger_obj._check_immediately))
  elseif trigger_type == eType.OnUIClose then
    parts[#parts + 1] = string.format("ui_name=%s", tostring(trigger_obj._target_ui_name))
  elseif trigger_type == eType.SystemActive then
    parts[#parts + 1] = string.format("system_type=%s, active=%s", tostring(trigger_obj._system_function_type), tostring(trigger_obj._system_active_state))
  elseif trigger_type == eType.TimeOut then
    parts[#parts + 1] = string.format("elapsed=%.1f/%.1f, triggered=%s, paused=%s", trigger_obj._elapsed_time or 0, trigger_obj._timeout_duration or 0, tostring(trigger_obj._is_triggered), tostring(trigger_obj._paused))
  elseif trigger_type == eType.TimeToSkip then
    parts[#parts + 1] = string.format("elapsed=%.1f/%.1f, triggered=%s", trigger_obj._elapsed_time or 0, trigger_obj._timeout_duration or 0, tostring(trigger_obj._is_triggered))
  else
    parts[#parts + 1] = string.format("type=%s", tostring(trigger_type))
  end
  return table.concat(parts, " | ")
end

function s_CSM_G_GMCommand:_DumpStepTriggers(executor, triggerNames, indent, log)
  local insert = table.insert
  local current_step = executor._current_guide_step
  if not current_step then
    insert(log, indent .. "Triggers: (no current step)")
    return
  end
  if current_step._current_triggers then
    local has_trigger = false
    for trigger_type, trigger_obj in pairs(current_step._current_triggers) do
      has_trigger = true
      local name = triggerNames[trigger_type] or tostring(trigger_type)
      insert(log, indent .. "Trigger: " .. self:_DumpTriggerDetail(trigger_type, trigger_obj, name))
    end
    if not has_trigger then
      insert(log, indent .. "Triggers: (none active)")
    end
  end
end

function s_CSM_G_GMCommand:PrintGuideSystemInfo()
  local log = {}
  local insert = table.insert
  insert(log, "================== [Guide System Info] ==================")
  local dispatcher = self.ParentSubModule:GetSubModuleSystem("Dispatcher")
  local launcher = self.ParentSubModule:GetSubModuleSystem("Launcher")
  local conditionMgr = self.ParentSubModule:GetSubModuleSystem("ConditionMgr")
  local triggerNames = self:_BuildEnumReverseLookup(_SP.DataManager.DataEnumTypeConfig.HighlightStepTrigger)
  local eventNames = self:_BuildEnumReverseLookup(_SP.DataManager.DataEnumTypeConfig.GuideLaunchEvent)
  insert(log, "")
  insert(log, "[Running Guide]")
  if dispatcher and dispatcher._guide_current then
    local gd = dispatcher._guide_current
    local desc = gd.Config and gd.Config.Desc or ""
    insert(log, string.format("  ID: %s  Desc: %s", tostring(gd.ID), tostring(desc)))
    insert(log, self:_DumpExecutorInfo(gd, "    "))
    if gd.Executor then
      self:_DumpStepTriggers(gd.Executor, triggerNames, "    ", log)
    end
  else
    insert(log, "  (none)")
  end
  insert(log, "")
  insert(log, "----------------------------------------------------------")
  if dispatcher then
    local waiting = dispatcher._guide_waiting_list
    insert(log, string.format("[Waiting Guides] (%d)", #waiting))
    if #waiting > 0 then
      for i, gd in ipairs(waiting) do
        local desc = gd.Config and gd.Config.Desc or ""
        insert(log, string.format("  [%d] ID: %s  Desc: %s", i, tostring(gd.ID), tostring(desc)))
        insert(log, self:_DumpExecutorInfo(gd, "      "))
      end
    else
      insert(log, "  (none)")
    end
  else
    insert(log, "[Waiting Guides] Dispatcher not found")
  end
  insert(log, "")
  insert(log, "----------------------------------------------------------")
  if launcher then
    local pending_count = 0
    for _ in pairs(launcher._pending_active_guides) do
      pending_count = pending_count + 1
    end
    insert(log, string.format("[Pending Guides \226\128\148 Waiting for Conditions] (%d)", pending_count))
    local pending_active_guide_ids_sorted = launcher._pending_active_guide_ids_sorted or {}
    insert(log, string.format("  PendingActiveGuideIDsSorted (%d): %s", #pending_active_guide_ids_sorted, #pending_active_guide_ids_sorted > 0 and table.concat(pending_active_guide_ids_sorted, ", ") or "(none)"))
    local active_guide_pool_ids = {}
    for guide_id, _ in pairs(launcher._active_guide_pool or {}) do
      active_guide_pool_ids[#active_guide_pool_ids + 1] = guide_id
    end
    table.sort(active_guide_pool_ids)
    insert(log, string.format("  ActiveGuidePool (%d): %s", #active_guide_pool_ids, #active_guide_pool_ids > 0 and table.concat(active_guide_pool_ids, ", ") or "(none)"))
    for _, guide_id in ipairs(active_guide_pool_ids) do
      local cfg = launcher._active_guide_pool[guide_id]
      local desc = cfg and cfg.Desc or ""
      insert(log, string.format("    [Active] ID: %s  Desc: %s", tostring(guide_id), tostring(desc)))
    end
    if pending_count > 0 then
      for guide_id, cfg in pairs(launcher._pending_active_guides) do
        local desc = cfg.Desc or ""
        insert(log, string.format("  ID: %s  Desc: %s", tostring(guide_id), tostring(desc)))
        for i = 1, 3 do
          local evt_type = cfg[string.format("EventType%d", i)]
          local evt_args = cfg[string.format("EventArgs%d", i)]
          if evt_type then
            local evt_name = eventNames[evt_type] or tostring(evt_type)
            local status_str = "unknown"
            if conditionMgr then
              if conditionMgr.eventActiveStatus[evt_type] then
                status_str = "active"
              elseif conditionMgr._pending_active_events[evt_type] then
                status_str = "pending"
              else
                status_str = "inactive"
              end
            end
            insert(log, string.format("    Event%d: %s(%s)  Args: %s", i, evt_name, status_str, tostring(evt_args or "")))
          end
        end
      end
    else
      insert(log, "  (none)")
    end
  else
    insert(log, "[Pending Guides] Launcher not found")
  end
  insert(log, "")
  insert(log, "----------------------------------------------------------")
  if launcher then
    local finished_ids = {}
    for guide_id, _ in pairs(launcher._finished_guides) do
      finished_ids[#finished_ids + 1] = guide_id
    end
    table.sort(finished_ids)
    insert(log, string.format("[Finished Guides] (%d)", #finished_ids))
    if #finished_ids > 0 then
      insert(log, "  " .. table.concat(finished_ids, ", "))
    else
      insert(log, "  (none)")
    end
  else
    insert(log, "[Finished Guides] Launcher not found")
  end
  insert(log, "")
  insert(log, "==========================================================")
  _SP.Logger.LogFormat(table.concat(log, "\n"))
end

return s_CSM_G_GMCommand

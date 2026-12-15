local s_CSM_GHB_ShortcutManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local GUIDE_TRACK_ACTION_NAME = "User_Guide"
local GUIDE_TRACK_ID_TYPE = {Shortcut = 2}
local GUIDE_TRACK_STATE_TYPE = {
  Start = "1",
  End = "2",
  Duration = "3"
}
local GUIDE_TRACK_ROOT_STEP = 1

function s_CSM_GHB_ShortcutManager:OnConstruct()
  self.INTERVAL_MIN = 0
  self.INTERVAL_MAX = 3
  self._current_entry_id = -1
  self._current_guide_cfg = nil
  self._guide_queue = _SP.BaseType.LuaQueue:new()
  self._guide_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._guide_timer:Bind(self, self._OnTimeout)
  self._interval_timer = 0
  self._is_waiting_interval = false
  self._last_stop_reason = 0
  self._guide_start_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._guide_stop_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._guide_timeout_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._sys_handbook = self:GetSubModuleOtherSystem("HandBook")
  self:_InitGuideInterval()
end

function s_CSM_GHB_ShortcutManager:_InitGuideInterval()
  self._guide_interval_map = {}
  for _, reason in pairs(_SP.DataManager.DataEnumTypeConfig.GuideStopReason) do
    self._guide_interval_map[reason] = self.INTERVAL_MIN
  end
end

function s_CSM_GHB_ShortcutManager:OnInitialize()
  self.IsNeedStartTime = false
end

function s_CSM_GHB_ShortcutManager:OnUnInitialize()
  self._guide_start_delegate:RemoveAll()
  self._guide_stop_delegate:RemoveAll()
  self._guide_timeout_delegate:RemoveAll()
  self._guide_queue:Clear()
  self.IsNeedStartTime = nil
end

function s_CSM_GHB_ShortcutManager:OnCoreTick(DeltaTime)
  if self._is_waiting_interval then
    self._interval_timer = self._interval_timer + DeltaTime
    local required_interval = self:GetInterval(self._last_stop_reason)
    if required_interval <= self._interval_timer then
      self._is_waiting_interval = false
      self._interval_timer = 0
    end
  end
  if self:IsGuiding() then
    if self._guide_timer:IsStart() then
      self._guide_timer:TickEvent(DeltaTime)
    elseif self.IsNeedStartTime then
      self:StartTimer()
      self.IsNeedStartTime = false
    end
  elseif not self._is_waiting_interval then
    self:_TryStartNextGuide()
  end
end

function s_CSM_GHB_ShortcutManager:_TryStartNextGuide()
  if self:IsGuiding() then
    return false
  end
  if 0 == self._guide_queue:Length() then
    return false
  end
  local queue_item = self._guide_queue:Dequeue()
  if nil == queue_item then
    return false
  end
  return self:_StartGuideInternal(queue_item.guidebook_id, queue_item.shortcut_id)
end

function s_CSM_GHB_ShortcutManager:_GetGuideDataCfg(guidebook_id)
  local content_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GraphicGuideTable, guidebook_id)
  if nil == content_cfg then
    _SP.Logger.LogCfgError("P_GraphicGuideTable", guidebook_id, nil, "s_CSM_GHB_ShortcutManager:_GetGuideDataCfg: P_GraphicGuideTable row not found by ID = %s", guidebook_id)
    return nil
  end
  local C_GraphicGuideContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GraphicGuideContentTable)
  if nil == C_GraphicGuideContentTable then
    return nil
  end
  local FirstStep
  for StepID, ContentCfg in pairs(C_GraphicGuideContentTable) do
    if ContentCfg.GraphicGuideGroupID == content_cfg.PopupGuideID then
      FirstStep = ContentCfg
      break
    end
  end
  local C_GraphicGuideBookTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GraphicGuideBookTable, content_cfg.Type)
  if nil == C_GraphicGuideBookTable then
    return nil
  end
  if not FirstStep then
    _SP.Logger.LogError("s_CSM_GHB_ShortcutManager:_GetGuideDataCfg: No steps found for PopupGuideID = %s", content_cfg.PopupGuideID)
    return nil
  end
  local Result = {
    ID = content_cfg.ID,
    MaxDuration = content_cfg.Shortcut,
    PopupGuideID = content_cfg.PopupGuideID,
    Title = C_GraphicGuideBookTable.TypeText,
    Content = FirstStep.GuideTitle,
    IconPath = C_GraphicGuideBookTable.IconPath
  }
  return Result
end

function s_CSM_GHB_ShortcutManager:_GetPlatformContentColumnName()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return "HandleContent"
  end
  return "PCContent"
end

function s_CSM_GHB_ShortcutManager:_StartGuideInternal(guidebook_id, shortcut_id)
  _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:_StartGuideInternal: guidebook_id = %q, shortcut_id = %q", guidebook_id, shortcut_id)
  local guide_cfg = self:_GetGuideDataCfg(guidebook_id)
  if nil == guide_cfg then
    _SP.Logger.LogWarn("[Guide] s_CSM_GHB_ShortcutManager:_StartGuideInternal: C_ShortcutDataTable row not found by id = %q", shortcut_id)
    return false
  end
  self._current_entry_id = guidebook_id
  self._current_guide_cfg = guide_cfg
  self:TrackDataReport_Guide(guidebook_id, true)
  self:_CallGuideStartDelegate(shortcut_id, guide_cfg)
  _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:_StartGuideInternal: Shortcut started successfully, shortcut_id = %q", shortcut_id)
  return true
end

function s_CSM_GHB_ShortcutManager:_Reset()
  self._current_entry_id = -1
  self._current_guide_cfg = nil
  self._guide_timer:Reset()
end

function s_CSM_GHB_ShortcutManager:_OnTimeout()
  _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:_OnTimeout: Guide %q timed out", self._current_entry_id)
  self._guide_timer:Reset()
  self._guide_timeout_delegate:Broadcast()
  self.IsNeedStartTime = false
end

function s_CSM_GHB_ShortcutManager:_CallGuideStartDelegate(entry_id, guide_cfg)
  self._guide_start_delegate:Broadcast(entry_id, guide_cfg)
end

function s_CSM_GHB_ShortcutManager:_CallGuideStopDelegate(entry_id, guide_cfg, reason, reason_param)
  self._guide_stop_delegate:Broadcast(entry_id, guide_cfg, reason, reason_param)
end

function s_CSM_GHB_ShortcutManager:AddGuideToQueue(guidebook_id, shortcut_id, priority)
  priority = priority or 0
  _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:AddGuideToQueue: shortcut_id = %q, priority = %q", shortcut_id, priority)
  if self:IsGuiding(shortcut_id) then
    _SP.Logger.LogWarn("[Guide] s_CSM_GHB_ShortcutManager:AddGuideToQueue: Guide %q is already playing", shortcut_id)
    return false
  end
  local queue_item = {
    guidebook_id = guidebook_id,
    shortcut_id = shortcut_id,
    priority = priority
  }
  self._guide_queue:Enqueue(queue_item)
  _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:AddGuideToQueue: Guide %q added to queue, queue length = %d", shortcut_id, self._guide_queue:Length())
  return true
end

function s_CSM_GHB_ShortcutManager:StartGuide(guidebook_id)
  _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:StartGuide: guidebook_id = %q", guidebook_id)
  local guidebook_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GraphicGuideTable, guidebook_id)
  if nil == guidebook_cfg then
    _SP.Logger.LogCfgError("P_GraphicGuideTable", guidebook_id, nil, "SM_Common_UIGraphicHandBook:StartGuide: guidebook_cfg is nil %s", tostring(guidebook_id))
    return false
  end
  local shortcut_id = guidebook_cfg.PopupGuideID
  if shortcut_id <= 0 then
    _SP.Logger.LogWarn("[Guide] s_CSM_GHB_ShortcutManager:StartGuide: not need to start shortcut")
    return true
  end
  return self:AddGuideToQueue(guidebook_id, shortcut_id)
end

function s_CSM_GHB_ShortcutManager:StartGuideTimer()
  self.IsNeedStartTime = true
end

function s_CSM_GHB_ShortcutManager:IsGuiding(id)
  if self._current_entry_id < 0 or self._current_guide_cfg == nil then
    return false
  end
  return type(id) ~= "number" or self._current_entry_id == id or self._current_guide_cfg.ID == id
end

function s_CSM_GHB_ShortcutManager:RemoveGuideFromQueue(shortcut_id)
  local new_queue = require("Global/Common/LuaQueue").New()
  local removed = false
  self._guide_queue:ForEach(function(_, item)
    if item and item.shortcut_id ~= shortcut_id then
      new_queue:Enqueue(item)
    else
      removed = true
    end
  end)
  if removed then
    self._guide_queue = new_queue
    _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:RemoveGuideFromQueue: Guide %q removed from queue", shortcut_id)
    return true
  end
  return false
end

function s_CSM_GHB_ShortcutManager:ClearQueue()
  self._guide_queue:Clear()
  _SP.Logger.Log("[Guide] s_CSM_GHB_ShortcutManager:ClearQueue: Queue cleared")
end

function s_CSM_GHB_ShortcutManager:GetQueueLength()
  return self._guide_queue:Length()
end

function s_CSM_GHB_ShortcutManager:GetEntryID()
  return self._current_entry_id
end

function s_CSM_GHB_ShortcutManager:GetGuideConfig()
  return self._current_guide_cfg
end

function s_CSM_GHB_ShortcutManager:IsNeedTimer()
  return self._current_guide_cfg ~= nil and type(self._current_guide_cfg.MaxDuration) == "number" and self._current_guide_cfg.MaxDuration > 0
end

function s_CSM_GHB_ShortcutManager:StartTimer()
  if not self:IsGuiding() then
    return false
  end
  if not self:IsNeedTimer() then
    return false
  end
  self._guide_timer:Start(false, self._current_guide_cfg.MaxDuration)
  return true
end

function s_CSM_GHB_ShortcutManager:PauseTimer()
  if not self:IsGuiding() then
    return false
  end
  self._guide_timer:Pause()
  return true
end

function s_CSM_GHB_ShortcutManager:GetTimeElapsed()
  return self._guide_timer:GetElapsed()
end

function s_CSM_GHB_ShortcutManager:GetTimeElapsedPercent()
  return self._guide_timer:GetTimerPercent()
end

function s_CSM_GHB_ShortcutManager:StopGuide(reason, reason_param)
  return self:OnGuideComplete(self._current_entry_id, reason, reason_param, false)
end

function s_CSM_GHB_ShortcutManager:OnGuideComplete(guidebook_id, reason, reason_param, is_all_pages_viewed)
  _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:OnGuideComplete: guide_id = %q, reason = %q(%q)", guidebook_id, reason, tostring(reason_param))
  if not self:IsGuiding() then
    return false
  end
  if guidebook_id ~= self._current_entry_id then
    _SP.Logger.LogWarn("[Guide] s_CSM_GHB_ShortcutManager:OnGuideComplete: guidebook_id %q does not match current guide id %q", guidebook_id, tostring(self._current_guide_cfg and self._current_guide_cfg.ID or "nil"))
    return false
  end
  local entry_id, guide_cfg = guidebook_id, self._current_guide_cfg
  if nil == guide_cfg then
    _SP.Logger.LogWarn("[Guide] s_CSM_GHB_ShortcutManager:StopGuide: guide_cfg is nil")
    return false
  end
  _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:StopGuide: entry_id = %q, guide_id = %q, reason = %q(%q)", entry_id, guide_cfg.ID, reason, tostring(reason_param))
  self._last_stop_reason = reason
  self._is_waiting_interval = true
  self._interval_timer = 0
  local b_is_timeout = reason == _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Timeout
  local b_is_abort = reason == _SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort
  if not b_is_timeout and not b_is_abort and is_all_pages_viewed then
    self:RewardGuideBook(guidebook_id)
  end
  self:TrackDataReport_Guide(entry_id, false, reason)
  self:_Reset()
  self:_CallGuideStopDelegate(entry_id, guide_cfg, reason, reason_param)
  return true
end

function s_CSM_GHB_ShortcutManager:RewardGuideBook(guidebook_id)
  if self._sys_handbook == nil then
    _SP.Logger.LogWarn("[Guide] s_CSM_GHB_ShortcutManager:RewardGuideBook: Handbook system is nil")
    return false
  end
  self._sys_handbook:ReqReadGuides({guidebook_id})
  return true
end

function s_CSM_GHB_ShortcutManager:ExecuteShortcut()
  if not self:IsGuiding() then
    return false
  end
  _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:ExecuteShortcut: entry_id = %q, guide_id = %q", self._current_entry_id, self._current_guide_cfg.ID)
  local popup_guide_id = self._current_guide_cfg.ID
  if nil == popup_guide_id or popup_guide_id <= 0 then
    _SP.Logger.LogWarn("[Guide] s_CSM_GHB_ShortcutManager:ExecuteShortcut: Invalid PopupGuideID = %q", tostring(popup_guide_id))
    return self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
  end
  local popup_guide_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GraphicGuideTable, popup_guide_id)
  if nil == popup_guide_cfg then
    _SP.Logger.LogCfgError("P_GraphicGuideTable", popup_guide_id, nil, "[Guide] s_CSM_GHB_ShortcutManager:ExecuteShortcut: P_GraphicGuideTable row not found by id = %q", popup_guide_id)
    return self:StopGuide(_SP.DataManager.DataEnumTypeConfig.GuideStopReason.Abort)
  end
  _SP.Logger.LogFormat("[Guide] s_CSM_GHB_ShortcutManager:ExecuteShortcut: Opening PopupGuide with id = %q", popup_guide_id)
  local GuideModule = self.ParentSubModule:GetOtherSubModule("GuideModule")
  if nil ~= GuideModule then
    GuideModule:OpenGuideWidget(self._current_entry_id, popup_guide_cfg.PopupGuideID)
  end
  return true
end

function s_CSM_GHB_ShortcutManager:GetInterval(guide_stop_reason)
  return _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.GuideStopReason, guide_stop_reason) and self._guide_interval_map[guide_stop_reason] or 0
end

function s_CSM_GHB_ShortcutManager:SetInterval(interval, ...)
  if type(interval) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_GHB_ShortcutManager:SetInterval: Invalid interval = %s", tostring(interval))
    return
  end
  if interval < self.INTERVAL_MIN then
    _SP.Logger.LogWarn("s_CSM_GHB_ShortcutManager:SetInterval: Interval (%ds) should be bigger than %d", interval, self.INTERVAL_MIN)
    interval = self.INTERVAL_MIN
  elseif interval > self.INTERVAL_MAX then
    _SP.Logger.LogWarn("s_CSM_GHB_ShortcutManager:SetInterval: Interval (%ds) should be smaller than %d", interval, self.INTERVAL_MAX)
    interval = self.INTERVAL_MAX
  end
  local reason_list = {
    ...
  }
  if #reason_list < 1 then
    reason_list = _SP.DataManager:CreateEnumValueList(_SP.DataManager.DataEnumTypeConfig.GuideStopReason)
  end
  for _, reason in ipairs(reason_list) do
    if _SP.DataManager:IsValidEnumValue(_SP.DataManager.DataEnumTypeConfig.GuideStopReason, reason) then
      self._guide_interval_map[reason] = interval
    else
      _SP.Logger.LogWarn("s_CSM_GHB_ShortcutManager:SetInterval: Invalid GuideStopReason = %s", tostring(reason))
    end
  end
end

function s_CSM_GHB_ShortcutManager:RegisterGuideStartDelegate(luaobject, callback, ...)
  return self._guide_start_delegate:Register(luaobject, callback, ...)
end

function s_CSM_GHB_ShortcutManager:UnRegisterGuideStartDelegate(bind_id)
  self._guide_start_delegate:UnRegister(bind_id)
end

function s_CSM_GHB_ShortcutManager:RegisterGuideStopDelegate(luaobject, callback, ...)
  return self._guide_stop_delegate:Register(luaobject, callback, ...)
end

function s_CSM_GHB_ShortcutManager:UnRegisterGuideStopDelegate(bind_id)
  self._guide_stop_delegate:UnRegister(bind_id)
end

function s_CSM_GHB_ShortcutManager:RegisterGuideTimeOutDelegate(luaobject, callback, ...)
  return self._guide_timeout_delegate:Register(luaobject, callback, ...)
end

function s_CSM_GHB_ShortcutManager:UnRegisterGuideTimeOutDelegate(bind_id)
  self._guide_timeout_delegate:UnRegister(bind_id)
end

function s_CSM_GHB_ShortcutManager:GetDebugInfo()
  local info = {}
  info.RunningGuide = self:IsGuiding() and self._current_entry_id .. "-" .. (self._current_guide_cfg and self._current_guide_cfg.ID or "nil") or "None"
  info.QueueLength = self._guide_queue:Length()
  info.IsWaitingInterval = self._is_waiting_interval
  info.IntervalTimer = string.format("%.2f", self._interval_timer)
  if self:IsNeedTimer() and self._current_guide_cfg then
    info.Timer = string.format("%.1f/%.1f", self:GetTimeElapsed(), self._current_guide_cfg.MaxDuration)
  end
  info.TotalCount = (self:IsGuiding() and 1 or 0) + self._guide_queue:Length()
  return info
end

function s_CSM_GHB_ShortcutManager:_GetGuideTrackActionID(b_is_start)
  if b_is_start then
    return _SP.TrackSystem:UpdateActionID(GUIDE_TRACK_ACTION_NAME)
  end
  return _SP.TrackSystem:GetActionID(GUIDE_TRACK_ACTION_NAME) or -1
end

function s_CSM_GHB_ShortcutManager:_MapGuideTrackEndType(end_reason)
  local guide_stop_reason = _SP.DataManager.DataEnumTypeConfig.GuideStopReason
  if end_reason == guide_stop_reason.Normal then
    return 1
  end
  if end_reason == guide_stop_reason.Abort or end_reason == guide_stop_reason.ServerClear then
    return 2
  end
  if end_reason == guide_stop_reason.Timeout or end_reason == guide_stop_reason.TemporaryTimeout then
    return 3
  end
  if end_reason == guide_stop_reason.DeviceSwitch then
    return 4
  end
  if end_reason == guide_stop_reason.Skip then
    return 5
  end
  return nil
end

function s_CSM_GHB_ShortcutManager:TrackDataReport_Guide(guide_id, b_is_start, end_reason)
  if type(guide_id) ~= "number" then
    return
  end
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:_GetGuideTrackActionID(b_is_start)
  event_data.guide_id = guide_id
  event_data.guide_state_type = b_is_start and GUIDE_TRACK_STATE_TYPE.Start or GUIDE_TRACK_STATE_TYPE.End
  event_data.guide_id_type = GUIDE_TRACK_ID_TYPE.Shortcut
  event_data.guide_step = 0
  event_data.guide_state_step_type = 0
  event_data.guide_node = 0
  event_data.guide_status = 0
  event_data.end_type = b_is_start and 0 or self:_MapGuideTrackEndType(end_reason)
  _SP.Logger.LogFormat("[Guide][Track] s_CSM_GHB_ShortcutManager:TrackDataReport_Guide - action_id=%s, guide_id=%s, guide_id_type=%s, guide_state_type=%s, guide_step=%s, guide_state_step_type=%s, end_type=%s", tostring(event_data.action_id), tostring(event_data.guide_id), tostring(event_data.guide_id_type), tostring(event_data.guide_state_type), tostring(event_data.guide_step), tostring(event_data.guide_state_step_type), tostring(event_data.end_type))
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Guide, "None", "None", event_data)
end

return s_CSM_GHB_ShortcutManager

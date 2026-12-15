local s_CSM_G_ConditionMgr = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ConditionType = {
  AND = _SP.DataManager.DataEnumTypeConfig.GuideUnlockType.UnlockAnd,
  OR = _SP.DataManager.DataEnumTypeConfig.GuideUnlockType.UnlockOr,
  ORDER = _SP.DataManager.DataEnumTypeConfig.GuideUnlockType.UnlockOrder
}
local SUBSCRIPTION_SEQUENCE_MAX = 1073741823
local GUIDE_ID_MAX = 4294967295

function s_CSM_G_ConditionMgr:OnConstruct()
  self._guide_conditions = {}
  self._guide_event_subscriptions = {}
  self._subscription_lookup = {}
  self._next_subscription_sequence = 0
  self.eventScriptCache = {}
  self.eventScriptPaths = {}
  self.eventActiveStatus = {}
  self._pending_active_events = {}
  self._need_delay_activate_events = false
  self._pending_unregister_guides = {}
  self._pending_unregister_lookup = {}
  self._pending_order_advances = {}
  self._pending_order_advance_lookup = {}
  self._event_complete_cache = {}
  self._event_listen_pause_reasons = {}
  self._event_listening_paused = false
  self._event_listening_op_running = false
end

function s_CSM_G_ConditionMgr:OnInitialize()
  self:RegisterEventScripts(self.ParentSubModule.SubModuleConfig.EventScriptPaths)
end

function s_CSM_G_ConditionMgr:OnUnInitialize()
  for eventName in pairs(self.eventActiveStatus) do
    self:_DeactivateEvent(eventName)
  end
  for _, eventScript in pairs(self.eventScriptCache) do
    if eventScript.Cleanup then
      pcall(function()
        eventScript:Cleanup()
      end)
    end
  end
  self.eventScriptCache = {}
  self.eventActiveStatus = {}
  self._guide_conditions = {}
  self._guide_event_subscriptions = {}
  self._subscription_lookup = {}
  self._next_subscription_sequence = 0
  self._pending_unregister_guides = {}
  self._pending_unregister_lookup = {}
  self._pending_order_advances = {}
  self._pending_order_advance_lookup = {}
  self._event_complete_cache = {}
  self._event_listen_pause_reasons = {}
  self._event_listening_paused = false
  self._event_listening_op_running = false
end

function s_CSM_G_ConditionMgr:OnCoreTick(DeltaTime)
  self:_FlushPendingUnregisterGuides()
  self:_FlushPendingOrderAdvances()
end

function s_CSM_G_ConditionMgr:RegisterEventScript(event_type, scriptPath)
  if not event_type or "" == event_type then
    _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:RegisterEventScript failed: event_type is nil or empty")
    return false
  end
  if not scriptPath or "" == scriptPath then
    _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:RegisterEventScript failed: scriptPath is nil or empty")
    return false
  end
  self.eventScriptPaths[event_type] = _SP.MakeClass(scriptPath)
  _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:RegisterEventScript: %s -> %s", event_type, scriptPath)
  return true
end

function s_CSM_G_ConditionMgr:RegisterEventScripts(eventConfigs)
  if not eventConfigs then
    return
  end
  for event_type, scriptPath in pairs(eventConfigs) do
    self:RegisterEventScript(event_type, scriptPath)
  end
end

function s_CSM_G_ConditionMgr:RegistGuideCondition(guide_cfg)
  local unlock_type = self:_NormalizeConditionType(guide_cfg.GuideUnlockType)
  local condition_state = {
    ConditionType = unlock_type,
    Conditions = {},
    TriggeredCount = 0,
    TotalCount = 0,
    PendingUnregister = false
  }
  local completed_indices = self._event_complete_cache and self._event_complete_cache[guide_cfg.ID] or {}
  local configured_conditions = {}
  for i = 1, 3 do
    local event_type = guide_cfg[string.format("EventType%d", i)]
    local params = guide_cfg[string.format("EventArgs%d", i)]
    if event_type then
      configured_conditions[#configured_conditions + 1] = {
        Index = i,
        EventType = event_type,
        Params = params,
        IsCompleted = true == completed_indices[i] and self:_IsServerPersistedEvent(event_type)
      }
    end
  end
  if unlock_type == ConditionType.ORDER then
    self:_RegistOrderGuideCondition(guide_cfg, condition_state, configured_conditions, completed_indices)
    return
  end
  local pre_triggered_count = 0
  for i = 1, #configured_conditions do
    if configured_conditions[i].IsCompleted then
      pre_triggered_count = pre_triggered_count + 1
    end
  end
  local already_satisfied = self:_IsGuideConditionSatisfied({
    ConditionType = unlock_type,
    TriggeredCount = pre_triggered_count,
    TotalCount = #configured_conditions
  })
  for i = 1, #configured_conditions do
    local configured = configured_conditions[i]
    local condition_index = configured.Index
    if configured.IsCompleted then
      condition_state.TotalCount = condition_state.TotalCount + 1
      condition_state.TriggeredCount = condition_state.TriggeredCount + 1
      condition_state.Conditions[condition_index] = {
        SubscriptionID = nil,
        EventType = configured.EventType,
        Params = configured.Params,
        IsTriggered = true
      }
      _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:RegistGuideCondition restore completed: guide[%d] condition[%d] event[%s] policy[Server]", guide_cfg.ID, condition_index, tostring(configured.EventType))
    elseif already_satisfied then
      condition_state.TotalCount = condition_state.TotalCount + 1
      condition_state.Conditions[condition_index] = {
        SubscriptionID = nil,
        EventType = configured.EventType,
        Params = configured.Params,
        IsTriggered = false
      }
      _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:RegistGuideCondition skip remaining: guide[%d] condition[%d] event[%s] policy[%s]", guide_cfg.ID, condition_index, tostring(configured.EventType), self:_GetEventPersistencePolicyName(configured.EventType))
    else
      local subscription_id, script_obj = self:_Subscribe(guide_cfg.ID, condition_index, configured.EventType, configured.Params)
      if subscription_id and script_obj then
        condition_state.TotalCount = condition_state.TotalCount + 1
        condition_state.Conditions[condition_index] = {
          SubscriptionID = subscription_id,
          EventType = configured.EventType,
          Params = configured.Params,
          IsTriggered = false
        }
        self._pending_active_events[configured.EventType] = true
      end
    end
  end
  if condition_state.TotalCount > 0 then
    self._guide_conditions[guide_cfg.ID] = condition_state
    if self:_IsGuideConditionSatisfied(condition_state) then
      self:_StartGuideAndQueueUnregister(guide_cfg.ID, condition_state)
    end
  end
end

function s_CSM_G_ConditionMgr:UnRegistGuideCondition(guide_id)
  local guide_subscriptions = self._guide_event_subscriptions[guide_id]
  if guide_subscriptions then
    for subscription_id, subscription in pairs(guide_subscriptions) do
      local event_type = subscription.EventType
      local event_script = self.eventScriptCache[event_type]
      if event_script and event_script.UnSubscribe then
        event_script:UnSubscribe(subscription_id)
      end
      self._subscription_lookup[subscription_id] = nil
    end
    self._guide_event_subscriptions[guide_id] = nil
  end
  self._guide_conditions[guide_id] = nil
  self._pending_unregister_lookup[guide_id] = nil
  self:_CleanUpEmptyEvents()
end

function s_CSM_G_ConditionMgr:SetGuideEventComplete(guide_id, index_completed)
  if type(guide_id) ~= "number" then
    _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:SetGuideEventComplete failed: invalid guide_id[%s]", tostring(guide_id))
    return
  end
  local normalized = self:_NormalizeCompletedIndexSet(index_completed)
  local filtered = self:_FilterServerCompletedIndices(guide_id, normalized)
  local raw_indices = self:_FormatIndexSet(normalized)
  local server_indices = self:_FormatIndexSet(filtered)
  if raw_indices ~= server_indices then
    _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:SetGuideEventComplete drop Runtime: guide[%d] raw[%s] server[%s]", guide_id, raw_indices, server_indices)
  end
  self._event_complete_cache = self._event_complete_cache or {}
  self._event_complete_cache[guide_id] = filtered
  self:_ApplyCompletedIndicesToCondition(guide_id)
end

function s_CSM_G_ConditionMgr:ClearGuideEventComplete(guide_id)
  if not self._event_complete_cache then
    return
  end
  if nil == guide_id then
    self._event_complete_cache = {}
    return
  end
  self._event_complete_cache[guide_id] = nil
end

function s_CSM_G_ConditionMgr:HasRegisteredGuideCondition(guide_id)
  return self._guide_conditions ~= nil and self._guide_conditions[guide_id] ~= nil
end

function s_CSM_G_ConditionMgr:ReStartGuideCondition(guide_cfg)
  self:UnRegistGuideCondition(guide_cfg.ID)
  self:RegistGuideCondition(guide_cfg)
  self:ActivatePendingEvents()
end

function s_CSM_G_ConditionMgr:ActivatePendingEvents()
  if self._event_listening_paused then
    return
  end
  for event_type, _ in pairs(self._pending_active_events) do
    self:_ActivateEvent(event_type)
  end
  self._pending_active_events = {}
end

function s_CSM_G_ConditionMgr:PauseEventListening(reason)
  if not self:_TryBeginEventListeningOp("PauseEventListening", reason) then
    return
  end
  local ok, err = pcall(function()
    if not self:_IsValidEventListenPauseReason(reason) then
      _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:PauseEventListening failed: invalid reason[%s]", tostring(reason))
      return
    end
    if self._event_listen_pause_reasons[reason] then
      return
    end
    self._event_listen_pause_reasons[reason] = true
    if not self._event_listening_paused then
      self._event_listening_paused = true
      self:_DeactivateAllActiveEvents()
    end
    _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:PauseEventListening reason[%s] paused[%s]", reason, tostring(self._event_listening_paused))
  end)
  self:_EndEventListeningOp()
  if not ok then
    _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:PauseEventListening failed: %s", tostring(err))
  end
end

function s_CSM_G_ConditionMgr:ResumeEventListening(reason)
  if not self:_TryBeginEventListeningOp("ResumeEventListening", reason) then
    return
  end
  local ok, err = pcall(function()
    if not self:_IsValidEventListenPauseReason(reason) then
      _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:ResumeEventListening failed: invalid reason[%s]", tostring(reason))
      return
    end
    if not self._event_listen_pause_reasons[reason] then
      _SP.Logger.LogWarn("[Guide]s_CSM_G_ConditionMgr:ResumeEventListening ignored: reason[%s] is not paused", tostring(reason))
      return
    end
    self._event_listen_pause_reasons[reason] = nil
    if nil == next(self._event_listen_pause_reasons) then
      self._event_listening_paused = false
      self:_ActivateSubscribedEvents()
      self._pending_active_events = {}
    end
    _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:ResumeEventListening reason[%s] paused[%s]", reason, tostring(self._event_listening_paused))
  end)
  self:_EndEventListeningOp()
  if not ok then
    _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:ResumeEventListening failed: %s", tostring(err))
  end
end

function s_CSM_G_ConditionMgr:IsEventListeningPaused()
  return self._event_listening_paused == true
end

function s_CSM_G_ConditionMgr:_TryBeginEventListeningOp(api_name, reason)
  if self._event_listening_op_running then
    _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:%s rejected: pause/resume is already in progress, reason[%s]", api_name, tostring(reason))
    return false
  end
  self._event_listening_op_running = true
  return true
end

function s_CSM_G_ConditionMgr:_EndEventListeningOp()
  self._event_listening_op_running = false
end

function s_CSM_G_ConditionMgr:_IsValidEventListenPauseReason(reason)
  return type(reason) == "string" and "" ~= reason
end

function s_CSM_G_ConditionMgr:_DeactivateAllActiveEvents()
  for event_type, is_active in pairs(self.eventActiveStatus) do
    if is_active then
      self:_DeactivateEvent(event_type)
    end
  end
end

function s_CSM_G_ConditionMgr:_ActivateSubscribedEvents()
  local desired_events = {}
  for _, subscriptions in pairs(self._guide_event_subscriptions) do
    for _, subscription in pairs(subscriptions) do
      if subscription.EventType then
        desired_events[subscription.EventType] = true
      end
    end
  end
  for event_type, _ in pairs(desired_events) do
    self:_ActivateEvent(event_type)
  end
end

function s_CSM_G_ConditionMgr:_NormalizeConditionType(condition_type)
  if condition_type == ConditionType.AND then
    return ConditionType.AND
  end
  if ConditionType.ORDER and condition_type == ConditionType.ORDER then
    return ConditionType.ORDER
  end
  return ConditionType.OR
end

function s_CSM_G_ConditionMgr:_GenerateSubscriptionID(guide_id, condition_index)
  if math.type(guide_id) ~= "integer" or guide_id < 0 or guide_id > GUIDE_ID_MAX then
    _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:_GenerateSubscriptionID failed: invalid guide_id[%s]", tostring(guide_id))
    return nil
  end
  if math.type(condition_index) ~= "integer" or condition_index < 1 or condition_index > 3 then
    _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:_GenerateSubscriptionID failed: invalid condition_index[%s]", tostring(condition_index))
    return nil
  end
  if self._next_subscription_sequence >= SUBSCRIPTION_SEQUENCE_MAX then
    _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:_GenerateSubscriptionID failed: sequence overflow")
    return nil
  end
  self._next_subscription_sequence = self._next_subscription_sequence + 1
  return (guide_id & GUIDE_ID_MAX) << 32 | (self._next_subscription_sequence & SUBSCRIPTION_SEQUENCE_MAX) << 2 | condition_index & 3
end

function s_CSM_G_ConditionMgr:_Subscribe(guide_id, condition_index, event_type, params)
  if not event_type then
    return nil, nil
  end
  if not self.eventScriptPaths[event_type] then
    _SP.Logger.LogError("[Guide] s_CSM_G_ConditionMgr:_Subscribe failed: event_type %s is not register !", event_type)
    return nil, nil
  end
  if not self.eventScriptCache[event_type] then
    self:_LoadEventScript(event_type)
  end
  local subscription_id = self:_GenerateSubscriptionID(guide_id, condition_index)
  if not subscription_id then
    return nil, nil
  end
  local subscription = {
    GuideID = guide_id,
    ConditionIndex = condition_index,
    EventType = event_type,
    Params = params
  }
  self._guide_event_subscriptions[guide_id] = self._guide_event_subscriptions[guide_id] or {}
  self._guide_event_subscriptions[guide_id][subscription_id] = subscription
  self._subscription_lookup[subscription_id] = subscription
  self.eventScriptCache[event_type]:Subscribe(subscription_id, params)
  _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:_Subscribe: guide[%d] condition[%d] event[%d] subscription[%d] param[%s]", guide_id, condition_index, event_type, subscription_id, tostring(params))
  return subscription_id, self.eventScriptCache[event_type]
end

function s_CSM_G_ConditionMgr:_IsGuideConditionSatisfied(condition_state)
  if not condition_state or condition_state.TotalCount <= 0 then
    return false
  end
  if condition_state.ConditionType == ConditionType.AND or condition_state.ConditionType == ConditionType.ORDER then
    return condition_state.TriggeredCount >= condition_state.TotalCount
  end
  return condition_state.TriggeredCount > 0
end

function s_CSM_G_ConditionMgr:_OnEventTriggered(event_type, subscription_id)
  local subscription = self._subscription_lookup[subscription_id]
  if not subscription then
    _SP.Logger.LogWarn(string.format("[Guide]s_CSM_G_ConditionMgr:_OnEventTriggered ignored: unknown subscription[%d] event[%s]", subscription_id, tostring(event_type)))
    return
  end
  local guide_id = subscription.GuideID
  local condition_index = subscription.ConditionIndex
  _SP.Logger.LogWithGFrameNumber("[Guide]s_CSM_G_ConditionMgr:_OnEventTriggered: guide[%d] condition[%d] subscription[%d] event[%s] policy[%s]", guide_id, condition_index, subscription_id, event_type, self:_GetEventPersistencePolicyName(event_type))
  local guide_condition = self._guide_conditions[guide_id]
  if not guide_condition then
    return
  end
  if guide_condition.PendingUnregister then
    return
  end
  local condition_item = guide_condition.Conditions[condition_index]
  if not condition_item or condition_item.IsTriggered then
    return
  end
  condition_item.IsTriggered = true
  if guide_condition.ConditionType == ConditionType.ORDER then
    condition_item.SatisfySource = "callback"
  end
  guide_condition.TriggeredCount = guide_condition.TriggeredCount + 1
  if self:_IsServerPersistedEvent(condition_item.EventType) then
    self:_MarkConditionIndexCompleted(guide_id, condition_index)
    self:_TryReportEventComplete(guide_id)
  end
  if self:_IsGuideConditionSatisfied(guide_condition) then
    self:_StartGuideAndQueueUnregister(guide_id, guide_condition)
  elseif guide_condition.ConditionType == ConditionType.ORDER then
    _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:_OnEventTriggered queue order advance: guide[%d] condition[%d]", guide_id, condition_index)
    self:_QueueOrderAdvance(guide_id)
  end
end

function s_CSM_G_ConditionMgr:_StartGuideAndQueueUnregister(guide_id, condition_state)
  if not condition_state or condition_state.PendingUnregister then
    return
  end
  condition_state.PendingUnregister = true
  self.ParentSubModule:StartGuide(guide_id)
  self:_QueueGuideConditionUnregister(guide_id)
end

function s_CSM_G_ConditionMgr:_NormalizeCompletedIndexSet(index_completed)
  local completed_indices = {}
  if not index_completed then
    return completed_indices
  end
  for _, index in pairs(index_completed) do
    local condition_index = tonumber(index)
    if condition_index then
      condition_index = math.floor(condition_index)
      if condition_index >= 1 and condition_index <= 3 then
        completed_indices[condition_index] = true
      else
        _SP.Logger.LogWarn("[Guide]s_CSM_G_ConditionMgr:_NormalizeCompletedIndexSet ignore invalid index[%s]", tostring(index))
      end
    end
  end
  return completed_indices
end

function s_CSM_G_ConditionMgr:_MarkConditionIndexCompleted(guide_id, condition_index)
  self._event_complete_cache = self._event_complete_cache or {}
  self._event_complete_cache[guide_id] = self._event_complete_cache[guide_id] or {}
  self._event_complete_cache[guide_id][condition_index] = true
end

function s_CSM_G_ConditionMgr:_IsServerPersistedEvent(event_type)
  if nil == event_type then
    return false
  end
  local config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local policy_enum = config and config.ConditionPersistencePolicy
  local policy_map = config and config.EventPersistencePolicy
  if not policy_enum or not policy_map then
    return false
  end
  return policy_map[event_type] == policy_enum.Server
end

function s_CSM_G_ConditionMgr:_GetEventPersistencePolicyName(event_type)
  if self:_IsServerPersistedEvent(event_type) then
    return "Server"
  end
  return "Runtime"
end

function s_CSM_G_ConditionMgr:_FormatIndexSet(index_set)
  local indices = {}
  if index_set then
    for index, completed in pairs(index_set) do
      if completed then
        indices[#indices + 1] = index
      end
    end
    table.sort(indices)
  end
  return table.concat(indices, ",")
end

function s_CSM_G_ConditionMgr:_FilterServerCompletedIndices(guide_id, completed_indices)
  local filtered = {}
  if not completed_indices then
    return filtered
  end
  local guide_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  if not guide_cfg then
    _SP.Logger.LogWarn("[Guide]s_CSM_G_ConditionMgr:_FilterServerCompletedIndices skip: guide_cfg not found [%s]", tostring(guide_id))
    return filtered
  end
  for index, completed in pairs(completed_indices) do
    if completed then
      local event_type = guide_cfg[string.format("EventType%d", index)]
      if self:_IsServerPersistedEvent(event_type) then
        filtered[index] = true
      end
    end
  end
  return filtered
end

function s_CSM_G_ConditionMgr:_ApplyCompletedIndicesToCondition(guide_id)
  local condition_state = self._guide_conditions[guide_id]
  local completed_indices = self._event_complete_cache and self._event_complete_cache[guide_id]
  if not (condition_state and completed_indices) or condition_state.PendingUnregister then
    return
  end
  if condition_state.ConditionType == ConditionType.ORDER then
    self:_RecomputeOrderSatisfaction(guide_id, condition_state)
    local satisfied = self:_IsGuideConditionSatisfied(condition_state)
    _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:_ApplyCompletedIndicesToCondition order: guide[%d] progress[%d/%d] action[%s]", guide_id, condition_state.TriggeredCount, condition_state.TotalCount, satisfied and "start" or "queue")
    if satisfied then
      self:_StartGuideAndQueueUnregister(guide_id, condition_state)
    else
      self:_QueueOrderAdvance(guide_id)
    end
    return
  end
  for index, _ in pairs(completed_indices) do
    local condition_item = condition_state.Conditions[index]
    if condition_item and not condition_item.IsTriggered and self:_IsServerPersistedEvent(condition_item.EventType) then
      condition_item.IsTriggered = true
      condition_state.TriggeredCount = condition_state.TriggeredCount + 1
      self:_UnSubscribeConditionItem(guide_id, condition_item)
    end
  end
  if self:_IsGuideConditionSatisfied(condition_state) then
    self:_StartGuideAndQueueUnregister(guide_id, condition_state)
  end
end

function s_CSM_G_ConditionMgr:_UnSubscribeConditionItem(guide_id, condition_item)
  local subscription_id = condition_item and condition_item.SubscriptionID
  if not subscription_id then
    return
  end
  local event_script = self.eventScriptCache[condition_item.EventType]
  if event_script and event_script.UnSubscribe then
    event_script:UnSubscribe(subscription_id)
  end
  local guide_subscriptions = self._guide_event_subscriptions[guide_id]
  if guide_subscriptions then
    guide_subscriptions[subscription_id] = nil
    if nil == next(guide_subscriptions) then
      self._guide_event_subscriptions[guide_id] = nil
    end
  end
  self._subscription_lookup[subscription_id] = nil
  condition_item.SubscriptionID = nil
end

function s_CSM_G_ConditionMgr:_CollectTriggeredIndices(guide_id)
  local indices = {}
  local condition_state = self._guide_conditions[guide_id]
  if condition_state then
    for index, condition_item in pairs(condition_state.Conditions) do
      if condition_item.IsTriggered and self:_IsServerPersistedEvent(condition_item.EventType) then
        indices[#indices + 1] = index
      end
    end
  else
    local completed_indices = self:_FilterServerCompletedIndices(guide_id, self._event_complete_cache and self._event_complete_cache[guide_id])
    for index, _ in pairs(completed_indices) do
      indices[#indices + 1] = index
    end
  end
  table.sort(indices)
  return indices
end

function s_CSM_G_ConditionMgr:_IsSaveLocalGuide(guide_id)
  local guide_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GuidePlatformTable, guide_id)
  return guide_cfg and 1 == guide_cfg.IsSaveLocal
end

function s_CSM_G_ConditionMgr:_TryReportEventComplete(guide_id)
  if self:_IsSaveLocalGuide(guide_id) then
    return
  end
  local network = self:GetSubModuleOtherSystem("NetWork")
  if not network or not network.ReqGuideEventModify then
    return
  end
  local index_completed = self:_CollectTriggeredIndices(guide_id)
  if 0 == #index_completed then
    return
  end
  network:ReqGuideEventModify(guide_id, index_completed)
end

function s_CSM_G_ConditionMgr:_QueueGuideConditionUnregister(guide_id)
  if self._pending_unregister_lookup[guide_id] then
    return
  end
  self._pending_unregister_lookup[guide_id] = true
  self._pending_unregister_guides[#self._pending_unregister_guides + 1] = guide_id
end

function s_CSM_G_ConditionMgr:_FlushPendingUnregisterGuides()
  if 0 == #self._pending_unregister_guides then
    return
  end
  local pending_unregister_guides = self._pending_unregister_guides
  self._pending_unregister_guides = {}
  for i = 1, #pending_unregister_guides do
    self:UnRegistGuideCondition(pending_unregister_guides[i])
  end
end

function s_CSM_G_ConditionMgr:_RegistOrderGuideCondition(guide_cfg, condition_state, configured_conditions, completed_indices)
  local subscribed_frontier = false
  for i = 1, #configured_conditions do
    local configured = configured_conditions[i]
    local condition_index = configured.Index
    local source = self:_ResolveConfiguredOrderSource(configured_conditions, i, completed_indices)
    condition_state.TotalCount = condition_state.TotalCount + 1
    if source then
      condition_state.TriggeredCount = condition_state.TriggeredCount + 1
      condition_state.Conditions[condition_index] = {
        SubscriptionID = nil,
        EventType = configured.EventType,
        Params = configured.Params,
        IsTriggered = true,
        SatisfySource = source,
        SubscribeFailed = false
      }
      _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:_RegistOrderGuideCondition satisfied: guide[%d] condition[%d] event[%s] source[%s]", guide_cfg.ID, condition_index, tostring(configured.EventType), source)
    elseif not subscribed_frontier then
      subscribed_frontier = true
      local subscription_id, script_obj = self:_Subscribe(guide_cfg.ID, condition_index, configured.EventType, configured.Params)
      if subscription_id and script_obj then
        condition_state.Conditions[condition_index] = {
          SubscriptionID = subscription_id,
          EventType = configured.EventType,
          Params = configured.Params,
          IsTriggered = false,
          SatisfySource = nil,
          SubscribeFailed = false
        }
        self._pending_active_events[configured.EventType] = true
      else
        condition_state.Conditions[condition_index] = {
          SubscriptionID = nil,
          EventType = configured.EventType,
          Params = configured.Params,
          IsTriggered = false,
          SatisfySource = nil,
          SubscribeFailed = true
        }
        _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:_RegistOrderGuideCondition subscribe failed, stop: guide[%d] condition[%d] event[%s]", guide_cfg.ID, condition_index, tostring(configured.EventType))
      end
    else
      condition_state.Conditions[condition_index] = {
        SubscriptionID = nil,
        EventType = configured.EventType,
        Params = configured.Params,
        IsTriggered = false,
        SatisfySource = nil,
        SubscribeFailed = false
      }
    end
  end
  if condition_state.TotalCount > 0 then
    self._guide_conditions[guide_cfg.ID] = condition_state
    if self:_IsGuideConditionSatisfied(condition_state) then
      self:_StartGuideAndQueueUnregister(guide_cfg.ID, condition_state)
    end
  end
end

function s_CSM_G_ConditionMgr:_ResolveConfiguredOrderSource(configured_conditions, position, completed_indices)
  local configured = configured_conditions[position]
  if completed_indices[configured.Index] and self:_IsServerPersistedEvent(configured.EventType) then
    return "server"
  end
  if self:_IsServerPersistedEvent(configured.EventType) then
    return nil
  end
  for later_position = position + 1, #configured_conditions do
    local later = configured_conditions[later_position]
    if completed_indices[later.Index] and self:_IsServerPersistedEvent(later.EventType) then
      return "implied"
    end
  end
  return nil
end

function s_CSM_G_ConditionMgr:_SortedConditionIndices(condition_state)
  local indices = {}
  for index in pairs(condition_state.Conditions or {}) do
    indices[#indices + 1] = index
  end
  table.sort(indices)
  return indices
end

function s_CSM_G_ConditionMgr:_RecomputeOrderSatisfaction(guide_id, condition_state)
  local completed_indices = self._event_complete_cache and self._event_complete_cache[guide_id] or {}
  local indices = self:_SortedConditionIndices(condition_state)
  local triggered_count = 0
  for position, index in ipairs(indices) do
    local condition_item = condition_state.Conditions[index]
    if condition_item.SatisfySource == "callback" then
      condition_item.IsTriggered = true
      triggered_count = triggered_count + 1
    else
      local source
      if completed_indices[index] and self:_IsServerPersistedEvent(condition_item.EventType) then
        source = "server"
      elseif not self:_IsServerPersistedEvent(condition_item.EventType) then
        for later_position = position + 1, #indices do
          local later_index = indices[later_position]
          local later_item = condition_state.Conditions[later_index]
          if completed_indices[later_index] and self:_IsServerPersistedEvent(later_item.EventType) then
            source = "implied"
            break
          end
        end
      end
      if source then
        condition_item.IsTriggered = true
        condition_item.SatisfySource = source
        condition_item.SubscribeFailed = false
        triggered_count = triggered_count + 1
      else
        condition_item.IsTriggered = false
        condition_item.SatisfySource = nil
      end
    end
  end
  condition_state.TriggeredCount = triggered_count
end

function s_CSM_G_ConditionMgr:_QueueOrderAdvance(guide_id)
  self._pending_order_advances = self._pending_order_advances or {}
  self._pending_order_advance_lookup = self._pending_order_advance_lookup or {}
  if self._pending_order_advance_lookup[guide_id] then
    return
  end
  self._pending_order_advance_lookup[guide_id] = true
  self._pending_order_advances[#self._pending_order_advances + 1] = guide_id
  _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:_QueueOrderAdvance queued: guide[%d]", guide_id)
end

function s_CSM_G_ConditionMgr:_FlushPendingOrderAdvances()
  if not self._pending_order_advances or 0 == #self._pending_order_advances then
    return
  end
  local pending_advances = self._pending_order_advances
  self._pending_order_advances = {}
  self._pending_order_advance_lookup = {}
  for i = 1, #pending_advances do
    self:_AdvanceOrderGuide(pending_advances[i])
  end
end

function s_CSM_G_ConditionMgr:_AdvanceOrderGuide(guide_id)
  local condition_state = self._guide_conditions[guide_id]
  if not condition_state or condition_state.PendingUnregister or condition_state.ConditionType ~= ConditionType.ORDER then
    return
  end
  self:_RecomputeOrderSatisfaction(guide_id, condition_state)
  for _, condition_item in pairs(condition_state.Conditions) do
    if condition_item.IsTriggered and condition_item.SubscriptionID then
      self:_UnSubscribeConditionItem(guide_id, condition_item)
    end
  end
  self:_CleanUpEmptyEvents()
  if self:_IsGuideConditionSatisfied(condition_state) then
    self:_StartGuideAndQueueUnregister(guide_id, condition_state)
    return
  end
  local frontier_index, frontier
  local indices = self:_SortedConditionIndices(condition_state)
  for i = 1, #indices do
    local condition_item = condition_state.Conditions[indices[i]]
    if not condition_item.IsTriggered then
      frontier_index = indices[i]
      frontier = condition_item
      break
    end
  end
  if not frontier then
    return
  end
  if frontier.SubscriptionID then
    self:_ActivateEvent(frontier.EventType)
    return
  end
  if frontier.SubscribeFailed then
    _SP.Logger.LogWarn("[Guide]s_CSM_G_ConditionMgr:_AdvanceOrderGuide stop: guide[%d] condition[%d] event[%s] subscribe already failed", guide_id, frontier_index, tostring(frontier.EventType))
    return
  end
  local subscription_id, script_obj = self:_Subscribe(guide_id, frontier_index, frontier.EventType, frontier.Params)
  if not subscription_id or not script_obj then
    frontier.SubscribeFailed = true
    _SP.Logger.LogError("[Guide]s_CSM_G_ConditionMgr:_AdvanceOrderGuide subscribe failed, stop: guide[%d] condition[%d] event[%s]", guide_id, frontier_index, tostring(frontier.EventType))
    return
  end
  frontier.SubscriptionID = subscription_id
  frontier.SubscribeFailed = false
  _SP.Logger.LogFormat("[Guide]s_CSM_G_ConditionMgr:_AdvanceOrderGuide frontier: guide[%d] condition[%d] event[%s]", guide_id, frontier_index, tostring(frontier.EventType))
  self:_ActivateEvent(frontier.EventType)
end

function s_CSM_G_ConditionMgr:_CleanUpEmptyEvents()
  local activated_events = {}
  for _, subscriptions in pairs(self._guide_event_subscriptions) do
    for _, subscription in pairs(subscriptions) do
      activated_events[subscription.EventType] = true
    end
  end
  for event_type, _ in pairs(self.eventScriptPaths) do
    if not activated_events[event_type] then
      self:_DeactivateEvent(event_type)
    end
  end
end

function s_CSM_G_ConditionMgr:_LoadEventScript(event_type)
  local SubmoduleConfig = self.ParentSubModule.SubModuleConfig
  if self:RegisterEventScript(event_type, SubmoduleConfig.EventScriptPaths[event_type]) then
    self.eventScriptCache[event_type] = self.eventScriptPaths[event_type].New(self, event_type)
    self.eventScriptCache[event_type]:RegisterEventTriggerDelegate(self, self._OnEventTriggered)
  end
end

function s_CSM_G_ConditionMgr:_ActivateEvent(event_type)
  if self._event_listening_paused then
    if event_type then
      self._pending_active_events[event_type] = true
    end
    return false
  end
  if not self.eventScriptCache[event_type] then
    return false
  end
  if self.eventActiveStatus[event_type] then
    return true
  end
  self.eventScriptCache[event_type]:OnActivate()
  self.eventActiveStatus[event_type] = true
end

function s_CSM_G_ConditionMgr:_DeactivateEvent(event_type)
  if not self.eventScriptCache[event_type] then
    return false
  end
  if not self.eventActiveStatus[event_type] then
    return true
  end
  self.eventScriptCache[event_type]:OnDeactivate()
  self.eventActiveStatus[event_type] = false
end

return s_CSM_G_ConditionMgr

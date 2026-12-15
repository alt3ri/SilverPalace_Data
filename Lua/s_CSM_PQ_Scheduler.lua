local s_CSM_PQ_Scheduler = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local PopupQueueLevel, LevelCInterceptResult
local DeferredRetryIntervalSeconds = 1.0
local SortedPopupQueue = {}
SortedPopupQueue.__index = SortedPopupQueue

function SortedPopupQueue.new()
  local self = setmetatable({}, SortedPopupQueue)
  self._items = {}
  return self
end

function SortedPopupQueue:Enqueue(req)
  local items = self._items
  local insertPos = #items + 1
  for i = 1, #items do
    local cur = items[i]
    if req.Order < cur.Order or req.Order == cur.Order and req.SeqId < cur.SeqId then
      insertPos = i
      break
    end
  end
  table.insert(items, insertPos, req)
end

function SortedPopupQueue:Dequeue()
  return table.remove(self._items, 1)
end

function SortedPopupQueue:Peek()
  return self._items[1]
end

function SortedPopupQueue:IsEmpty()
  return 0 == #self._items
end

function SortedPopupQueue:Length()
  return #self._items
end

function SortedPopupQueue:Clear()
  self._items = {}
end

function SortedPopupQueue:RemoveByOrderKey(orderKey)
  local items = self._items
  local removed = {}
  local writeIndex = 1
  local itemCount = #items
  for readIndex = 1, itemCount do
    local req = items[readIndex]
    if req.OrderKey == orderKey then
      removed[#removed + 1] = req
    else
      items[writeIndex] = req
      writeIndex = writeIndex + 1
    end
  end
  for index = writeIndex, itemCount do
    items[index] = nil
  end
  return removed
end

function SortedPopupQueue:Iter()
  return ipairs(self._items)
end

function SortedPopupQueue:Dump()
  local parts = {}
  for i, req in ipairs(self._items) do
    parts[#parts + 1] = string.format("[%d](Order=%d,OrderKey=%s,SeqId=%d,Type=%s,Sub=%s)", i, req.Order, tostring(req.OrderKey), req.SeqId, tostring(req.PopupType), tostring(req.SubType))
  end
  if 0 == #parts then
    return "<empty>"
  end
  return table.concat(parts, ", ")
end

function s_CSM_PQ_Scheduler:OnConstruct()
  PopupQueueLevel = self.SubModuleConfig.PopupQueueLevel
  LevelCInterceptResult = self.SubModuleConfig.LevelCInterceptResult
  self.FullScreenQueue = SortedPopupQueue.new()
  self.LevelAQueue = SortedPopupQueue.new()
  self.LevelBQueue = SortedPopupQueue.new()
  self.LevelCQueue = SortedPopupQueue.new()
  self.BlockedEnqueueOrderKeyReasons = {}
  self.bFullScreenActive = false
  self.ActiveFullScreen = nil
  self.ActiveA = nil
  self.ActiveB = nil
  self.SuspendedA = nil
  self.SuspendedB = nil
  self.FailedThisFrame = {}
  self.DeferredRetryThisFrame = {}
  self.DeferredRetryCount = {}
  self.DeferredRetryDelay = {}
  self.bInFullScreenChain = false
  self.FullScreenChainMaxPerFrame = 32
  self.FullScreenChainCountThisFrame = 0
  self.NextSeqIdValue = 1
  self.ForcePauseReasons = {}
  self.ForcePauseCount = 0
  self.PreCheckBlockedConsumers = {}
  self.LevelCInterceptors = {}
  self._LevelCInterceptorSeq = 0
  self.ActiveFullScreenElapsed = 0
  self.ActiveAElapsed = 0
  self.ActiveBElapsed = 0
  self.ActiveFullScreenTimeoutFired = false
  self.ActiveATimeoutFired = false
  self.ActiveBTimeoutFired = false
end

function s_CSM_PQ_Scheduler:OnInitialize()
end

function s_CSM_PQ_Scheduler:OnUnInitialize()
  self:ClearAll()
  self.BlockedEnqueueOrderKeyReasons = {}
end

function s_CSM_PQ_Scheduler:NextSeqId()
  local id = self.NextSeqIdValue
  self.NextSeqIdValue = id + 1
  return id
end

function s_CSM_PQ_Scheduler:Enqueue(req)
  if not req or not req.Level then
    _SP.Logger.LogError("[PopupQueue] Scheduler:Enqueue - req or req.Level is nil")
    return
  end
  if not req.Consumer then
    _SP.Logger.LogError("[PopupQueue] Scheduler:Enqueue - Consumer is required, level=%s, popupType=%s", tostring(req.Level), tostring(req.PopupType))
    return
  end
  req.SeqId = self:NextSeqId()
  req.Order = req.Order or self.SubModuleConfig.DefaultOrder
  local queue = self:_GetQueueByLevel(req.Level)
  if not queue then
    _SP.Logger.LogError("[PopupQueue] Scheduler:Enqueue - invalid level: %s", tostring(req.Level))
    return
  end
  queue:Enqueue(req)
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] Enqueue: Level=%s, Order=%d, OrderKey=%s, PopupType=%s, SubType=%s, SeqId=%d, QueueLen=%d", tostring(req.Level), req.Order, tostring(req.OrderKey), tostring(req.PopupType), tostring(req.SubType), req.SeqId, queue:Length())
  if req.Level == PopupQueueLevel.FullScreen and self.PreCheckBlockedConsumers[req.Consumer] then
    self.PreCheckBlockedConsumers[req.Consumer] = nil
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] PreCheck RESUMED on Enqueue: Consumer=%s", tostring(req.Consumer))
  end
end

function s_CSM_PQ_Scheduler:_GetQueueByLevel(level)
  if level == PopupQueueLevel.FullScreen then
    return self.FullScreenQueue
  end
  if level == PopupQueueLevel.LevelA then
    return self.LevelAQueue
  end
  if level == PopupQueueLevel.LevelB then
    return self.LevelBQueue
  end
  if level == PopupQueueLevel.LevelC then
    return self.LevelCQueue
  end
  return nil
end

function s_CSM_PQ_Scheduler:MergeQueueData(req)
  if not req or not req.Level then
    _SP.Logger.LogError("[PopupQueue] Scheduler:MergeQueueData - req or req.Level is nil")
    return
  end
  if not req.Consumer then
    _SP.Logger.LogError("[PopupQueue] Scheduler:MergeQueueData - Consumer is required, level=%s, popupType=%s", tostring(req.Level), tostring(req.PopupType))
    return
  end
  local queue = self:_GetQueueByLevel(req.Level)
  if not queue then
    _SP.Logger.LogError("[PopupQueue] Scheduler:MergeQueueData - invalid level: %s", tostring(req.Level))
    return
  end
  local mergeRet = false
  for index, q_req in queue:Iter() do
    if q_req.Level == req.Level and q_req.Order == req.Order and q_req.OrderKey == req.OrderKey and q_req.PopupType == req.PopupType and q_req.Consumer and q_req.Consumer.OnPopupMergeData then
      mergeRet = q_req.Consumer:OnPopupMergeData(q_req.PopupType, q_req.ShowData, req.ShowData)
    end
  end
  if not mergeRet then
    self:Enqueue(req)
  end
end

function s_CSM_PQ_Scheduler:IsEnqueueOrderKeyBlocked(orderKey)
  if nil == orderKey then
    return false
  end
  local reasons = self.BlockedEnqueueOrderKeyReasons[orderKey]
  if not reasons then
    return false
  end
  local reasonList = {}
  for reason, bBlocked in pairs(reasons) do
    if bBlocked then
      reasonList[#reasonList + 1] = reason
    end
  end
  if 0 == #reasonList then
    return false
  end
  table.sort(reasonList)
  return true, table.concat(reasonList, ",")
end

function s_CSM_PQ_Scheduler:_RemoveQueuedByOrderKey(orderKey)
  local removedCount = 0
  for level = PopupQueueLevel.FullScreen, PopupQueueLevel.LevelC do
    local queue = self:_GetQueueByLevel(level)
    if queue then
      local removed = queue:RemoveByOrderKey(orderKey)
      removedCount = removedCount + #removed
      for _, req in ipairs(removed) do
        self.DeferredRetryThisFrame[req] = nil
        self.DeferredRetryCount[req] = nil
        self.DeferredRetryDelay[req] = nil
        self.FailedThisFrame[req.SeqId] = nil
      end
    else
      _SP.Logger.LogError("[PopupQueue] _RemoveQueuedByOrderKey: queue is nil, level=%s", tostring(level))
    end
  end
  return removedCount
end

function s_CSM_PQ_Scheduler:_FinishActiveByOrderKey(orderKey)
  local fields = {
    "SuspendedA",
    "SuspendedB",
    "ActiveA",
    "ActiveB",
    "ActiveFullScreen"
  }
  local handled = {}
  local success, finishedCount = true, 0
  for _, field in ipairs(fields) do
    local req = self[field]
    if req and req.OrderKey == orderKey and not handled[req] then
      handled[req] = true
      local consumer = req.Consumer
      if not consumer or type(consumer.OnPopupFinishEarly) ~= "function" then
        _SP.Logger.LogError("[PopupQueue] FinishEarly: Consumer missing OnPopupFinishEarly, orderKey=%s, SeqId=%s", orderKey, tostring(req.SeqId))
        success = false
      else
        local ok, result = pcall(consumer.OnPopupFinishEarly, consumer, req)
        local stillActive = false
        for _, activeField in ipairs(fields) do
          if self[activeField] == req then
            stillActive = true
            break
          end
        end
        if not ok or false == result or stillActive then
          _SP.Logger.LogError("[PopupQueue] FinishEarly failed: orderKey=%s, SeqId=%s, stillActive=%s, result=%s", orderKey, tostring(req.SeqId), tostring(stillActive), tostring(result))
          success = false
        else
          finishedCount = finishedCount + 1
          _SP.Logger.LogWithGFrameNumber("[PopupQueue] FinishEarly: orderKey=%s, SeqId=%s, slot=%s", orderKey, tostring(req.SeqId), field)
        end
      end
    end
  end
  return success, finishedCount
end

function s_CSM_PQ_Scheduler:BlockEnqueueOrderKey(orderKey, reason)
  if type(orderKey) ~= "string" or "" == orderKey or type(reason) ~= "string" or "" == reason then
    _SP.Logger.LogError("[PopupQueue] BlockEnqueueOrderKey: invalid orderKey or reason")
    return false
  end
  local reasons = self.BlockedEnqueueOrderKeyReasons[orderKey]
  if not reasons then
    reasons = {}
    self.BlockedEnqueueOrderKeyReasons[orderKey] = reasons
  end
  reasons[reason] = true
  local removedCount = self:_RemoveQueuedByOrderKey(orderKey)
  local success, finishedCount = self:_FinishActiveByOrderKey(orderKey)
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] BlockEnqueueOrderKey: orderKey=%s, reason=%s, removedCount=%d, finishedCount=%d, success=%s", orderKey, reason, removedCount, finishedCount, tostring(success))
  return success
end

function s_CSM_PQ_Scheduler:UnblockEnqueueOrderKey(orderKey, reason)
  if type(orderKey) ~= "string" or "" == orderKey or type(reason) ~= "string" or "" == reason then
    _SP.Logger.LogError("[PopupQueue] UnblockEnqueueOrderKey: invalid orderKey or reason")
    return false
  end
  local reasons = self.BlockedEnqueueOrderKeyReasons[orderKey]
  if not reasons then
    return true
  end
  reasons[reason] = nil
  if nil == next(reasons) then
    self.BlockedEnqueueOrderKeyReasons[orderKey] = nil
  end
  local bStillBlocked, remainingReasons = self:IsEnqueueOrderKeyBlocked(orderKey)
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] UnblockEnqueueOrderKey: orderKey=%s, reason=%s, stillBlocked=%s, remainingReasons=%s", orderKey, reason, tostring(bStillBlocked), remainingReasons or "")
  return true
end

function s_CSM_PQ_Scheduler:OnCoreTick(dt)
  self.FailedThisFrame = {}
  self.DeferredRetryThisFrame = {}
  self.FullScreenChainCountThisFrame = 0
  for req, remainingSeconds in pairs(self.DeferredRetryDelay) do
    remainingSeconds = remainingSeconds - dt
    if remainingSeconds <= 0 then
      self.DeferredRetryDelay[req] = nil
    else
      self.DeferredRetryDelay[req] = remainingSeconds
    end
  end
  if self.ForcePauseCount > 0 then
    return
  end
  if self.bFullScreenActive and not self.ActiveFullScreen and self.FullScreenQueue:IsEmpty() then
    self.bFullScreenActive = false
    self:ResumeSuspendedAB()
  end
  self:TryConsumeFullScreen()
  self:_TickConsumeTimeout(dt)
  if self.bFullScreenActive then
    return
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Normal then
    self:TryConsumeSerial(PopupQueueLevel.LevelA)
  end
  self:TryConsumeSerial(PopupQueueLevel.LevelB)
  self:DrainLevelC()
end

function s_CSM_PQ_Scheduler:TryConsumeFullScreen()
  if self.ActiveFullScreen then
    return false
  end
  if self.FullScreenQueue:IsEmpty() then
    return false
  end
  if self.bInFullScreenChain then
    return
  end
  self.bInFullScreenChain = true
  local ok, err = pcall(self._RunFullScreenChainLoop, self)
  self.bInFullScreenChain = false
  if not ok then
    _SP.Logger.LogError("[PopupQueue] TryConsumeFullScreen chain crashed: %s", tostring(err))
  end
end

function s_CSM_PQ_Scheduler:_RunFullScreenChainLoop()
  while true do
    if self.FullScreenChainCountThisFrame >= self.FullScreenChainMaxPerFrame then
      _SP.Logger.LogWarn("[PopupQueue] Chain loop hit FullScreenChainMaxPerFrame=%d, break to next frame", self.FullScreenChainMaxPerFrame)
      return
    end
    if not self:_ConsumeOneFullScreen() then
      return
    end
    self.FullScreenChainCountThisFrame = self.FullScreenChainCountThisFrame + 1
  end
end

function s_CSM_PQ_Scheduler:_ConsumeOneFullScreen()
  if self.ActiveFullScreen then
    return false
  end
  if self.FullScreenQueue:IsEmpty() then
    return false
  end
  local items = self.FullScreenQueue._items
  local pickIndex
  for i = 1, #items do
    local req = items[i]
    if not self.DeferredRetryThisFrame[req] and not self.DeferredRetryDelay[req] and not self:_IsPreCheckPaused(req.Consumer, req) then
      pickIndex = i
      break
    end
  end
  if not pickIndex then
    return false
  end
  self:SuspendActiveAB()
  local item = table.remove(items, pickIndex)
  self.ActiveFullScreen = item
  self.bFullScreenActive = true
  self.ActiveFullScreenElapsed = 0
  self.ActiveFullScreenTimeoutFired = false
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] Consume: Level=FullScreen, PopupType=%s, SeqId=%d, Consumer=%s, pickIndex=%d", tostring(item.PopupType), item.SeqId, tostring(item.Consumer), pickIndex)
  if item.Consumer.OnPopupConsume then
    item.Consumer:OnPopupConsume(item)
  else
    _SP.Logger.LogError("[PopupQueue] Consume: Consumer missing OnPopupConsume, type=%s", tostring(item.PopupType))
  end
  return true
end

function s_CSM_PQ_Scheduler:_IsPreCheckPaused(consumer, req)
  if not consumer or not consumer.OnPopupConsumePreCheck then
    return false
  end
  if self.PreCheckBlockedConsumers[consumer] then
    return true
  end
  local ok = consumer:OnPopupConsumePreCheck(req)
  if ok then
    return false
  end
  self.PreCheckBlockedConsumers[consumer] = true
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] PreCheck BLOCKED: PopupType=%s, SeqId=%d, Consumer=%s (waiting NotifyConsumerReady)", tostring(req.PopupType), req.SeqId, tostring(consumer))
  return true
end

function s_CSM_PQ_Scheduler:NotifyConsumerReady(consumer)
  if not consumer then
    return
  end
  if not self.PreCheckBlockedConsumers[consumer] then
    return
  end
  self.PreCheckBlockedConsumers[consumer] = nil
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] PreCheck RESUMED: Consumer=%s ready", tostring(consumer))
end

function s_CSM_PQ_Scheduler:TryConsumeSerial(level)
  local queue, activeField
  if level == PopupQueueLevel.LevelA then
    queue, activeField = self.LevelAQueue, "ActiveA"
  elseif level == PopupQueueLevel.LevelB then
    queue, activeField = self.LevelBQueue, "ActiveB"
  else
    return
  end
  if self[activeField] then
    return
  end
  if queue:IsEmpty() then
    return
  end
  local item = queue:Dequeue()
  self[activeField] = item
  if level == PopupQueueLevel.LevelA then
    self.ActiveAElapsed = 0
    self.ActiveATimeoutFired = false
  elseif level == PopupQueueLevel.LevelB then
    self.ActiveBElapsed = 0
    self.ActiveBTimeoutFired = false
  end
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] Consume: Level=%s, PopupType=%s, SeqId=%d, Consumer=%s", tostring(level), tostring(item.PopupType), item.SeqId, tostring(item.Consumer))
  if item.Consumer.OnPopupConsume then
    item.Consumer:OnPopupConsume(item)
  else
    _SP.Logger.LogError("[PopupQueue] Consume: Consumer missing OnPopupConsume, type=%s", tostring(item.PopupType))
  end
end

function s_CSM_PQ_Scheduler:_GetSortedLevelCInterceptors()
  local arr = {}
  for _, entry in pairs(self.LevelCInterceptors) do
    arr[#arr + 1] = entry
  end
  table.sort(arr, function(a, b)
    if a.Priority ~= b.Priority then
      return a.Priority < b.Priority
    end
    return a.RegisterSeq > b.RegisterSeq
  end)
  return arr
end

function s_CSM_PQ_Scheduler:RegisterLevelCInterceptor(token, consumer, priority, predicate)
  if type(token) ~= "string" or "" == token then
    _SP.Logger.LogError("[PopupQueue][LevelC] Register rejected: invalid token (type=%s)", type(token))
    return nil
  end
  if type(consumer) ~= "table" or type(consumer.OnLevelCIntercept) ~= "function" then
    _SP.Logger.LogError("[PopupQueue][LevelC] Register rejected: consumer missing OnLevelCIntercept, token=%s", token)
    return nil
  end
  if type(priority) ~= "number" then
    _SP.Logger.LogError("[PopupQueue][LevelC] Register rejected: invalid priority (type=%s), token=%s", type(priority), token)
    return nil
  end
  if type(predicate) ~= "function" then
    _SP.Logger.LogError("[PopupQueue][LevelC] Register rejected: invalid predicate (type=%s), token=%s", type(predicate), token)
    return nil
  end
  local existing = self.LevelCInterceptors[token]
  if existing then
    _SP.Logger.LogError("[PopupQueue][LevelC] Interceptor DUPLICATE TOKEN rejected: token=%s (existing priority=%d)", token, existing.Priority)
    return nil
  end
  self._LevelCInterceptorSeq = self._LevelCInterceptorSeq + 1
  local entry = {
    Token = token,
    Consumer = consumer,
    Priority = priority,
    Predicate = predicate,
    RegisterSeq = self._LevelCInterceptorSeq
  }
  self.LevelCInterceptors[token] = entry
  local total = 0
  for _ in pairs(self.LevelCInterceptors) do
    total = total + 1
  end
  _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC] Interceptor REGISTER: token=%s, priority=%d, registerSeq=%d, totalCount=%d", token, priority, entry.RegisterSeq, total)
  return token
end

function s_CSM_PQ_Scheduler:UnregisterLevelCInterceptor(token)
  if type(token) ~= "string" or "" == token then
    _SP.Logger.LogWarn("[PopupQueue][LevelC] Unregister ignored: invalid token (type=%s)", type(token))
    return
  end
  if not self.LevelCInterceptors[token] then
    _SP.Logger.LogWarn("[PopupQueue][LevelC] Unregister ignored: token=%s not found", token)
    return
  end
  self.LevelCInterceptors[token] = nil
  local remaining = 0
  for _ in pairs(self.LevelCInterceptors) do
    remaining = remaining + 1
  end
  _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC] Interceptor UNREGISTER: token=%s, remainingCount=%d", token, remaining)
end

function s_CSM_PQ_Scheduler:_RouteLevelCItem(item, sortedChain)
  for _, entry in ipairs(sortedChain) do
    local predicateOk, predicateResult = pcall(entry.Predicate, item)
    if not predicateOk then
      _SP.Logger.LogError("[PopupQueue][LevelC] Interceptor token=%s predicate threw: %s \226\134\146 auto-unregister", entry.Token, tostring(predicateResult))
      self.LevelCInterceptors[entry.Token] = nil
    elseif predicateResult then
      _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC]   \226\134\146 Interceptor token=%s predicate=true, calling OnLevelCIntercept", entry.Token)
      local ok, result = pcall(entry.Consumer.OnLevelCIntercept, entry.Consumer, item)
      if not ok then
        _SP.Logger.LogError("[PopupQueue][LevelC] Interceptor token=%s threw: %s \226\134\146 auto-unregister", entry.Token, tostring(result))
        self.LevelCInterceptors[entry.Token] = nil
      elseif result == LevelCInterceptResult.Consumed then
        _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC]   \226\134\146 token=%s Consumed (chain terminated)", entry.Token)
        return "Consumed"
      elseif result == LevelCInterceptResult.Skip then
        _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC]   \226\134\146 token=%s Skip (hold to next frame)", entry.Token)
        return "Skip"
      elseif result == LevelCInterceptResult.PassDown then
        _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC]   \226\134\146 token=%s PassDown", entry.Token)
      else
        _SP.Logger.LogWarn("[PopupQueue][LevelC] Interceptor token=%s returned invalid result=%s, treat as PassDown", entry.Token, tostring(result))
      end
    else
      _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC]   \226\134\146 Interceptor token=%s predicate=false, skip", entry.Token)
    end
  end
  local canConsume = true
  if item.Consumer.CanConsumeNow then
    canConsume = item.Consumer:CanConsumeNow()
  end
  if canConsume then
    _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC]   \226\134\146 Default consumer=%s CanConsumeNow=true \226\134\146 OnPopupConsume", tostring(item.Consumer))
    if item.Consumer.OnPopupConsume then
      item.Consumer:OnPopupConsume(item)
    else
      _SP.Logger.LogError("[PopupQueue][LevelC] DrainC: Consumer missing OnPopupConsume")
    end
    return "Consumed"
  end
  _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC]   \226\134\146 Default consumer=%s CanConsumeNow=false \226\134\146 hold to next frame", tostring(item.Consumer))
  return "DefaultPending"
end

function s_CSM_PQ_Scheduler:DrainLevelC()
  if self.LevelCQueue:IsEmpty() then
    return
  end
  local sortedChain = self:_GetSortedLevelCInterceptors()
  if #sortedChain > 0 then
    _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC] Order chain (priority ASC, registerSeq DESC for tie):")
    for i, entry in ipairs(sortedChain) do
      _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC]   [%d] token=%s priority=%d registerSeq=%d", i, entry.Token, entry.Priority, entry.RegisterSeq)
    end
  end
  local drained = 0
  local skipped = 0
  local pending = {}
  while not self.LevelCQueue:IsEmpty() do
    local item = self.LevelCQueue:Dequeue()
    _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC] Drain item: SubType=%s, SeqId=%d, Consumer=%s", tostring(item.SubType), item.SeqId, tostring(item.Consumer))
    local result = self:_RouteLevelCItem(item, sortedChain)
    if "Consumed" == result then
      drained = drained + 1
    else
      pending[#pending + 1] = item
      skipped = skipped + 1
    end
  end
  for _, item in ipairs(pending) do
    self.LevelCQueue:Enqueue(item)
  end
  if drained > 0 or skipped > 0 then
    _SP.Logger.LogWithGFrameNumber("[PopupQueue][LevelC] DrainC: drained=%d, skipped=%d, remaining=%d", drained, skipped, self.LevelCQueue:Length())
  end
end

function s_CSM_PQ_Scheduler:_TickConsumeTimeout(dt)
  local config = self.SubModuleConfig.ConsumeTimeout
  if not config then
    return
  end
  if self.ActiveA and not self.ActiveATimeoutFired then
    self.ActiveAElapsed = self.ActiveAElapsed + dt
  end
  if self.ActiveB and not self.ActiveBTimeoutFired then
    self.ActiveBElapsed = self.ActiveBElapsed + dt
  end
  if self.ActiveFullScreen and not self.ActiveFullScreenTimeoutFired then
    self.ActiveFullScreenElapsed = self.ActiveFullScreenElapsed + dt
  end
  local fsTimeout = config[PopupQueueLevel.FullScreen]
  if self.ActiveFullScreen and not self.ActiveFullScreenTimeoutFired and fsTimeout and fsTimeout > 0 and fsTimeout <= self.ActiveFullScreenElapsed then
    self.ActiveFullScreenTimeoutFired = true
    self:_FireConsumeTimeout(PopupQueueLevel.FullScreen, self.ActiveFullScreen)
    return
  end
  local aTimeout = config[PopupQueueLevel.LevelA]
  if self.ActiveA and not self.ActiveATimeoutFired and aTimeout and aTimeout > 0 and aTimeout <= self.ActiveAElapsed then
    self.ActiveATimeoutFired = true
    self:_FireConsumeTimeout(PopupQueueLevel.LevelA, self.ActiveA)
    return
  end
  local bTimeout = config[PopupQueueLevel.LevelB]
  if self.ActiveB and not self.ActiveBTimeoutFired and bTimeout and bTimeout > 0 and bTimeout <= self.ActiveBElapsed then
    self.ActiveBTimeoutFired = true
    self:_FireConsumeTimeout(PopupQueueLevel.LevelB, self.ActiveB)
    return
  end
end

function s_CSM_PQ_Scheduler:_FireConsumeTimeout(level, req)
  _SP.Logger.LogError("[PopupQueue] ConsumeTimeout! Level=%s, PopupType=%s, SeqId=%d, Elapsed=%.1fs, Consumer=%s", tostring(level), tostring(req.PopupType), req.SeqId, level == PopupQueueLevel.LevelA and self.ActiveAElapsed or level == PopupQueueLevel.LevelB and self.ActiveBElapsed or self.ActiveFullScreenElapsed, tostring(req.Consumer))
  if type(req.Consumer.OnPopupTimeout) ~= "function" then
    _SP.Logger.LogError("[PopupQueue] ConsumeTimeout fallback: Consumer missing OnPopupTimeout, force-finish. Level=%s", tostring(level))
    self:OnPopupConsumeFinished(level, req.Consumer)
    return
  end
  local ok, err = pcall(req.Consumer.OnPopupTimeout, req.Consumer, req)
  if not ok then
    _SP.Logger.LogError("[PopupQueue] ConsumeTimeout fallback: OnPopupTimeout threw [%s], force-finish. Level=%s", tostring(err), tostring(level))
    self:OnPopupConsumeFinished(level, req.Consumer)
  end
end

function s_CSM_PQ_Scheduler:SuspendActiveAB()
  local suspendedA, suspendedB = "nil", "nil"
  if self.ActiveA then
    self.SuspendedA = self.ActiveA
    if self.ActiveA.Consumer.OnPopupPause then
      self.ActiveA.Consumer:OnPopupPause(self.ActiveA)
    end
    suspendedA = tostring(self.ActiveA.PopupType)
    self.ActiveA = nil
  end
  if self.ActiveB then
    self.SuspendedB = self.ActiveB
    if self.ActiveB.Consumer.OnPopupPause then
      self.ActiveB.Consumer:OnPopupPause(self.ActiveB)
    end
    suspendedB = tostring(self.ActiveB.PopupType)
    self.ActiveB = nil
  end
  if self.SuspendedA or self.SuspendedB then
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] Suspend: ActiveA=%s, ActiveB=%s (FullScreen incoming)", suspendedA, suspendedB)
  end
  self.ActiveAElapsed = 0
  self.ActiveBElapsed = 0
  self.ActiveATimeoutFired = false
  self.ActiveBTimeoutFired = false
end

function s_CSM_PQ_Scheduler:ResumeSuspendedAB()
  local resumedA, resumedB = "nil", "nil"
  if self.SuspendedA then
    self.ActiveA = self.SuspendedA
    if self.ActiveA.Consumer.OnPopupResume then
      self.ActiveA.Consumer:OnPopupResume(self.ActiveA)
    end
    resumedA = tostring(self.ActiveA.PopupType)
    self.SuspendedA = nil
  end
  if self.SuspendedB then
    self.ActiveB = self.SuspendedB
    if self.ActiveB.Consumer.OnPopupResume then
      self.ActiveB.Consumer:OnPopupResume(self.ActiveB)
    end
    resumedB = tostring(self.ActiveB.PopupType)
    self.SuspendedB = nil
  end
  if "nil" ~= resumedA or "nil" ~= resumedB then
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] Resume: SuspendedA=%s, SuspendedB=%s (FullScreen cleared)", resumedA, resumedB)
  end
  if self.ActiveA then
    self.ActiveAElapsed = 0
    self.ActiveATimeoutFired = false
  end
  if self.ActiveB then
    self.ActiveBElapsed = 0
    self.ActiveBTimeoutFired = false
  end
end

function s_CSM_PQ_Scheduler:OnPopupConsumeFinished(level, consumer)
  if level == PopupQueueLevel.FullScreen then
    local finished = self.ActiveFullScreen
    if finished then
      self.DeferredRetryThisFrame[finished] = nil
      self.DeferredRetryCount[finished] = nil
      self.DeferredRetryDelay[finished] = nil
    end
    self.ActiveFullScreen = nil
    self.ActiveFullScreenElapsed = 0
    self.ActiveFullScreenTimeoutFired = false
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] Finished: Level=FullScreen, Consumer=%s, RemainingLen=%d", tostring(consumer), self.FullScreenQueue:Length())
    if not self.FullScreenQueue:IsEmpty() then
      _SP.Logger.LogWithGFrameNumber("[PopupQueue] Finished: same-frame chain to next FullScreen, QueueLen=%d", self.FullScreenQueue:Length())
      self:TryConsumeFullScreen()
      return
    end
    self.bFullScreenActive = false
    self:ResumeSuspendedAB()
  elseif level == PopupQueueLevel.LevelA then
    if self.SuspendedA and self.SuspendedA.Consumer == consumer then
      self.SuspendedA = nil
    end
    self.ActiveA = nil
    self.ActiveAElapsed = 0
    self.ActiveATimeoutFired = false
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] Finished: Level=LevelA, Consumer=%s, RemainingLen=%d", tostring(consumer), self.LevelAQueue:Length())
  elseif level == PopupQueueLevel.LevelB then
    if self.SuspendedB and self.SuspendedB.Consumer == consumer then
      self.SuspendedB = nil
    end
    self.ActiveB = nil
    self.ActiveBElapsed = 0
    self.ActiveBTimeoutFired = false
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] Finished: Level=LevelB, Consumer=%s, RemainingLen=%d", tostring(consumer), self.LevelBQueue:Length())
  elseif level == PopupQueueLevel.LevelC then
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] Finished: Level=LevelC ignored (drain mode), Consumer=%s", tostring(consumer))
  end
end

function s_CSM_PQ_Scheduler:OnPopupConsumeFailed(level, consumer, bRetryNextFrame)
  if level ~= PopupQueueLevel.FullScreen then
    _SP.Logger.LogWarn("[PopupQueue] Failed: Level=%s ignored (only FullScreen supports rollback), Consumer=%s", tostring(level), tostring(consumer))
    if level == PopupQueueLevel.LevelA then
      self.ActiveA = nil
    end
    if level == PopupQueueLevel.LevelB then
      self.ActiveB = nil
    end
    return
  end
  local failed = self.ActiveFullScreen
  self.ActiveFullScreen = nil
  if not failed then
    _SP.Logger.LogWarn("[PopupQueue] Failed: ActiveFullScreen is nil, ignore")
    self.bFullScreenActive = false
    self:ResumeSuspendedAB()
    return
  end
  if bRetryNextFrame then
    local retryCount = (self.DeferredRetryCount[failed] or 0) + 1
    self.DeferredRetryCount[failed] = retryCount
    if 1 == retryCount then
      self.DeferredRetryThisFrame[failed] = true
      self.DeferredRetryDelay[failed] = nil
    else
      self.DeferredRetryThisFrame[failed] = nil
      self.DeferredRetryDelay[failed] = DeferredRetryIntervalSeconds
    end
    failed.SeqId = self:NextSeqId()
    self.FullScreenQueue:Enqueue(failed)
    if 1 == retryCount then
      _SP.Logger.LogWithGFrameNumber("[PopupQueue] Failed: PopupType=%s deferred to next frame, NewSeqId=%d, QueueLen=%d", tostring(failed.PopupType), failed.SeqId, self.FullScreenQueue:Length())
    else
      _SP.Logger.LogWithGFrameNumber("[PopupQueue] Failed: PopupType=%s deferred for %.1fs, RetryCount=%d, NewSeqId=%d, QueueLen=%d", tostring(failed.PopupType), DeferredRetryIntervalSeconds, retryCount, failed.SeqId, self.FullScreenQueue:Length())
    end
  else
    self.DeferredRetryThisFrame[failed] = nil
    self.DeferredRetryCount[failed] = nil
    self.DeferredRetryDelay[failed] = nil
    if self.FailedThisFrame[failed.SeqId] then
      _SP.Logger.LogWithGFrameNumber("[PopupQueue] Failed: PopupType=%s, SeqId=%d already retried this frame, dropped", tostring(failed.PopupType), failed.SeqId)
      if self.FullScreenQueue:IsEmpty() then
        self.bFullScreenActive = false
        self:ResumeSuspendedAB()
      end
      return
    end
    self.FailedThisFrame[failed.SeqId] = true
    failed.SeqId = self:NextSeqId()
    self.FullScreenQueue:Enqueue(failed)
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] Failed: PopupType=%s rolled to tail, NewSeqId=%d, QueueLen=%d", tostring(failed.PopupType), failed.SeqId, self.FullScreenQueue:Length())
  end
  self:TryConsumeFullScreen()
end

function s_CSM_PQ_Scheduler:ForcePause(reason)
  reason = reason or "Unknown"
  if self.ForcePauseReasons[reason] then
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] ForcePause: reason=%s already paused (count=%d), skip", reason, self.ForcePauseCount)
    return
  end
  self.ForcePauseReasons[reason] = true
  self.ForcePauseCount = self.ForcePauseCount + 1
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] ForcePause: reason=%s, totalCount=%d", reason, self.ForcePauseCount)
end

function s_CSM_PQ_Scheduler:ForceResume(reason)
  reason = reason or "Unknown"
  if not self.ForcePauseReasons[reason] then
    _SP.Logger.LogWarn("[PopupQueue] ForceResume: reason=%s was not paused, ignore", reason)
    return
  end
  self.ForcePauseReasons[reason] = nil
  self.ForcePauseCount = self.ForcePauseCount - 1
  if self.ForcePauseCount < 0 then
    self.ForcePauseCount = 0
  end
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] ForceResume: reason=%s, remainingCount=%d", reason, self.ForcePauseCount)
end

function s_CSM_PQ_Scheduler:IsForcePaused()
  return self.ForcePauseCount > 0
end

function s_CSM_PQ_Scheduler:DumpQueues()
  _SP.Logger.Log("===== [PopupQueue] Queues Dump =====")
  local reasonList = {}
  for r, _ in pairs(self.ForcePauseReasons) do
    reasonList[#reasonList + 1] = r
  end
  _SP.Logger.LogWithGFrameNumber("ForcePause: count=%d, reasons=[%s]", self.ForcePauseCount, table.concat(reasonList, ","))
  local blockedList = {}
  for c, _ in pairs(self.PreCheckBlockedConsumers) do
    blockedList[#blockedList + 1] = tostring(c)
  end
  _SP.Logger.LogWithGFrameNumber("PreCheckBlocked: count=%d, consumers=[%s]", #blockedList, table.concat(blockedList, ","))
  _SP.Logger.LogWithGFrameNumber("FullScreenActive: %s", tostring(self.bFullScreenActive))
  _SP.Logger.LogWithGFrameNumber("ActiveFullScreen: %s", self.ActiveFullScreen and string.format("Type=%s,SeqId=%d", tostring(self.ActiveFullScreen.PopupType), self.ActiveFullScreen.SeqId) or "nil")
  _SP.Logger.LogWithGFrameNumber("ActiveA: %s | SuspendedA: %s", self.ActiveA and tostring(self.ActiveA.PopupType) or "nil", self.SuspendedA and tostring(self.SuspendedA.PopupType) or "nil")
  _SP.Logger.LogWithGFrameNumber("ActiveB: %s | SuspendedB: %s", self.ActiveB and tostring(self.ActiveB.PopupType) or "nil", self.SuspendedB and tostring(self.SuspendedB.PopupType) or "nil")
  _SP.Logger.LogWithGFrameNumber("FullScreenQueue (len=%d): %s", self.FullScreenQueue:Length(), self.FullScreenQueue:Dump())
  _SP.Logger.LogWithGFrameNumber("LevelAQueue     (len=%d): %s", self.LevelAQueue:Length(), self.LevelAQueue:Dump())
  _SP.Logger.LogWithGFrameNumber("LevelBQueue     (len=%d): %s", self.LevelBQueue:Length(), self.LevelBQueue:Dump())
  _SP.Logger.LogWithGFrameNumber("LevelCQueue     (len=%d): %s", self.LevelCQueue:Length(), self.LevelCQueue:Dump())
  local sortedChain = self:_GetSortedLevelCInterceptors()
  _SP.Logger.LogWithGFrameNumber("LevelCInterceptors (count=%d):", #sortedChain)
  for i, entry in ipairs(sortedChain) do
    _SP.Logger.LogWithGFrameNumber("  [%d] token=%s priority=%d registerSeq=%d consumer=%s", i, entry.Token, entry.Priority, entry.RegisterSeq, tostring(entry.Consumer))
  end
  _SP.Logger.Log("===================================")
end

function s_CSM_PQ_Scheduler:ClearAll()
  self.FullScreenQueue:Clear()
  self.LevelAQueue:Clear()
  self.LevelBQueue:Clear()
  self.LevelCQueue:Clear()
  self.bFullScreenActive = false
  self.ActiveFullScreen = nil
  self.ActiveA = nil
  self.ActiveB = nil
  self.SuspendedA = nil
  self.SuspendedB = nil
  self.FailedThisFrame = {}
  self.DeferredRetryThisFrame = {}
  self.DeferredRetryCount = {}
  self.DeferredRetryDelay = {}
  self.ForcePauseReasons = {}
  self.ForcePauseCount = 0
  self.PreCheckBlockedConsumers = {}
  self.bInFullScreenChain = false
  self.FullScreenChainCountThisFrame = 0
  self.LevelCInterceptors = {}
  self._LevelCInterceptorSeq = 0
  self.ActiveFullScreenElapsed = 0
  self.ActiveAElapsed = 0
  self.ActiveBElapsed = 0
  self.ActiveFullScreenTimeoutFired = false
  self.ActiveATimeoutFired = false
  self.ActiveBTimeoutFired = false
  _SP.Logger.Log("[PopupQueue] Scheduler:ClearAll - all queues, active states, force-pause, precheck-blocked, chain-sentinel, levelC-interceptors, timeout-timers cleared")
end

return s_CSM_PQ_Scheduler

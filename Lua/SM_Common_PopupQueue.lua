local SM_Common_PopupQueue = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PopupQueue.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_PopupQueue/SMC_Common_PopupQueue"):New()
SM_Common_PopupQueue.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_PopupQueue/SL_Common_PopupQueue"):New()

function SM_Common_PopupQueue:OnConstruct(MainModuleConfig)
  self._BlockedEnqueueSourceReasons = {}
end

function SM_Common_PopupQueue:OnInitialize(MainModuleConfig)
end

function SM_Common_PopupQueue:OnUnInitialize()
  self._BlockedEnqueueSourceReasons = {}
end

function SM_Common_PopupQueue:NeedAutoTickSystem()
  return true
end

function SM_Common_PopupQueue:_GetScheduler()
  return self:GetSubModuleSystem("Scheduler")
end

function SM_Common_PopupQueue:_ResolveOrder(level, orderKey, order)
  if nil ~= order then
    return order
  end
  if nil == orderKey then
    return self.SubModuleConfig.DefaultOrder
  end
  local levelOrders = self.SubModuleConfig.PopupQueueOrder[level]
  if not levelOrders then
    _SP.Logger.LogWarn("[PopupQueue] _ResolveOrder: invalid level %s, use default %d", tostring(level), self.SubModuleConfig.DefaultOrder)
    return self.SubModuleConfig.DefaultOrder
  end
  local resolved = levelOrders[orderKey]
  if nil == resolved then
    _SP.Logger.LogWarn("[PopupQueue] _ResolveOrder: orderKey '%s' not found in level %s, use default %d", tostring(orderKey), tostring(level), self.SubModuleConfig.DefaultOrder)
    return self.SubModuleConfig.DefaultOrder
  end
  return resolved
end

function SM_Common_PopupQueue:_Enqueue(level, popupType, subType, showData, consumer, orderKey, order, bMergeShowData, source)
  if not consumer then
    _SP.Logger.LogError("[PopupQueue] _Enqueue: consumer is nil, level=%s, popupType=%s", tostring(level), tostring(popupType))
    return
  end
  local bSourceBlocked, BlockReason = self:_IsEnqueueSourceBlocked(source)
  if bSourceBlocked then
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] _Enqueue: source=%s is blocked, drop request; reason=%s, level=%s, popupType=%s", tostring(source), tostring(BlockReason), tostring(level), tostring(popupType))
    return
  end
  local Scheduler = self:_GetScheduler()
  if not Scheduler then
    return
  end
  local bOrderKeyBlocked, OrderKeyBlockReason = Scheduler:IsEnqueueOrderKeyBlocked(orderKey)
  if bOrderKeyBlocked then
    _SP.Logger.LogWithGFrameNumber("[PopupQueue] _Enqueue: orderKey=%s is blocked, drop request; reason=%s, level=%s, popupType=%s", tostring(orderKey), tostring(OrderKeyBlockReason), tostring(level), tostring(popupType))
    return
  end
  local resolvedOrder = self:_ResolveOrder(level, orderKey, order)
  local queueData = {
    Level = level,
    Order = resolvedOrder,
    OrderKey = orderKey,
    PopupType = popupType,
    SubType = subType,
    ShowData = showData,
    Consumer = consumer
  }
  if bMergeShowData then
    Scheduler:MergeQueueData(queueData)
  else
    Scheduler:Enqueue(queueData)
  end
end

function SM_Common_PopupQueue:_IsEnqueueSourceBlocked(source)
  if nil == source then
    return false
  end
  local reasons = self._BlockedEnqueueSourceReasons[source]
  if not reasons then
    return false
  end
  local ReasonList = {}
  for reason, bBlocked in pairs(reasons) do
    if bBlocked then
      ReasonList[#ReasonList + 1] = reason
    end
  end
  if 0 == #ReasonList then
    return false
  end
  table.sort(ReasonList)
  return true, table.concat(ReasonList, ",")
end

function SM_Common_PopupQueue:BlockEnqueueSource(source, reason)
  if type(source) ~= "number" or type(reason) ~= "string" or "" == reason then
    _SP.Logger.LogError("[PopupQueue] BlockEnqueueSource: invalid source or reason")
    return false
  end
  local reasons = self._BlockedEnqueueSourceReasons[source]
  if not reasons then
    reasons = {}
    self._BlockedEnqueueSourceReasons[source] = reasons
  end
  reasons[reason] = true
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] BlockEnqueueSource: source=%s, reason=%s", tostring(source), reason)
  return true
end

function SM_Common_PopupQueue:UnblockEnqueueSource(source, reason)
  if type(source) ~= "number" or type(reason) ~= "string" or "" == reason then
    _SP.Logger.LogError("[PopupQueue] UnblockEnqueueSource: invalid source or reason")
    return false
  end
  local reasons = self._BlockedEnqueueSourceReasons[source]
  if not reasons then
    return true
  end
  reasons[reason] = nil
  if nil == next(reasons) then
    self._BlockedEnqueueSourceReasons[source] = nil
  end
  _SP.Logger.LogWithGFrameNumber("[PopupQueue] UnblockEnqueueSource: source=%s, reason=%s", tostring(source), reason)
  return true
end

function SM_Common_PopupQueue:BlockEnqueueOrderKey(orderKey, reason)
  local Scheduler = self:_GetScheduler()
  if not Scheduler then
    _SP.Logger.LogError("[PopupQueue] BlockEnqueueOrderKey: Scheduler is nil")
    return false
  end
  return Scheduler:BlockEnqueueOrderKey(orderKey, reason)
end

function SM_Common_PopupQueue:UnblockEnqueueOrderKey(orderKey, reason)
  local Scheduler = self:_GetScheduler()
  if not Scheduler then
    _SP.Logger.LogError("[PopupQueue] UnblockEnqueueOrderKey: Scheduler is nil")
    return false
  end
  return Scheduler:UnblockEnqueueOrderKey(orderKey, reason)
end

function SM_Common_PopupQueue:EnqueueFullScreen(popupType, showData, consumer, orderKey, order, source)
  self:_Enqueue(self.SubModuleConfig.PopupQueueLevel.FullScreen, popupType, nil, showData, consumer, orderKey, order, nil, source)
end

function SM_Common_PopupQueue:EnqueueLevelA(popupType, showData, consumer, orderKey, order, bMergeShowData, source)
  self:_Enqueue(self.SubModuleConfig.PopupQueueLevel.LevelA, popupType, nil, showData, consumer, orderKey, order, bMergeShowData, source)
end

function SM_Common_PopupQueue:EnqueueLevelB(popupType, showData, consumer, orderKey, order, source)
  self:_Enqueue(self.SubModuleConfig.PopupQueueLevel.LevelB, popupType, nil, showData, consumer, orderKey, order, nil, source)
end

function SM_Common_PopupQueue:EnqueueLevelC(popupType, subType, showData, consumer, orderKey, order, source)
  self:_Enqueue(self.SubModuleConfig.PopupQueueLevel.LevelC, popupType, subType, showData, consumer, orderKey, order, nil, source)
end

function SM_Common_PopupQueue:NotifyFullScreenFinished(consumer)
  self:_NotifyFinished(self.SubModuleConfig.PopupQueueLevel.FullScreen, consumer)
end

function SM_Common_PopupQueue:NotifyLevelAFinished(consumer)
  self:_NotifyFinished(self.SubModuleConfig.PopupQueueLevel.LevelA, consumer)
end

function SM_Common_PopupQueue:NotifyLevelBFinished(consumer)
  self:_NotifyFinished(self.SubModuleConfig.PopupQueueLevel.LevelB, consumer)
end

function SM_Common_PopupQueue:NotifyFullScreenFailed(consumer, bRetryNextFrame)
  local Scheduler = self:_GetScheduler()
  if Scheduler then
    Scheduler:OnPopupConsumeFailed(self.SubModuleConfig.PopupQueueLevel.FullScreen, consumer, bRetryNextFrame)
  end
end

function SM_Common_PopupQueue:_NotifyFinished(level, consumer)
  local Scheduler = self:_GetScheduler()
  if Scheduler then
    Scheduler:OnPopupConsumeFinished(level, consumer)
  end
end

function SM_Common_PopupQueue:ForcePause(reason)
  local Scheduler = self:_GetScheduler()
  if Scheduler then
    Scheduler:ForcePause(reason)
  end
end

function SM_Common_PopupQueue:ForceResume(reason)
  local Scheduler = self:_GetScheduler()
  if Scheduler then
    Scheduler:ForceResume(reason)
  end
end

function SM_Common_PopupQueue:IsForcePaused()
  local Scheduler = self:_GetScheduler()
  return Scheduler and Scheduler:IsForcePaused() or false
end

function SM_Common_PopupQueue:NotifyConsumerReady(consumer)
  local Scheduler = self:_GetScheduler()
  if Scheduler then
    Scheduler:NotifyConsumerReady(consumer)
  end
end

function SM_Common_PopupQueue:GetActiveFullScreenPopupType()
  local Scheduler = self:_GetScheduler()
  if not Scheduler or not Scheduler.ActiveFullScreen then
    return nil
  end
  return Scheduler.ActiveFullScreen.PopupType
end

function SM_Common_PopupQueue:RegisterLevelCInterceptor(token, consumer, priority, predicate)
  local Scheduler = self:_GetScheduler()
  if not Scheduler then
    return nil
  end
  return Scheduler:RegisterLevelCInterceptor(token, consumer, priority, predicate)
end

function SM_Common_PopupQueue:UnregisterLevelCInterceptor(token)
  local Scheduler = self:_GetScheduler()
  if not Scheduler then
    return
  end
  Scheduler:UnregisterLevelCInterceptor(token)
end

function SM_Common_PopupQueue:DumpQueues()
  local Scheduler = self:_GetScheduler()
  if Scheduler then
    Scheduler:DumpQueues()
  end
end

function SM_Common_PopupQueue:IsDebug()
  return false
end

return SM_Common_PopupQueue

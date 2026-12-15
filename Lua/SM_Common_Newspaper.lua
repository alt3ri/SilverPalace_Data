local SM_Common_Newspaper = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Newspaper.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Newspaper/SMC_Common_Newspaper"):New()
SM_Common_Newspaper.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Newspaper/SL_Common_Newspaper"):New()

function SM_Common_Newspaper:OnConstruct(MainModuleConfig)
end

function SM_Common_Newspaper:OnInitialize(MainModuleConfig)
  self.NewspaperSystem = self:GetSubModuleSystem("Newspaper")
end

function SM_Common_Newspaper:NeedAutoTickSystem()
  return true
end

function SM_Common_Newspaper:OnUnInitialize()
  self.NewspaperSystem = nil
end

function SM_Common_Newspaper:GetPeriodID()
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetPeriodID() or self.SubModuleConfig.NewspaperConfig.InvalidID
end

function SM_Common_Newspaper:GetPeriodEndTimestamp(PeriodID)
  if self.NewspaperSystem == nil then
    return nil
  end
  return self.NewspaperSystem:GetPeriodEndTimestamp(PeriodID)
end

function SM_Common_Newspaper:GetCurrentPeriodCountdown()
  if self.NewspaperSystem == nil then
    return nil
  end
  return self.NewspaperSystem:GetCurrentPeriodCountdown()
end

function SM_Common_Newspaper:GetAvailableMessageIDs()
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetAvailableMessageIDs() or {}
end

function SM_Common_Newspaper:GetAvailableMessages()
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetAvailableMessages() or {}
end

function SM_Common_Newspaper:GetMessagePicSlots()
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetMessagePicSlots() or {}
end

function SM_Common_Newspaper:GetGreenBubbleDuration()
  if self.NewspaperSystem ~= nil then
    return self.NewspaperSystem:GetGreenBubbleDuration()
  end
  return self.SubModuleConfig.NewspaperConfig.DefaultGreenBubbleDuration
end

function SM_Common_Newspaper:GetGreenAvatarPath()
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetGreenAvatarPath() or nil
end

function SM_Common_Newspaper:GetPublishNpcAvatarPath(Index)
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetPublishNpcAvatarPath(Index) or nil
end

function SM_Common_Newspaper:GetPublishRewardID()
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetPublishRewardID() or nil
end

function SM_Common_Newspaper:IsCompositionActive()
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:IsCompositionActive() or false
end

function SM_Common_Newspaper:GetSlotComposition()
  if self.NewspaperSystem ~= nil then
    return self.NewspaperSystem:GetSlotComposition()
  end
  local Config = self.SubModuleConfig.NewspaperConfig
  local EmptySlots = {}
  for Index = 1, Config.SlotCount do
    EmptySlots[Index] = Config.EmptyMessageID
  end
  return EmptySlots
end

function SM_Common_Newspaper:GetMessageConfig(MessageID)
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetMessageConfig(MessageID) or nil
end

function SM_Common_Newspaper:GetMessageDisplayData(MessageID, Slot)
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetMessageDisplayData(MessageID, Slot) or nil
end

function SM_Common_Newspaper:GetTagConfig(TagID)
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetTagConfig(TagID) or nil
end

function SM_Common_Newspaper:GetCommentResultForMessage(MessageID)
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetCommentResultForMessage(MessageID) or nil
end

function SM_Common_Newspaper:GetHistory()
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetHistory() or {}
end

function SM_Common_Newspaper:GetPublicationState()
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:GetPublicationState() or {
    PeriodID = self.SubModuleConfig.NewspaperConfig.InvalidID,
    bPublished = false,
    bPublishing = false
  }
end

function SM_Common_Newspaper:GetCompositionMainTagNpcID()
  if self.NewspaperSystem == nil then
    local InvalidID = self.SubModuleConfig.NewspaperConfig.InvalidID
    return InvalidID, InvalidID
  end
  return self.NewspaperSystem:GetCompositionMainTagNpcID()
end

function SM_Common_Newspaper:GetConfigValidationResult()
  if self.NewspaperSystem == nil then
    return false, {
      "newspaper system is unavailable"
    }
  end
  return self.NewspaperSystem:GetConfigValidationResult()
end

function SM_Common_Newspaper:BeginComposition()
  if self.NewspaperSystem == nil then
    return false, "newspaper_system_unavailable"
  end
  return self.NewspaperSystem:BeginComposition()
end

function SM_Common_Newspaper:PlaceMessage(Slot, MessageID)
  if self.NewspaperSystem == nil then
    return false, "newspaper_system_unavailable"
  end
  return self.NewspaperSystem:PlaceMessage(Slot, MessageID)
end

function SM_Common_Newspaper:ReplaceMessage(Slot, MessageID)
  if self.NewspaperSystem == nil then
    return false, "newspaper_system_unavailable"
  end
  return self.NewspaperSystem:ReplaceMessage(Slot, MessageID)
end

function SM_Common_Newspaper:RemoveMessage(Slot)
  if self.NewspaperSystem == nil then
    return false, "newspaper_system_unavailable"
  end
  return self.NewspaperSystem:RemoveMessage(Slot)
end

function SM_Common_Newspaper:SwapMessageSlots(FirstSlot, SecondSlot)
  if self.NewspaperSystem == nil then
    return false, "newspaper_system_unavailable"
  end
  return self.NewspaperSystem:SwapMessageSlots(FirstSlot, SecondSlot)
end

function SM_Common_Newspaper:EndComposition()
  if self.NewspaperSystem ~= nil then
    self.NewspaperSystem:EndComposition()
  end
end

function SM_Common_Newspaper:Publish()
  if self.NewspaperSystem == nil then
    return false, "newspaper_system_unavailable"
  end
  return self.NewspaperSystem:Publish()
end

function SM_Common_Newspaper:RequestAllData()
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:RequestAllData() or false
end

function SM_Common_Newspaper:RegisterOnMessageDataUpdated(LuaObject, Callback, ...)
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:RegisterOnMessageDataUpdated(LuaObject, Callback, ...)
end

function SM_Common_Newspaper:UnRegisterOnMessageDataUpdated(BindID)
  if self.NewspaperSystem ~= nil then
    self.NewspaperSystem:UnRegisterOnMessageDataUpdated(BindID)
  end
end

function SM_Common_Newspaper:RegisterOnPeriodChanged(LuaObject, Callback, ...)
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:RegisterOnPeriodChanged(LuaObject, Callback, ...)
end

function SM_Common_Newspaper:UnRegisterOnPeriodChanged(BindID)
  if self.NewspaperSystem ~= nil then
    self.NewspaperSystem:UnRegisterOnPeriodChanged(BindID)
  end
end

function SM_Common_Newspaper:RegisterOnCompositionChanged(LuaObject, Callback, ...)
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:RegisterOnCompositionChanged(LuaObject, Callback, ...)
end

function SM_Common_Newspaper:UnRegisterOnCompositionChanged(BindID)
  if self.NewspaperSystem ~= nil then
    self.NewspaperSystem:UnRegisterOnCompositionChanged(BindID)
  end
end

function SM_Common_Newspaper:RegisterOnCommentResult(LuaObject, Callback, ...)
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:RegisterOnCommentResult(LuaObject, Callback, ...)
end

function SM_Common_Newspaper:UnRegisterOnCommentResult(BindID)
  if self.NewspaperSystem ~= nil then
    self.NewspaperSystem:UnRegisterOnCommentResult(BindID)
  end
end

function SM_Common_Newspaper:RegisterOnPublishResult(LuaObject, Callback, ...)
  return self.NewspaperSystem ~= nil and self.NewspaperSystem:RegisterOnPublishResult(LuaObject, Callback, ...)
end

function SM_Common_Newspaper:UnRegisterOnPublishResult(BindID)
  if self.NewspaperSystem ~= nil then
    self.NewspaperSystem:UnRegisterOnPublishResult(BindID)
  end
end

return SM_Common_Newspaper

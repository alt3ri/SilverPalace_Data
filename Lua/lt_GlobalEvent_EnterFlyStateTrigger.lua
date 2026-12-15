local lt_GlobalEvent_EnterFlyStateTrigger = _SP.MakeClass("Module/CommonSubModule/SubModule_GlobalEvent/Triggers/lt_GlobalEvent_EventTriggerBase")

function lt_GlobalEvent_EnterFlyStateTrigger:OnInitialize()
  self.EventCheckCD = 1.0
  self.EventCheckRemain = 0
  self.bLastbWithWingsState = false
  self.RoleManagerModule = self.EventTriggerSystem.ParentSubModule:GetOtherSubModule("RoleManager")
  if not self.RoleManagerModule then
    return false
  end
  local EventList = self.EventTriggerSystem.ParentSubModule:GetClientEventByType(self.SubType) or {}
  if not next(EventList) then
    return false
  end
  self.bNeedCoreTick = true
  return true
end

function lt_GlobalEvent_EnterFlyStateTrigger:OnCoreTick(DeltaTime)
  if not self.RoleManagerModule then
    return
  end
  self.EventCheckRemain = self.EventCheckRemain - DeltaTime
  if self.EventCheckRemain > 0 then
    return
  end
  self.EventCheckRemain = self.EventCheckCD
  local _, bWithWings, _ = self.RoleManagerModule:GetRidingStateDetail()
  local bEnterRidingState = bWithWings and not self.bLastbWithWingsState
  self.bLastbWithWingsState = bWithWings
  if not bEnterRidingState then
    return
  end
  local EventList = self.EventTriggerSystem.ParentSubModule:GetClientEventByType(self.SubType) or {}
  if not next(EventList) then
    self.EventTriggerSystem:DestroyTrigger(self.SubType)
    _SP.Logger.LogFormat("[GlobalEvent] lt_GlobalEvent_EnterFlyStateTrigger no config EventSubType:%s to report, Destory self", self.SubType)
    return
  end
  local bNeedReportIDs = {}
  for _, Event in pairs(EventList) do
    if Event.UnlockConditionID == nil or not self.EventTriggerSystem.ParentSubModule:IsUnlockConditionReached(Event.UnlockConditionID) then
      bNeedReportIDs[#bNeedReportIDs + 1] = tostring(Event.ID)
    end
  end
  if not next(EventList) then
    self.EventTriggerSystem:DestroyTrigger(self.SubType)
    _SP.Logger.LogFormat("[GlobalEvent] lt_GlobalEvent_EnterFlyStateTrigger no more EventSubType:%s to report, Destory self", self.SubType)
  else
    for _, v in pairs(bNeedReportIDs) do
      _SP.Logger.LogFormat("[GlobalEvent] lt_GlobalEvent_EnterFlyStateTrigger reporting EventID:%s", v)
      _SP.ReporterUtil:ReportEvent(self.SubType, {v})
    end
  end
end

function lt_GlobalEvent_EnterFlyStateTrigger:OnUnInitialize()
  self.RoleManagerModule = nil
  self.ReportedEventIDMap = nil
end

return lt_GlobalEvent_EnterFlyStateTrigger

local lt_GlobalEvent_EventTriggerBase = {}

function lt_GlobalEvent_EventTriggerBase:OnConstruct(EventTriggerSystem, SubType)
  self.EventTriggerSystem = EventTriggerSystem
  self.SubType = SubType
  self.bNeedCoreTick = false
end

function lt_GlobalEvent_EventTriggerBase:OnInitialize()
  return true
end

function lt_GlobalEvent_EventTriggerBase:OnCoreTick(DeltaTime)
end

function lt_GlobalEvent_EventTriggerBase:OnUnInitialize()
end

function lt_GlobalEvent_EventTriggerBase:SetTickEnable(bEnable)
  if self.bNeedCoreTick ~= bEnable then
    self.bNeedCoreTick = bEnable
    self.EventTriggerSystem:UpdateCoreTickRegistration()
  end
end

return lt_GlobalEvent_EventTriggerBase

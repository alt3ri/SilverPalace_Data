local EEBEventState = {
  None = 0,
  Preparing = 1,
  Running = 2,
  Completed = 3
}
local EEBEvent = {}
EEBEvent.__index = EEBEvent

function EEBEvent:New(eventConfig)
  local newObj = {
    eventID = -1,
    eventName = eventConfig.EventName,
    duration = eventConfig.EventTime,
    preEvent = eventConfig.PreEvent,
    preEventDelay = eventConfig.PreEventDelayTime,
    eventParam = _SP.CopyTable(eventConfig.EventParam, {}),
    state = EEBEventState.None,
    timer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New(),
    profilerName_Start = string.format("EEBEvent[%s]:Start", eventConfig.EventName),
    profilerName_Tick = string.format("EEBEvent[%s]:Tick", eventConfig.EventName),
    profilerName_End = string.format("EEBEvent[%s]:End", eventConfig.EventName)
  }
  setmetatable(newObj, EEBEvent)
  return newObj
end

function EEBEvent:Reset(eventConfig)
  self.eventID = -1
  self.eventName = eventConfig.EventName
  self.duration = eventConfig.EventTime
  self.preEvent = eventConfig.PreEvent
  self.preEventDelay = eventConfig.PreEventDelayTime
  self.eventParam = _SP.CopyTable(eventConfig.EventParam, {})
  self.state = EEBEventState.None
  self.timer:Reset()
end

local EventPool = {}

function EventPool:GetEvent(eventConfig)
  local eventName = eventConfig.EventName
  if not self[eventName] then
    self[eventName] = EEBEvent:New(eventConfig)
  else
    self[eventName]:Reset(eventConfig)
  end
  return self[eventName]
end

return {
  EEBEventState = EEBEventState,
  EEBEvent = EEBEvent,
  EventPool = EventPool
}

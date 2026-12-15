local UIAudioEndEventCenter = {}
local NextTimerEventID = 1

function UIAudioEndEventCenter:OnConstruct()
  self.bTimerIsOnTick = false
  self.TimerEventTbl = {}
  self.TimerEventTbl_PendingDestroy = {}
  self.TimerEventTbl_PendingAdd = {}
  self.TimerEventTbl_Map = {}
  self.EventIDToAudioID = {}
  self.WaitingRefreshTimerEventIDMap = {}
end

function UIAudioEndEventCenter:StartListenAudioEndEvent(AudioID, DefaultTime, LuaObject, CallBackFun, ...)
  local EventID = NextTimerEventID
  NextTimerEventID = NextTimerEventID + 1
  local TimerEvent = _SP.DeclarationUtil.LuaTimerEvent()
  TimerEvent:Bind(LuaObject, CallBackFun, ...)
  TimerEvent:Start(false, DefaultTime)
  self.TimerEventTbl_PendingAdd[EventID] = TimerEvent
  self.TimerEventTbl_Map[EventID] = TimerEvent
  self.EventIDToAudioID[EventID] = AudioID
  if self.WaitingRefreshTimerEventIDMap[AudioID] == nil then
    self.WaitingRefreshTimerEventIDMap[AudioID] = {}
  end
  table.insert(self.WaitingRefreshTimerEventIDMap[AudioID], EventID)
  return EventID
end

function UIAudioEndEventCenter:OnAudioEndTimeReceived(AudioID, EndTime)
  local TimerEventIDList = self.WaitingRefreshTimerEventIDMap[AudioID]
  if nil ~= TimerEventIDList then
    for i = 1, #TimerEventIDList do
      local TimerEventID = TimerEventIDList[i]
      local TimerEvent = self.TimerEventTbl_Map[TimerEventID]
      if nil ~= TimerEvent then
        TimerEvent.Time = EndTime
      end
    end
  end
end

function UIAudioEndEventCenter:OnCoreTick(DeltaTime)
  local PendingDestroy = self.TimerEventTbl_PendingDestroy
  for i = 1, #PendingDestroy do
    self.TimerEventTbl[PendingDestroy[i]] = nil
  end
  self.TimerEventTbl_PendingDestroy = {}
  self.bTimerIsOnTick = true
  for k, v in pairs(self.TimerEventTbl) do
    if nil ~= v then
      v:TickEvent(DeltaTime)
    end
  end
  self.bTimerIsOnTick = false
  for k, v in pairs(self.TimerEventTbl_PendingAdd) do
    self.TimerEventTbl[k] = v
    self.TimerEventTbl_PendingAdd[k] = nil
  end
end

function UIAudioEndEventCenter:StopListenAudioEndEvent(EventID)
  local TimerEvent = self.TimerEventTbl_Map[EventID]
  if nil == TimerEvent then
    return
  end
  local AudioID = self.EventIDToAudioID[EventID]
  TimerEvent:Reset()
  self.TimerEventTbl_Map[EventID] = nil
  self.EventIDToAudioID[EventID] = nil
  self.TimerEventTbl_PendingAdd[EventID] = nil
  self.TimerEventTbl_PendingDestroy[#self.TimerEventTbl_PendingDestroy + 1] = EventID
  if nil ~= AudioID then
    local TimerEventIDList = self.WaitingRefreshTimerEventIDMap[AudioID]
    if nil ~= TimerEventIDList then
      for i = 1, #TimerEventIDList do
        if TimerEventIDList[i] == EventID then
          table.remove(TimerEventIDList, i)
          break
        end
      end
    end
  end
end

return UIAudioEndEventCenter

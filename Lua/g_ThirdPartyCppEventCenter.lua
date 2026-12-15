local ThirdPartyCppEventCenter = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local _eventLinstenerID = 0

function ThirdPartyCppEventCenter:OnInitialize(bIsPrintEventLog)
  self.profileName = "g_ThirdPartyCppEventCenter"
  self.EventLinstenerTable = {}
  self.bIsPrintEventLog = bIsPrintEventLog
  self.EventIDTable = {}
  
  function _SP.ThirdPartyDispatchEventFromCpp(EThirdPartyLuaEvent, ...)
    _SP.ThirdPartyCppEventCenter:DispatchEventFromCpp(EThirdPartyLuaEvent, ...)
  end
  
  self.ApplicationWillDeactiveEventID = self:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnApplicationWillDeactive, self, self.OnApplicationWillDeactive)
  self.ApplicationHasReactiveEventID = self:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnApplicationHasReactive, self, self.OnApplicationHasReactive)
  self.ApplicationTerminateID = self:RegisterCppEvent(UE.EThirdPartyLuaEvent.OnApplicationTerminate, self, self.OnApplicationTerminate)
end

function ThirdPartyCppEventCenter:OnUnInitialize()
  self:UnRegisterCppEvent(self.ApplicationWillDeactiveEventID)
  self.ApplicationWillDeactiveEventID = nil
  self:UnRegisterCppEvent(self.ApplicationHasReactiveEventID)
  self.ApplicationHasReactiveEventID = nil
  self:UnRegisterCppEvent(self.ApplicationTerminateID)
  self.ApplicationTerminateID = nil
  self.EventLinstenerTable = {}
  self.EventIDTable = {}
end

function ThirdPartyCppEventCenter:OnApplicationTerminate()
  _SP.GameSettingSystem:SaveSetting()
  _SP.GraphicsSettingSystem:ResetRayTracingCVarApplied()
  _SP.GraphicsSettingSystem:WriteFrameGenerationStartupConfig()
  _SP.GraphicsSettingSystem:ResetGraphicsPopupShown()
  _SP.GraphicsSettingSystem:SaveCustomGraphicsQuality()
  _SP.GraphicsSettingSystem:WriteRayTracingToIni()
  local NormalExit = false
  if _SP.SPUtil.IsManualExit ~= nil and _SP.SPUtil.IsManualExit == true then
    NormalExit = _SP.SPUtil.IsManualExit
  end
  if true == NormalExit then
    _SP.TrackSystem:ActiveAppLifecycleTrack({logout_type = 5}, 300)
  else
    _SP.TrackSystem:ActiveAppLifecycleTrack({logout_type = 3}, 300)
  end
end

function ThirdPartyCppEventCenter:OnApplicationWillDeactive()
  if not _SP.TrackSystem then
    return
  end
  self.BackGroundID = _SP.TrackSystem:UpdateActionID("Background")
  local event_data = {}
  event_data.background_id = self.BackGroundID
  event_data.game_state = _SP.TrackSystem:GetGameState()
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.User_Status, config.SubCategoryType.Game_Background, event_data)
end

function ThirdPartyCppEventCenter:OnApplicationHasReactive()
  if not _SP.TrackSystem then
    return
  end
  local event_data = {}
  event_data.background_id = self.BackGroundID
  event_data.game_state = _SP.TrackSystem:GetGameState()
  local config = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.User_Status, config.SubCategoryType.Game_Foreground, event_data)
end

function ThirdPartyCppEventCenter:RegisterCppEvent(EThirdPartyLuaEvent, luaobject, callback, ...)
  if nil == EThirdPartyLuaEvent then
    _SP.Logger.LogError("ThirdPartyCppEventCenter:RegisterCppEvent EThirdPartyLuaEvent is nil")
    return -1
  end
  if nil == luaobject or type(luaobject) ~= "table" then
    _SP.Logger.LogError("ThirdPartyCppEventCenter:RegisterCppEvent luaobject is invaild")
    return -1
  end
  if nil == callback or type(callback) ~= "function" then
    _SP.Logger.LogError("ThirdPartyCppEventCenter:RegisterCppEvent callback is invaild")
    return -1
  end
  local EventID, callhandle = self:MakeNewEvent(luaobject, callback, ...)
  if self.bIsPrintEventLog then
    _SP.Logger.Log(string.format("ThirdPartyCppEventCenter:RegisterCppEvent EThirdPartyLuaEvent : %d EventID : %d", EThirdPartyLuaEvent, _eventLinstenerID))
  end
  self.EventLinstenerTable[EThirdPartyLuaEvent] = self.EventLinstenerTable[EThirdPartyLuaEvent] or {}
  self.EventLinstenerTable[EThirdPartyLuaEvent][EventID] = callhandle
  self.EventIDTable[EventID] = EThirdPartyLuaEvent
  return EventID
end

function ThirdPartyCppEventCenter:MakeNewEvent(luaobject, callback, ...)
  _eventLinstenerID = _eventLinstenerID + 1
  local EventID = _eventLinstenerID
  local callhandle = {
    callback = callback,
    luaobject = luaobject,
    args = {
      ...
    },
    EventID = EventID
  }
  return EventID, callhandle
end

function ThirdPartyCppEventCenter:DispatchEventFromCpp(EThirdPartyLuaEvent, ...)
  if self.bIsPrintEventLog then
    _SP.Logger.Log(string.format("ThirdPartyCppEventCenter:DispatchEventFromCpp EThirdPartyLuaEvent : %d", EThirdPartyLuaEvent))
  end
  if self.EventLinstenerTable[EThirdPartyLuaEvent] == nil then
    _SP.Logger.Log(string.format("ThirdPartyCppEventCenter:DispatchEventFromCpp EThirdPartyLuaEvent : %d have not registed", EThirdPartyLuaEvent))
    return
  end
  for key, value in pairs(self.EventLinstenerTable[EThirdPartyLuaEvent]) do
    local callback = value.callback
    local luaobject = value.luaobject
    local args = value.args
    local callargs = {
      ...
    }
    for i = 1, #args do
      table.insert(callargs, args[i])
    end
    callback(luaobject, table.unpack(callargs))
  end
end

function ThirdPartyCppEventCenter:UnRegisterCppEvent(EventID)
  local EThirdPartyLuaEvent = self.EventIDTable[EventID]
  if nil == EThirdPartyLuaEvent then
    _SP.Logger.Log(string.format("ThirdPartyCppEventCenter:UnRegisterCppEvent EventIDTable[EventID] is nil EventID : %d ", EventID or 0))
    return
  end
  if self.bIsPrintEventLog then
    _SP.Logger.Log(string.format("ThirdPartyCppEventCenter:UnRegisterCppEvent EventID : %d EThirdPartyLuaEvent : %d", EventID, EThirdPartyLuaEvent))
  end
  if nil == self.EventLinstenerTable[EThirdPartyLuaEvent] then
    _SP.Logger.Log(string.format("ThirdPartyCppEventCenter:UnRegisterCppEvent EventLinstenerTable[EThirdPartyLuaEvent] is nil EventID : %d EThirdPartyLuaEvent : %d", EventID, EThirdPartyLuaEvent))
    return
  end
  if nil == self.EventLinstenerTable[EThirdPartyLuaEvent][EventID] then
    _SP.Logger.Log(string.format("ThirdPartyCppEventCenter:UnRegisterCppEvent EventLinstenerTable[EThirdPartyLuaEvent][EventID] is nil EventID : %d EThirdPartyLuaEvent : %d", EventID, EThirdPartyLuaEvent))
    return
  end
  self.EventIDTable[EventID] = nil
  self.EventLinstenerTable[EThirdPartyLuaEvent][EventID] = nil
end

return ThirdPartyCppEventCenter

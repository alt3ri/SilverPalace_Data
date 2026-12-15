local CppEventCenter = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
local _eventLinstenerID = 0

function CppEventCenter:OnInitialize(bIsPrintEventLog)
  self.profileName = "g_CppEventCenter"
  self.EventLinstenerTable = {}
  self.bIsPrintEventLog = bIsPrintEventLog
  self.EventIDTable = {}
  self.NoListenerEventLoggedTable = {}
  
  function _SP.DispatchEventFromCpp(ESPGameLuaEvent, ...)
    _SP.CppEventCenter:DispatchEventFromCpp(ESPGameLuaEvent, ...)
  end
end

function CppEventCenter:OnUnInitialize()
  self.EventLinstenerTable = {}
  self.EventIDTable = {}
  self.NoListenerEventLoggedTable = {}
end

function CppEventCenter:SetCurrentModuleType(ModuleType)
  local LuaEventCenter = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.ULuaEventCenter.StaticClass())
  if nil == LuaEventCenter then
    _SP.Logger.LogWarn(string.format("CppEventCenter:SetCurrentModuleType LuaEventCenter is nil"))
    return
  end
end

function CppEventCenter:RegisterCppEvent(ESPGameLuaEvent, luaobject, callback, ...)
  if nil == ESPGameLuaEvent then
    _SP.Logger.LogError("CppEventCenter:RegisterCppEvent ESPGameLuaEvent is nil")
    return -1
  end
  if nil == luaobject or type(luaobject) ~= "table" then
    _SP.Logger.LogError("CppEventCenter:RegisterCppEvent luaobject is invaild")
    return -1
  end
  if nil == callback or type(callback) ~= "function" then
    _SP.Logger.LogError("CppEventCenter:RegisterCppEvent callback is invaild")
    return -1
  end
  local EventID, callhandle = self:MakeNewEvent(luaobject, callback, ...)
  if self.bIsPrintEventLog then
    _SP.Logger.Log(string.format("CppEventCenter:RegisterCppEvent ESPGameLuaEvent : %d EventID : %d", ESPGameLuaEvent, _eventLinstenerID))
  end
  if 36 == ESPGameLuaEvent or 35 == ESPGameLuaEvent then
    _SP.Logger.Log(string.format("CppEventCenter:DispatchEventFromCpp ESPGameLuaEvent : %d", ESPGameLuaEvent))
  end
  self.EventLinstenerTable[ESPGameLuaEvent] = self.EventLinstenerTable[ESPGameLuaEvent] or {}
  self.EventLinstenerTable[ESPGameLuaEvent][EventID] = callhandle
  self.EventIDTable[EventID] = ESPGameLuaEvent
  self.NoListenerEventLoggedTable[ESPGameLuaEvent] = nil
  return EventID
end

function CppEventCenter:MakeNewEvent(luaobject, callback, ...)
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

function CppEventCenter:DispatchEventFromCpp(ESPGameLuaEvent, ...)
  if self.bIsPrintEventLog then
    _SP.Logger.Log(string.format("CppEventCenter:DispatchEventFromCpp ESPGameLuaEvent : %d", ESPGameLuaEvent))
  end
  if 36 == ESPGameLuaEvent or 35 == ESPGameLuaEvent then
    _SP.Logger.Log(string.format("CppEventCenter:DispatchEventFromCpp ESPGameLuaEvent : %d", ESPGameLuaEvent))
  end
  local eventListenerTable = self.EventLinstenerTable[ESPGameLuaEvent]
  if nil == eventListenerTable or nil == next(eventListenerTable) then
    if not self.NoListenerEventLoggedTable[ESPGameLuaEvent] then
      self.NoListenerEventLoggedTable[ESPGameLuaEvent] = true
      _SP.Logger.Log(string.format("CppEventCenter:DispatchEventFromCpp ESPGameLuaEvent : %d has no current listener (first occurrence)", ESPGameLuaEvent))
    end
    return
  end
  for key, value in pairs(eventListenerTable) do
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

function CppEventCenter:UnRegisterCppEvent(EventID)
  local ESPGameLuaEvent = self.EventIDTable[EventID]
  if nil == ESPGameLuaEvent then
    _SP.Logger.Log(string.format("CppEventCenter:UnRegisterCppEvent EventIDTable[EventID] is nil EventID : %d ", EventID or 0))
    return
  end
  if self.bIsPrintEventLog then
    _SP.Logger.Log(string.format("CppEventCenter:UnRegisterCppEvent EventID : %d ESPGameLuaEvent : %d", EventID, ESPGameLuaEvent))
  end
  if 36 == ESPGameLuaEvent or 35 == ESPGameLuaEvent then
    _SP.Logger.Log(string.format("CppEventCenter:DispatchEventFromCpp ESPGameLuaEvent : %d", ESPGameLuaEvent))
  end
  if nil == self.EventLinstenerTable[ESPGameLuaEvent] then
    _SP.Logger.Log(string.format("CppEventCenter:UnRegisterCppEvent EventLinstenerTable[ESPGameLuaEvent] is nil EventID : %d ESPGameLuaEvent : %d", EventID, ESPGameLuaEvent))
    return
  end
  if nil == self.EventLinstenerTable[ESPGameLuaEvent][EventID] then
    _SP.Logger.Log(string.format("CppEventCenter:UnRegisterCppEvent EventLinstenerTable[ESPGameLuaEvent][EventID] is nil EventID : %d ESPGameLuaEvent : %d", EventID, ESPGameLuaEvent))
    return
  end
  self.EventIDTable[EventID] = nil
  self.EventLinstenerTable[ESPGameLuaEvent][EventID] = nil
end

return CppEventCenter

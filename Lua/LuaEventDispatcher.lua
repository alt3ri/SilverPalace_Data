local LuaEventDispatcher = {}

function LuaEventDispatcher:OnConstruct()
  self.EventIDTable = {}
  self.EventListenerTable = {}
  self.EventListenerID = 0
end

function LuaEventDispatcher:OnInitialize(bPrintLog, PrintLogKey)
  self.bPrintLog = bPrintLog
  self.PrintLogKey = PrintLogKey
end

function LuaEventDispatcher:OnUnInitialize()
  self.EventIDTable = {}
  self.EventListenerTable = {}
  self.EventListenerID = 0
end

function LuaEventDispatcher:RegisterEvent(eventkey, luaobject, callback, ...)
  if self.bPrintLog then
    _SP.Logger.Log("LuaEventDispatcher:RegisterEvent PrintLogKey : " .. tostring(self.PrintLogKey) .. " eventkey : " .. tostring(eventkey))
  end
  if nil == luaobject or type(luaobject) ~= "table" then
    _SP.Logger.LogError("LuaEventDispatcher:RegisterEvent luaobject is invalid")
    return
  end
  if nil == callback or type(callback) ~= "function" then
    _SP.Logger.LogError("LuaEventDispatcher:RegisterEvent callback is invalid")
    return
  end
  local EventID, callhandle = self:MakeNewEventAction(luaobject, callback, ...)
  self.EventListenerTable[eventkey] = self.EventListenerTable[eventkey] or {}
  self.EventListenerTable[eventkey][EventID] = callhandle
  self.EventIDTable[EventID] = eventkey
  if self.bPrintLog then
    _SP.Logger.Log("LuaEventDispatcher:RegisterEvent PrintLogKey : " .. tostring(self.PrintLogKey) .. " eventKey : " .. tostring(eventkey) .. " eventID : " .. tostring(EventID))
  end
  return EventID
end

function LuaEventDispatcher:MakeNewEventAction(luaobject, callback, ...)
  self.EventListenerID = self.EventListenerID + 1
  local EventID = self.EventListenerID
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

function LuaEventDispatcher:UnRegisterEvent(EventID)
  if self.bPrintLog then
    _SP.Logger.Log("LuaEventDispatcher:UnRegisterEvent PrintLogKey : " .. tostring(self.PrintLogKey) .. " EventID : " .. tostring(EventID))
  end
  if self.EventIDTable[EventID] == nil then
    _SP.Logger.Log(string.format("LuaEventDispatcher:UnRegisterEvent EventIDTable[EventID] is nil EventID : %d ", tostring(EventID)))
  end
  local EventKey = self.EventIDTable[EventID]
  if nil == self.EventListenerTable[EventKey] then
    _SP.Logger.Log(string.format("LuaEventDispatcher:UnRegisterEvent EventListenerTable[EventKey] is nil EventID : %d EventKey : %d", EventID, EventKey))
  end
  if nil == self.EventListenerTable[EventKey][EventID] then
    _SP.Logger.Log(string.format("LuaEventDispatcher:UnRegisterEvent EventListenerTable[EventKey][EventID] is nil EventID : %d EventKey : %d", EventID, EventKey))
  end
  self.EventIDTable[EventID] = nil
  self.EventListenerTable[EventKey][EventID] = nil
end

function LuaEventDispatcher:DispatchEvent(EventKey, ...)
  if self.bPrintLog then
    _SP.Logger.Log("LuaEventDispatcher:DispatchEvent PrintLogKey : " .. tostring(self.PrintLogKey) .. " EventKey : " .. tostring(EventKey))
  end
  if self.EventListenerTable[EventKey] == nil then
    _SP.Logger.Log(string.format("LuaEventDispatcher:DispatchEvent EventKey : %s have not registed", tostring(EventKey)))
  end
  local eventTable = self.EventListenerTable[EventKey]
  if eventTable then
    local snapshot = _SP.CopyTable(eventTable, {})
    for key, value in pairs(snapshot) do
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
end

return _SP.LuaClass(LuaEventDispatcher)

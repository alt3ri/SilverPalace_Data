local LuaMulticastDelegate = {}

function LuaMulticastDelegate:OnConstruct()
  self.NextBindID = self.NextBindID or 1
  self.BindInfo = self.BindInfo or {}
  self.ProfileTag = {}
  self.BindIndexInfo = {}
  self.BindIndexInfo_PendingDestroy = {}
  self.BindInfo_CallArgs = {}
  self.bIsInBroadcast = false
end

function LuaMulticastDelegate:MarkAsWeakReference()
end

function LuaMulticastDelegate:Debug_Force()
end

function LuaMulticastDelegate:Register(luaobject, callback, ...)
  if type(callback) ~= "function" then
    _SP.Logger.LogWarn("LuaMulticastDelegate:Register callback is not a function")
    return -1
  end
  if type(luaobject) ~= "table" then
    _SP.Logger.LogWarn("LuaMulticastDelegate:Register luaobject is not a table")
    return -1
  end
  local BindID = self.NextBindID
  self.NextBindID = self.NextBindID + 1
  self.BindInfo_CallArgs[BindID] = {
    ...
  }
  if 0 == #self.BindInfo_CallArgs[BindID] then
    self.BindInfo_CallArgs[BindID] = nil
  else
    setmetatable(self.BindInfo_CallArgs[BindID], {__mode = "kv"})
  end
  local BindInfoItem = {
    luaobject = luaobject,
    callback = callback,
    args = self.BindInfo_CallArgs[BindID]
  }
  local SetWeakReference = false
  if true == SetWeakReference then
    setmetatable(BindInfoItem, {__mode = "kv"})
  end
  self.BindInfo[BindID] = BindInfoItem
  table.insert(self.BindIndexInfo, BindID)
  return BindID
end

function LuaMulticastDelegate:UnRegister(BindID)
  if not BindID then
    _SP.Logger.LogWarn("LuaMulticastDelegate:UnRegister, BindID is nil")
    return
  end
  if self.BindInfo[BindID] ~= nil then
    self.BindInfo[BindID] = nil
  end
  self.BindInfo_CallArgs[BindID] = nil
  local index = _SP.FindValueKeyInTbl(self.BindIndexInfo, BindID)
  if nil == index then
    if _SP.IsShipping then
      _SP.Logger.LogWarn(string.format("LuaMulticastDelegate:UnRegister, BindID=%s not found!", tostring(BindID)))
    else
    end
    return
  end
  if self.bIsInBroadcast == false then
    table.remove(self.BindIndexInfo, _SP.FindValueKeyInTbl(self.BindIndexInfo, BindID))
  else
    table.insert(self.BindIndexInfo_PendingDestroy, BindID)
  end
end

function LuaMulticastDelegate:MarkCallerWarning(WhiteList)
end

function LuaMulticastDelegate:Broadcast(...)
  if next(self.BindInfo) == nil then
    return
  end
  self.bIsInBroadcast = true
  for i = 1, #self.BindIndexInfo do
    local key = self.BindIndexInfo[i]
    local CallBackInfo = self.BindInfo[self.BindIndexInfo[i]]
    if nil == CallBackInfo then
      _SP.Logger.LogWarn("LuaMulticastDelegate:Broadcast CallBackInfo is nil, BindID : %s", tostring(self.BindIndexInfo[i]))
    else
      local bSafeCall = true
      local callback = CallBackInfo.callback
      if type(callback) ~= "function" then
        _SP.Logger.LogWarn("LuaMulticastDelegate:Broadcast callback is not a function")
        if nil ~= self.DebugInfo and nil ~= self.DebugInfo.BindTrace and nil ~= self.DebugInfo.BindTrace[key] then
          _SP.Logger.LogWarn("LuaMulticastDelegate:Broadcast callback is not a function, auto unregister %s RegisterStack : %s", tostring(key), tostring(self.DebugInfo.BindTrace[key]))
        end
        bSafeCall = false
      end
      local luaobject = CallBackInfo.luaobject
      if type(luaobject) ~= "table" then
        _SP.Logger.LogWarn("LuaMulticastDelegate:Broadcast luaobject is not a table")
        if nil ~= self.DebugInfo and nil ~= self.DebugInfo.BindTrace and nil ~= self.DebugInfo.BindTrace[key] then
          _SP.Logger.LogWarn("LuaMulticastDelegate:Broadcast luaobject is not a table, auto unregister %s RegisterStack : %s", tostring(key), tostring(self.DebugInfo.BindTrace[key]))
        end
        bSafeCall = false
      end
      if true == bSafeCall then
        local argCount = select("#", ...)
        local args = CallBackInfo.args
        if nil == args or #args <= 0 then
          if argCount > 0 then
            callback(luaobject, ...)
          else
            callback(luaobject)
          end
        elseif argCount > 0 then
          local callargs = {
            ...
          }
          for i = 1, #args do
            table.insert(callargs, args[i])
          end
          callback(luaobject, table.unpack(callargs))
        else
          callback(luaobject, table.unpack(args))
        end
      else
        _SP.Logger.LogWarn("LuaMulticastDelegate:Broadcast callback or luaobject is not a function")
      end
    end
  end
  self.bIsInBroadcast = false
  if #self.BindIndexInfo_PendingDestroy > 0 then
    for i = 1, #self.BindIndexInfo_PendingDestroy do
      local k = _SP.FindValueKeyInTbl(self.BindIndexInfo, self.BindIndexInfo_PendingDestroy[i])
      table.remove(self.BindIndexInfo, k)
    end
    self.BindIndexInfo_PendingDestroy = {}
  end
end

function LuaMulticastDelegate:RemoveAll()
  self.BindInfo = {}
  self.BindIndexInfo = {}
  self.BindInfo_CallArgs = {}
end

return _SP.LuaClass(LuaMulticastDelegate)

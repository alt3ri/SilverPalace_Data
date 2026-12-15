local LuaDelegate = {}

function LuaDelegate:OnConstruct(...)
  self.callbackinfo = nil
end

function LuaDelegate:Debug_Force()
end

function LuaDelegate:is_method_of(func, tbl)
  for k, v in pairs(tbl) do
    if v == func then
      return true, k
    end
  end
  return false
end

function LuaDelegate:Bind(luaobject, callback, ...)
  if type(callback) ~= "function" then
    _SP.Logger.LogWarn("LuaDelegate:Bind callback is not a function")
    return -1
  end
  if type(luaobject) ~= "table" then
    _SP.Logger.LogWarn("LuaDelegate:Bind luaobject is not a table")
    return -1
  end
  local callbackinfo = {
    luaobject = luaobject,
    callback = callback,
    args = {
      ...
    }
  }
  self.callbackinfo = callbackinfo
end

function LuaDelegate:Execute(...)
  if self.callbackinfo == nil then
    _SP.Logger.LogWarn("LuaDelegate:Execute this delegate have not binded")
    return
  end
  local callback = self.callbackinfo.callback
  local luaobject = self.callbackinfo.luaobject
  if type(callback) ~= "function" then
    _SP.Logger.LogWarn("LuaDelegate:Execute callback is not a function. If marco DELEGATE_AUTO_UNREGISTER is on, maybe the caller has been destructed")
    return
  end
  if type(luaobject) ~= "table" then
    _SP.Logger.LogWarn("LuaDelegate:Execute luaobject is not a table. If marco DELEGATE_AUTO_UNREGISTER is on, maybe the caller has been destructed")
    return
  end
  local callargs = {
    ...
  }
  local args = self.callbackinfo.args
  if nil ~= args then
    for i = 1, #args do
      table.insert(callargs, args[i])
    end
  end
  callback(luaobject, table.unpack(callargs))
end

function LuaDelegate:UnBind()
  self.callbackinfo = nil
end

function LuaDelegate:IsBinded()
  return self.callbackinfo ~= nil
end

function LuaDelegate:ExecuteIfBind(...)
  if self.callbackinfo == nil then
    return
  end
  self:Execute(...)
end

return _SP.LuaClass(LuaDelegate)

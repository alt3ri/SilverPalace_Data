local lc_B_LiveEventBus = {}

function lc_B_LiveEventBus:OnConstruct()
  self.Listeners = {}
  self._nextId = 0
end

function lc_B_LiveEventBus:Subscribe(luaobject, handler)
  if type(handler) ~= "function" then
    _SP.Logger.LogError("[LiveEventBus] handler must be function")
    return 0
  end
  self._nextId = self._nextId + 1
  table.insert(self.Listeners, {
    id = self._nextId,
    owner = luaobject,
    handler = handler
  })
  return self._nextId
end

function lc_B_LiveEventBus:Unsubscribe(handleId)
  for i = #self.Listeners, 1, -1 do
    if self.Listeners[i].id == handleId then
      table.remove(self.Listeners, i)
      return
    end
  end
end

function lc_B_LiveEventBus:UnsubscribeAll(luaobject)
  for i = #self.Listeners, 1, -1 do
    if self.Listeners[i].owner == luaobject then
      table.remove(self.Listeners, i)
    end
  end
end

function lc_B_LiveEventBus:Emit(event)
  local snapshot = {}
  for i, ls in ipairs(self.Listeners) do
    snapshot[i] = ls
  end
  for _, ls in ipairs(snapshot) do
    ls.handler(event)
  end
end

function lc_B_LiveEventBus:Clear()
  self.Listeners = {}
end

function lc_B_LiveEventBus:Count()
  return #self.Listeners
end

return _SP.LuaClass(lc_B_LiveEventBus)

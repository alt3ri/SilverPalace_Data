local ObjectPoolBase = {}
ObjectPoolBase.__index = ObjectPoolBase

function ObjectPoolBase:new(luaObject, createFunc, onResetFunc, onRecycleFunc, maxCount)
  local PoolObj = {
    _pool = {},
    luaObject = luaObject,
    createFunc = createFunc,
    onResetFunc = onResetFunc,
    onRecycleFunc = onRecycleFunc,
    maxCount = maxCount or 50,
    _num = 0
  }
  setmetatable(PoolObj, self)
  return PoolObj
end

function ObjectPoolBase:Prepare(Count, ...)
  for i = 1, Count do
    local obj = self.createFunc(self.luaObject, ...)
    self._pool[obj] = true
    self._num = self._num + 1
  end
end

function ObjectPoolBase:Get(...)
  local obj = next(self._pool)
  if obj then
    self.onResetFunc(self.luaObject, obj, ...)
    self._pool[obj] = nil
    self._num = self._num - 1
    return obj
  end
  obj = self.createFunc(self.luaObject, ...)
  return obj
end

function ObjectPoolBase:Recycle(obj)
  if not obj then
    return
  end
  self.onRecycleFunc(self.luaObject, obj)
  if self._num >= self.maxCount then
    return
  end
  self._pool[obj] = true
  self._num = self._num + 1
end

return ObjectPoolBase

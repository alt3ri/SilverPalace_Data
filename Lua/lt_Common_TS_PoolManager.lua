local lt_Common_TS_PoolManager = {}

function lt_Common_TS_PoolManager:OnConstruct()
  self._pools = {}
  self._poolTemplateClass = {}
end

function lt_Common_TS_PoolManager:Register(PoolName, PoolClassTempPath, customPoolSize)
  if nil == PoolName then
    return false
  end
  self._poolTemplateClass[PoolName] = _SP.MakeClass(PoolClassTempPath)
  if nil == self._poolTemplateClass[PoolName] then
    return false
  end
  if nil == customPoolSize then
    customPoolSize = 50
  end
  self._pools[PoolName] = _SP.BaseType.ObjectPool:new(self, self._InnerMakePoolObject, self._InnerResetPoolObject, self._InnerRecyclePoolObject, customPoolSize)
  return true
end

function lt_Common_TS_PoolManager:Unregister(PoolName)
  self._pools[PoolName] = nil
end

function lt_Common_TS_PoolManager:ClearAllPool()
  self._pools = {}
  self._poolTemplateClass = {}
end

function lt_Common_TS_PoolManager:GetPoolObject(PoolName, ...)
  if self._pools[PoolName] == nil then
    return nil
  end
  return self._pools[PoolName]:Get(PoolName, ...)
end

function lt_Common_TS_PoolManager:RecyclePoolObject(PoolName, Object)
  if self._pools[PoolName] == nil then
    return false
  end
  self._pools[PoolName]:Recycle(Object)
end

function lt_Common_TS_PoolManager:_InnerMakePoolObject(PoolName, ...)
  if self._pools[PoolName] == nil then
    return nil
  end
  return self._poolTemplateClass[PoolName].New(...)
end

function lt_Common_TS_PoolManager:_InnerResetPoolObject(PoolObj, ...)
  PoolObj:OnConstruct(select(2, ...))
end

function lt_Common_TS_PoolManager:_InnerRecyclePoolObject()
end

function lt_Common_TS_PoolManager:GetPoolTemplateName(LuaTablePathString)
  local pathArray = _SP.SPUtil.split(LuaTablePathString, "/")
  return pathArray[#pathArray]
end

return lt_Common_TS_PoolManager

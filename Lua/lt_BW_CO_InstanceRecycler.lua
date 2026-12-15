local lt_BW_CO_InstanceRecycler = {}
local InstanceClass = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/Instance/lt_BW_CO_Instance")

function lt_BW_CO_InstanceRecycler:New(ownerSystem, destroyQueueSize)
  local obj = {
    OwnerSystem = ownerSystem,
    DestroyQueueSize = destroyQueueSize,
    InstancePool = {},
    DestroyQueue = {},
    DestroyQueueMap = {},
    ItemsPendingForceDestroy = {},
    PendingForceDestroyItemNum = 0
  }
  
  function obj.DestroyCallback(uuid, clearData)
    ownerSystem:DestroyObjectInternal(uuid, clearData)
  end
  
  setmetatable(obj, {__index = self})
  return obj
end

function lt_BW_CO_InstanceRecycler:InitializeInstancePool(poolSize)
  self.InstancePool = {}
  for i = 1, poolSize do
    local instance = InstanceClass.New(self.OwnerSystem)
    table.insert(self.InstancePool, instance)
  end
end

function lt_BW_CO_InstanceRecycler:AllocateInstance()
  local PoolSize = #self.InstancePool
  if PoolSize > 0 then
    local instance = self.InstancePool[PoolSize]
    self.InstancePool[PoolSize] = nil
    return instance
  else
    return InstanceClass.New(self.OwnerSystem)
  end
end

function lt_BW_CO_InstanceRecycler:ReleaseInstance(instance)
  if nil ~= instance then
    instance.Delegate_OnEnterOperateState:UnBind()
    instance.Delegate_OnEnterDestroyState:UnBind()
    instance.Delegate_OnStartSpawnFly:UnBind()
    instance:DestroyObject()
    self.InstancePool[#self.InstancePool + 1] = instance
  end
end

function lt_BW_CO_InstanceRecycler:ScheduleDestroy(uuid, clearData)
  if self.DestroyQueueMap[uuid] ~= nil then
    if true == clearData then
      self.DestroyQueueMap[uuid] = true
    end
    return
  end
  self.DestroyQueue[#self.DestroyQueue + 1] = uuid
  self.DestroyQueueMap[uuid] = clearData
end

function lt_BW_CO_InstanceRecycler:ConsumePendingDestroys()
  local count = 0
  while count < self.DestroyQueueSize and #self.DestroyQueue > 0 do
    local uuid = table.remove(self.DestroyQueue, 1)
    local clearData = self.DestroyQueueMap[uuid]
    self.DestroyQueueMap[uuid] = nil
    self.DestroyCallback(uuid, clearData)
    count = count + 1
  end
end

function lt_BW_CO_InstanceRecycler:ScheduleForceDestroy(uuid, delayTime)
  if self.ItemsPendingForceDestroy[uuid] ~= nil then
    return
  end
  self.ItemsPendingForceDestroy[uuid] = math.max(delayTime or 0.0, 0.0)
  self.PendingForceDestroyItemNum = self.PendingForceDestroyItemNum + 1
end

function lt_BW_CO_InstanceRecycler:TickForceDestroy(deltaTime)
  if self.PendingForceDestroyItemNum <= 0 then
    return
  end
  local toDestroy = {}
  local newRemainingTime = 0
  for uuid, remainingTime in pairs(self.ItemsPendingForceDestroy) do
    newRemainingTime = remainingTime - deltaTime
    self.ItemsPendingForceDestroy[uuid] = newRemainingTime
    if newRemainingTime <= 0 then
      toDestroy[#toDestroy + 1] = uuid
    end
  end
  for _, uuid in ipairs(toDestroy) do
    self.DestroyCallback(uuid, true)
  end
end

function lt_BW_CO_InstanceRecycler:HasPendingForceDestroy(uuid)
  return self.ItemsPendingForceDestroy[uuid] ~= nil
end

function lt_BW_CO_InstanceRecycler:ClearPendingForceDestroy(uuid)
  if self.ItemsPendingForceDestroy[uuid] ~= nil then
    self.ItemsPendingForceDestroy[uuid] = nil
    self.PendingForceDestroyItemNum = self.PendingForceDestroyItemNum - 1
  end
end

function lt_BW_CO_InstanceRecycler:Tick(deltaTime)
  self:ConsumePendingDestroys()
  self:TickForceDestroy(deltaTime)
end

function lt_BW_CO_InstanceRecycler:Clear()
  self.InstancePool = {}
  self.DestroyQueue = {}
  self.DestroyQueueMap = {}
  self.ItemsPendingForceDestroy = {}
  self.PendingForceDestroyItemNum = 0
end

return lt_BW_CO_InstanceRecycler

local ScenarioObjectPool = _SP.LuaClass()

function ScenarioObjectPool:OnConstruct(CreateFunc, ResetFunc, DestroyFunc, MaxSize)
  self._Pool = {}
  self._AllObjects = {}
  self._CreateFunc = CreateFunc
  self._ResetFunc = ResetFunc
  self._DestroyFunc = DestroyFunc
  self._MaxSize = MaxSize or 0
  self._CurrentSize = 0
  self._TotalCreated = 0
end

function ScenarioObjectPool:PreCreate(Count)
  if nil == Count or Count <= 0 then
    _SP.Logger.LogWarn("PreCreate count is nil or <= 0, ignore")
    return
  end
  local LeftCount = self._MaxSize - self._CurrentSize
  if Count > LeftCount then
    _SP.Logger.Log("PreCreate count %d, but only %d left in pool", Count, LeftCount)
  end
  Count = math.max(math.min(Count, LeftCount), 0)
  for I = 1, Count do
    local Obj = self._CreateFunc()
    self:_RecycleInternal(Obj)
  end
end

function ScenarioObjectPool:Get(...)
  local Obj
  if self._CurrentSize > 0 then
    Obj = table.remove(self._Pool)
    self._CurrentSize = self._CurrentSize - 1
    local Func = self._ResetFunc
    if Func then
      Func(Obj, ...)
    end
  else
    Obj = self._CreateFunc()
    self._TotalCreated = self._TotalCreated + 1
    self._AllObjects[Obj] = true
  end
  return Obj
end

function ScenarioObjectPool:Recycle(Obj)
  if not Obj then
    return
  end
  local isFromPool = self._AllObjects[Obj]
  if not isFromPool then
    _SP.Logger.Log("Recycle object %s, but it is not created by pool", tostring(Obj))
    return
  end
  local onRecycle = Obj.OnRecycle
  if type(onRecycle) == "function" then
    Obj:OnRecycle()
  end
  self:_RecycleInternal(Obj)
end

function ScenarioObjectPool:_RecycleInternal(Obj)
  if self._MaxSize > 0 and self._CurrentSize >= self._MaxSize then
    if self._DestroyFunc ~= nil then
      self._DestroyFunc(Obj)
    end
    self._AllObjects[Obj] = nil
    return
  end
  table.insert(self._Pool, Obj)
  self._CurrentSize = self._CurrentSize + 1
end

function ScenarioObjectPool:GetAvailableCount()
  return self._CurrentSize
end

function ScenarioObjectPool:GetTotalCreated()
  return self._TotalCreated
end

function ScenarioObjectPool:GetInUseCount()
  return self._TotalCreated - self._CurrentSize
end

function ScenarioObjectPool:Clear(bDestroyAll)
  for I, Obj in ipairs(self._Pool) do
    if self._DestroyFunc ~= nil then
      self._DestroyFunc(Obj)
    end
    self._AllObjects[Obj] = nil
  end
  self._Pool = {}
  self._CurrentSize = 0
  if bDestroyAll then
    for Obj in pairs(self._AllObjects) do
      if self._DestroyFunc ~= nil then
        self._DestroyFunc(Obj)
      end
    end
    self._AllObjects = {}
    self._TotalCreated = 0
  end
end

function ScenarioObjectPool:GetStats()
  return {
    Available = self._CurrentSize,
    InUse = self._TotalCreated - self._CurrentSize,
    TotalCreated = self._TotalCreated,
    MaxSize = self._MaxSize
  }
end

return ScenarioObjectPool

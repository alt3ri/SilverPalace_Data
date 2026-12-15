local ScenarioCppObjectCache = _SP.LuaClass()

function ScenarioCppObjectCache:OnConstruct(DataType)
  self._ObjectHandleCaches = {}
end

function ScenarioCppObjectCache:OnInitialize()
  self._ScenarioPlayerManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UScenarioPlayerManager.StaticClass())
  if self._ScenarioPlayerManager == nil then
    _SP.Logger.LogError("ScenarioPlayerManager is nil")
  end
end

function ScenarioCppObjectCache:OnUninitialize()
  self:ReleaseAll()
end

function ScenarioCppObjectCache:AcquireObject(DataType)
  if nil == DataType then
    _SP.Logger.LogError("ScenarioCppObjectCache:AcquireObject DataType is nil")
    return nil
  end
  local Uid = self._ScenarioPlayerManager.AcquireUid(_SP.GetWorld(), DataType)
  if nil == Uid or -1 == Uid then
    _SP.Logger.LogError(string.format("ScenarioCppObjectCache:AcquireObject AcquireUid Failed: Uid: %s", Uid))
    return nil
  end
  local Obj = self._ScenarioPlayerManager.GetObject(_SP.GetWorld(), DataType, Uid)
  if nil == Obj then
    _SP.Logger.LogError("ScenarioCppObjectCache:AcquireObject Failed")
    return nil
  end
  local Handle = {DataType = DataType, Uid = Uid}
  self._ObjectHandleCaches[Handle] = true
  return Handle
end

function ScenarioCppObjectCache:GetObject(Handle)
  local IsExist = self._ObjectHandleCaches[Handle]
  if not IsExist then
    _SP.Logger.LogWarn("ScenarioCppObjectCache:Release Failed, Handle is not in cache")
    return nil
  end
  return self._ScenarioPlayerManager.GetObject(_SP.GetWorld(), Handle.DataType, Handle.Uid)
end

function ScenarioCppObjectCache:Release(Handle)
  if nil == Handle then
    _SP.Logger.LogWarn("ScenarioCppObjectCache:Release Failed, Handle is nil")
    return
  end
  local IsExist = self._ObjectHandleCaches[Handle]
  if not IsExist then
    _SP.Logger.LogWarn("ScenarioCppObjectCache:Release Failed, Handle is not in cache")
    return
  end
  self._ObjectHandleCaches[Handle] = nil
  self._ScenarioPlayerManager.ReleaseObject(_SP.GetWorld(), Handle.DataType, Handle.Uid)
end

function ScenarioCppObjectCache:ReleaseAll()
  _SP.Logger.Log("ScenarioCppObjectCache:ReleaseAll Start --------------------")
  for Handle, _ in pairs(self._ObjectHandleCaches) do
    _SP.Logger.LogWarn(string.format("ScenarioCppObjectCache:ReleaseAll Memory Leak, Release DataType: %s Uid: %s", Handle.DataType, Handle.Uid))
    self._ScenarioPlayerManager.ReleaseObject(_SP.GetWorld(), Handle.DataType, Handle.Uid)
  end
  self._ObjectHandleCaches = {}
end

return ScenarioCppObjectCache

local lt_HD_RuntimeEditStateActor = {}
lt_HD_RuntimeEditStateActor.__index = lt_HD_RuntimeEditStateActor
lt_HD_RuntimeEditStateActor.LoadTag = "HomeDecorationRuntimeEdit"

function lt_HD_RuntimeEditStateActor:New()
  return setmetatable({
    Config = nil,
    LoadManager = nil,
    WorldProvider = nil,
    TypeConversion = nil,
    IsRuntimeEditState = nil,
    CurrentActor = nil,
    LoadHandle = nil,
    bLoading = false
  }, lt_HD_RuntimeEditStateActor)
end

function lt_HD_RuntimeEditStateActor:SetDependencies(Dependencies)
  Dependencies = Dependencies or {}
  self.Config = Dependencies.Config
  self.LoadManager = Dependencies.LoadManager
  self.WorldProvider = Dependencies.WorldProvider
  self.TypeConversion = Dependencies.TypeConversion
  self.IsRuntimeEditState = Dependencies.IsRuntimeEditState
end

function lt_HD_RuntimeEditStateActor:Request()
  if self.CurrentActor ~= nil or self.bLoading then
    _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>Request  request ignored, already active or loading, HasActor=%s, bLoading=%s", tostring(self.CurrentActor ~= nil), tostring(self.bLoading)))
    return false
  end
  local ActorPath = self.Config and self.Config.RuntimeEditStateActorPath or nil
  if "string" ~= type(ActorPath) or "" == ActorPath then
    return false
  end
  if nil == self.LoadManager or nil == self.WorldProvider or nil == self.TypeConversion then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>Request  dependencies unavailable, ActorPath=%s", tostring(ActorPath)))
    return false
  end
  self.bLoading = true
  local LoadHandle = self.LoadManager:AsyncLoadAsset(ActorPath, self, self.OnLoaded, {}, lt_HD_RuntimeEditStateActor.LoadTag)
  if nil == LoadHandle or LoadHandle <= 0 then
    self.bLoading = false
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>Request  async load rejected, ActorPath=%s, LoadHandle=%s", tostring(ActorPath), tostring(LoadHandle)))
    return false
  end
  self.LoadHandle = LoadHandle
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>Request  load requested, ActorPath=%s, LoadHandle=%s", tostring(ActorPath), tostring(LoadHandle)))
  return true
end

function lt_HD_RuntimeEditStateActor:OnLoaded(Handle, ActorObject, ErrorCode)
  if self.LoadHandle ~= Handle then
    _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>OnLoaded  stale callback, skip spawn, Handle=%s", tostring(Handle)))
    return
  end
  self.bLoading = false
  self.LoadHandle = nil
  self:SpawnLoadedActor(Handle, ActorObject, ErrorCode)
  self:ReleaseLoadHandle(Handle)
end

function lt_HD_RuntimeEditStateActor:SpawnLoadedActor(Handle, ActorObject, ErrorCode)
  local LoadError = _SP.LoadManager and _SP.LoadManager.LoadError or nil
  if nil ~= ErrorCode and nil ~= LoadError and ErrorCode ~= LoadError.Success then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>SpawnLoadedActor  load failed, Handle=%s, ErrorCode=%s", tostring(Handle), tostring(ErrorCode)))
    return false
  end
  if nil == ActorObject then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>SpawnLoadedActor  asset unavailable, Handle=%s", tostring(Handle)))
    return false
  end
  if nil == self.IsRuntimeEditState or self.IsRuntimeEditState() ~= true then
    _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>SpawnLoadedActor  runtime edit state already exited, skip spawn, Handle=%s", tostring(Handle)))
    return false
  end
  if nil ~= self.CurrentActor then
    _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>SpawnLoadedActor  actor already created, skip spawn, Handle=%s", tostring(Handle)))
    return false
  end
  local World = self.WorldProvider()
  if nil == World then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>SpawnLoadedActor  world unavailable, Handle=%s", tostring(Handle)))
    return false
  end
  local Origin = _SP.BaseType.FVector:new(0, 0, 0)
  local Rotation = _SP.BaseType.FRotator:new(0, 0, 0)
  local Transform = self.TypeConversion.NewTransform(Origin, Rotation)
  local Actor = World:SpawnActor(ActorObject, Transform, UE.ESpawnActorCollisionHandlingMethod.AlwaysSpawn)
  if nil == Actor then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>SpawnLoadedActor  spawn failed, Handle=%s", tostring(Handle)))
    return false
  end
  if nil == self.IsRuntimeEditState or self.IsRuntimeEditState() ~= true then
    if Actor:IsValid() and nil ~= Actor.K2_DestroyActor then
      Actor:K2_DestroyActor()
    end
    _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>SpawnLoadedActor  runtime edit state exited during spawn, actor destroyed, Handle=%s", tostring(Handle)))
    return false
  end
  self.CurrentActor = Actor
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>SpawnLoadedActor  actor spawned, Handle=%s, Location=%s, Note=post process material may need first-use shader compilation before outline appears", tostring(Handle), tostring(Actor:K2_GetActorLocation())))
  return true
end

function lt_HD_RuntimeEditStateActor:ReleasePendingLoadEvent(ActorPath)
  local DelegateEntry = _SP.DelegateEntry
  local EventIDTable = DelegateEntry and DelegateEntry.EventIDTable
  if nil == EventIDTable then
    return false
  end
  local bReleased = false
  for DelegateID, Event in pairs(EventIDTable) do
    if type(Event) == "table" and Event.LuaObject == self and Event.Callback == self.OnLoaded and (nil == ActorPath or Event.Path == ActorPath) then
      EventIDTable[DelegateID] = nil
      bReleased = true
    end
  end
  return bReleased
end

function lt_HD_RuntimeEditStateActor:ReleaseLoadHandle(LoadHandle)
  if nil == LoadHandle or LoadHandle <= 0 then
    return false
  end
  if nil == self.LoadManager or nil == self.LoadManager.ReleaseLoadHandle then
    return false
  end
  local bReleased, ReleaseError = pcall(self.LoadManager.ReleaseLoadHandle, self.LoadManager, LoadHandle)
  if not bReleased then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_RuntimeEditStateActor=>ReleaseLoadHandle  release failed, LoadHandle=%s, Error=%s", tostring(LoadHandle), tostring(ReleaseError)))
    return false
  end
  return true
end

function lt_HD_RuntimeEditStateActor:Destroy()
  self.bLoading = false
  local LoadHandle = self.LoadHandle
  self.LoadHandle = nil
  if nil ~= LoadHandle then
    self:ReleaseLoadHandle(LoadHandle)
    self:ReleasePendingLoadEvent(self.Config and self.Config.RuntimeEditStateActorPath or nil)
  end
  local Actor = self.CurrentActor
  self.CurrentActor = nil
  if nil == Actor then
    _SP.Logger.Log("[HomeDecoration] lt_HD_RuntimeEditStateActor=>Destroy  no runtime edit state actor to destroy")
    return false
  end
  if Actor:IsValid() and nil ~= Actor.K2_DestroyActor then
    Actor:K2_DestroyActor()
    _SP.Logger.Log("[HomeDecoration] lt_HD_RuntimeEditStateActor=>Destroy  runtime edit state actor destroyed")
    return true
  end
  _SP.Logger.LogWarn("[HomeDecoration] lt_HD_RuntimeEditStateActor=>Destroy  runtime edit state actor already invalid")
  return false
end

return lt_HD_RuntimeEditStateActor

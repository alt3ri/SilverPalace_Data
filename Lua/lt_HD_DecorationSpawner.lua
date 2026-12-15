local lt_HD_DecorationSpawnRequestHandle = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/HomeDecoration/Spawner/lt_HD_DecorationSpawnRequestHandle")
local lt_HD_SoftDecorationSpawner = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/HomeDecoration/Spawner/lt_HD_SoftDecorationSpawner")
local lt_HD_DecorationSpawner = {}
lt_HD_DecorationSpawner.__index = lt_HD_DecorationSpawner

function lt_HD_DecorationSpawner:New(Config, Dependencies)
  return setmetatable({
    Config = Config,
    SoftSpawner = Dependencies.SoftSpawner or lt_HD_SoftDecorationSpawner:New(Config, Dependencies.ObjectLoaderSystem),
    bDestroyed = false
  }, lt_HD_DecorationSpawner)
end

function lt_HD_DecorationSpawner:SpawnAsync(Request, CallbackOwner, Callback)
  local SpawnSpec = Request and Request.SpawnSpec or nil
  if self.bDestroyed or self.SoftSpawner == nil or nil == SpawnSpec or SpawnSpec.SpawnRoute ~= self.Config.SpawnRoute.Soft then
    Callback(CallbackOwner, Request and Request.Context or nil, Request and Request.DecorationItemID or nil, nil, false)
    return nil
  end
  local ConcreteRequest = {
    Context = Request.Context,
    DecorationItemID = Request.DecorationItemID,
    EntryID = SpawnSpec.EntryID,
    ConfigSnapshot = Request.ConfigSnapshot,
    Transform = Request.Transform,
    Anchor = Request.Anchor
  }
  local RequestID = self.SoftSpawner:SpawnAsync(ConcreteRequest, CallbackOwner, Callback)
  return lt_HD_DecorationSpawnRequestHandle:New(self.SoftSpawner, RequestID)
end

function lt_HD_DecorationSpawner:Destroy()
  if self.bDestroyed then
    return
  end
  self.bDestroyed = true
  if self.SoftSpawner ~= nil then
    self.SoftSpawner:Destroy()
    self.SoftSpawner = nil
  end
end

return lt_HD_DecorationSpawner

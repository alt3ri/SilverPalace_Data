local SM_Common_Map = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Map.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Map/SMC_Common_Map"):New()
SM_Common_Map.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Map/SL_Common_Map"):New()

function SM_Common_Map:OnConstruct(MainModuleConfig)
  self.TagTypeNameMap = {}
  for TagTypeName, TagType in pairs(_SP.DataManager.DataEnumTypeConfig.MapTagType) do
    self.TagTypeNameMap[TagType] = string.format("%s(%d)", TagTypeName, TagType)
  end
  self.LayerTypeNameMap = {}
  for LayerTypeName, LayerType in pairs(_SP.DataManager.DataEnumTypeConfig.MapLayerType) do
    self.LayerTypeNameMap[LayerType] = string.format("%s(%d)", LayerTypeName, LayerType)
  end
  self.bDebugCtrlClick = false
  self.Delegate_DebugCtrlClick = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnOpenBigMap = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnCloseBigMap = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_BigMapPrepareData = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DynamicSetTagNotifyMap = {}
  self.SetTagNotifyMap = {}
  self.RemoveTagNotifyMap = {}
end

function SM_Common_Map:OnInitialize(MainModuleConfig)
end

function SM_Common_Map:OnUnInitialize()
end

function SM_Common_Map:GetTagParam()
  local MapSys = self.SubSystems.Map
  return MapSys:GetTagParam()
end

function SM_Common_Map:GetTagTypeName(TagType)
  local TagTypeName = self.TagTypeNameMap[TagType]
  if not TagTypeName then
    _SP.Logger.LogError("SM_Common_Map:GetTagTypeName unknown TagType: %s", tostring(TagType))
    return "Unknown"
  end
  return TagTypeName
end

function SM_Common_Map:GetLayerTypeName(LayerType)
  local LayerTypeName = self.LayerTypeNameMap[LayerType]
  if not LayerTypeName then
    _SP.Logger.LogError("SM_Common_Map:GetLayerTypeName unknown LayerType: %s", tostring(LayerType))
    return "Unknown"
  end
  return LayerTypeName
end

function SM_Common_Map:RegisterDynamicSetTagNotify(TagType, LuaObject, Callback, ...)
  local Delegate = self.DynamicSetTagNotifyMap[TagType]
  if not Delegate then
    Delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self.DynamicSetTagNotifyMap[TagType] = Delegate
  end
  return Delegate:Register(LuaObject, Callback, ...)
end

function SM_Common_Map:UnRegisterDynamicSetTagNotify(TagType, BindId)
  local Delegate = self.DynamicSetTagNotifyMap[TagType]
  if not Delegate then
    _SP.Logger.LogError("SM_Common_Map:UnRegisterDynamicSetTagNotify TagType not found, TagType: %q", TagType)
    return
  end
  Delegate:UnRegister(BindId)
end

function SM_Common_Map:CallDynamicSetTagDelegate(TagType, WorldID, TagID)
  local Delegate = self.DynamicSetTagNotifyMap[TagType]
  if Delegate then
    Delegate:Broadcast(TagType, WorldID, TagID)
  end
end

function SM_Common_Map:RegisterSystemSetTagNotify(SystemIndex, LuaObject, Callback, ...)
  local Delegate = self.SetTagNotifyMap[SystemIndex]
  if not Delegate then
    Delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self.SetTagNotifyMap[SystemIndex] = Delegate
    local MapStream = self:GetSubModuleSystem("MapStreaming")
    MapStream:AddAttentSystemIndex(SystemIndex)
  end
  return Delegate:Register(LuaObject, Callback, ...)
end

function SM_Common_Map:UnRegisterSystemSetTagNotify(SystemIndex, BindId)
  local Delegate = self.SetTagNotifyMap[SystemIndex]
  if not Delegate then
    _SP.Logger.LogError("SM_Common_Map:UnRegisterSystemSetTagNotify SystemIndex not found, SystemIndex: %q", SystemIndex)
    return
  end
  local MapStream = self:GetSubModuleSystem("MapStreaming")
  MapStream:RemoveAttentSystemIndex(SystemIndex)
  Delegate:UnRegister(BindId)
end

function SM_Common_Map:RegisterSystemRemoveTagNotify(SystemIndex, LuaObject, Callback, ...)
  local Delegate = self.RemoveTagNotifyMap[SystemIndex]
  if not Delegate then
    Delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self.RemoveTagNotifyMap[SystemIndex] = Delegate
  end
  return Delegate:Register(LuaObject, Callback, ...)
end

function SM_Common_Map:UnRegisterSystemRemoveTagNotify(SystemIndex, BindId)
  local Delegate = self.RemoveTagNotifyMap[SystemIndex]
  if not Delegate then
    _SP.Logger.LogError("SM_Common_Map:UnRegisterSystemRemoveTagNotify SystemIndex not found, SystemIndex: %q", SystemIndex)
    return
  end
  Delegate:UnRegister(BindId)
end

function SM_Common_Map:CallSetTagDelegate(SystemIndex, InstanceIDList)
  local MapStream = self.SubSystems.MapStreaming
  MapStream:SetDelegateBroadcast(SystemIndex, InstanceIDList)
end

function SM_Common_Map:EnableMiniMapStream(MapWorldSizeX, MapWorldSizeY)
  local MapStream = self:GetSubModuleSystem("MapStreaming")
  MapStream:EnableMiniMapStreaming(MapWorldSizeX, MapWorldSizeY)
end

function SM_Common_Map:DisableMiniMapStream()
  local MapStream = self:GetSubModuleSystem("MapStreaming")
  MapStream:DisableMiniMapStreaming()
end

function SM_Common_Map:RegisterOpenBigMapCallback(LuaObject, Callback, ...)
  return self.Delegate_OnOpenBigMap:Register(LuaObject, Callback, ...)
end

function SM_Common_Map:UnRegisterOpenBigMapCallback(BindId)
  self.Delegate_OnOpenBigMap:UnRegister(BindId)
end

function SM_Common_Map:RegisterCloseBigMapCallback(LuaObject, Callback, ...)
  return self.Delegate_OnCloseBigMap:Register(LuaObject, Callback, ...)
end

function SM_Common_Map:UnRegisterCloseBigMapCallback(BindId)
  self.Delegate_OnCloseBigMap:UnRegister(BindId)
end

function SM_Common_Map:RegisterBigMapPrepareDataCallback(LuaObject, Callback, ...)
  return self.Delegate_BigMapPrepareData:Register(LuaObject, Callback, ...)
end

function SM_Common_Map:UnRegisterBigMapPrepareDataCallback(BindId)
  self.Delegate_BigMapPrepareData:UnRegister(BindId)
end

function SM_Common_Map:BuildBigMapSystemData()
  local MapSys = self:GetSubModuleSystem("Map")
  MapSys:BuildBigMapSystemData()
end

function SM_Common_Map:ReleaseBigMapSystemData()
  local MapSys = self:GetSubModuleSystem("Map")
  MapSys:ReleaseBigMapSystemData()
end

function SM_Common_Map:NeedAutoTickSystem()
  return true
end

function SM_Common_Map:UpdateTagLocationInTrack(WorldID, TagType, TagID, X, Y, Z)
  local MapSystem = self:GetSubModuleSystem("Map")
  MapSystem:UpdateTagLocationInTrack(WorldID, TagType, TagID, X, Y, Z)
end

function SM_Common_Map:HasTagData(WorldID, TagType, TagID)
  local MapSystem = self:GetSubModuleSystem("Map")
  return MapSystem:GetTagData(WorldID, TagType, TagID) ~= nil
end

function SM_Common_Map:GetTagData(WorldID, TagType, TagID)
  local MapSystem = self:GetSubModuleSystem("Map")
  return MapSystem:GetTagData(WorldID, TagType, TagID)
end

function SM_Common_Map:SetTagData(WorldID, TagType, TagID, TagParam)
  local MapSystem = self:GetSubModuleSystem("Map")
  MapSystem:SetTagData(WorldID, TagType, TagID, TagParam)
end

function SM_Common_Map:RemoveTagData(WorldID, TagType, TagID, bRemoveTrack)
  local MapSystem = self:GetSubModuleSystem("Map")
  MapSystem:RemoveTagData(WorldID, TagType, TagID, bRemoveTrack)
end

function SM_Common_Map:SetTrackTag(TrackType, WorldID, TagType, TagID)
  local MapSystem = self:GetSubModuleSystem("Map")
  MapSystem:SetTrackTag(TrackType, WorldID, TagType, TagID)
end

function SM_Common_Map:SetTagLockWhitelist(WorldID, TagType, TagID)
  local MapUnlockSystem = self:GetSubModuleSystem("MapTagUnlock")
  MapUnlockSystem:SetTagLockWhitelist(WorldID, TagType, TagID)
end

function SM_Common_Map:RemoveTagLockWhitelist(WorldID, TagType, TagID)
  local MapUnlockSystem = self:GetSubModuleSystem("MapTagUnlock")
  MapUnlockSystem:RemoveTagLockWhitelist(WorldID, TagType, TagID)
end

function SM_Common_Map:IsTagInLockWhitelist(WorldID, TagType, TagID)
  local MapUnlockSystem = self:GetSubModuleSystem("MapTagUnlock")
  return MapUnlockSystem:IsTagInLockWhitelist(WorldID, TagType, TagID)
end

return SM_Common_Map

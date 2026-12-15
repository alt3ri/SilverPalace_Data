local SM_BW_CollectionObject = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_CollectionObject.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_CollectionObject/SMC_BW_CollectionObject"):New()
SM_BW_CollectionObject.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_CollectionObject/SL_BW_CollectionObject"):New()

function SM_BW_CollectionObject:OnInitialize(MainModuleConfig)
  self.bShowDebugCollectObjID = false
  self.bForceStreamCollectionObj = false
end

function SM_BW_CollectionObject:NeedAutoTickSystem()
  return true
end

function SM_BW_CollectionObject:OnUnInitialize(MainModuleConfig)
end

function SM_BW_CollectionObject:GetNearestObjTransform()
  return self.SubSystems.CollectionSystem:GetNearestObjTransform()
end

function SM_BW_CollectionObject:SpawnCollectObjDropChest(InChestTemplateID)
  return self.SubSystems.DynamicCollectionSystem:SpawnCollectObjDropChest(InChestTemplateID)
end

function SM_BW_CollectionObject:GetNearestRadarObjInfo()
  return self.SubSystems.CollectionSystem:GetNearestRadarObjInfo()
end

function SM_BW_CollectionObject:GetNearestCoreCollectionLocation(InCoreCollectionID)
  return self.SubSystems.WorldCollectionSystem:GetNearestCoreCollectionLocation(InCoreCollectionID)
end

function SM_BW_CollectionObject:GetCollectionLocationFromInstanceID(InCollectionInstanceID)
  return self.SubSystems.WorldCollectionSystem:GetCollectionLocationFromInstanceID(InCollectionInstanceID)
end

function SM_BW_CollectionObject:GetObjTransform(InLocateID)
  return self.SubSystems.CollectionSystem:GetObjTransform(InLocateID)
end

function SM_BW_CollectionObject:InitWantedPosterCollectionList(InSubRegionIDs)
  return self.SubSystems.CollectionSystem:InitWantedPosterCollectionList(InSubRegionIDs)
end

function SM_BW_CollectionObject:GetGMInfo()
  local GMInfo = self.SubSystems.CollectionSystem:GetGMInfo()
  GMInfo.bShowDebugCollectObjID = self.bShowDebugCollectObjID
  GMInfo.bForceStreamCollectionObj = self.bForceStreamCollectionObj
  return GMInfo
end

function SM_BW_CollectionObject:SetCollectObjLoadDist(InValue)
  self.SubSystems.CollectionSystem:SetCollectObjLoadDist(InValue)
end

function SM_BW_CollectionObject:SetSkyCollectObjLoadDist(InValue)
  self.SubSystems.CollectionSystem:SetSkyCollectObjLoadDist(InValue)
end

function SM_BW_CollectionObject:SetCalcDistanceMaxNum(InValue)
  self.SubSystems.CollectionSystem:SetCalcDistanceMaxNum(InValue)
end

function SM_BW_CollectionObject:SetCalcDistanceTimeInterval(InValue)
  self.SubSystems.CollectionSystem:SetCalcDistanceTimeInterval(InValue)
end

function SM_BW_CollectionObject:TryLockAllObjects()
  return self.SubSystems.CollectionSystem:TryLockAllObjects()
end

function SM_BW_CollectionObject:TryUnlockAllObjects()
  return self.SubSystems.CollectionSystem:TryUnlockAllObjects()
end

function SM_BW_CollectionObject:GetObjectHandleByWidgetCompID(SceneWidgetCompID)
  return self.SubSystems.CollectionUISystem:GetObjectHandleByWidgetCompID(SceneWidgetCompID)
end

function SM_BW_CollectionObject:GetIconInfoByComponentID(SceneWidgetCompID)
  return self.SubSystems.CollectionUISystem:GetIconInfoByComponentID(SceneWidgetCompID)
end

function SM_BW_CollectionObject:GetCollectionObjectCompletionState(locateID)
  return self.SubSystems.WorldCollectionSystem:GetCollectionObjectCompletionState(locateID)
end

function SM_BW_CollectionObject:QueryCollectionStatistics(MapID, CollectionCategories)
  self.SubSystems.CollectionSystem:QueryCollectionStatistics(MapID, CollectionCategories)
end

function SM_BW_CollectionObject:RegisterOnCollectionStatisticsDelegate(LuaObject, Callback, ...)
  return self.SubSystems.CollectionSystem:RegisterOnCollectionStatisticsDelegate(LuaObject, Callback, ...)
end

function SM_BW_CollectionObject:UnRegisterOnCollectionStatisticsDelegate(BindID)
  self.SubSystems.CollectionSystem:UnRegisterOnCollectionStatisticsDelegate(BindID)
end

function SM_BW_CollectionObject:RegisterOnCollectionStateRefreshDelegate(LuaObject, Callback, ...)
  return self.SubSystems.CollectionSystem:RegisterOnCollectionStateRefreshDelegate(LuaObject, Callback, ...)
end

function SM_BW_CollectionObject:UnRegisterOnCollectionStateRefreshDelegate(BindID)
  self.SubSystems.CollectionSystem:UnRegisterOnCollectionStateRefreshDelegate(BindID)
end

function SM_BW_CollectionObject:StartEnrichmentAreaTrack(TemplateIDList)
  return self.SubSystems.EnrichmentAreaTrack:StartTrack(TemplateIDList)
end

function SM_BW_CollectionObject:CancelEnrichmentAreaTrack()
  return self.SubSystems.EnrichmentAreaTrack:CancelTrack()
end

function SM_BW_CollectionObject:GetCurrentTrackEnrichmentAreaID()
  return self.SubSystems.EnrichmentAreaTrack:GetCurrentTrackEnrichmentAreaID()
end

function SM_BW_CollectionObject:GetEnrichmentAreaNameID(EnrichmentAreaID)
  return self.SubSystems.EnrichmentAreaTrack:GetEnrichmentAreaNameID(EnrichmentAreaID)
end

function SM_BW_CollectionObject:GetEnrichmentAreaDescID(EnrichmentAreaID)
  return self.SubSystems.EnrichmentAreaTrack:GetEnrichmentAreaDescID(EnrichmentAreaID)
end

function SM_BW_CollectionObject:GetEnrichmentAreaNum(EnrichmentAreaID)
  return self.SubSystems.EnrichmentAreaTrack:GetEnrichmentAreaNum(EnrichmentAreaID)
end

function SM_BW_CollectionObject:RegisterOnEnrichmentAreaNumChangedDelegate(LuaObject, Callback, ...)
  return self.SubSystems.EnrichmentAreaTrack:RegisterOnEnrichmentAreaNumChangedDelegate(LuaObject, Callback, ...)
end

function SM_BW_CollectionObject:UnRegisterOnEnrichmentAreaNumChangedDelegate(BindID)
  return self.SubSystems.EnrichmentAreaTrack:UnRegisterOnEnrichmentAreaNumChangedDelegate(BindID)
end

function SM_BW_CollectionObject:RegisterOnTrackTargetChangedDelegate(LuaObject, Callback, ...)
  return self.SubSystems.EnrichmentAreaTrack:RegisterOnTrackTargetChangedDelegate(LuaObject, Callback, ...)
end

function SM_BW_CollectionObject:UnRegisterOnTrackTargetChangedDelegate(BindID)
  return self.SubSystems.EnrichmentAreaTrack:UnRegisterOnTrackTargetChangedDelegate(BindID)
end

function SM_BW_CollectionObject:GetForceStreamCollectionObj()
  return false
end

function SM_BW_CollectionObject:SetForceStreamCollectionObj(InValue)
end

return SM_BW_CollectionObject

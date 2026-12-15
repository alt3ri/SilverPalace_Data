local SM_Common_LocationPoint = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_LocationPoint.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_LocationPoint/SMC_Common_LocationPoint"):New()
SM_Common_LocationPoint.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_LocationPoint/SL_Common_LocationPoint"):New()
local FunctionNPCType = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType

function SM_Common_LocationPoint:OnConstruct(MainModuleConfig)
end

function SM_Common_LocationPoint:OnInitialize(MainModuleConfig)
end

function SM_Common_LocationPoint:OnUnInitialize()
end

function SM_Common_LocationPoint:GetTeleportPointState(FunctionalNPCInstanceID)
  return self:GetSubModuleSystem("TeleportPoint"):GetTeleportPointState(FunctionalNPCInstanceID)
end

function SM_Common_LocationPoint:CheckTransmitPointUnLockState(FunctionalNPCInstanceID, NPCType)
  local Result = false
  if NPCType == FunctionNPCType.TeleportPoint then
    Result = self:GetSubModuleSystem("TeleportPoint"):CheckTransmitPointUnLockState(FunctionalNPCInstanceID)
  elseif NPCType == FunctionNPCType.SavePoint then
    Result = self:GetSubModuleSystem("SavePoint"):CheckTransmitPointUnLockState(FunctionalNPCInstanceID)
  end
  return Result
end

function SM_Common_LocationPoint:GetMapIDFromTransmitPoint(FunctionalNPCInstanceID, NPCType)
  local Result
  if NPCType == FunctionNPCType.TeleportPoint then
    Result = self:GetSubModuleSystem("TeleportPoint"):GetMapIDFromTeleportPoint(FunctionalNPCInstanceID)
  elseif NPCType == FunctionNPCType.SavePoint then
    Result = self:GetSubModuleSystem("SavePoint"):GetMapIDFromSavePoint(FunctionalNPCInstanceID)
  end
  return Result
end

function SM_Common_LocationPoint:GetTransformFromTransmitPoint(FunctionalNPCInstanceID, NPCType)
  local Result
  if NPCType == FunctionNPCType.SavePoint then
    Result = self:GetSubModuleSystem("SavePoint"):GetSpawnTransformFromSavePoint(FunctionalNPCInstanceID)
  elseif NPCType == FunctionNPCType.TeleportPoint then
    Result = self:GetSubModuleSystem("TeleportPoint"):GetSpawnTransformFromTeleportPoint(FunctionalNPCInstanceID)
  end
  return Result
end

function SM_Common_LocationPoint:HasSavePointLoginGameEffect(SavePointID)
  local SavePointSystem = self:GetSubModuleSystem("SavePoint")
  return nil ~= SavePointSystem and SavePointSystem:HasLoginGameEffect(SavePointID)
end

function SM_Common_LocationPoint:GetNearestTransmitIDByWorldID(InPos, InWorldID, bExcludeDefault, TargetNPCTpye)
  local FunctionalNPCInstanceID
  local IsValidNPCType = TargetNPCTpye and (TargetNPCTpye == FunctionNPCType.SavePoint or TargetNPCTpye == FunctionNPCType.TeleportPoint)
  if IsValidNPCType then
    if TargetNPCTpye == FunctionNPCType.SavePoint then
      FunctionalNPCInstanceID = self:GetSubModuleSystem("SavePoint"):GetNearestUnlockedSavePointInWorldID(InPos, InWorldID)
    elseif TargetNPCTpye == FunctionNPCType.TeleportPoint then
      FunctionalNPCInstanceID = self:GetSubModuleSystem("TeleportPoint"):GetNearestUnlockedTeleportPointInWorldID(InPos, InWorldID, bExcludeDefault)
    end
    return FunctionalNPCInstanceID
  end
  local NearestTEID, NearestDistanceTP = self:GetSubModuleSystem("TeleportPoint"):GetNearestUnlockedTeleportPointInWorldID(InPos, InWorldID, bExcludeDefault)
  local NearestSPID, NearestDistanceSP = self:GetSubModuleSystem("SavePoint"):GetNearestUnlockedSavePointInWorldID(InPos, InWorldID)
  if nil ~= NearestTEID and nil ~= NearestSPID then
    FunctionalNPCInstanceID = NearestDistanceTP >= NearestDistanceSP and NearestSPID or NearestTEID
  else
    FunctionalNPCInstanceID = nil ~= NearestTEID and NearestTEID or NearestSPID
  end
  return FunctionalNPCInstanceID
end

function SM_Common_LocationPoint:RegisterTeleportPointStateChange(luaobject, callback, ...)
  if self.SubSystems.TeleportPoint.OnTeleportPointStateChangeDelegate then
    return self.SubSystems.TeleportPoint.OnTeleportPointStateChangeDelegate:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_LocationPoint:UnregisterTeleportPointStateChange(bindID)
  if self.SubSystems.TeleportPoint.OnTeleportPointStateChangeDelegate then
    self.SubSystems.TeleportPoint.OnTeleportPointStateChangeDelegate:UnRegister(bindID)
  end
end

function SM_Common_LocationPoint:RegisterSavePointSyncSuccess(luaobject, callback, ...)
  if self.SubSystems.SavePoint.OnCurrentSavePointSyncSuccess then
    return self.SubSystems.SavePoint.OnCurrentSavePointSyncSuccess:Register(luaobject, callback, ...)
  else
    return nil
  end
end

function SM_Common_LocationPoint:UnregisterSavePointSyncSuccess(bindID)
  if self.SubSystems.SavePoint.OnCurrentSavePointSyncSuccess then
    self.SubSystems.SavePoint.OnCurrentSavePointSyncSuccess:UnRegister(bindID)
  end
end

function SM_Common_LocationPoint:RegisterPOITaskRegionStateChangeDelegate(luaobject, callback, ...)
  if self.SubSystems.POITaskRegionSystem then
    return self.SubSystems.POITaskRegionSystem:BindCharacterPOITaskRegionStateChangeDelegate(luaobject, callback, ...)
  end
end

function SM_Common_LocationPoint:UnregisterPOITaskRegionStateChangeDelegate(bindID)
  if self.SubSystems.POITaskRegionSystem then
    self.SubSystems.POITaskRegionSystem:UnBindCharacterPOITaskRegionStateChangeDelegate(bindID)
  end
end

function SM_Common_LocationPoint:RegisterPOITaskInsideRegionStateChangeDelegate(luaobject, callback, ...)
  if self.SubSystems.POITaskRegionSystem then
    return self.SubSystems.POITaskRegionSystem:BindCharacterPOITaskInsideRegionStateChangeDelegate(luaobject, callback, ...)
  end
end

function SM_Common_LocationPoint:UnregisterPOITaskInsideRegionStateChangeDelegate(bindID)
  if self.SubSystems.POITaskRegionSystem then
    self.SubSystems.POITaskRegionSystem:UnBindCharacterPOITaskInsideRegionStateChangeDelegate(bindID)
  end
end

function SM_Common_LocationPoint:AcquirePOITaskRegionEventSuppression(SourceID)
  if self.SubSystems.POITaskRegionSystem then
    self.SubSystems.POITaskRegionSystem:AcquirePOITaskRegionEventSuppression(SourceID)
  end
end

function SM_Common_LocationPoint:ReleasePOITaskRegionEventSuppression(SourceID)
  if self.SubSystems.POITaskRegionSystem then
    self.SubSystems.POITaskRegionSystem:ReleasePOITaskRegionEventSuppression(SourceID)
  end
end

function SM_Common_LocationPoint:IsPOITaskRegionEventSuppressed()
  if self.SubSystems.POITaskRegionSystem then
    return self.SubSystems.POITaskRegionSystem:IsPOITaskRegionEventSuppressed()
  end
  return false
end

function SM_Common_LocationPoint:CheckPlayerInRegion(InstanceID)
  if self.SubSystems.POITaskRegionSystem then
    self.SubSystems.POITaskRegionSystem:CheckPlayerInRegion(InstanceID)
  end
end

function SM_Common_LocationPoint:CheckPlayerInRegionByTaskID(TaskID)
  if self.SubSystems.POITaskRegionSystem then
    return self.SubSystems.POITaskRegionSystem:CheckPlayerInRegionByTaskID(TaskID)
  end
  return false
end

function SM_Common_LocationPoint:IsDefaultTeleportPoint(PointID)
  if self.SubSystems.TeleportPoint then
    return PointID == self.SubSystems.TeleportPoint.DefaultTeleportTemplateID
  end
  return false
end

function SM_Common_LocationPoint:IsInPOIRange(InLocation, POIInstanceID)
  return self.SubSystems.POITaskRegionSystem:IsInPOIRange(InLocation, POIInstanceID)
end

function SM_Common_LocationPoint:IsInPOITaskRegion(TaskID)
  if self.SubSystems.POITaskRegionSystem then
    return self.SubSystems.POITaskRegionSystem:IsInPOITaskRegion(TaskID)
  end
  return false
end

function SM_Common_LocationPoint:Debug_GMUnlockSavePoint(SavePointID)
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:Debug_GMUnlockSavePoint, SavePointID: %s", SavePointID))
  self.SubSystems.SavePoint:UnlockSavePoint(SavePointID)
end

function SM_Common_LocationPoint:Debug_GMPrintUnlockSavePoints()
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:Debug_GMPrintUnlockSavePoints"))
  self.SubSystems.SavePoint:PrintUnlockedSavePointList()
end

function SM_Common_LocationPoint:Debug_ShowPOITaskRegion()
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:Debug_GMPrintUnlockSavePoints"))
  self.SubSystems.POITaskRegionSystem:Debug_ShowPOITaskRegion()
end

function SM_Common_LocationPoint:Debug_DisablePOTTaslRegion()
  _SP.Logger.Log(string.format("SM_Common_WorldRegion:Debug_DisablePOTTaslRegion"))
  self.SubSystems.POITaskRegionSystem:Debug_DisablePOTTaslRegion()
end

return SM_Common_LocationPoint

local SM_Common_ResetPoint = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ResetPoint.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ResetPoint/SMC_Common_ResetPoint"):New()
SM_Common_ResetPoint.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ResetPoint/SL_Common_ResetPoint"):New()

function SM_Common_ResetPoint:OnConstruct(MainModuleConfig)
end

function SM_Common_ResetPoint:OnInitialize(MainModuleConfig)
end

function SM_Common_ResetPoint:OnUnInitialize()
end

function SM_Common_ResetPoint:RegisterOverlapResetPointDelegate(luaObject, luaCallback)
  return self.SubSystems.ResetPoint:RegisterOverlapResetPointDelegate(luaObject, luaCallback)
end

function SM_Common_ResetPoint:UnregisterOverlapResetPointDelegate(BindID)
  self.SubSystems.ResetPoint:UnregisterOverlapResetPointDelegate(BindID)
end

function SM_Common_ResetPoint:ClearLastOverlapInfo(VolumeType)
  self.SubSystems.ResetPoint:ClearLastOverlapInfo(VolumeType)
end

function SM_Common_ResetPoint:TryLockDeathTransmit()
  if self.SubSystems.DeathVolume == nil then
    return true
  end
  return self.SubSystems.DeathVolume:TryLockDeathTransmit()
end

function SM_Common_ResetPoint:UnlockDeathTransmit()
  if self.SubSystems.DeathVolume ~= nil then
    self.SubSystems.DeathVolume:UnlockDeathTransmit()
  end
end

function SM_Common_ResetPoint:GetKillBoxCameraConfigByID(ResetPointID)
  if self.SubSystems.ResetPoint ~= nil then
    return self.SubSystems.ResetPoint:GetKillBoxCameraConfigByID(ResetPointID)
  end
  return false
end

function SM_Common_ResetPoint:SetEnableDebug(bEnable)
end

function SM_Common_ResetPoint:SavePointID(PointID, MapID)
  self.SubSystems.ResetPoint:SavePointID(PointID, MapID)
end

function SM_Common_ResetPoint:QueryResetPointByMapID(MapID)
  return self.SubSystems.ResetPoint:QueryResetPointByMapID(MapID)
end

function SM_Common_ResetPoint:ClearSavedResetPointByMapID(MapID)
  self.SubSystems.ResetPoint:ClearSavedResetPointByMapID(MapID)
end

function SM_Common_ResetPoint:QueryResetPoint(PointID)
  return self.SubSystems.ResetPoint:QueryResetPoint(PointID)
end

function SM_Common_ResetPoint:QueryResetPointMapID(PointID)
  return self.SubSystems.ResetPoint:QueryResetPointMapID(PointID)
end

function SM_Common_ResetPoint:GetLastPersistentResetPointData()
  return self.SubSystems.ResetPoint:GetLastPersistentResetPointData()
end

function SM_Common_ResetPoint:GetLastPersistentResetPoint()
  return self.SubSystems.ResetPoint:GetLastPersistentResetPoint()
end

return SM_Common_ResetPoint

local SM_Common_MapUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_MapUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/SMC_Common_MapUI"):New()
SM_Common_MapUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/SL_Common_MapUI"):New()

function SM_Common_MapUI:OnConstruct(MainModuleConfig)
  self.Preset_JumpWorldID = nil
  self.Preset_JumpTagType = nil
  self.Preset_JumpTagID = nil
  self.Delegate_OnShowIndoorTab = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnHideIndoorTab = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnShowIndoor = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnHideIndoor = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_FloorLoadFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_MiniMapIndoorChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_Common_MapUI:OnInitialize(MainModuleConfig)
  local WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  if not WorldRegion then
    return
  end
  local MapID = WorldRegion:GetCurrentWorldID()
  local MapDataRows = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldData)
  if not MapDataRows[MapID] then
    return
  end
  local MapTables = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapTable)
  local MapCfgID = MapDataRows[MapID].MapCfgID
  self.MapConfig = MapTables[MapCfgID]
  self.MapIconCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MapIconTable)
end

function SM_Common_MapUI:OnUnInitialize()
end

function SM_Common_MapUI:NeedAutoTickSystem()
  return true
end

function SM_Common_MapUI:GetIconPath(MapIconID)
  local IconPath
  local IconCfg = self.MapIconCfgTable[MapIconID]
  if IconCfg then
    IconPath = IconCfg.IconPath
  else
    _SP.Logger.LogWarn("SM_Common_MapUI:GetIconPath, IconCfg is nil in C_MapIconTable, MapIconID: %s", tostring(MapIconID))
  end
  return IconPath
end

function SM_Common_MapUI:GetTopIconPath(MapIconID)
  local IconPath
  local IconCfg = self.MapIconCfgTable[MapIconID]
  if IconCfg then
    IconPath = IconCfg.TopIconPath
  else
    _SP.Logger.LogWarn("SM_Common_MapUI:GetTopIconPath, IconCfg is nil in C_MapIconTable, MapIconID: %s", tostring(MapIconID))
  end
  return IconPath
end

function SM_Common_MapUI:GetIconPathByTagInfo(TagInfo)
  local IconPath
  local IconID = TagInfo.IconID
  if IconID then
    IconPath = self:GetIconPath(IconID)
  else
    IconPath = TagInfo.IconPath
  end
  return IconPath
end

function SM_Common_MapUI:GetTopIconPathByTagInfo(TagInfo)
  local IconPath
  local IconID = TagInfo.IconID
  if IconID then
    IconPath = self:GetTopIconPath(IconID)
  else
    IconPath = TagInfo.IconPath
  end
  return IconPath
end

function SM_Common_MapUI:GetNearTeleport(TagInfo)
  local LocationModule = self:GetOtherSubModule("LocationPointModule")
  if not LocationModule then
    _SP.Logger.LogError("SM_Common_MapUI:GetNearTeleport, LocationPointModule is nil")
    return nil, nil
  end
  local LocationSystem = LocationModule:GetSubModuleSystem("TeleportPoint")
  if not LocationSystem then
    _SP.Logger.LogError("SM_Common_MapUI:GetNearTeleport, TeleportPoint system is nil")
    return nil, nil
  end
  local Pos = UE.FVector(TagInfo.LocationX, TagInfo.LocationY, TagInfo.LocationZ)
  local TransmitID, Distance = LocationSystem:GetNearestUnlockedTeleportPointInWorldID(Pos, TagInfo.MapID, true)
  return TransmitID, Distance
end

function SM_Common_MapUI:IsDistanceFarThanPlayer(TagInfo, TargetDistance)
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    _SP.Logger.LogError("SM_Common_MapUI:IsDistanceFarThanPlayer, NavigationSubModule is nil")
    return false
  end
  local DistanceSquare = NavModule:GetTargetDistanceSquareToPlayer(TagInfo.LocationX, TagInfo.LocationY, TagInfo.LocationZ)
  if DistanceSquare >= TargetDistance * TargetDistance then
    return false
  end
  return true
end

function SM_Common_MapUI:SetPresetJumpTag(MapID, TagType, TagID)
  self.Preset_JumpWorldID = MapID
  self.Preset_JumpTagType = TagType
  self.Preset_JumpTagID = TagID
end

function SM_Common_MapUI:GetPresetJumpTag()
  return self.Preset_JumpWorldID, self.Preset_JumpTagType, self.Preset_JumpTagID
end

function SM_Common_MapUI:ClearPresetJumpTag()
  self.Preset_JumpWorldID = nil
  self.Preset_JumpTagType = nil
  self.Preset_JumpTagID = nil
end

function SM_Common_MapUI:RegisterOpenBigMapCheck(TagTypeList, LuaObject, Callback)
  local MapUISystem = self:GetSubModuleSystem("MapUI")
  return MapUISystem:RegisterOpenBigMapCheck(TagTypeList, LuaObject, Callback)
end

function SM_Common_MapUI:UnRegisterOpenBigMapCheck(BindInfoList)
  local MapUISystem = self:GetSubModuleSystem("MapUI")
  return MapUISystem:UnRegisterOpenBigMapCheck(BindInfoList)
end

return SM_Common_MapUI

local s_CSM_HR_HouseRegionNavSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HR_HouseRegionNavSystem:OnConstruct()
  self.SystemNameIndex = UE.ESPLESystemType.HouseRegionEditMode
  self.NavPointOffsetZ = 0
  self.TrackedHouseTagMap = {}
end

function s_CSM_HR_HouseRegionNavSystem:OnInitialize()
  self.HouseRegionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseRegion)
  if not self.HouseRegionTable then
    _SP.Logger.LogCfgError("C_HouseRegion", nil, nil, "s_CSM_HR_HouseRegionNavSystem:OnInitialize, Empty HouseRegionTable")
    return false
  end
  self.HouseTable_C = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)
  if not self.HouseTable_C then
    _SP.Logger.LogCfgError("C_HouseTable", nil, nil, "s_CSM_HR_HouseRegionNavSystem:OnInitialize, Empty HouseTable_C")
    return false
  end
  self.NPCInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCInfo)
  if not self.NPCInfoTable then
    _SP.Logger.LogCfgError("C_FunctionalNPCInfo", nil, nil, "s_CSM_HR_HouseRegionNavSystem:OnInitialize, Empty NPCInfoTable")
    return false
  end
  local ConfigData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseConfig)
  if ConfigData then
    self.NavPointOffsetZ = tonumber(ConfigData.NavPointOffsetZ)
  end
  self.HouseDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)
  self.WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  self.HouseContainerSystem = self.ParentSubModule.SubSystems.HouseContainerSystem
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if MapModule and self.SystemNameIndex then
    self.MapSetTagBindID = MapModule:RegisterSystemSetTagNotify(self.SystemNameIndex, self, self.OnSetMapTagNotify)
    self.MapRemoveTagBindID = MapModule:RegisterSystemRemoveTagNotify(self.SystemNameIndex, self, self.OnRemoveMapTagNotify)
    self.MapDynSetTagBindID = MapModule:RegisterDynamicSetTagNotify(_SP.DataManager.DataEnumTypeConfig.MapTagType.House, self, self.OnSetDynMapTagNotify)
    self.MapDynSetTagBindID2 = MapModule:RegisterDynamicSetTagNotify(_SP.DataManager.DataEnumTypeConfig.MapTagType.SurroundHouse, self, self.OnSetDynMapTagNotify)
    self.MapDynSetTagBindID3 = MapModule:RegisterDynamicSetTagNotify(_SP.DataManager.DataEnumTypeConfig.MapTagType.LandmarkHouse, self, self.OnSetDynMapTagNotify)
    self.MapDynSetTagBindID4 = MapModule:RegisterDynamicSetTagNotify(_SP.DataManager.DataEnumTypeConfig.MapTagType.IntelHouse, self, self.OnSetDynMapTagNotify)
    self.MapDynSetTagBindID5 = MapModule:RegisterDynamicSetTagNotify(_SP.DataManager.DataEnumTypeConfig.MapTagType.InteriorHouse, self, self.OnSetDynMapTagNotify)
  end
  local HouseModule = self.ParentSubModule:GetOtherSubModule("House")
  if HouseModule then
    self._HouseStateChangeHandle = HouseModule:RegisterHouseV2ChangeStateDelegate(self, self._OnHouseStateChange)
  end
  local NavigationModule = self.ParentSubModule:GetOtherSubModule("NavigationSubModule")
  if NavigationModule then
    self.NavObjectType = _SP.DataManager.DataEnumTypeConfig.NavObjectType.House
    NavigationModule:RegisterSetNavPointDelegate(self.NavObjectType, self, self.OnSetNavPoint)
    self.bNavPositionBind = NavigationModule:RegisterNavPositionHandleDelegate(self.NavObjectType, self, self.OnSetNavPosition)
    self.bNavHeadBind = NavigationModule:RegisterNavHeadHandleDelegate(self.NavObjectType, self, self.OnSetNavHead)
  end
end

function s_CSM_HR_HouseRegionNavSystem:OnUnInitialize()
  if self._HouseStateChangeHandle then
    local HouseModule = self.ParentSubModule:GetOtherSubModule("House")
    if HouseModule then
      HouseModule:UnRegisterHouseV2ChangeStateDelegate(self._HouseStateChangeHandle)
    end
    self._HouseStateChangeHandle = nil
  end
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if MapModule then
    if self.MapSetTagBindID then
      MapModule:UnRegisterSystemSetTagNotify(self.SystemNameIndex, self.MapSetTagBindID)
      self.MapSetTagBindID = nil
    end
    if self.MapRemoveTagBindID then
      MapModule:UnRegisterSystemRemoveTagNotify(self.SystemNameIndex, self.MapRemoveTagBindID)
      self.MapRemoveTagBindID = nil
    end
    if self.MapDynSetTagBindID then
      MapModule:UnRegisterDynamicSetTagNotify(_SP.DataManager.DataEnumTypeConfig.MapTagType.House, self.MapDynSetTagBindID)
      self.MapDynSetTagBindID = nil
    end
    if self.MapDynSetTagBindID2 then
      MapModule:UnRegisterDynamicSetTagNotify(_SP.DataManager.DataEnumTypeConfig.MapTagType.SurroundHouse, self.MapDynSetTagBindID2)
      self.MapDynSetTagBindID2 = nil
    end
    if self.MapDynSetTagBindID3 then
      MapModule:UnRegisterDynamicSetTagNotify(_SP.DataManager.DataEnumTypeConfig.MapTagType.LandmarkHouse, self.MapDynSetTagBindID3)
      self.MapDynSetTagBindID3 = nil
    end
    if self.MapDynSetTagBindID4 then
      MapModule:UnRegisterDynamicSetTagNotify(_SP.DataManager.DataEnumTypeConfig.MapTagType.IntelHouse, self.MapDynSetTagBindID4)
      self.MapDynSetTagBindID4 = nil
    end
    if self.MapDynSetTagBindID5 then
      MapModule:UnRegisterDynamicSetTagNotify(_SP.DataManager.DataEnumTypeConfig.MapTagType.InteriorHouse, self.MapDynSetTagBindID5)
      self.MapDynSetTagBindID5 = nil
    end
  end
  local NavigationModule = self.ParentSubModule:GetOtherSubModule("NavigationSubModule")
  if NavigationModule then
    local NavObjectType = _SP.DataManager.DataEnumTypeConfig.NavObjectType.House
    NavigationModule:UnRegisterSetNavPointDelegate(_SP.DataManager.DataEnumTypeConfig.NavType.House)
    if self.bNavPositionBind then
      NavigationModule:UnRegisterNavPositionHandleDelegate(NavObjectType)
      self.bNavPositionBind = nil
    end
    if self.bNavHeadBind then
      NavigationModule:UnRegisterNavHeadHandleDelegate(NavObjectType)
      self.bNavHeadBind = nil
    end
  end
end

function s_CSM_HR_HouseRegionNavSystem:_OnHouseStateChange(HouseID, NewState)
  if NewState < UE.ESPHouseItemState.ToBePurchased then
    return
  end
  local InstanceID = self.HouseContainerSystem.HouseContainerIdLUT[HouseID]
  if not InstanceID then
    return
  end
  local MapInfo = self:GetMapInfo(InstanceID)
  if not self:_ShouldRegisterMapInfo(MapInfo) then
    return
  end
  self:_CallSetHouseMapTagDelegate(HouseID, InstanceID, "HouseStateChange")
end

function s_CSM_HR_HouseRegionNavSystem:OnSetDynMapTagNotify(TagType, WorldID, TagID)
  if TagType == _SP.DataManager.DataEnumTypeConfig.MapTagType.SurroundHouse and not self.TrackedHouseTagMap[TagID] then
    return
  end
  self:RegisterToMap(TagID)
end

function s_CSM_HR_HouseRegionNavSystem:OnSetMapTagNotify(bSetAll, InstanceIds)
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  local MapSystem = MapModule.SubSystems.Map
  local HouseModule = self.ParentSubModule:GetOtherSubModule("House")
  if bSetAll then
    for _, ContainerData in pairs(self.HouseRegionTable) do
      local MapInfo = self:GetMapInfo(ContainerData.ID)
      if self:_ShouldRegisterMapInfo(MapInfo) and HouseModule and HouseModule:IsUnlockHouse(MapInfo.HouseID) then
        self:_SetMapInfoTag(MapSystem, MapInfo)
      end
    end
  else
    for _, InstanceId in ipairs(InstanceIds) do
      local MapInfo = self:GetMapInfo(InstanceId)
      if self:_ShouldRegisterMapInfo(MapInfo) and HouseModule and HouseModule:IsUnlockHouse(MapInfo.HouseID) then
        self:_SetMapInfoTag(MapSystem, MapInfo)
      end
    end
  end
end

function s_CSM_HR_HouseRegionNavSystem:RegisterToMap(HouseID)
  local InstanceID = self.HouseContainerSystem.HouseContainerIdLUT[HouseID]
  if nil == InstanceID then
    _SP.Logger.LogError("s_CSM_HR_HouseRegionNavSystem:RegisterToMap InstanceID is nil, house id:%d", HouseID)
    return
  end
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  local MapSystem = MapModule.SubSystems.Map
  local MapInfo = self:GetMapInfo(InstanceID)
  if self:_ShouldRegisterMapInfo(MapInfo) then
    self:_SetMapInfoTag(MapSystem, MapInfo)
  end
end

function s_CSM_HR_HouseRegionNavSystem:OnRemoveMapTagNotify(InstanceIds)
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  local MapSystem = MapModule.SubSystems.Map
  for _, InstanceId in ipairs(InstanceIds) do
    local MapInfo = self:GetMapInfo(InstanceId)
    if MapInfo.HouseID > 0 then
      local WorldID = select(1, self:_GetMapInfoWorldID(MapInfo))
      self:_RemoveMapInfoTag(MapSystem, MapInfo, WorldID, true)
    end
  end
end

function s_CSM_HR_HouseRegionNavSystem:OnSetNavPoint(NavObjectType, PointID)
  self:SetNavPoint(PointID)
end

function s_CSM_HR_HouseRegionNavSystem:SetNavPoint(HouseID)
  local _, _, MapInfo = self:GetHouseMapTagInfo(HouseID)
  if MapInfo and MapInfo.HouseType == _SP.CommonEnumType.EnmHouseType.Surround then
    self:SetSurroundHouseTrackedTag(HouseID)
    return
  end
  self:_SetNavPoint(HouseID)
end

function s_CSM_HR_HouseRegionNavSystem:_SetNavPoint(HouseID)
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    _SP.Logger.LogError("s_CSM_HR_HouseRegionNavSystem:SetNavPoint NavModule is nil")
    return
  end
  local InstanceID = self.HouseContainerSystem.HouseContainerIdLUT[HouseID]
  if nil == InstanceID then
    _SP.Logger.LogError("s_CSM_HR_HouseRegionNavSystem:SetNavPoint InstanceID is nil, house id:%d", HouseID)
    return
  end
  local MapInfo = self:GetMapInfo(InstanceID)
  if MapInfo.HouseID > 0 then
    local HouseData_C = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, MapInfo.HouseID)
    local MapID = nil ~= HouseData_C and HouseData_C.MapID or 0
    NavModule:SetNavigationPointByNPCIconInfo(_SP.DataManager.DataEnumTypeConfig.NavType.House, UE.ESPLESystemType.HouseRegionEditMode, MapInfo.HouseID, InstanceID, MapID, MapInfo.Position, MapInfo.NPCInfo, false)
  end
end

function s_CSM_HR_HouseRegionNavSystem:OnSetNavPosition(InstanceID, NavPosition)
  local MapInfo = self:GetMapInfo(InstanceID)
  if MapInfo.HouseID > 0 and MapInfo.NPCInfo ~= nil then
    NavPosition.x = MapInfo.Position.x + MapInfo.NPCInfo.NavOffset.x
    NavPosition.y = MapInfo.Position.y + MapInfo.NPCInfo.NavOffset.y
    NavPosition.z = MapInfo.Position.z + MapInfo.NPCInfo.NavOffset.z
  end
end

function s_CSM_HR_HouseRegionNavSystem:OnSetNavHead(InstanceID, bHide)
end

function s_CSM_HR_HouseRegionNavSystem:_GetHouseMapIconInfoID(HouseType)
  local Config = self.ParentSubModule.SubModuleConfig
  local HouseTypeEnum = _SP.CommonEnumType.EnmHouseType
  local TypeToIconInfoID = {
    [HouseTypeEnum.Central] = Config.PrimaryHouseIconID or Config.CentralHouseIconID,
    [HouseTypeEnum.Surround] = Config.SurroundHouseIconID,
    [HouseTypeEnum.LandMark] = Config.LandmarkHouseIconID,
    [HouseTypeEnum.Intel] = Config.IntelHouseIconID,
    [HouseTypeEnum.Interior] = Config.InteriorHouseIconID
  }
  return TypeToIconInfoID[HouseType]
end

function s_CSM_HR_HouseRegionNavSystem:_IsPersistentMapHouseType(HouseType)
  return HouseType ~= _SP.CommonEnumType.EnmHouseType.Surround
end

function s_CSM_HR_HouseRegionNavSystem:_ShouldRegisterMapInfo(MapInfo)
  if not MapInfo or MapInfo.HouseID == nil or MapInfo.HouseID <= 0 then
    return false
  end
  return self:_IsPersistentMapHouseType(MapInfo.HouseType) or self.TrackedHouseTagMap[MapInfo.HouseID] == true
end

function s_CSM_HR_HouseRegionNavSystem:_GetMapInfoWorldID(MapInfo)
  if not (MapInfo and MapInfo.HouseID) or MapInfo.HouseID <= 0 then
    return nil, nil
  end
  local HouseData_C = self.HouseDataTable and self.HouseDataTable[MapInfo.HouseID] or nil
  if not HouseData_C then
    _SP.Logger.LogWarn("s_CSM_HR_HouseRegionNavSystem:_GetMapInfoWorldID, empty C_HouseTable data, house id: %d", MapInfo.HouseID)
    return nil, nil
  end
  local WorldID = self.WorldRegionModule and self.WorldRegionModule:GetWorldID(HouseData_C.MapID) or nil
  return WorldID, HouseData_C
end

function s_CSM_HR_HouseRegionNavSystem:_SetMapInfoTag(MapSystem, MapInfo)
  if not (MapSystem and MapInfo and MapInfo.NPCInfo) or not MapInfo.Position then
    return nil, nil
  end
  local WorldID, HouseData_C = self:_GetMapInfoWorldID(MapInfo)
  if WorldID and HouseData_C then
    MapSystem:SetTagDataByNPCInfo(WorldID, self.SystemNameIndex, MapInfo.HouseID, MapInfo.Position, MapInfo.NPCInfo, HouseData_C.MapID)
    return WorldID, MapInfo.NPCInfo.TagType
  end
  return nil, nil
end

function s_CSM_HR_HouseRegionNavSystem:_RemoveMapInfoTag(MapSystem, MapInfo, WorldID, bRemoveTrack)
  if not (MapSystem and MapInfo) or not MapInfo.NPCInfo then
    return
  end
  WorldID = WorldID or self:_GetMapInfoWorldID(MapInfo)
  if WorldID then
    MapSystem:RemoveTagData(WorldID, MapInfo.NPCInfo.TagType, MapInfo.HouseID, bRemoveTrack)
  end
end

function s_CSM_HR_HouseRegionNavSystem:GetHouseMapTagInfo(HouseID)
  local InstanceID = self.HouseContainerSystem.HouseContainerIdLUT[HouseID]
  if nil == InstanceID then
    return nil, nil, nil
  end
  local MapInfo = self:GetMapInfo(InstanceID)
  local WorldID = select(1, self:_GetMapInfoWorldID(MapInfo))
  local TagType = MapInfo and MapInfo.NPCInfo and MapInfo.NPCInfo.TagType or nil
  return WorldID, TagType, MapInfo
end

function s_CSM_HR_HouseRegionNavSystem:_CallSetHouseMapTagDelegate(HouseID, InstanceID, Reason)
  if not InstanceID then
    return
  end
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if not MapModule then
    return
  end
  MapModule:CallSetTagDelegate(self.SystemNameIndex, {InstanceID})
end

function s_CSM_HR_HouseRegionNavSystem:ShowTrackedHouseTag(HouseID)
  return self:ShowSurroundHouseTrackedTag(HouseID)
end

function s_CSM_HR_HouseRegionNavSystem:HideTrackedHouseTag(HouseID)
  return self:HideSurroundHouseTrackedTag(HouseID)
end

function s_CSM_HR_HouseRegionNavSystem:IsSurroundHouseTracked(HouseID)
  return self.TrackedHouseTagMap[HouseID] == true
end

function s_CSM_HR_HouseRegionNavSystem:_RemoveOtherSurroundHouseTrackedTags(HouseID)
  local HouseIDList = {}
  for TrackedHouseID in pairs(self.TrackedHouseTagMap) do
    if TrackedHouseID ~= HouseID then
      table.insert(HouseIDList, TrackedHouseID)
    end
  end
  for _, TrackedHouseID in ipairs(HouseIDList) do
    self:RemoveSurroundHouseTrackedTag(TrackedHouseID)
  end
end

function s_CSM_HR_HouseRegionNavSystem:SetSurroundHouseTrackedTag(HouseID)
  self:_RemoveOtherSurroundHouseTrackedTags(HouseID)
  local InstanceID = self.HouseContainerSystem.HouseContainerIdLUT[HouseID]
  self.TrackedHouseTagMap[HouseID] = true
  local MapInfo = InstanceID and self:GetMapInfo(InstanceID) or nil
  local WorldID, TagType
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  local MapSystem = MapModule and MapModule.SubSystems and MapModule.SubSystems.Map or nil
  if MapSystem and MapInfo then
    WorldID, TagType = self:_SetMapInfoTag(MapSystem, MapInfo)
    if MapSystem.HandleAllQueueTag then
      MapSystem:HandleAllQueueTag()
    end
  end
  self:_CallSetHouseMapTagDelegate(HouseID, InstanceID, "SetSurroundHouseTrackedTag")
  self:_SetNavPoint(HouseID)
  if MapSystem and MapSystem.HandleAllQueueTag then
    MapSystem:HandleAllQueueTag()
  end
  if not WorldID or not TagType then
    WorldID, TagType, MapInfo = self:GetHouseMapTagInfo(HouseID)
  end
  return WorldID, TagType, MapInfo
end

function s_CSM_HR_HouseRegionNavSystem:RemoveSurroundHouseTrackedTag(HouseID)
  if not self.TrackedHouseTagMap[HouseID] then
    return
  end
  local WorldID, _, MapInfo = self:GetHouseMapTagInfo(HouseID)
  self.TrackedHouseTagMap[HouseID] = nil
  self:_RemoveNavPoint(HouseID)
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  local MapSystem = MapModule and MapModule.SubSystems and MapModule.SubSystems.Map or nil
  if MapSystem and MapInfo then
    self:_RemoveMapInfoTag(MapSystem, MapInfo, WorldID, true)
    if MapSystem.HandleAllQueueTag then
      MapSystem:HandleAllQueueTag()
    end
  end
end

function s_CSM_HR_HouseRegionNavSystem:ShowSurroundHouseTrackedTag(HouseID)
  return self:SetSurroundHouseTrackedTag(HouseID)
end

function s_CSM_HR_HouseRegionNavSystem:HideSurroundHouseTrackedTag(HouseID)
  self:RemoveSurroundHouseTrackedTag(HouseID)
end

function s_CSM_HR_HouseRegionNavSystem:GetMapInfo(InstanceID)
  local MapInfo = {
    HouseID = 0,
    Position = nil,
    NPCInfo = nil,
    HouseType = nil,
    bCentral = false
  }
  local ContainerInst = self.HouseContainerSystem:GetHouseContainerInst(InstanceID)
  if ContainerInst then
    local HouseType = ContainerInst.Data.ImportanceType
    local IconInfoID = self:_GetHouseMapIconInfoID(HouseType)
    local NPCInfo = self.NPCInfoTable[IconInfoID]
    MapInfo.HouseID = ContainerInst.Data.HouseId
    MapInfo.Position = ContainerInst:GetHouseLocation()
    MapInfo.NPCInfo = NPCInfo
    MapInfo.HouseType = HouseType
    MapInfo.bCentral = ContainerInst:IsCentral()
    MapInfo.bNotSurround = ContainerInst:NotIsSurround()
  else
    local ContainerData = self.HouseContainerSystem:FindOrAddContainerData(InstanceID)
    if ContainerData then
      MapInfo.HouseID = ContainerData.HouseId
      MapInfo.Position = ContainerData.Position
      local SelectIdx = 0
      local MinExistPhase = 1 << UE.ESPHouseItemState.ESPHouseItemState_MAX
      local ExistPhase_None = UE.ESPHouseItemState.None
      for Index, HouseSubItemData in ipairs(ContainerData.Items) do
        if HouseSubItemData.bIsBillboard and MinExistPhase > HouseSubItemData.ExistPhases and HouseSubItemData.ExistPhases ~= ExistPhase_None then
          SelectIdx = Index
          MinExistPhase = HouseSubItemData.ExistPhases
        end
      end
      if SelectIdx > 0 then
        local ItemData = ContainerData.Items[SelectIdx]
        MapInfo.Position = self:ConvertWorldLocation(ItemData.WorldLocation, ItemData.WorldRotator, ItemData.InteractPointOffset)
      end
      local HouseType = ContainerData.ImportanceType
      local bCentral = HouseType == _SP.CommonEnumType.EnmHouseType.Central
      local bNotSurround = HouseType ~= _SP.CommonEnumType.EnmHouseType.Surround
      local IconInfoID = self:_GetHouseMapIconInfoID(HouseType)
      local NPCInfo = self.NPCInfoTable[IconInfoID]
      MapInfo.NPCInfo = NPCInfo
      MapInfo.HouseType = HouseType
      MapInfo.bCentral = bCentral
      MapInfo.bNotSurround = bNotSurround
    end
  end
  return MapInfo
end

function s_CSM_HR_HouseRegionNavSystem:ConvertWorldLocation(OriginLoc, OriginRotator, RelativeLoc)
  local RotatorUE = _SP.TypeConversion.toUERotator(OriginRotator)
  local RelativeLocUE = _SP.TypeConversion.toUEVector(RelativeLoc)
  local RotatorVectorUE = RotatorUE:RotateVector(RelativeLocUE)
  local FinalLoc = OriginLoc + _SP.TypeConversion.toLuaVector(RotatorVectorUE)
  FinalLoc.z = FinalLoc.z + self.NavPointOffsetZ
  return FinalLoc
end

function s_CSM_HR_HouseRegionNavSystem:RemoveNavPoint(HouseID)
  local _, _, MapInfo = self:GetHouseMapTagInfo(HouseID)
  if MapInfo and MapInfo.HouseType == _SP.CommonEnumType.EnmHouseType.Surround then
    self:RemoveSurroundHouseTrackedTag(HouseID)
    return
  end
  self:_RemoveNavPoint(HouseID)
end

function s_CSM_HR_HouseRegionNavSystem:_RemoveNavPoint(HouseID)
  local NavigationModule = self.ParentSubModule:GetOtherSubModule("NavigationSubModule")
  if NavigationModule then
    NavigationModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.House, HouseID)
  end
end

return s_CSM_HR_HouseRegionNavSystem

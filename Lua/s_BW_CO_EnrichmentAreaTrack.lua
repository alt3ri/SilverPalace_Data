local s_BW_CO_EnrichmentAreaTrack = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LogPrefix = "[CollectionObjSystem][EnrichmentAreaTrack]"
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/SMC_BW_CollectionObject")
local CollectionUtil = require("Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/lt_BW_CO_CollectionUtil")

function s_BW_CO_EnrichmentAreaTrack:OnConstruct(WaitingList)
  self.EnrichmentAreaTable = nil
  self.EnrichmentAreaMap = {}
  self.CollectionObjectTrackDataMap = {}
  self.CollectionObjectToAreaMap = {}
  self.CollectionObjectToTemplateMap = {}
  self.TemplateIDToAreaSet = {}
  self.AreaNumCache = {}
  self.GoTrackModule = nil
  self.GoTrackHandle = nil
  self.WorldRegionModule = nil
  self.WorldCollectionSystem = nil
  self.CollectionTemplateTable = nil
  self.ActiveTrackTemplateSet = nil
  self.ActiveTrackAreaSet = nil
  self.CurrentTrackEnrichmentAreaID = nil
  self.CollectionAreaNumChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TrackTargetChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.EnrichmentAreaTableWaitingHandle = WaitingList:RegisterWaitingList("CollectionEnrichmentAreaTable")
  local TableType = _SP.DataManager.DBConfig.TableType.C_CollectionEnrichmentArea
  _SP.DataManager:LoadTable(TableType, self, self.OnEnrichmentAreaTableLoaded)
end

function s_BW_CO_EnrichmentAreaTrack:OnEnrichmentAreaTableLoaded(TableName)
  self.EnrichmentAreaTable = _SP.DataManager:GetTable(TableName)
  self.EnrichmentAreaTableWaitingHandle:OnWaitingOver()
  self.EnrichmentAreaTableWaitingHandle = nil
end

function s_BW_CO_EnrichmentAreaTrack:OnInitialize(WaitingList)
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  self.WorldCollectionSystem = self:GetSubModuleOtherSystem("WorldCollectionSystem")
  self.CollectionTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CollectionTable)
  if self.CollectionTemplateTable == nil then
    _SP.Logger.LogCfgError("P_CollectionTable", nil, nil, "%s: table is not loaded", LogPrefix)
  end
  self.GoTrackModule = self:GetOtherSubModule("GoTrack")
  self:BuildEnrichmentAreaInfo()
  self:InitializeGoTrack()
end

function s_BW_CO_EnrichmentAreaTrack:OnActive(WaitingList)
  self:RefreshAreaNumCache()
end

function s_BW_CO_EnrichmentAreaTrack:OnClear(WaitingList)
  self.ActiveTrackTemplateSet = nil
  self.ActiveTrackAreaSet = nil
  self.CurrentTrackEnrichmentAreaID = nil
  self.AreaNumCache = {}
  if self.GoTrackModule and self.GoTrackHandle then
    self.GoTrackModule:StopGoTrack(self.GoTrackHandle.GoTrackType)
  end
end

function s_BW_CO_EnrichmentAreaTrack:OnUnInitialize()
  if self.GoTrackModule ~= nil and nil ~= self.GoTrackHandle then
    self.GoTrackModule:ReleaseGoTrackHandle(self.GoTrackHandle)
  end
  self.GoTrackHandle = nil
  self.GoTrackModule = nil
  self.EnrichmentAreaMap = {}
  self.CollectionObjectTrackDataMap = {}
  self.CollectionObjectToAreaMap = {}
  self.CollectionObjectToTemplateMap = {}
  self.TemplateIDToAreaSet = {}
  self.ActiveTrackTemplateSet = nil
  self.ActiveTrackAreaSet = nil
  self.AreaNumCache = {}
  if nil ~= self.CollectionAreaNumChangedDelegate then
    self.CollectionAreaNumChangedDelegate:RemoveAll()
  end
  if nil ~= self.TrackTargetChangedDelegate then
    self.TrackTargetChangedDelegate:RemoveAll()
  end
  self.WorldRegionModule = nil
  self.WorldCollectionSystem = nil
  self.CollectionTemplateTable = nil
end

function s_BW_CO_EnrichmentAreaTrack:BuildEnrichmentAreaInfo()
  self.EnrichmentAreaMap = {}
  self.CollectionObjectTrackDataMap = {}
  self.CollectionObjectToAreaMap = {}
  self.CollectionObjectToTemplateMap = {}
  self.TemplateIDToAreaSet = {}
  if self.EnrichmentAreaTable == nil then
    _SP.Logger.LogCfgError("C_CollectionEnrichmentArea", nil, nil, "%s: table is not loaded", LogPrefix)
    return
  end
  local WorldCollectObjTable = self.WorldCollectionSystem and self.WorldCollectionSystem.WorldCollectObjTable or nil
  if nil == WorldCollectObjTable then
    _SP.Logger.LogWarn("%s: P_WorldCollectObjTable is not ready", LogPrefix)
    return
  end
  local AreaObjectMap = {}
  for _, WorldData in pairs(WorldCollectObjTable) do
    local AreaID = WorldData.EnrichmentAreaID
    if nil ~= AreaID and AreaID > 0 then
      AreaObjectMap[AreaID] = AreaObjectMap[AreaID] or {}
      table.insert(AreaObjectMap[AreaID], WorldData)
    end
  end
  local ValidAreaCount = 0
  local ValidCollectionObjectCount = 0
  for AreaID, ObjectList in pairs(AreaObjectMap) do
    table.sort(ObjectList, function(Left, Right)
      return (Left.ID or 0) < (Right.ID or 0)
    end)
    local AreaConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CollectionEnrichmentArea, AreaID)
    local FirstObject = ObjectList[1]
    if nil == AreaConfig then
      _SP.Logger.LogCfgError("C_CollectionEnrichmentArea", AreaID, nil, "%s: enrichment area config is missing", LogPrefix)
    elseif nil == FirstObject or nil == FirstObject.ClientBlockID then
      _SP.Logger.LogCfgError("P_WorldCollectObj", AreaID, "BlockID", "%s: enrichment area has no valid collection object", LogPrefix)
    else
      local Position = AreaConfig.Location
      local WorldID = self.WorldRegionModule and self.WorldRegionModule:GetWorldID(FirstObject.ClientBlockID) or nil
      if nil == Position or nil == WorldID or 0 == WorldID then
        _SP.Logger.LogCfgError("C_CollectionEnrichmentArea", AreaID, nil, "%s: enrichment area location or WorldID is invalid", LogPrefix)
      else
        local AreaInfo = {
          ID = AreaID,
          Config = AreaConfig,
          WorldID = WorldID,
          SubRegionID = FirstObject.ClientBlockID,
          Position = Position,
          CollectionObjectList = {}
        }
        for _, ObjectData in ipairs(ObjectList) do
          local CollectionObjectID = ObjectData.ID
          local BlockID = ObjectData.ClientBlockID
          local ObjectWorldID = BlockID and self.WorldRegionModule and self.WorldRegionModule:GetWorldID(BlockID) or nil
          if nil == CollectionObjectID or nil == ObjectData.TemplateID or nil == BlockID or nil == ObjectWorldID or 0 == ObjectWorldID or nil == ObjectData.PosX or nil == ObjectData.PosY or nil == ObjectData.PosZ then
            _SP.Logger.LogCfgError("P_WorldCollectObj", CollectionObjectID, nil, "%s: collection object ID, TemplateID, BlockID, WorldID or location is invalid", LogPrefix)
          else
            local TrackData = {
              InstanceID = CollectionObjectID,
              TemplateID = ObjectData.TemplateID,
              WorldID = ObjectWorldID,
              SubRegionID = BlockID,
              Position = {
                x = ObjectData.PosX,
                y = ObjectData.PosY,
                z = ObjectData.PosZ
              }
            }
            self.CollectionObjectTrackDataMap[CollectionObjectID] = TrackData
            table.insert(AreaInfo.CollectionObjectList, CollectionObjectID)
            self.CollectionObjectToAreaMap[CollectionObjectID] = AreaID
            self.CollectionObjectToTemplateMap[CollectionObjectID] = ObjectData.TemplateID
            local TemplateID = ObjectData.TemplateID
            if nil ~= TemplateID then
              local AreaSet = self.TemplateIDToAreaSet[TemplateID]
              if nil == AreaSet then
                AreaSet = {}
                self.TemplateIDToAreaSet[TemplateID] = AreaSet
              end
              AreaSet[AreaID] = true
            end
          end
        end
        self.EnrichmentAreaMap[AreaID] = AreaInfo
        ValidAreaCount = ValidAreaCount + 1
        ValidCollectionObjectCount = ValidCollectionObjectCount + #AreaInfo.CollectionObjectList
      end
    end
  end
end

function s_BW_CO_EnrichmentAreaTrack:GetEnrichmentAreaInfo(EnrichmentAreaID)
  return EnrichmentAreaID and self.EnrichmentAreaMap[EnrichmentAreaID] or nil
end

function s_BW_CO_EnrichmentAreaTrack:GetEnrichmentAreaNameID(EnrichmentAreaID)
  local AreaInfo = self:GetEnrichmentAreaInfo(EnrichmentAreaID)
  return AreaInfo and AreaInfo.Config.TitleNameID or nil
end

function s_BW_CO_EnrichmentAreaTrack:GetEnrichmentAreaDescID(EnrichmentAreaID)
  local AreaInfo = self:GetEnrichmentAreaInfo(EnrichmentAreaID)
  return AreaInfo and AreaInfo.Config.DescNameID or nil
end

function s_BW_CO_EnrichmentAreaTrack:ShowToastByID(TipsID)
  if nil == TipsID or TipsID <= 0 then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  local PopupSystem = PopupModule and PopupModule:GetSubModuleSystem("PopupSystem")
  if nil == PopupSystem then
    _SP.Logger.LogWarn("%s: PopupSystem is not ready, TipsID: %s", LogPrefix, tostring(TipsID))
    return
  end
  PopupSystem:ShowToastWidgetByID(TipsID)
end

function s_BW_CO_EnrichmentAreaTrack:IsCollectionObjectAvailable(CollectionObjectID, StatusOverride)
  if self.WorldCollectionSystem == nil then
    return false
  end
  if nil ~= StatusOverride then
    return not CollectionUtil.IsCompletedStatus(StatusOverride)
  end
  local IsSuccess, IsCompleted = self.WorldCollectionSystem:GetCollectionObjectCompletionState(CollectionObjectID)
  return true == IsSuccess and true ~= IsCompleted
end

function s_BW_CO_EnrichmentAreaTrack:GetEnrichmentAreaNum(EnrichmentAreaID, TemplateIDSet, StatusOverrideID, StatusOverride)
  local AreaInfo = self:GetEnrichmentAreaInfo(EnrichmentAreaID)
  if nil == AreaInfo then
    return 0
  end
  if nil == TemplateIDSet and nil == StatusOverrideID and nil ~= self.AreaNumCache[EnrichmentAreaID] then
    return self.AreaNumCache[EnrichmentAreaID]
  end
  local Num = 0
  for _, CollectionObjectID in ipairs(AreaInfo.CollectionObjectList) do
    local TemplateID = self.CollectionObjectToTemplateMap[CollectionObjectID]
    local ObjectStatusOverride = CollectionObjectID == StatusOverrideID and StatusOverride or nil
    if (nil == TemplateIDSet or true == TemplateIDSet[TemplateID]) and self:IsCollectionObjectAvailable(CollectionObjectID, ObjectStatusOverride) then
      Num = Num + 1
    end
  end
  return Num
end

function s_BW_CO_EnrichmentAreaTrack:NormalizeTemplateIDList(ExtraParam)
  local TemplateIDList = {}
  local SeenTemplateID = {}
  for _, TemplateID in ipairs(ExtraParam or {}) do
    if nil ~= TemplateID and not SeenTemplateID[TemplateID] then
      table.insert(TemplateIDList, TemplateID)
      SeenTemplateID[TemplateID] = true
    end
  end
  return TemplateIDList
end

function s_BW_CO_EnrichmentAreaTrack:ResolveTrackTemplateSelection(TemplateIDList, bLogError)
  local CandidateAreaSet = {}
  local TemplateIDSet = {}
  for _, TemplateID in ipairs(TemplateIDList) do
    if self.CollectionTemplateTable ~= nil and self.CollectionTemplateTable[TemplateID] == nil and bLogError then
      _SP.Logger.LogError("%s: template ID is not configured, TemplateID: %s", LogPrefix, tostring(TemplateID))
    end
    local AreaSet = self.TemplateIDToAreaSet[TemplateID]
    if nil == AreaSet then
      if bLogError then
        _SP.Logger.LogError("%s: template has no enrichment area, TemplateID: %s", LogPrefix, tostring(TemplateID))
      end
    else
      TemplateIDSet[TemplateID] = true
      for AreaID, _ in pairs(AreaSet) do
        CandidateAreaSet[AreaID] = true
      end
    end
  end
  if nil == next(CandidateAreaSet) and bLogError then
    _SP.Logger.LogError("%s: templates have no enrichment area, TemplateIDs: [%s]", LogPrefix, table.concat(TemplateIDList, ","))
  end
  return CandidateAreaSet, TemplateIDSet
end

function s_BW_CO_EnrichmentAreaTrack:RefreshAreaNumCache()
  self.AreaNumCache = {}
  local AreaCount = 0
  for AreaID, _ in pairs(self.EnrichmentAreaMap) do
    self.AreaNumCache[AreaID] = self:GetEnrichmentAreaNum(AreaID)
    AreaCount = AreaCount + 1
  end
end

function s_BW_CO_EnrichmentAreaTrack:OnCollectionObjectStatusChanged(CollectionObjectID, Status)
  local AreaID = self.CollectionObjectToAreaMap[CollectionObjectID]
  if nil == AreaID then
    return
  end
  local AreaInfo = self:GetEnrichmentAreaInfo(AreaID)
  if nil == AreaInfo then
    _SP.Logger.LogError(string.format("%s: enrichment area data is missing, ObjectID=%s AreaID=%s", LogPrefix, tostring(CollectionObjectID), tostring(AreaID)))
    return
  end
  local NewNum = 0
  for _, AreaObjectID in ipairs(AreaInfo.CollectionObjectList) do
    local StatusOverride = AreaObjectID == CollectionObjectID and Status or nil
    if self:IsCollectionObjectAvailable(AreaObjectID, StatusOverride) then
      NewNum = NewNum + 1
    end
  end
  local OldNum = self.AreaNumCache[AreaID]
  self.AreaNumCache[AreaID] = NewNum
  if OldNum ~= NewNum then
    self.CollectionAreaNumChangedDelegate:Broadcast(AreaID, NewNum)
  end
  if self.CurrentTrackEnrichmentAreaID == AreaID and nil ~= self.GoTrackHandle then
    local CollectionPlaceTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.CollectionPlace
    if CollectionUtil.IsCompletedStatus(Status) then
      self.GoTrackHandle:FinishTarget(CollectionPlaceTagType, CollectionObjectID)
    else
      self:SetCollectionPlaceTrackTarget(CollectionObjectID, Status)
    end
  end
  local TrackNum = self:GetEnrichmentAreaNum(AreaID, self.ActiveTrackTemplateSet, CollectionObjectID, Status)
  if 0 == TrackNum and self.GoTrackHandle then
    self.GoTrackHandle:FinishTarget(_SP.DataManager.DataEnumTypeConfig.MapTagType.CollectionRegion, AreaID)
  end
end

function s_BW_CO_EnrichmentAreaTrack:InitializeGoTrack()
  if self.GoTrackModule == nil then
    _SP.Logger.Log("%s: GoTrack module is not ready", LogPrefix)
    return
  end
  local EnumConfig = _SP.DataManager.DataEnumTypeConfig
  local GoTrackType = EnumConfig.GoTrackType.CollectionRegion
  local MapTagType = EnumConfig.MapTagType.CollectionRegion
  local NavType = EnumConfig.NavType.CollectionRegion
  self.GoTrackHandle = self.GoTrackModule:RequestGoTrackHandle(GoTrackType)
  if nil == self.GoTrackHandle then
    _SP.Logger.LogWarn("%s: failed to request GoTrack handle", LogPrefix)
    return
  end
  self.GoTrackHandle:AddListenTrackType(MapTagType, NavType)
  self.GoTrackHandle:RegisterOnPreCheckCanTrack(self, self.OnPreCheckCanTrack)
  self.GoTrackHandle:RegisterOnPrepareTrackData(self, self.OnPrepareTrackData)
  self.GoTrackHandle:RegisterOnAssignTrackTarget(self, self.OnAssignTrackTarget)
  self.GoTrackHandle:RegisterOnStartTrackTarget(self, self.OnStartTrackTarget)
  self.GoTrackHandle:RegisterOnCancelTrackTarget(self, self.OnCancelTrackTarget)
  self.GoTrackHandle:RegisterOnAllTargetFinished(self, self.OnAllTargetFinished)
  self.GoTrackHandle:RegisterOnEndGoTrack(self, self.OnEndGoTrack)
end

function s_BW_CO_EnrichmentAreaTrack:GetCurrentWorldID()
  return self.WorldRegionModule and self.WorldRegionModule:GetCurrentWorldID() or nil
end

function s_BW_CO_EnrichmentAreaTrack:HasUnfinishedAreaInCurrentWorld(TemplateIDSet, AreaSet)
  local CurrentWorldID = self:GetCurrentWorldID()
  for AreaID, AreaInfo in pairs(self.EnrichmentAreaMap) do
    if AreaInfo.WorldID == CurrentWorldID and (nil == AreaSet or true == AreaSet[AreaID]) and self:GetEnrichmentAreaNum(AreaID, TemplateIDSet) > 0 then
      return true
    end
  end
  return false
end

function s_BW_CO_EnrichmentAreaTrack:OnPreCheckCanTrack(PreCheckContext)
  local TemplateIDList = self:NormalizeTemplateIDList(PreCheckContext.ExtraParam)
  if 0 == #TemplateIDList then
    PreCheckContext.bCanTrack = false
    return
  end
  local AreaSet, TemplateIDSet = self:ResolveTrackTemplateSelection(TemplateIDList, true)
  PreCheckContext.bCanTrack = self:HasUnfinishedAreaInCurrentWorld(TemplateIDSet, AreaSet)
  if not PreCheckContext.bCanTrack then
    self:ShowToastByID(SubModuleConfig.EnrichmentAreaEmptyTipsID)
  end
end

function s_BW_CO_EnrichmentAreaTrack:OnPrepareTrackData(PrepareContext)
  local TemplateIDList = self:NormalizeTemplateIDList(PrepareContext.ExtraParam)
  self.ActiveTrackAreaSet, self.ActiveTrackTemplateSet = self:ResolveTrackTemplateSelection(TemplateIDList, false)
  local CurrentWorldID = self:GetCurrentWorldID()
  local EnumConfig = _SP.DataManager.DataEnumTypeConfig
  local MapTagType = EnumConfig.MapTagType.CollectionRegion
  local NavType = EnumConfig.NavType.CollectionRegion
  local TargetCount = 0
  for AreaID, AreaInfo in pairs(self.EnrichmentAreaMap) do
    if AreaInfo.WorldID == CurrentWorldID and (self.ActiveTrackAreaSet == nil or self.ActiveTrackAreaSet[AreaID] == true) and self:GetEnrichmentAreaNum(AreaID, self.ActiveTrackTemplateSet) > 0 then
      local TrackParam = self.GoTrackHandle:GetTrackParam()
      TrackParam.TargetID = AreaID
      TrackParam.WorldID = AreaInfo.WorldID
      TrackParam.LocationX = AreaInfo.Position.x
      TrackParam.LocationY = AreaInfo.Position.y
      TrackParam.LocationZ = AreaInfo.Position.z
      TrackParam.IconID = AreaInfo.Config.MapIconID or 0
      TrackParam.SubRegionID = AreaInfo.SubRegionID
      TrackParam.MapTagType = MapTagType
      TrackParam.NavType = NavType
      if AreaInfo.Config.AreaDiameter and AreaInfo.Config.AreaDiameter > 0 then
        TrackParam.NavRange = AreaInfo.Config.AreaDiameter
        TrackParam.bShowRangeNoDisLimit = true
      end
      self.GoTrackHandle:SetTrackTarget(TrackParam)
      TargetCount = TargetCount + 1
    end
  end
end

function s_BW_CO_EnrichmentAreaTrack:OnAssignTrackTarget(AssignContext, LastFinishedTagType)
  local MapTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.CollectionRegion
  local NearestID = self.GoTrackHandle:CalcNearestTargetToPlayer(MapTagType)
  if nil ~= NearestID then
    AssignContext:AddAssignTargetID(MapTagType, NearestID)
    if nil ~= LastFinishedTagType then
      self:ShowToastByID(SubModuleConfig.EnrichmentAreaNextTrackTipsID)
    else
    end
  end
end

function s_BW_CO_EnrichmentAreaTrack:OnStartTrackTarget(_, EnrichmentAreaID)
  self.CurrentTrackEnrichmentAreaID = EnrichmentAreaID
  self:SetCollectionPlaceTrackTargets(EnrichmentAreaID)
  self.TrackTargetChangedDelegate:Broadcast(EnrichmentAreaID)
end

function s_BW_CO_EnrichmentAreaTrack:OnCancelTrackTarget(_, EnrichmentAreaID)
  self:RemoveCollectionPlaceTrackTargets(EnrichmentAreaID)
  if self.CurrentTrackEnrichmentAreaID == EnrichmentAreaID then
    self.CurrentTrackEnrichmentAreaID = nil
    self.TrackTargetChangedDelegate:Broadcast(nil)
  end
end

function s_BW_CO_EnrichmentAreaTrack:OnAllTargetFinished()
  self.CurrentTrackEnrichmentAreaID = nil
  self.TrackTargetChangedDelegate:Broadcast(nil)
  self:ShowToastByID(SubModuleConfig.EnrichmentAreaEmptyTipsID)
end

function s_BW_CO_EnrichmentAreaTrack:OnEndGoTrack()
  self.ActiveTrackTemplateSet = nil
  self.ActiveTrackAreaSet = nil
  self.CurrentTrackEnrichmentAreaID = nil
end

function s_BW_CO_EnrichmentAreaTrack:StartTrack(TemplateIDList)
  TemplateIDList = self:NormalizeTemplateIDList(TemplateIDList)
  if 0 == #TemplateIDList then
    return false
  end
  if self.GoTrackModule == nil or nil == self.GoTrackHandle then
    return false
  end
  self.GoTrackModule:StartGoTrack(self.GoTrackHandle.GoTrackType, TemplateIDList)
  return true
end

function s_BW_CO_EnrichmentAreaTrack:CancelTrack()
  if self.GoTrackModule and self.GoTrackHandle then
    self.GoTrackModule:StopGoTrack(self.GoTrackHandle.GoTrackType)
  else
    self.CurrentTrackEnrichmentAreaID = nil
  end
end

function s_BW_CO_EnrichmentAreaTrack:GetCurrentTrackEnrichmentAreaID()
  return self.CurrentTrackEnrichmentAreaID
end

function s_BW_CO_EnrichmentAreaTrack:SetCollectionPlaceTrackTarget(CollectionObjectID, StatusOverride)
  if self.GoTrackHandle == nil or not self:IsCollectionObjectAvailable(CollectionObjectID, StatusOverride) then
    return
  end
  local TrackData = self.CollectionObjectTrackDataMap[CollectionObjectID]
  if nil == TrackData or nil == TrackData.Position then
    return
  end
  local TrackParam = self.GoTrackHandle:GetTrackParam()
  TrackParam.TargetID = CollectionObjectID
  TrackParam.WorldID = TrackData.WorldID
  TrackParam.LocationX = TrackData.Position.x
  TrackParam.LocationY = TrackData.Position.y
  TrackParam.LocationZ = TrackData.Position.z
  TrackParam.IconID = SubModuleConfig.EnrichmentAreaCollectionPlaceIconID
  TrackParam.SubRegionID = TrackData.SubRegionID
  TrackParam.MapTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.CollectionPlace
  self.GoTrackHandle:SetTrackTarget(TrackParam)
end

function s_BW_CO_EnrichmentAreaTrack:SetCollectionPlaceTrackTargets(EnrichmentAreaID)
  local AreaInfo = self:GetEnrichmentAreaInfo(EnrichmentAreaID)
  if nil == AreaInfo then
    return
  end
  for _, CollectionObjectID in ipairs(AreaInfo.CollectionObjectList) do
    self:SetCollectionPlaceTrackTarget(CollectionObjectID)
  end
end

function s_BW_CO_EnrichmentAreaTrack:RemoveCollectionPlaceTrackTargets(EnrichmentAreaID)
  local AreaInfo = self:GetEnrichmentAreaInfo(EnrichmentAreaID)
  if nil == AreaInfo or nil == self.GoTrackHandle then
    return
  end
  local CollectionPlaceTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.CollectionPlace
  for _, CollectionObjectID in ipairs(AreaInfo.CollectionObjectList) do
    self.GoTrackHandle:RemoveTrackTarget(CollectionPlaceTagType, CollectionObjectID)
  end
end

function s_BW_CO_EnrichmentAreaTrack:RegisterOnEnrichmentAreaNumChangedDelegate(LuaObject, Callback, ...)
  return self.CollectionAreaNumChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_CO_EnrichmentAreaTrack:UnRegisterOnEnrichmentAreaNumChangedDelegate(BindID)
  self.CollectionAreaNumChangedDelegate:UnRegister(BindID)
end

function s_BW_CO_EnrichmentAreaTrack:RegisterOnTrackTargetChangedDelegate(LuaObject, Callback, ...)
  return self.TrackTargetChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_CO_EnrichmentAreaTrack:UnRegisterOnTrackTargetChangedDelegate(BindID)
  self.TrackTargetChangedDelegate:UnRegister(BindID)
end

return s_BW_CO_EnrichmentAreaTrack

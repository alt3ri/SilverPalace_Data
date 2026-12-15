local s_Common_InstanceSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_Common_InstanceSystem.InstanceDataType = {Static = "Static", Dynamic = "Dynamic"}

function s_Common_InstanceSystem:OnConstruct()
  self.InstanceStateMap = {}
  self.InstanceStateMap[self.InstanceDataType.Static] = {}
  self.InstanceStateMap[self.InstanceDataType.Dynamic] = {}
  self.FilterInstanceDataMap = {
    [self.InstanceDataType.Static] = {},
    [self.InstanceDataType.Dynamic] = {}
  }
  self.OnInstancesStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDynamicInstancesStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMiniMapInstanceStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  if ScalePlatform == _SP.CommonEnumType.EDynamicScalePlatform.Mobile then
    self.IsMobilePlatform = true
  else
    self.IsMobilePlatform = false
  end
  InstanceSystem:SetMobilePlatform(self.IsMobilePlatform)
  local LoadingRangeRate = self.IsMobilePlatform and 0.5 or 1
  self:SetLoadingRangeRate(LoadingRangeRate)
  InstanceSystem:SetFullLoadState(true)
  local CurrentModuleType = _SP.ModuleManager.CurrentModuleType
  local SystemList = self.ParentSubModule.SubModuleConfig.ModuleTypeToSystemsList[CurrentModuleType]
  if nil == SystemList then
    SystemList = self.ParentSubModule.SubModuleConfig.ModuleTypeToSystemsList[-1]
  end
  for key, value in pairs(SystemList) do
    self:NewRegisterSystemNameIndex(value)
  end
  if _SP.NetWork:IsNetMode() and nil ~= _SP.NetWork.TargetMapID then
    InstanceSystem:UpdateMapID(_SP.NetWork.TargetMapID)
  end
  local WorldRegionSystemUE = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPWorldRegionSystem.StaticClass())
  local bIsValidSpawnInfo = WorldRegionSystemUE:IsSpawnInfoValid()
  if true == bIsValidSpawnInfo then
    local _, SpawnTransform = WorldRegionSystemUE:GetSpawnTransform()
    if nil ~= SpawnTransform then
      InstanceSystem:UpdateMainSourcePosition(SpawnTransform.Translation)
      InstanceSystem:UpdateMainSourceRotator(SpawnTransform.Rotation:ToRotator())
      InstanceSystem:UpdateCharacterInfo(0, 0, 0, false, false, 0, 1)
      InstanceSystem:UpdateEnvironmentInfo(-1, -1)
    end
  end
  InstanceSystem:SetSyncPrepareDataFlag(true)
end

function s_Common_InstanceSystem:OnInitialize(WaitingList)
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  self:InitEnvironmentBitMaskInfo()
  local GameBigWorldTimeModule = self:GetOtherSubModule("GameBigWorldTime")
  if GameBigWorldTimeModule then
    self:UpdateEnvironmentInfo(GameBigWorldTimeModule:GetCurrentGameTimePeriod(), GameBigWorldTimeModule:GetCurrentGameWeather())
  end
  InstanceSystem:SetSyncPrepareDataFlag(false)
  InstanceSystem:EnableSystem()
  local WorldRegionSubModule = self:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionSubModule then
    _SP.Logger.LogError("s_Common_InstanceSystem:OnInitialize invalid WorldRegionSubModule")
    return
  end
  if _SP.NetWork:IsNetMode() and nil ~= _SP.NetWork.TargetMapID then
    local Success, Result = WorldRegionSubModule:GetAverageGroundSurfaceBySubRegionID(_SP.NetWork.TargetMapID)
    if Success then
      InstanceSystem:UpdateSubRegionAverageGroundSurface(Result)
    end
  end
  _SP.Logger.Log(string.format("s_Common_InstanceSystem OnInitialize 5"))
  self.MapIDChangeEventID = WorldRegionSubModule:RegisterMapIDChange(self, self.OnEnterNewMap)
  local FilterSystem = self.ParentSubModule.SubSystems.FilterSystem
  if nil ~= FilterSystem then
    FilterSystem.OnExpectedFilterChanged:Bind(self, self.OnFilterRealChanged)
  end
end

function s_Common_InstanceSystem:OnFilterRealChanged(NewFilterData, RemoveFilterData)
  local UnloadState = UE.ESPLEInstancesState.Unload
  local InstanceDataTypes = {
    self.InstanceDataType.Static,
    self.InstanceDataType.Dynamic
  }
  if nil ~= NewFilterData then
    for DataTypeIndex = 1, #InstanceDataTypes do
      local InstanceDataType = InstanceDataTypes[DataTypeIndex]
      local bBroadCastDynamic = InstanceDataType == self.InstanceDataType.Dynamic
      local VisibleMap = self.InstanceStateMap[InstanceDataType]
      local FilterMap = self.FilterInstanceDataMap[InstanceDataType]
      for SysIdx, IIDs in pairs(NewFilterData) do
        local SubVisible = VisibleMap[SysIdx]
        if nil ~= SubVisible then
          local Buckets
          for i = 1, #IIDs do
            local IID = IIDs[i]
            local State = SubVisible[IID]
            if State == UnloadState then
              SubVisible[IID] = nil
            else
              if nil ~= State then
                if nil == Buckets then
                  Buckets = {}
                end
                local Bucket = Buckets[State]
                if nil == Bucket then
                  Bucket = {}
                  Buckets[State] = Bucket
                end
                table.insert(Bucket, IID)
              else
              end
            end
          end
          if nil ~= Buckets then
            local SubFilter = FilterMap[SysIdx]
            if nil == SubFilter then
              SubFilter = {}
              FilterMap[SysIdx] = SubFilter
            end
            for State, BIIDs in pairs(Buckets) do
              self:PostInstanceIDsByState(UE.ESPLEInstancesState.Unload, SysIdx, BIIDs, bBroadCastDynamic)
              for j = 1, #BIIDs do
                local IID = BIIDs[j]
                SubFilter[IID] = State
                SubVisible[IID] = nil
              end
            end
          end
        end
      end
    end
  end
  if nil ~= RemoveFilterData then
    for DataTypeIndex = 1, #InstanceDataTypes do
      local InstanceDataType = InstanceDataTypes[DataTypeIndex]
      local bBroadCastDynamic = InstanceDataType == self.InstanceDataType.Dynamic
      local FilterMap = self.FilterInstanceDataMap[InstanceDataType]
      for SysIdx, IIDs in pairs(RemoveFilterData) do
        local SubFilter = FilterMap[SysIdx]
        if nil ~= SubFilter then
          local Buckets
          for i = 1, #IIDs do
            local IID = IIDs[i]
            local State = SubFilter[IID]
            if nil ~= State then
              if nil == Buckets then
                Buckets = {}
              end
              local Bucket = Buckets[State]
              if nil == Bucket then
                Bucket = {}
                Buckets[State] = Bucket
              end
              table.insert(Bucket, IID)
              SubFilter[IID] = nil
            end
          end
          if nil ~= Buckets then
            for State, BIIDs in pairs(Buckets) do
              if State == UE.ESPLEInstancesState.Unload then
                local InstanceIdsStr = table.concat(BIIDs, ",")
                _SP.Logger.LogError([[
s_Common_InstanceSystem:PostInstanceIDsWithFilter, Invalid state, System Index:%d 
 InstanceIds:%s]], SysIdx, InstanceIdsStr)
              else
                self:PostInstanceIDsByState(State, SysIdx, BIIDs, bBroadCastDynamic)
              end
            end
          end
        end
      end
    end
  end
end

function s_Common_InstanceSystem:OnActive()
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  self:RefreshInstanceManagerTickInterval()
  InstanceSystem:SetFullLoadState(false)
  InstanceSystem:ClearCacheData()
end

function s_Common_InstanceSystem:OnClear(WaitingList)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  self:SetInstanceManagerTickInterval(0)
  InstanceSystem:ClearSystem()
  self:UpdateMiniMapStateStage()
  self:UpdateInstanceStateStage()
  self.InstanceStateMap[self.InstanceDataType.Static] = {}
  self.InstanceStateMap[self.InstanceDataType.Dynamic] = {}
  self.FilterInstanceDataMap[self.InstanceDataType.Static] = {}
  self.FilterInstanceDataMap[self.InstanceDataType.Dynamic] = {}
end

function s_Common_InstanceSystem:OnUnInitialize()
  local WorldRegionSubModule = self.ParentSubModule.MainModule:GetSubModule("WorldRegionModule")
  if nil ~= WorldRegionSubModule and nil ~= self.MapIDChangeEventID then
    WorldRegionSubModule:UnregisterMapIDChange(self.MapIDChangeEventID)
    self.MapIDChangeEventID = nil
  end
  if nil ~= self.DynamicScaleChangeEventID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
    self.DynamicScaleChangeEventID = nil
  end
  local FilterSystem = self.ParentSubModule.SubSystems.FilterSystem
  if nil ~= FilterSystem and nil ~= FilterSystem.OnExpectedFilterChanged then
    FilterSystem.OnExpectedFilterChanged:UnBind()
  end
end

function s_Common_InstanceSystem:OnCoreTick(DeltaTime)
  self:UpdateMiniMapStateStage()
  self:UpdateInstanceStateStage()
end

function s_Common_InstanceSystem:OnEnterNewMap(NewMapID)
  _SP.Logger.Log(string.format("s_Common_InstanceSystem OnEnterNewMap : %d", NewMapID))
  local WorldRegionSubModule = self.ParentSubModule.MainModule:GetSubModule("WorldRegionModule")
  if nil == WorldRegionSubModule then
    return
  end
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  local Success, Result = WorldRegionSubModule:GetCurrentSubRegionAverageGroundSurface()
  if Success then
    InstanceSystem:UpdateSubRegionAverageGroundSurface(Result)
  end
end

function s_Common_InstanceSystem:SetLoadingRangeRate(LoadingRangeRate)
  if LoadingRangeRate and self.LoadingRangeRate ~= LoadingRangeRate then
    self.LoadingRangeRate = LoadingRangeRate
    local InstanceSystem = self:GetInstanceManager()
    if nil == InstanceSystem then
      _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
      return
    end
    InstanceSystem:UpdateLoadingRangeRate(LoadingRangeRate)
  end
end

function s_Common_InstanceSystem:SetInstanceManagerTickInterval(TickInterval)
  TickInterval = TickInterval or 0
  if self.InstanceManagerTickInterval == TickInterval then
    return
  end
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  self.InstanceManagerTickInterval = TickInterval
  InstanceSystem:SetTickInterval(TickInterval)
end

function s_Common_InstanceSystem:RefreshInstanceManagerTickInterval()
  local LevelConfig = self:GetDynamicScaleLevelConfig()
  local TickInterval = 0
  if nil ~= LevelConfig and nil ~= LevelConfig.InstanceManagerTickInterval then
    TickInterval = LevelConfig.InstanceManagerTickInterval
  end
  self:SetInstanceManagerTickInterval(TickInterval)
end

function s_Common_InstanceSystem:GetCacheDataBySystemIndex(InSystemNameIndex)
  local Result
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return Result
  end
  InstanceSystem:UpdateLuaCachedSystemStateStage(InSystemNameIndex)
  local SystemNameIndex = InstanceSystem.LuaCachedSystemStateStage.SystemNameIndex
  if SystemNameIndex ~= InSystemNameIndex then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem GetCacheDataBySystemIndex is nil"))
    return Result
  end
  local SwitchState = UE.ESPLEInstancesState
  local List = InstanceSystem.LuaCachedSystemStateStage.LoadList
  if not List.bEmpty then
    local InstanceIds = List.InstanceIds:ToTable()
    if nil == Result then
      Result = {}
    end
    Result[SwitchState.Load] = InstanceIds
  end
  List = InstanceSystem.LuaCachedSystemStateStage.ActiveList
  if not List.bEmpty then
    local InstanceIds = List.InstanceIds:ToTable()
    if nil == Result then
      Result = {}
    end
    Result[SwitchState.Active] = InstanceIds
  end
  InstanceSystem:ResetLuaCachedSystemStateStage(InSystemNameIndex)
  return Result
end

function s_Common_InstanceSystem:GetInstanceManager()
  local InstanceSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEInstanceManager.StaticClass())
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
  end
  return InstanceSystem
end

function s_Common_InstanceSystem:UpdateDataLinker(InstanceDataType, SystemTypeIndex, TargetWorldId, bRemove)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UpdateDataLinker(InstanceDataType, SystemTypeIndex, TargetWorldId, bRemove)
end

function s_Common_InstanceSystem:SetSystemFilter(SystemTypeIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:SetSystemTypeFilter(SystemTypeIndex)
end

function s_Common_InstanceSystem:NewRegisterSystemNameIndex(SystemNameIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:RegisterSystemNameIndex(SystemNameIndex)
end

function s_Common_InstanceSystem:NewUnregisterSystemNameIndex(SystemNameIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UnregisterSystemNameIndex(SystemNameIndex)
end

function s_Common_InstanceSystem:RegisterLuaSystemNameIndex(SystemNameIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:RegisterLuaSystemNameIndex(SystemNameIndex)
end

function s_Common_InstanceSystem:UnregisterLuaSystemNameIndex(SystemNameIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UnregisterLuaSystemNameIndex(SystemNameIndex)
end

function s_Common_InstanceSystem:BroadcastCachedDataBySystemNameIndex(SystemNameIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:BroadcastCachedDataBySystemNameIndex(SystemNameIndex)
end

function s_Common_InstanceSystem:RegisterDynamicSystemNameIndex(SystemNameIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:RegisterDynamicSystemNameIndex(SystemNameIndex)
end

function s_Common_InstanceSystem:UnregisterDynamicSystemNameIndex(SystemNameIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UnregisterDynamicSystemNameIndex(SystemNameIndex)
end

function s_Common_InstanceSystem:RegisterMiniMapSystem(SystemNameIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:RegisterMiniMapSystem(SystemNameIndex)
end

function s_Common_InstanceSystem:UnregisterMiniMapSystem(SystemNameIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UnregisterMiniMapSystem(SystemNameIndex)
end

function s_Common_InstanceSystem:InitMiniMapRange(InBoxExtent)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:InitMiniMapRange(InBoxExtent)
end

function s_Common_InstanceSystem:RegisterTaskId(TaskId, TaskType)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:RegisterTaskId(TaskId, TaskType)
end

function s_Common_InstanceSystem:UnregisterTaskId(TaskId, TaskType)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UnregisterTaskId(TaskId, TaskType)
end

function s_Common_InstanceSystem:UpdateSourcePosition(position)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UpdateMainSourcePosition(position)
end

function s_Common_InstanceSystem:UpdateMapID(mapId)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UpdateMapID(mapId)
end

function s_Common_InstanceSystem:UpdateSourceRotator(rotator)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UpdateMainSourceRotator(rotator)
end

function s_Common_InstanceSystem:UpdateCharacterInfo(velocity, bInRiding, bInFight, playerMoveType, vehicleMoveType)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  if nil == velocity then
    return
  end
  playerMoveType = playerMoveType or 0
  vehicleMoveType = vehicleMoveType or 1
  InstanceSystem:UpdateCharacterInfo(velocity.x, velocity.y, velocity.z, bInRiding, bInFight, playerMoveType, vehicleMoveType)
end

function s_Common_InstanceSystem:InitEnvironmentBitMaskInfo()
  self.TimeBitMaskIndex = {}
  self.WeatherBitMaskIndex = {}
  self.SpecialTimeData = {}
  local RawGameTimeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GameTimeTable)
  for _, v in pairs(RawGameTimeTable) do
    self.TimeBitMaskIndex[v.ID] = v.TagBitMaskID
  end
  local RawGameWeatherTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GameWeatherConfig)
  for _, v in pairs(RawGameWeatherTable) do
    self.WeatherBitMaskIndex[v.ID] = v.TagBitMaskID
  end
  local RawSpecialTimeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SpecialGameTimeTable)
  for _, v in pairs(RawSpecialTimeTable) do
    self.SpecialTimeData[v.ID] = v
  end
end

function s_Common_InstanceSystem:UpdateEnvironmentInfo(timeID, weatherID)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem UpdateEnvironmentInfo USPLEInstanceManager is nil"))
    return
  end
  if nil == timeID or nil == weatherID then
    _SP.Logger.LogError(string.format("s_Common_InstanceSystem UpdateEnvironmentInfo error"))
    return
  end
  if timeID < 0 or weatherID < 0 then
    InstanceSystem:UpdateEnvironmentInfo(timeID, weatherID)
    return
  end
  local currentTimeBitMaskIndex = self.TimeBitMaskIndex[timeID]
  local currentWeatherBitMaskIndex = self.WeatherBitMaskIndex[weatherID]
  if nil ~= currentTimeBitMaskIndex and nil ~= currentWeatherBitMaskIndex then
    InstanceSystem:UpdateEnvironmentInfo(currentTimeBitMaskIndex, currentWeatherBitMaskIndex)
  else
    _SP.Logger.LogError(string.format("s_Common_InstanceSystem UpdateEnvironmentInfo error, please check P_GameTimeTable and C_GameWeatherConfig timeID : %s weatherID : %s", tostring(timeID), tostring(weatherID)))
  end
end

function s_Common_InstanceSystem:UpdateExternalFilterInfo(FilterType, IDs)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    return false
  end
  local CurrentIDs = UE.TArray(UE.int64)
  for _, ID in ipairs(IDs) do
    CurrentIDs:Add(ID)
  end
  return InstanceSystem:UpdateExternalFilterInfo(FilterType, CurrentIDs)
end

function s_Common_InstanceSystem:IsEnvironmentMatched(timeID, weatherID)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    return false
  end
  return InstanceSystem:IsEnvironmentMatched(timeID, weatherID)
end

function s_Common_InstanceSystem:RequestSpecialTimeEnable(bSpecialTimeEnable, specialTimeID)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem RequestSpecialTimeEnable USPLEInstanceManager is nil"))
    return
  end
  if false == bSpecialTimeEnable then
    InstanceSystem:RequestSpecialTimeEnable(false, 0)
    return
  end
  local specialTimeInfo = self.SpecialTimeData[specialTimeID]
  if nil == specialTimeInfo then
    _SP.Logger.LogError(string.format("s_Common_InstanceSystem RequestSpecialTimeEnable error, please check C_SpecialGameTimeTable specialTimeID : %s", tostring(specialTimeID)))
  else
    InstanceSystem:RequestSpecialTimeEnable(true, specialTimeID)
    self:UpdateEnvironmentInfo(specialTimeInfo.GameTimeID, specialTimeInfo.GameWeatherID)
  end
end

function s_Common_InstanceSystem:TestLoadMobileJson()
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem TestLoadMobileJson USPLEInstanceManager is nil"))
    return
  end
  local TestPath = "StaticMobile/100/CollectionObjectEditMode/100001001001/4_1_1_0_Partition.json"
  InstanceSystem:TestLoadMobileJson(TestPath)
end

function s_Common_InstanceSystem:GetGridSize(SystemNameIndex, InstanceID)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return -1
  end
  return InstanceSystem:GetGridSize(SystemNameIndex, InstanceID)
end

function s_Common_InstanceSystem:GetLoadingRange(SystemNameIndex)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return -1
  end
  return InstanceSystem:GetLoadingRange(SystemNameIndex)
end

function s_Common_InstanceSystem:UpdateMiniMapStateStage()
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UpdateMiniMapStateStage()
  for i = 1, InstanceSystem.MinimapStateStage.FrameShowMap:Num() do
    local SystemIntsanceMap = InstanceSystem.MinimapStateStage.FrameShowMap:Get(i)
    local SystemNameIndex = SystemIntsanceMap.SystemNameIndex
    local InstanceIds = SystemIntsanceMap.InstanceIds:ToTable()
    self.OnMiniMapInstanceStateChanged:Broadcast(true, SystemNameIndex, InstanceIds, false)
  end
  for i = 1, InstanceSystem.MinimapStateStage.FrameHideMap:Num() do
    local SystemIntsanceMap = InstanceSystem.MinimapStateStage.FrameHideMap:Get(i)
    local SystemNameIndex = SystemIntsanceMap.SystemNameIndex
    local InstanceIds = SystemIntsanceMap.InstanceIds:ToTable()
    self.OnMiniMapInstanceStateChanged:Broadcast(false, SystemNameIndex, InstanceIds, false)
  end
  InstanceSystem:ResetMiniMapStateStage()
end

function s_Common_InstanceSystem:UpdateInstanceStateStage()
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UpdateInstanceStateStage()
  local SwitchState = UE.ESPLEInstancesState
  self:PostStateMap(InstanceSystem.InstanceStateStage.LoadMap, SwitchState.Load)
  self:PostStateMap(InstanceSystem.InstanceStateStage.ActiveMap, SwitchState.Active)
  self:PostStateMap(InstanceSystem.InstanceStateStage.DeactiveMap, SwitchState.Deactive)
  self:PostStateMap(InstanceSystem.InstanceStateStage.UnloadMap, SwitchState.Unload)
  InstanceSystem:ResetInstanceStateStage()
end

function s_Common_InstanceSystem:PostStateMap(StateMap, SwicthState)
  for i = 1, StateMap:Num() do
    local SystemIntsanceMap = StateMap:Get(i)
    local SystemNameIndex = SystemIntsanceMap.SystemNameIndex
    local InstanceIds = SystemIntsanceMap.InstanceIds:ToTable()
    local DynamicInstanceIds = SystemIntsanceMap.DynamicInstanceIds:ToTable()
    self:PostStateIDsWithFilter(SwicthState, SystemNameIndex, InstanceIds, false)
    self:PostStateIDsWithFilter(SwicthState, SystemNameIndex, DynamicInstanceIds, true)
  end
end

function s_Common_InstanceSystem:PostStateIDsWithFilter(SwitchState, SystemNameIndex, InstanceIds, bBroadCastDynamic)
  local FilterSystem = self.ParentSubModule.SubSystems.FilterSystem
  local UnloadState = UE.ESPLEInstancesState.Unload
  local KeptIids = {}
  local InstanceDataType = bBroadCastDynamic and self.InstanceDataType.Dynamic or self.InstanceDataType.Static
  local FilterMap = self.FilterInstanceDataMap[InstanceDataType]
  local SubFilter = FilterMap[SystemNameIndex]
  local SubVisible = self.InstanceStateMap[InstanceDataType][SystemNameIndex]
  for i = 1, #InstanceIds do
    local IID = InstanceIds[i]
    if FilterSystem:IsFilter(SystemNameIndex, IID) then
      if SwitchState == UnloadState then
        if nil ~= SubFilter then
          SubFilter[IID] = nil
        end
        if nil ~= SubVisible then
          SubVisible[IID] = nil
        end
      else
        if nil == SubFilter then
          SubFilter = {}
          FilterMap[SystemNameIndex] = SubFilter
        end
        SubFilter[IID] = SwitchState
      end
    else
      table.insert(KeptIids, IID)
    end
  end
  self:PostInstanceIDsByState(SwitchState, SystemNameIndex, KeptIids, bBroadCastDynamic)
end

function s_Common_InstanceSystem:PostInstanceIDsByState(SwicthState, SystemNameIndex, InstanceIds, bBroadCastDynamic)
  local SPLEInstancesState = UE.ESPLEInstancesState
  local Index = self.InstanceDataType.Static
  if bBroadCastDynamic then
    Index = self.InstanceDataType.Dynamic
  end
  local bExsitSystem = self.InstanceStateMap[Index][SystemNameIndex] ~= nil
  local TempLoadTable = {}
  local TempActiveTable = {}
  local TempDeactiveTable = {}
  local TempUnloadTable = {}
  if not bExsitSystem then
    self.InstanceStateMap[Index][SystemNameIndex] = {}
  end
  local TruelyTable = {}
  for i = 1, #InstanceIds do
    local InstanceId = InstanceIds[i]
    local LuaInstanceState = self.InstanceStateMap[Index][SystemNameIndex][InstanceId]
    if SwicthState ~= LuaInstanceState then
      if SwicthState == SPLEInstancesState.Active then
        if not bExsitSystem or nil == LuaInstanceState or LuaInstanceState == SPLEInstancesState.Unload then
          table.insert(TempLoadTable, InstanceId)
        end
      elseif SwicthState == SPLEInstancesState.Deactive then
        if not bExsitSystem or nil == LuaInstanceState or LuaInstanceState == SPLEInstancesState.Unload then
          table.insert(TempLoadTable, InstanceId)
          table.insert(TempActiveTable, InstanceId)
        elseif LuaInstanceState == SPLEInstancesState.Load then
          table.insert(TempActiveTable, InstanceId)
        end
      elseif SwicthState == SPLEInstancesState.Load then
        if LuaInstanceState == SPLEInstancesState.Deactive then
          table.insert(TempUnloadTable, InstanceId)
        end
      elseif SwicthState == SPLEInstancesState.Unload and LuaInstanceState == SPLEInstancesState.Active then
        table.insert(TempDeactiveTable, InstanceId)
      end
      self.InstanceStateMap[Index][SystemNameIndex][InstanceId] = SwicthState
      table.insert(TruelyTable, InstanceId)
    end
  end
  if #TempUnloadTable > 0 then
    if bBroadCastDynamic then
      self.OnDynamicInstancesStateChanged:Broadcast(SPLEInstancesState.Unload, SystemNameIndex, TempUnloadTable)
    else
      self.OnInstancesStateChanged:Broadcast(SPLEInstancesState.Unload, SystemNameIndex, TempUnloadTable)
    end
  end
  if #TempLoadTable > 0 then
    if bBroadCastDynamic then
      self.OnDynamicInstancesStateChanged:Broadcast(SPLEInstancesState.Load, SystemNameIndex, TempLoadTable)
    else
      self.OnInstancesStateChanged:Broadcast(SPLEInstancesState.Load, SystemNameIndex, TempLoadTable)
    end
  end
  if #TempActiveTable > 0 then
    if bBroadCastDynamic then
      self.OnDynamicInstancesStateChanged:Broadcast(SPLEInstancesState.Active, SystemNameIndex, TempActiveTable)
    else
      self.OnInstancesStateChanged:Broadcast(SPLEInstancesState.Active, SystemNameIndex, TempActiveTable)
    end
  end
  if #TempDeactiveTable > 0 then
    if bBroadCastDynamic then
      self.OnDynamicInstancesStateChanged:Broadcast(SPLEInstancesState.Deactive, SystemNameIndex, TempDeactiveTable)
    else
      self.OnInstancesStateChanged:Broadcast(SPLEInstancesState.Deactive, SystemNameIndex, TempDeactiveTable)
    end
  end
  if #TruelyTable > 0 then
    if bBroadCastDynamic then
      self.OnDynamicInstancesStateChanged:Broadcast(SwicthState, SystemNameIndex, TruelyTable)
    else
      self.OnInstancesStateChanged:Broadcast(SwicthState, SystemNameIndex, TruelyTable)
    end
  end
end

function s_Common_InstanceSystem:GetDynamicScaleLevelConfig()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local LevelConfig
  local PlatformConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil ~= PlatformConfig then
    LevelConfig = PlatformConfig[ScaleLevel]
    if nil == LevelConfig then
      _SP.Logger.LogWarn(string.format("[InstanceSystem] Not found %d scale platform config, Use default config", ScaleLevel))
    end
  else
    _SP.Logger.LogWarn(string.format("[InstanceSystem] Not found %d scale platform config, Use default config ", ScalePlatform))
  end
  if nil == LevelConfig then
    LevelConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[-1]
  end
  return LevelConfig
end

function s_Common_InstanceSystem:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local LevelConfig = self:GetDynamicScaleLevelConfig()
  self:SetLoadingRangeRate(LevelConfig.LoadingRangeRate)
end

function s_Common_InstanceSystem:GetActiveInstanceCount()
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return 0
  end
  return InstanceSystem:GetActiveInstanceCount()
end

function s_Common_InstanceSystem:GetLoadInstanceCount()
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return 0
  end
  return InstanceSystem:GetLoadInstanceCount()
end

function s_Common_InstanceSystem:SetForceWPLevelStreamingFlag(bInForceWPStreaming)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:SetForceWPLevelStreamingFlag(bInForceWPStreaming)
end

function s_Common_InstanceSystem:LoadWorldStreamingData(WorldID, KeepSystemIndices)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:LoadWorldStreamingData(WorldID, KeepSystemIndices)
end

function s_Common_InstanceSystem:UnloadWorldStreamingData(WorldID, SystemIndices)
  local InstanceSystem = self:GetInstanceManager()
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_Common_InstanceSystem USPLEInstanceManager is nil"))
    return
  end
  InstanceSystem:UnloadWorldStreamingData(WorldID, SystemIndices)
end

return s_Common_InstanceSystem

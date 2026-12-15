local s_BW_NPCM_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TickBlockReason = {
  Functional = "Functional",
  Dialogue = "Dialogue",
  Fight = "Fight"
}

function s_BW_NPCM_Manager:OnConstruct(WaitingList)
  _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager  OnConstruct")
  local NPCMonsterConfigPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_NPCMonsterConfig, "NPCMonsterConfigPath")
  self:GetNPCMonsterManager():SetNPCMonsterConfigPath(NPCMonsterConfigPath)
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnLeaveWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  local NPCMonsterRefreshTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_NPCMonsterRefreshTable)
  local luaArray = _SP.BaseType.TArray:new()
  for i, j in pairs(NPCMonsterRefreshTable) do
    luaArray:Add(i)
  end
  self:GetNPCMonsterManager():SetRefreshMonsterList(_SP.TypeConversion.toUETArray(luaArray))
  self.AssetsPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterAssetsPrepared, self, self.CPPCallBack_OnAssetsPrepared)
  self.MonsterPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterPrepared, self, self.CPPCallBack_OnNPCMonsterPrepared)
  self.OnNPCMonsterAssassinatePostIdleID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterAssassinatePostIdle, self, self.CPPCallBack_OnNPCMonsterAssassinatePostIdle)
  self.OnNPCMonsterAssassinateStartedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterAssassinateStarted, self, self.CPPCallBack_OnNPCMonsterAssassinateStarted)
  self.OnClusterEvictedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnClusterEvictedByOverlap, self, self.OnClusterEvictedByOverlap)
  self.OnClusterStateChangedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnClusterStateChanged, self, self.CPPCallBack_OnClusterStateChanged)
  self.OnNPCMonsterBehaviorFinishedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterBehaviorFinished, self, self.CPPCallBack_OnNPCMonsterBehaviorFinished)
  self.OnNPCMonsterBehaviorChangedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterBehaviorChanged, self, self.CPPCallBack_OnNPCMonsterBehaviorChanged)
  self.OnNPCMonsterSplinePointArriveID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterSplinePointArrive, self, self.CPPCallBack_OnNPCMonsterSplinePointArrive)
  self.OnNPCMonsterPlayScenarioID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterPlayScenario, self, self.CPPCallBack_OnNPCMonsterPlayScenario)
  self.OnNPCMonsterEnterDeathID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMonsterEnterDeath, self, self.CPPCallBack_OnNPCMonsterEnterDeath)
  self.BubbleDataByCompID = {}
  self.OnPlayerEnterNPCMonsterBubbleAreaID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPlayerEnterNPCMonsterBubbleArea, self, self.CPPCallBack_OnPlayerEnterNPCMonsterBubbleArea)
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("NPCMonster_Manager")
  end
  self.OnClusterDestroyedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnClusterStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnClusterEnterBattleDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPatrolAssassinatedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPatrolAssassinateStartedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPatrolMonsterRefresh = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnNPCMonsterBehaviorFinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnNPCMonsterBehaviorChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnNPCMonsterSplinePointArriveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnNPCMonsterInstanceDeadDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTrackableBehaviorChangedHandle = self.OnNPCMonsterBehaviorChangedDelegate:Register(self, self.OnTrackableBehaviorChanged)
  self:GetNPCMonsterManager():PrepareSystemAssets()
  self.bIsTickEnabled = true
  self.TickBlockReasons = {}
  self.FightingClusterID = 0
  self.PendingRemoveDynamicClusters = {}
end

function s_BW_NPCM_Manager:CPPCallBack_OnAssetsPrepared()
  _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnAssetsPrepared")
  self:GetNPCMonsterManager():InitializeSystem()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterPrepared()
  _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterPrepared")
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterAssassinatePostIdle(NPCInstanceID)
  local bSuccess, ClusterID, InstanceID = self:GetNPCMonsterManager():TryGetClusterInfoFromNPCID(NPCInstanceID)
  _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterAssassinatePostIdle ClusterID:%s, InstanceID:%s", tostring(ClusterID), tostring(InstanceID))
  if bSuccess then
    self.OnPatrolAssassinatedDelegate:Broadcast(ClusterID, InstanceID)
  else
    _SP.Logger.LogWarn("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterAssassinatePostIdle Cant Find ClusterInfo NPCInstanceID=%s", tostring(NPCInstanceID))
  end
end

function s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterAssassinateStarted(NPCInstanceID)
  local bSuccess, ClusterID, InstanceID = self:GetNPCMonsterManager():TryGetClusterInfoFromNPCID(NPCInstanceID)
  _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterAssassinateStarted ClusterID:%s, InstanceID:%s", tostring(ClusterID), tostring(InstanceID))
  if bSuccess then
    self.OnPatrolAssassinateStartedDelegate:Broadcast(ClusterID, InstanceID)
  else
    _SP.Logger.LogWarn("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterAssassinateStarted Cant Find ClusterInfo NPCInstanceID=%s", tostring(NPCInstanceID))
  end
end

function s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterEnterDeath(ClusterID)
  _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterEnterDeath ClusterID:%s", tostring(ClusterID))
  self.OnNPCMonsterInstanceDeadDelegate:Broadcast(ClusterID)
end

function s_BW_NPCM_Manager:CPPCallBack_OnPlayerEnterNPCMonsterBubbleArea(NPCInstanceID)
  local BubbleData = self:GetNPCMonsterManager():GetNPCMonsterBubbleData(NPCInstanceID)
  local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
  if not SceneWidgetSubModule then
    return
  end
  local Mgr = self:GetNPCMonsterManager()
  local AvatarID = Mgr:TryGetAvatarIDFromNPCID(NPCInstanceID)
  local CompID = SceneWidgetSubModule:CreateSceneWidget(27, UE.ESPActorType.e_at_PatrolNPC, AvatarID)
  if CompID and 0 ~= CompID then
    self.BubbleDataByCompID[CompID] = {
      BubbleContentID = BubbleData.BubbleContentID,
      BubbleShowTime = BubbleData.BubbleShowTime,
      ElapsedTime = 0
    }
    local Offset = Mgr:TryGetUIOffsetFromNPCID(NPCInstanceID)
    SceneWidgetSubModule:SetSceneWidgetLocation(CompID, 0, 0, Offset.z)
  end
end

function s_BW_NPCM_Manager:OnClusterEvictedByOverlap(Param)
  Param = math.floor(Param)
  local Category = Param >> 48 & 255
  local ClusterType = Param >> 32 & 65535
  local ClusterID = Param & 4294967295
  _SP.Logger.Log("s_BW_NPCM_Manager:OnClusterEvictedByOverlap ClusterID:%s, ClusterType:%s, Category:%s", tostring(ClusterID), tostring(ClusterType), tostring(Category))
  if self.CurrentClusterInstanceLists[ClusterType] then
    self.CurrentClusterInstanceLists[ClusterType][ClusterID] = nil
  end
end

function s_BW_NPCM_Manager:CPPCallBack_OnClusterStateChanged(Param)
  Param = math.floor(Param)
  local Category = Param >> 48 & 255
  local State = Param >> 40 & 255
  local ClusterType = Param >> 32 & 255
  local ClusterID = Param & 4294967295
  _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnClusterStateChanged ClusterID:%s, ClusterType:%s, Category:%s, State:%s", tostring(ClusterID), tostring(ClusterType), tostring(Category), tostring(State))
  if State == UE.EPatrolClusterState.Loaded then
    self:AddOrRemoveDScenario(ClusterID, ClusterType, Category, true)
  end
  self.OnClusterStateChangedDelegate:Broadcast(ClusterID, ClusterType, State, Category)
end

function s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterBehaviorFinished(Param)
  Param = math.floor(Param)
  _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterBehaviorFinished NPCID:%s", tostring(Param))
  self.OnNPCMonsterBehaviorFinishedDelegate:Broadcast(Param)
end

function s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterBehaviorChanged(Param)
  Param = math.floor(Param)
  local NPCID = Param & 4294967295
  local NewState = Param >> 32 & 4294967295
  _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterBehaviorChanged NPCID:%s, NewState:%s", tostring(NPCID), tostring(NewState))
  self.OnNPCMonsterBehaviorChangedDelegate:Broadcast(NPCID, NewState)
end

function s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterSplinePointArrive(Param)
  Param = math.floor(Param)
  local NPCID = Param & 4294967295
  local PointIndex = Param >> 32 & 4294967295
  _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterSplinePointArrive NPCID:%s, PointIndex:%s", tostring(NPCID), tostring(PointIndex))
  self.OnNPCMonsterSplinePointArriveDelegate:Broadcast(NPCID, PointIndex)
end

function s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterPlayScenario(ScenarioInstanceID)
  local PlayReason = "NPCMonsterExitPlayScenario"
  _SP.Logger.Log("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterPlayScenario ScenarioInstanceID:%s, PlayReason:%s", tostring(ScenarioInstanceID), PlayReason)
  local ScenarioModule = self:GetOtherSubModule("ScenarioModule")
  if not ScenarioModule then
    _SP.Logger.LogError("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterPlayScenario ScenarioModule nil, ScenarioInstanceID:%s", tostring(ScenarioInstanceID))
    return
  end
  local ScenarioSystem = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  if not ScenarioSystem then
    _SP.Logger.LogError("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterPlayScenario ScenarioSystem nil, ScenarioInstanceID:%s", tostring(ScenarioInstanceID))
    return
  end
  local PlayerParams = ScenarioSystem.GetPlayerParams()
  if not PlayerParams then
    _SP.Logger.LogError("s_BW_NPCM_Manager:CPPCallBack_OnNPCMonsterPlayScenario PlayerParams nil, ScenarioInstanceID:%s, PlayReason:%s", tostring(ScenarioInstanceID), PlayReason)
    return
  end
  PlayerParams.ScenarioInstanceIDs = {ScenarioInstanceID}
  PlayerParams.PlayReason = PlayReason
  ScenarioSystem:ControllerPlay(PlayerParams)
end

function s_BW_NPCM_Manager:OnTrackableBehaviorChanged(NPCID, NewState)
  if NewState ~= UE.ENPCBehaviorState.PlayScenario_TRK then
    return
  end
  local Mgr = self:GetNPCMonsterManager()
  if not Mgr then
    _SP.Logger.LogError("s_BW_NPCM_Manager:OnTrackableBehaviorChanged NPCMonsterManager nil, NPCID:%d", NPCID)
    return
  end
  local bValid, ScenarioID = self:GetBBValueAsInt(NPCID, "ScenarioID")
  if not bValid or ScenarioID <= 0 then
    _SP.Logger.LogError("s_BW_NPCM_Manager:OnTrackableBehaviorChanged invalid ScenarioID, NPCID:%d, ok:%s, ScenarioID:%d", NPCID, tostring(bValid), ScenarioID)
    Mgr:NotifyTrackableScenarioFinished(NPCID, true)
    return
  end
  local bWaitForScenarioFinished = false
  bValid, bWaitForScenarioFinished = self:GetNPCBBValueAsBool(NPCID, "bWaitForScenarioFinished")
  self:PlayTrackableScenarioInternal(NPCID, ScenarioID, bWaitForScenarioFinished)
end

function s_BW_NPCM_Manager:PlayTrackableScenarioInternal(NPCID, ScenarioID, bWaitForScenarioFinished)
  _SP.Logger.LogWithGFrameNumber("s_BW_NPCM_Manager:PlayTrackableScenarioInternal", NPCID, ScenarioID)
  local Mgr = self:GetNPCMonsterManager()
  if not Mgr then
    _SP.Logger.LogError("s_BW_NPCM_Manager:PlayTrackableScenarioInternal NPCMonsterManager nil, NPCID:%d", NPCID)
    return
  end
  local ScenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  if not ScenarioModule then
    _SP.Logger.LogError("s_BW_NPCM_Manager:PlayTrackableScenarioInternal ScenarioModule nil, NPCID:%d, ScenarioID:%d", NPCID, ScenarioID)
    Mgr:NotifyTrackableScenarioFinished(NPCID, true)
    return
  end
  local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  if not ScenarioSys then
    _SP.Logger.LogError("s_BW_NPCM_Manager:PlayTrackableScenarioInternal ScenarioSys nil, NPCID:%d, ScenarioID:%d", NPCID, ScenarioID)
    Mgr:NotifyTrackableScenarioFinished(NPCID, true)
    return
  end
  local PlayerParams = ScenarioSys.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {ScenarioID}
  PlayerParams.PlayReason = "PlayTrackableScenario"
  if bWaitForScenarioFinished then
    PlayerParams.LuaObj = self
    
    function PlayerParams.LuaCallBack()
      self:OnTrackableScenarioCompleted(NPCID)
    end
  end
  ScenarioSys:ControllerPlay(PlayerParams)
  if not bWaitForScenarioFinished then
    Mgr:NotifyTrackableScenarioFinished(NPCID, true)
  end
end

function s_BW_NPCM_Manager:OnTrackableScenarioCompleted(NPCID)
  _SP.Logger.LogWithGFrameNumber("s_BW_NPCM_Manager:OnTrackableScenarioCompleted", NPCID)
  local Mgr = self:GetNPCMonsterManager()
  if Mgr then
    Mgr:NotifyTrackableScenarioFinished(NPCID, true)
  end
end

function s_BW_NPCM_Manager:OnTrackTaskChanged(TaskID)
  local Mgr = self:GetNPCMonsterManager()
  if not Mgr then
    return
  end
  if nil == TaskID then
    Mgr:ClearProtectedCluster()
    self.CurrentProtectedClusterID = nil
    return
  end
  local InstanceID = self.TaskID2InstanceID[TaskID]
  if nil == InstanceID then
    Mgr:ClearProtectedCluster()
    self.CurrentProtectedClusterID = nil
    return
  end
  local ClusterID = self.DynamicInstanceID2ClusterID[InstanceID]
  if nil == ClusterID then
    Mgr:ClearProtectedCluster()
    self.CurrentProtectedClusterID = nil
    return
  end
  Mgr:ClearProtectedCluster()
  Mgr:SetProtectedCluster(ClusterID)
  self.CurrentProtectedClusterID = ClusterID
  _SP.Logger.Log("s_BW_NPCM_Manager:OnTrackTaskChanged TaskID:%s, ClusterID:%s, InstanceID:%s", tostring(TaskID), tostring(ClusterID), tostring(InstanceID))
  self:RefreshClusterInstanceDynamic(ClusterID, InstanceID)
end

function s_BW_NPCM_Manager:InitMapData()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  self.CurrentMapID = WorldRegionModule:GetCurrentMapID()
  self.CurWorldID = tonumber(string.sub(tostring(self.CurrentMapID), 1, 3))
  self.AllMapIDs = {}
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable)
  for _, MapData in pairs(MapDataTable) do
    if MapData.WorldID == self.CurWorldID then
      self.AllMapIDs[MapData.ID] = false
    end
  end
  self.AllBlockIDs = {}
  local PatrolMonsterClusterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_PatrolMonsterClusterTable)
  for _, ClusterData in pairs(PatrolMonsterClusterTable) do
    local BlockID = ClusterData.BlockID
    if tonumber(string.sub(tostring(BlockID), 1, 3)) == self.CurWorldID then
      self.AllBlockIDs[BlockID] = false
    end
  end
  local X, Y, Z = self:GetOtherSubModule("RoleManager"):GetCharacterLocation()
  local PlayerLocation = _SP.BaseType.FVector:new(X, Y, Z)
  self.NearByMapIDs = WorldRegionModule:GetSubRegionsByRange(PlayerLocation, self.SubModuleConfig.FindNearByRegionRange)
end

function s_BW_NPCM_Manager:OnInitialize(WaitingList)
  self:GetNPCMonsterManager():PostInitializeSystem()
  self.OnScaleLevelChangedBindID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnScaleLevelChanged)
  self:GetNPCMonsterManager():SetScalePlatform(_SP.DynamicScaleSystem:GetScalePlatform())
  self:OnScaleLevelChanged(_SP.DynamicScaleSystem:GetCurrentScaleLevel())
  self.OnTaskPersistentCreateBindID = nil
  self.OnTaskPersistentDestroyBindID = nil
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
    self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
  end
  self.ShowUIInstances = {}
  self.ShowLevelUIInstances = {}
  self._AlertActiveSetCache = {}
  self._LevelUIActiveSetCache = {}
  self._CachedNPCMonsterMgr = nil
  self.DynamicInstanceID2ClusterID = {}
  self.TaskID2InstanceID = {}
  self.CurrentProtectedClusterID = nil
  self.CachedDynamicInstanceStateList = {}
  self.ClusterTypes = {
    UE.ENPCMonsterClusterType.Static,
    UE.ENPCMonsterClusterType.Task,
    UE.ENPCMonsterClusterType.Dungeon
  }
  self.CurrentClusterInstanceLists = {}
  for _, ClusterType in pairs(self.ClusterTypes) do
    self.CurrentClusterInstanceLists[ClusterType] = {}
  end
  self.TaskClusterInstanceList = {}
  self.CachedStaticClusterStreamingList = {}
  self.MonsterCDChangeDelegateID = nil
  self.ServerDataSystem = self.ParentSubModule:GetSubModuleSystem("NPCMonster_ServerData")
  if self.ServerDataSystem then
    self.MonsterCDChangeDelegateID = self.ServerDataSystem:RegisterMonsterCDChangeDelegate(self, self.OnMonsterCDChangeDelegate)
  end
  local TaskNavModule = self.ParentSubModule.MainModule:GetSubModule("SubModule_TaskNav")
  if TaskNavModule then
    local TaskNavSystem = TaskNavModule:GetSubModuleSystem("TaskNavSystem")
    if TaskNavSystem then
      self.TaskNavSystem = TaskNavSystem
      self.OnTrackTaskChangeHandle = TaskNavSystem.OnTrackTaskChange:Register(self, self.OnTrackTaskChanged)
    end
  end
  self.InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= self.InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.MonsterAIEditMode
    self.InstanceStateChangedEventID = self.InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChanged)
    self.DynamicSystemNameIndex = UE.ESPLESystemType.MonsterAITemplateEditMode
    self.InstanceSystem:RegisterDynamicSystemNameIndex(self.DynamicSystemNameIndex)
    self.DynamicInstanceStateChangeBindID = self.InstanceSystem:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnDynamicInstanceStateChange)
  end
  if _SP.NetWork:IsNetMode() then
    self:InitializeClusterStaticState(WaitingList)
  else
    self:GetNPCMonsterManager():EnableSystem()
  end
  self:GMAddDebugPanel()
end

function s_BW_NPCM_Manager:InitializeClusterStaticState(WaitingList)
  local NPCMonsterManager = self:GetNPCMonsterManager()
  NPCMonsterManager:EnableSystem()
  if self.InstanceSystem == nil then
    return
  end
  local InstanceList = self.InstanceSystem:GetCacheDataBySystemIndex(self.SystemNameIndex)
  if nil == InstanceList then
    return
  end
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("NPCMonster_Manager_PostInit")
  end
  NPCMonsterManager:SetWaiting(true)
  for InstanceState, InstanceIDs in pairs(InstanceList) do
    self:OnInstanceStateChanged(InstanceState, self.SystemNameIndex, InstanceIDs)
  end
end

function s_BW_NPCM_Manager:OnActive()
end

function s_BW_NPCM_Manager:GMAddDebugPanel()
  local MonsterIDInput = {
    type = "input",
    hinttext = "input BattleMonsterID here",
    width = 500,
    value = ""
  }
  local BattleAreaIDInput = {
    type = "input",
    hinttext = "input BattleAreaID here",
    width = 500,
    value = ""
  }
  local BattleFieldIDInput = {
    type = "input",
    hinttext = "input BattleFieldID here",
    width = 500,
    value = ""
  }
  local CreateDebugPatrolMonster = {
    "NPCMonster",
    "CreateDebugPatrolMonster",
    self,
    self.CreateDebugPatrolMonster,
    {
      MonsterIDInput,
      BattleAreaIDInput,
      BattleFieldIDInput
    }
  }
  local InputData = {
    type = "input",
    hinttext = "input LoadDistance here",
    width = 500,
    value = "9000"
  }
  local SetLoadDistance = {
    "NPCMonster",
    "SetLoadDistance",
    self,
    self.SetLoadDistance,
    {InputData}
  }
  local InputData1 = {
    type = "input",
    hinttext = "input UnLoadDistance here",
    width = 500,
    value = "10000"
  }
  local SetUnLoadDistance = {
    "NPCMonster",
    "SetUnLoadDistance",
    self,
    self.SetUnLoadDistance,
    {InputData1}
  }
  local BoxContent_EnablePoolLog = {
    "EnablePoolLog",
    "DisablePoolLog"
  }
  local ScrollBoxInfo_EnablePoolLog = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_EnablePoolLog
  }
  local BoxContent_EnableDebugLog = {
    "EnableDebugLog",
    "DisableDebugLog"
  }
  local ScrollBoxInfo_EnableDebugLog = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_EnableDebugLog
  }
  local BoxContent_EnableAvoidanceDraw = {
    "EnableAvoidanceDraw",
    "DisableAvoidanceDraw"
  }
  local ScrollBoxInfo_EnableAvoidanceDraw = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_EnableAvoidanceDraw
  }
  local BoxContent_EnableBasicInfoDraw = {
    "EnableBasicInfoDraw",
    "DisableBasicInfoDraw"
  }
  local ScrollBoxInfo_EnableBasicInfoDraw = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_EnableBasicInfoDraw
  }
  local BoxContent_EnableDetailInfoDraw = {
    "EnableDetailInfoDraw",
    "DisableDetailInfoDraw"
  }
  local ScrollBoxInfo_EnableDetailInfoDraw = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_EnableDetailInfoDraw
  }
  local BoxContent_EnableDebugLog = {
    "EnableLuaLog",
    "DisableLuaLog"
  }
  local ScrollBoxInfo_EnableLuaLog = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_EnableDebugLog
  }
  local MonsterLoadDistance, MonsterUnloadDistance, MonsterAlertResetDistance, MonsterTickDistance = self:GetNPCMonsterManager():GetCurrentPerformanceData()
  local PerformanceData = string.format("MonsterLoadDistance:%d, MonsterUnloadDistance:%f, MonsterAlertResetDistance:%f, MonsterTickDistance:%f", MonsterLoadDistance, MonsterUnloadDistance, MonsterAlertResetDistance, MonsterTickDistance)
end

function s_BW_NPCM_Manager:CreateDebugPatrolMonster(MonsterID, BattleAreaID, BattleFieldID)
  local BattleMonsterID = tonumber(MonsterID)
  BattleAreaID = (nil == BattleAreaID or "" == BattleAreaID) and 1 or tonumber(BattleAreaID)
  BattleFieldID = (nil == BattleFieldID or "" == BattleFieldID) and 1 or tonumber(BattleFieldID)
  if not BattleMonsterID or BattleMonsterID ~= BattleMonsterID or BattleMonsterID == math.huge or BattleMonsterID == -math.huge or BattleMonsterID < 1 or BattleMonsterID > 2147483647 or 0 ~= BattleMonsterID % 1 then
    _SP.Logger.LogError("s_BW_NPCM_Manager:CreateDebugPatrolMonster MonsterID must be an int32 positive integer.")
    return
  end
  if not BattleAreaID or BattleAreaID ~= BattleAreaID or BattleAreaID == math.huge or BattleAreaID == -math.huge or BattleAreaID < 0 or BattleAreaID > 9007199254740991 or 0 ~= BattleAreaID % 1 then
    _SP.Logger.LogError("s_BW_NPCM_Manager:CreateDebugPatrolMonster BattleAreaID must be an int64 non-negative integer.")
    return
  end
  if not BattleFieldID or BattleFieldID ~= BattleFieldID or BattleFieldID == math.huge or BattleFieldID == -math.huge or BattleFieldID < 0 or BattleFieldID > 2147483647 or 0 ~= BattleFieldID % 1 then
    _SP.Logger.LogError("s_BW_NPCM_Manager:CreateDebugPatrolMonster BattleFieldID must be an int32 non-negative integer.")
    return
  end
  local Mgr = self:GetNPCMonsterManager()
  if Mgr then
    Mgr:CreateDebugPatrolMonster(BattleMonsterID, BattleAreaID, BattleFieldID)
  end
end

function s_BW_NPCM_Manager:SetLoadDistance(Distance)
  self:GetNPCMonsterManager():SetLoadDistance(tonumber(Distance))
end

function s_BW_NPCM_Manager:SetUnLoadDistance(Distance)
  self:GetNPCMonsterManager():SetUnLoadDistance(tonumber(Distance))
end

function s_BW_NPCM_Manager:OnScaleLevelChanged(ScaleLevel)
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local SubModuleConfig = self.ParentSubModule.SubModuleConfig
  local MainModuleScaleConfig = SubModuleConfig.MainModuleConfig
  local MainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  local MainModuleLevelConfig = MainModuleScaleConfig and MainModuleScaleConfig[MainModuleType]
  if nil ~= MainModuleLevelConfig then
    _SP.Logger.Log(string.format("s_BW_NPCM_Manager:OnScaleLevelChanged: Use main module config, MainModuleType:%d, ScalePlatform:%d, ScaleLevel:%d, MonsterLoadDistance:%.2f, MonsterUnloadDistance:%.2f, MonsterAlertResetDistance:%.2f, MonsterTickDistance:%.2f", MainModuleType, ScalePlatform, ScaleLevel, MainModuleLevelConfig.MonsterLoadDistance, MainModuleLevelConfig.MonsterUnloadDistance, MainModuleLevelConfig.MonsterAlertResetDistance, MainModuleLevelConfig.MonsterTickDistance))
    self:GetNPCMonsterManager():SetScaleLevel(ScaleLevel, MainModuleLevelConfig.MonsterLoadDistance, MainModuleLevelConfig.MonsterUnloadDistance, MainModuleLevelConfig.MonsterAlertResetDistance, MainModuleLevelConfig.MonsterTickDistance)
    return
  end
  local DynamicScaleConfig = SubModuleConfig.DynamicScaleConfig
  local PlatformConfig = DynamicScaleConfig[ScalePlatform]
  local LevelConfig = PlatformConfig and PlatformConfig[ScaleLevel]
  local DefaultScalePlatform = _SP.CommonEnumType.EDynamicScalePlatform.PC
  local DefaultScaleLevel = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle
  if nil == PlatformConfig then
    _SP.Logger.LogError(string.format("s_BW_NPCM_Manager:OnScaleLevelChanged: Not found scale platform config [%s], use PC Middle config", tostring(ScalePlatform)))
  elseif nil == LevelConfig then
    _SP.Logger.LogError(string.format("s_BW_NPCM_Manager:OnScaleLevelChanged: Not found scale level config [%s] for platform [%s], use PC Middle config", tostring(ScaleLevel), tostring(ScalePlatform)))
  end
  if nil == LevelConfig then
    ScalePlatform = DefaultScalePlatform
    ScaleLevel = DefaultScaleLevel
    LevelConfig = DynamicScaleConfig[ScalePlatform][ScaleLevel]
  end
  _SP.Logger.Log(string.format("s_BW_NPCM_Manager:OnScaleLevelChanged: ScalePlatform:%d, ScaleLevel:%d, MonsterLoadDistance:%.2f, MonsterUnloadDistance:%.2f, MonsterAlertResetDistance:%.2f, MonsterTickDistance:%.2f", ScalePlatform, ScaleLevel, LevelConfig.MonsterLoadDistance, LevelConfig.MonsterUnloadDistance, LevelConfig.MonsterAlertResetDistance, LevelConfig.MonsterTickDistance))
  self:GetNPCMonsterManager():SetScaleLevel(ScaleLevel, LevelConfig.MonsterLoadDistance, LevelConfig.MonsterUnloadDistance, LevelConfig.MonsterAlertResetDistance, LevelConfig.MonsterTickDistance)
end

function s_BW_NPCM_Manager:EnablePoolLog()
  self:GetNPCMonsterManager():SetEnablePoolLog(true)
end

function s_BW_NPCM_Manager:DisablePoolLog()
  self:GetNPCMonsterManager():SetEnablePoolLog(false)
end

function s_BW_NPCM_Manager:EnableDebugLog()
  self:GetNPCMonsterManager():SetEnableDebugLog(true)
end

function s_BW_NPCM_Manager:DisableDebugLog()
  self:GetNPCMonsterManager():SetEnableDebugLog(false)
end

function s_BW_NPCM_Manager:EnableAvoidanceDraw()
  self:GetNPCMonsterManager():SetEnableAvoidanceDraw(true)
end

function s_BW_NPCM_Manager:DisableAvoidanceDraw()
  self:GetNPCMonsterManager():SetEnableAvoidanceDraw(false)
end

function s_BW_NPCM_Manager:EnableBasicInfoDraw()
  self:GetNPCMonsterManager():SetEnableBasicInfoDraw(true)
end

function s_BW_NPCM_Manager:DisableBasicInfoDraw()
  self:GetNPCMonsterManager():SetEnableBasicInfoDraw(false)
end

function s_BW_NPCM_Manager:EnableDetailInfoDraw()
  self:GetNPCMonsterManager():SetEnableDetailInfoDraw(true)
end

function s_BW_NPCM_Manager:DisableDetailInfoDraw()
  self:GetNPCMonsterManager():SetEnableDetailInfoDraw(false)
end

function s_BW_NPCM_Manager:EnableLuaLog()
  self.ParentSubModule:SetEnableDebug(true)
end

function s_BW_NPCM_Manager:DisableLuaLog()
  self.ParentSubModule:SetEnableDebug(false)
end

function s_BW_NPCM_Manager:OnClear(WaitingList)
  self.CurrentProtectedClusterID = nil
  self:GetNPCMonsterManager():DisableSystem()
  self.TickBlockReasons = {}
  self.bIsTickEnabled = true
  if self.OnScaleLevelChangedBindID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.OnScaleLevelChangedBindID)
  end
end

function s_BW_NPCM_Manager:OnUnInitialize()
  _SP.CppEventCenter:UnRegisterCppEvent(self.OnPlayerEnterNPCMonsterBubbleAreaID)
  self.OnPlayerEnterNPCMonsterBubbleAreaID = nil
  local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
  for CompID in pairs(self.BubbleDataByCompID) do
    SceneWidgetSubModule:RequestDestroySceneWidget(CompID)
  end
  self.BubbleDataByCompID = {}
  _SP.CppEventCenter:UnRegisterCppEvent(self.AssetsPreparedID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.OnNPCMonsterAssassinatePostIdleID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.OnNPCMonsterAssassinateStartedID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.MonsterPreparedID)
  if self.OnClusterEvictedID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnClusterEvictedID)
  end
  if self.OnClusterStateChangedID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnClusterStateChangedID)
  end
  if self.OnNPCMonsterBehaviorFinishedID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnNPCMonsterBehaviorFinishedID)
    self.OnNPCMonsterBehaviorFinishedID = nil
  end
  if self.OnNPCMonsterBehaviorChangedID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnNPCMonsterBehaviorChangedID)
    self.OnNPCMonsterBehaviorChangedID = nil
  end
  if self.OnNPCMonsterSplinePointArriveID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnNPCMonsterSplinePointArriveID)
    self.OnNPCMonsterSplinePointArriveID = nil
  end
  if self.OnNPCMonsterPlayScenarioID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnNPCMonsterPlayScenarioID)
    self.OnNPCMonsterPlayScenarioID = nil
  end
  if self.OnNPCMonsterEnterDeathID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnNPCMonsterEnterDeathID)
    self.OnNPCMonsterEnterDeathID = nil
  end
  if self.OnTrackableBehaviorChangedHandle and self.OnNPCMonsterBehaviorChangedDelegate then
    self.OnNPCMonsterBehaviorChangedDelegate:UnRegister(self.OnTrackableBehaviorChangedHandle)
    self.OnTrackableBehaviorChangedHandle = nil
  end
  if self.TaskNavSystem and self.OnTrackTaskChangeHandle then
    self.TaskNavSystem.OnTrackTaskChange:UnRegister(self.OnTrackTaskChangeHandle)
    self.OnTrackTaskChangeHandle = nil
    self.TaskNavSystem = nil
  end
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnLeaveWorldStateHandle)
  if nil ~= self.InstanceSystem then
    self.InstanceSystem:UnregisterDynamicSystemNameIndex(self.DynamicSystemNameIndex)
    if nil ~= self.DynamicInstanceStateChangeBindID then
      self.InstanceSystem:UnRegisterOnDynamicInstanceStateChangeEvent(self.DynamicInstanceStateChangeBindID)
      self.DynamicInstanceStateChangeBindID = nil
    end
    if nil ~= self.InstanceStateChangedEventID then
      self.InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangedEventID)
    end
    self.InstanceStateChangedEventID = nil
  end
  if self.ServerDataSystem and self.MonsterCDChangeDelegateID then
    self.ServerDataSystem:UnRegisterMonsterCDChangeDelegate(self.MonsterCDChangeDelegateID)
  end
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if TaskInfoSystem then
      if nil ~= self.OnTaskPersistentCreateBindID then
        TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
        self.OnTaskPersistentCreateBindID = nil
      end
      if nil ~= self.OnTaskPersistentDestroyBindID then
        TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
        self.OnTaskPersistentDestroyBindID = nil
      end
    end
  end
  self.CachedDynamicInstanceStateList = {}
  self.DynamicInstanceID2ClusterID = {}
  self.TaskID2InstanceID = {}
  self.TaskClusterInstanceList = {}
  self.CurrentClusterInstanceLists = {}
  self.OnClusterEnterBattleDelegate = nil
end

function s_BW_NPCM_Manager:OnEnterPreFight()
  self:SetTickBlock(TickBlockReason.Fight, true)
  self.bWorldStateFighting = true
  local NavModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
  local Mgr = self:GetNPCMonsterManager()
  if NavModule and Mgr then
    for _, AvatarID in pairs(self.ShowUIInstances) do
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.WarningTape, AvatarID)
      _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:OnEnterPreFight Remove NavPoint for AvatarID:", AvatarID)
    end
    self.ShowUIInstances = {}
  end
  local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
  if SceneWidgetSubModule then
    for _, Data in pairs(self.ShowLevelUIInstances) do
      SceneWidgetSubModule:RequestDestroySceneWidget(Data.CompID)
    end
    self.ShowLevelUIInstances = {}
  end
  for _, ClusterType in pairs(self.ClusterTypes) do
    local Clusters = Mgr:GetClustersInvolvedInFightByType(ClusterType, UE.ENPCMonsterCategory.Patrol)
    Clusters = Clusters:ToTable()
    for _, ClusterID in pairs(Clusters) do
      if self.CurrentClusterInstanceLists[ClusterType] then
        self.CurrentClusterInstanceLists[ClusterType][ClusterID] = nil
      end
    end
  end
  Mgr:OnEnterPreFight()
end

function s_BW_NPCM_Manager:OnLeaveFight()
  self.bWorldStateFighting = false
  self:GetNPCMonsterManager():OnLeaveFight()
  self:SetTickBlock(TickBlockReason.Fight, false)
  for ClusterID, _ in pairs(self.CachedStaticClusterStreamingList) do
    self:RefreshClusterInstanceStatic(ClusterID)
  end
  for InstanceID, _ in pairs(self.CachedDynamicInstanceStateList) do
    self:RefreshClusterInstanceDynamic(self.DynamicInstanceID2ClusterID[InstanceID], InstanceID)
  end
end

function s_BW_NPCM_Manager:SetTickBlock(reason, blocked)
  local current = self.TickBlockReasons[reason] == true
  if current == blocked then
    _SP.Logger.LogWarn("s_BW_NPCM_Manager:SetTickBlock duplicate call, reason:%s blocked:%s", tostring(reason), tostring(blocked))
    return
  end
  if blocked then
    self.TickBlockReasons[reason] = true
  else
    self.TickBlockReasons[reason] = nil
  end
  self:ApplyTickState()
end

function s_BW_NPCM_Manager:ApplyTickState()
  local blocked = next(self.TickBlockReasons) ~= nil
  self.bIsTickEnabled = not blocked
  local Mgr = self:GetNPCMonsterManager()
  if Mgr then
    Mgr:SetTickEnabled(not blocked)
  end
end

function s_BW_NPCM_Manager:OnEnterWorldState(fromState, toState)
  if toState.EWS == UE.EWorldState.EWS_PreFight then
    self:OnEnterPreFight()
  elseif toState.EWS == UE.EWorldState.EWS_Fight then
    self:GetNPCMonsterManager():OnEnterFight()
  elseif toState.EWS == UE.EWorldState.EWS_Dialogue then
    self:SetTickBlock(TickBlockReason.Dialogue, true)
  end
end

function s_BW_NPCM_Manager:OnLeaveWorldState(fromState, toState)
  if self.bWorldStateFighting == true then
    local FightState = {
      UE.EWorldState.EWS_PostFight,
      UE.EWorldState.EWS_Fight,
      UE.EWorldState.EWS_PreFight
    }
    local Fighting = false
    for _, WorldState in ipairs(FightState) do
      if _SP.WorldStateSystem:IsContainsTargetState(WorldState) then
        Fighting = true
        break
      end
    end
    if not Fighting then
      self:OnLeaveFight()
    end
  end
  if fromState.EWS == UE.EWorldState.EWS_Dialogue then
    self:SetTickBlock(TickBlockReason.Dialogue, false)
  end
end

function s_BW_NPCM_Manager:NPCShowFX(NPCInstanceID, FXID)
  self:GetNPCMonsterManager():NPCShowFX(NPCInstanceID, FXID)
end

function s_BW_NPCM_Manager:NPCShowHitFX(NPCInstanceID, FXID)
  self:GetNPCMonsterManager():NPCShowHitFX(NPCInstanceID, FXID)
end

function s_BW_NPCM_Manager:NPCEncounter(NPCID, NPCEncounterRotation)
  self:GetNPCMonsterManager():NPCEncounter(NPCID, NPCEncounterRotation)
end

function s_BW_NPCM_Manager:NPCEncounterToPlayer(NPCID)
  self:GetNPCMonsterManager():NPCEncounterToPlayer(NPCID)
end

function s_BW_NPCM_Manager:NPCBeAttackDoubleFaced(NPCID, ShotType, NPCHitGEID)
  local Result = self:GetNPCMonsterManager():NPCBeAttackDoubleFaced(NPCID, ShotType, NPCHitGEID)
  if Result > 0 then
    self.OnClusterEnterBattleDelegate:Broadcast(NPCID)
  end
  return Result
end

function s_BW_NPCM_Manager:ClusterAttackedToPlayer(NPCID, ShotType, NPCHitGEID)
  local Result = self:GetNPCMonsterManager():ClusterAttackedToPlayer(NPCID, ShotType, NPCHitGEID)
  for _, ClusterType in pairs(self.ClusterTypes) do
    local Clusters = self:GetNPCMonsterManager():GetClustersInvolvedInFightByType(ClusterType, UE.ENPCMonsterCategory.Patrol)
    Clusters = Clusters:ToTable()
    for _, ClusterID in pairs(Clusters) do
      if self.CurrentClusterInstanceLists[ClusterType] then
        self.CurrentClusterInstanceLists[ClusterType][ClusterID] = nil
        _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:ClusterEncounterToPlayer ", ClusterID)
        self.OnClusterEnterBattleDelegate:Broadcast(ClusterID)
      end
    end
  end
  return Result
end

function s_BW_NPCM_Manager:ClusterEncounterToPlayer()
  for _, ClusterType in pairs(self.ClusterTypes) do
    local Clusters = self:GetNPCMonsterManager():GetClustersInvolvedInFightByType(ClusterType, UE.ENPCMonsterCategory.Patrol)
    Clusters = Clusters:ToTable()
    for _, ClusterID in pairs(Clusters) do
      _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:ClusterEncounterToPlayer ", ClusterID)
      self.OnClusterEnterBattleDelegate:Broadcast(ClusterID)
    end
  end
  return self:GetNPCMonsterManager():ClusterEncounterToPlayer()
end

function s_BW_NPCM_Manager:IsNPCValid(NPCID)
  return self:GetNPCMonsterManager():IsNPCValid(NPCID)
end

function s_BW_NPCM_Manager:DestroyCluster(NPCID, NPCType)
  self:AddOrRemoveDScenario(NPCID, NPCType, UE.ENPCMonsterCategory.Patrol, false)
  self:GetNPCMonsterManager():DestroyCluster(NPCID, NPCType, UE.ENPCMonsterCategory.Patrol)
end

function s_BW_NPCM_Manager:DestroyClusterByBattle(ClusterID, NPCType)
  if NPCType == UE.ENPCMonsterClusterType.Dungeon then
    _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:DestroyClusterByBattle NPCType == UE.ENPCMonsterClusterType.Dungeon ", self.FightingClusterID)
    self:SetDungeonClusterHidden(ClusterID, true)
    return
  end
  self:AddOrRemoveDScenario(ClusterID, NPCType, UE.ENPCMonsterCategory.Patrol, false)
  self:GetNPCMonsterManager():DestroyCluster(ClusterID, NPCType, UE.ENPCMonsterCategory.Patrol)
  if self.TaskClusterInstanceList[ClusterID] then
    self.FightingClusterID = ClusterID
    _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:DestroyClusterByBattle ", self.FightingClusterID)
    local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if WorldEnemyEncounterModule then
      self.WorldBattleResultHandle = WorldEnemyEncounterModule:RegisterOnWorldBattleFinished(self, self.FinishDungeonBattle)
    end
  end
end

function s_BW_NPCM_Manager:FinishDungeonBattle(BattleType, Result)
  if self.FightingClusterID > 0 and Result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:Dynamic FinishDungeonBattle BattleSuccess ClusterID:%s BattleType:%s Result:%s", tostring(self.FightingClusterID), tostring(BattleType), tostring(Result))
    self:GetNPCMonsterManager():ClearDynamicClusterAliveMonsterInstanceIDs(self.FightingClusterID)
    if self.TaskClusterInstanceList[self.FightingClusterID] then
      _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:Dynamic FinishDungeonBattle Add PendingRemoveDynamicClusters ClusterID:%s", tostring(self.FightingClusterID))
      self.PendingRemoveDynamicClusters[self.FightingClusterID] = true
    end
    local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if WorldEnemyEncounterModule and self.WorldBattleResultHandle then
      WorldEnemyEncounterModule:UnRegisterOnWorldBattleFinished(self.WorldBattleResultHandle)
    end
  end
  self.FightingClusterID = 0
end

function s_BW_NPCM_Manager:GetClusterInfoByInstanceID(NPCID)
  local TemplateID, ClusterType, Category = self:GetNPCMonsterManager():GetClusterInfoByInstanceID(NPCID)
  return TemplateID, ClusterType, Category
end

function s_BW_NPCM_Manager:ReSpawnMonsters()
  self:GetNPCMonsterManager():ReSpawnMonsters()
end

function s_BW_NPCM_Manager:OnPauseNPCMonsters()
  self:SetTickBlock(TickBlockReason.Functional, true)
  self:GetNPCMonsterManager():SetAllClusterHiddenInGame(true)
  local NavModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
  local Mgr = self:GetNPCMonsterManager()
  if NavModule and Mgr then
    for _, AvatarID in pairs(self.ShowUIInstances) do
      NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.WarningTape, AvatarID)
    end
    self.ShowUIInstances = {}
  end
  local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
  if SceneWidgetSubModule then
    for _, Data in pairs(self.ShowLevelUIInstances) do
      SceneWidgetSubModule:RequestDestroySceneWidget(Data.CompID)
    end
    self.ShowLevelUIInstances = {}
  end
end

function s_BW_NPCM_Manager:OnContinueNPCMonsters()
  self:SetTickBlock(TickBlockReason.Functional, false)
  self:GetNPCMonsterManager():SetAllClusterHiddenInGame(false)
end

function s_BW_NPCM_Manager:GetNPCEnterBattleConfigID(NPCID)
  return self:GetNPCMonsterManager():GetNPCEnterBattleConfigID(NPCID)
end

function s_BW_NPCM_Manager:GetNPCLocation(NPCID)
  return self:GetNPCMonsterManager():GetNPCLocation(NPCID)
end

function s_BW_NPCM_Manager:GetNPCFeetLocation(NPCID)
  return self:GetNPCMonsterManager():GetNPCFeetLocation(NPCID)
end

function s_BW_NPCM_Manager:GetNPCRotation(NPCID)
  return self:GetNPCMonsterManager():GetNPCRotation(NPCID)
end

function s_BW_NPCM_Manager:EnterTimeDilation(DilationFactor)
  self:GetNPCMonsterManager():OnEnterTimeDilation(DilationFactor)
end

function s_BW_NPCM_Manager:CancelTimeDilation()
  self:GetNPCMonsterManager():OnCancelTimeDilation()
end

function s_BW_NPCM_Manager:GetNPCAlertValue(NPCID)
  return self:GetNPCMonsterManager():GetNPCAlertValue(NPCID)
end

function s_BW_NPCM_Manager:GetNPCBBValueAsBool(InstanceID, KeyName)
  return self:GetNPCMonsterManager():GetBBValueAsBool(InstanceID, KeyName)
end

function s_BW_NPCM_Manager:IsMonsterInstanceAssassinated(ClusterID, InstanceID)
  return self:GetNPCMonsterManager():IsMonsterInstanceAssassinated(ClusterID, InstanceID)
end

function s_BW_NPCM_Manager:GetNPCBBValueAsFloat(InstanceID, KeyName)
  return self:GetNPCMonsterManager():GetBBValueAsFloat(InstanceID, KeyName)
end

function s_BW_NPCM_Manager:GetBBValueAsInt(InstanceID, KeyName)
  return self:GetNPCMonsterManager():GetBBValueAsInt(InstanceID, KeyName)
end

function s_BW_NPCM_Manager:GetNPCMonsterManager()
  if self._CachedNPCMonsterMgr then
    return self._CachedNPCMonsterMgr
  end
  local NPCMonsterManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UNPCMonsterManager.StaticClass())
  if nil == NPCMonsterManager then
    _SP.Logger.LogWarn("NPCMonsterManager is nil")
    return nil
  end
  self._CachedNPCMonsterMgr = NPCMonsterManager
  return NPCMonsterManager
end

function s_BW_NPCM_Manager:OnCoreTick(DeltaTime)
  if not self.bIsTickEnabled or self.ParentSubModule:IsGlobalSystemPauseActive(UE.ESPGameSystemPauseType.UIOpen) then
    return
  end
  local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
  for CompID, BubbleData in pairs(self.BubbleDataByCompID) do
    BubbleData.ElapsedTime = BubbleData.ElapsedTime + DeltaTime
    if BubbleData.ElapsedTime > BubbleData.BubbleShowTime then
      SceneWidgetSubModule:RequestDestroySceneWidget(CompID)
      self.BubbleDataByCompID[CompID] = nil
    end
  end
  local NavModule = _SP.ModuleManager:GetSubModule("NavigationSubModule")
  local Mgr = self:GetNPCMonsterManager()
  if NavModule and Mgr and SceneWidgetSubModule then
    local MonstersWithAlert = Mgr:GetMonstersWithAlert()
    local AlertCount = MonstersWithAlert:Num()
    local AlertActiveSet = self._AlertActiveSetCache
    for k in pairs(AlertActiveSet) do
      AlertActiveSet[k] = nil
    end
    for i = 1, AlertCount do
      do
        local NPCID = MonstersWithAlert:Get(i)
        local AvatarID = Mgr:TryGetAvatarIDFromNPCID(NPCID)
        local Offset = Mgr:TryGetUIOffsetFromNPCID(NPCID)
        AlertActiveSet[NPCID] = true
        if not self.ShowUIInstances[NPCID] then
          local NavParam = NavModule:GetNavParam()
          NavParam.WorldID = _SP.ModuleManager:GetSubModule("WorldRegionModule"):GetCurrentWorldID()
          NavParam.bAutoExitNav = false
          NavParam.bTrackOnBorder = false
          NavParam.ConsumerID = AvatarID
          NavParam.FunctionConsumerType = UE.ESPActorType.e_at_PatrolNPC
          NavParam.InstanceID = NPCID
          NavParam.SocketName = ""
          NavParam.OffsetLocationX = Offset.x
          NavParam.OffsetLocationY = Offset.y
          NavParam.OffsetLocationZ = Offset.z
          self.ShowUIInstances[NPCID] = AvatarID
          NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.WarningTape, AvatarID, NavParam)
        end
      end
    end
    for NPCID, AvatarID in pairs(self.ShowUIInstances) do
      if not AlertActiveSet[NPCID] then
        NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.WarningTape, AvatarID)
        self.ShowUIInstances[NPCID] = nil
      end
    end
    local LevelUIIDList = Mgr:GetMonstersToShowLevelUI()
    local LevelUICount = LevelUIIDList:Num()
    local LevelUIActiveSet = self._LevelUIActiveSetCache
    for k in pairs(LevelUIActiveSet) do
      LevelUIActiveSet[k] = nil
    end
    local BattleMonster = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
    for i = 1, LevelUICount do
      local NPCID = LevelUIIDList:Get(i)
      LevelUIActiveSet[NPCID] = true
      if not self.ShowLevelUIInstances[NPCID] then
        local AvatarID = Mgr:TryGetAvatarIDFromNPCID(NPCID)
        local Offset = Mgr:TryGetUIOffsetFromNPCID(NPCID)
        local CompID = SceneWidgetSubModule:CreateSceneWidget(33, UE.ESPActorType.e_at_PatrolNPC, AvatarID)
        if CompID and 0 ~= CompID then
          self.ShowLevelUIInstances[NPCID] = {
            CompID = CompID,
            Level = self:GetMonsterLevel(NPCID, BattleMonster, Mgr)
          }
          SceneWidgetSubModule:SetSceneWidgetLocation(CompID, 0, 0, Offset.z)
        end
      end
    end
    for NPCID, Data in pairs(self.ShowLevelUIInstances) do
      if not LevelUIActiveSet[NPCID] then
        SceneWidgetSubModule:RequestDestroySceneWidget(Data.CompID)
        self.ShowLevelUIInstances[NPCID] = nil
      end
    end
  end
end

function s_BW_NPCM_Manager:GetMonsterLevel(NPCID, BattleMonster, Mgr)
  if BattleMonster then
    local ClusterID = Mgr:TryGetClusterIDFromNPCID(NPCID)
    local BattleMonsterID = Mgr:TryGetBattleMonsterIDFromNPCID(NPCID)
    local ClusterTableRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_PatrolMonsterClusterTable, ClusterID)
    if ClusterTableRowData then
      local SubRegionData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, ClusterTableRowData.BlockID)
      if SubRegionData then
        return BattleMonster:GetBattleMonsterFinalLevel(BattleMonsterID, SubRegionData.DistrictLevelCorrectionID)
      end
    end
    local battlemonster_sys = BattleMonster.SubSystems.BattleMonster
    if battlemonster_sys then
      return battlemonster_sys:GetBattleMonsterFinalLevel(BattleMonsterID, nil)
    end
  end
  return -1
end

function s_BW_NPCM_Manager:GetBubbleContentIDByWidgetCompID(WidgetCompID)
  local BubbleData = self.BubbleDataByCompID[WidgetCompID]
  if BubbleData then
    return BubbleData.BubbleContentID
  end
  return -1
end

function s_BW_NPCM_Manager:GetNPCLevelByWidgetCompID(WidgetCompID)
  for NPCID, Data in pairs(self.ShowLevelUIInstances) do
    if Data.CompID == WidgetCompID then
      return Data.Level
    end
  end
  return -1
end

function s_BW_NPCM_Manager:RefreshClusterInstanceDynamic(ClusterID, InstanceID)
  if not ClusterID or not InstanceID then
    return
  end
  local StreamingState = self.CachedDynamicInstanceStateList[InstanceID]
  local TaskState = self.TaskClusterInstanceList[ClusterID]
  local bShouldExist = nil ~= TaskState and nil ~= StreamingState and not self.PendingRemoveDynamicClusters[ClusterID]
  local CurrentClusterInstance = self.CurrentClusterInstanceLists[UE.ENPCMonsterClusterType.Task][ClusterID]
  _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:Dynamic RefreshClusterInstanceDynamic ClusterID:%s InstanceID:%s ShouldExist:%s", tostring(ClusterID), tostring(InstanceID), tostring(bShouldExist))
  local Mgr = self:GetNPCMonsterManager()
  if nil ~= CurrentClusterInstance then
    if not bShouldExist then
      self:AddOrRemoveDScenario(ClusterID, UE.ENPCMonsterClusterType.Task, UE.ENPCMonsterCategory.Patrol, false)
      Mgr:RemoveCluster(ClusterID, UE.ENPCMonsterClusterType.Task, UE.ENPCMonsterCategory.Patrol)
      self.CurrentClusterInstanceLists[UE.ENPCMonsterClusterType.Task][ClusterID] = nil
      self.PendingRemoveDynamicClusters[ClusterID] = nil
      _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:Dynamic RefreshClusterInstanceDynamic Remove ClusterID:%s InstanceID:%s", tostring(ClusterID), tostring(InstanceID))
    end
  elseif bShouldExist then
    _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:Dynamic RefreshClusterInstanceDynamic Add ClusterID:%s InstanceID:%s", tostring(ClusterID), tostring(InstanceID))
    local BattleFieldID = Mgr:GetBattleFieldIDByClusterID(ClusterID, UE.ENPCMonsterClusterType.Task)
    local FieldEffectCollector = self.ParentSubModule:GetOtherSubModule("FieldEffectCollector")
    local ExtraMonsterIDList = {}
    local ExtraSpawnGroupList = {}
    if FieldEffectCollector then
      FieldEffectCollector:GetExtraBattleMonsterList(BattleFieldID, ExtraMonsterIDList, ExtraSpawnGroupList)
    else
      _SP.Logger.LogFormat("~~~~~~~~~~~ s_BW_NPCM_Manager:Dynamic RefreshClusterInstanceDynamic FieldEffectCollector is nil ClusterID:%s InstanceID:%s", tostring(ClusterID), tostring(InstanceID))
    end
    local ExtraMonsterIDs = UE.TArray(0)
    for _, MonsterID in ipairs(ExtraMonsterIDList) do
      _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:Dynamic RefreshClusterInstanceDynamic Add ExtraMonster ClusterID:%s InstanceID:%s MonsterID:%s", tostring(ClusterID), tostring(InstanceID), tostring(MonsterID))
      ExtraMonsterIDs:Add(MonsterID)
    end
    Mgr:SetClusterIDToExtraMonster(ClusterID, ExtraMonsterIDs)
    Mgr:AddCluster(ClusterID, UE.ENPCMonsterClusterType.Task, UE.ENPCMonsterCategory.Patrol)
    self.CurrentClusterInstanceLists[UE.ENPCMonsterClusterType.Task][ClusterID] = true
  end
end

function s_BW_NPCM_Manager:AddOrRemoveDScenario(ClusterID, NPCMonsterClusterType, NPCMonsterCategory, bShow)
  local Mgr = self:GetNPCMonsterManager()
  if not Mgr then
    return
  end
  local DScenarioIDs = Mgr:GetDScenarioIDByClusterID(ClusterID, NPCMonsterClusterType, NPCMonsterCategory)
  if nil == DScenarioIDs then
    return
  end
  local IDs = {}
  if nil ~= DScenarioIDs.Length and nil ~= DScenarioIDs.Get then
    local Count = DScenarioIDs:Length()
    for Index = 1, Count do
      IDs[#IDs + 1] = DScenarioIDs:Get(Index)
    end
  end
  if #IDs > 0 then
    local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
    if ScenarioSubModule then
      local ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
      if ScenarioSystem then
        _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:AddOrRemoveDScenario ClusterID:%s ClusterType:%s Category:%s ScenarioID:%s Show:%s", tostring(ClusterID), tostring(NPCMonsterClusterType), tostring(NPCMonsterCategory), tostring(IDs[1]), tostring(bShow))
        ScenarioSystem:UpdateDScenarioState(bShow and UE.ESPLEInstancesState.Active or UE.ESPLEInstancesState.Unload, IDs)
      end
    end
  end
end

function s_BW_NPCM_Manager:RefreshClusterInstanceStatic(ClusterID)
  local bShouldExist = self.CachedStaticClusterStreamingList[ClusterID] and not self.ServerDataSystem:IsMonsterInCD(ClusterID)
  local CurrentClusterInstance = self.CurrentClusterInstanceLists[UE.ENPCMonsterClusterType.Static][ClusterID]
  local Mgr = self:GetNPCMonsterManager()
  if nil ~= CurrentClusterInstance then
    if not bShouldExist then
      self:AddOrRemoveDScenario(ClusterID, UE.ENPCMonsterClusterType.Static, UE.ENPCMonsterCategory.Patrol, false)
      Mgr:RemoveCluster(ClusterID, UE.ENPCMonsterClusterType.Static, UE.ENPCMonsterCategory.Patrol)
      self.CurrentClusterInstanceLists[UE.ENPCMonsterClusterType.Static][ClusterID] = nil
    end
  elseif bShouldExist then
    Mgr:AddCluster(ClusterID, UE.ENPCMonsterClusterType.Static, UE.ENPCMonsterCategory.Patrol)
    self.CurrentClusterInstanceLists[UE.ENPCMonsterClusterType.Static][ClusterID] = true
  end
end

function s_BW_NPCM_Manager:AddDungeonCluster(ClusterID)
  _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:AddDungeonCluster", ClusterID)
  local Mgr = self:GetNPCMonsterManager()
  if Mgr then
    Mgr:AddCluster(ClusterID, UE.ENPCMonsterClusterType.Dungeon, UE.ENPCMonsterCategory.Patrol)
    self.CurrentClusterInstanceLists[UE.ENPCMonsterClusterType.Dungeon][ClusterID] = true
  end
end

function s_BW_NPCM_Manager:SetDungeonClusterHidden(ClusterID, bHidden)
  local Mgr = self:GetNPCMonsterManager()
  if Mgr then
    Mgr:SetClusterHiddenInGame(ClusterID, UE.ENPCMonsterClusterType.Dungeon, UE.ENPCMonsterCategory.Patrol, bHidden)
  end
end

function s_BW_NPCM_Manager:RemoveDungeonCluster(ClusterID)
  _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:RemoveDungeonCluster", ClusterID)
  local Mgr = self:GetNPCMonsterManager()
  if Mgr then
    Mgr:RemoveCluster(ClusterID, UE.ENPCMonsterClusterType.Dungeon, UE.ENPCMonsterCategory.Patrol)
    self.CurrentClusterInstanceLists[UE.ENPCMonsterClusterType.Dungeon][ClusterID] = nil
  end
end

function s_BW_NPCM_Manager:AddTrackableCluster(ClusterID)
  _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:AddTrackableCluster", ClusterID)
  local Mgr = self:GetNPCMonsterManager()
  if Mgr then
    Mgr:AddCluster(ClusterID, UE.ENPCMonsterClusterType.Dungeon, UE.ENPCMonsterCategory.Trackable)
  end
end

function s_BW_NPCM_Manager:RemoveTrackableCluster(ClusterID)
  _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCM_Manager:RemoveTrackableCluster", ClusterID)
  local Mgr = self:GetNPCMonsterManager()
  if Mgr then
    Mgr:RemoveCluster(ClusterID, UE.ENPCMonsterClusterType.Dungeon, UE.ENPCMonsterCategory.Trackable)
  end
end

function s_BW_NPCM_Manager:SetTrackableClusterHidden(ClusterID, bHidden)
  local Mgr = self:GetNPCMonsterManager()
  if Mgr then
    Mgr:SetClusterHiddenInGame(ClusterID, UE.ENPCMonsterClusterType.Dungeon, UE.ENPCMonsterCategory.Trackable, bHidden)
  end
end

function s_BW_NPCM_Manager:GetMonsterIDs(ClusterID, Category, ClusterType)
  local Mgr = self:GetNPCMonsterManager()
  local MonsterIDArray
  if Mgr then
    if nil == ClusterType then
      if Category == UE.ENPCMonsterCategory.Trackable then
        ClusterType = UE.ENPCMonsterClusterType.Dungeon
      else
        ClusterType = UE.ENPCMonsterClusterType.Static
        _SP.Logger.LogError("s_BW_NPCM_Manager:GetMonsterIDs, ClusterType can not be nil")
      end
    end
    MonsterIDArray = Mgr:GetMonsterIDs(ClusterID, ClusterType, Category)
  end
  return MonsterIDArray and MonsterIDArray:ToTable() or {}
end

function s_BW_NPCM_Manager:GetMonsterInstanceIDList(ClusterID)
  return self:GetNPCMonsterManager():GetMonsterInstanceIDListByCluster(ClusterID):ToTable()
end

function s_BW_NPCM_Manager:GetMonsterCountByClusterID(ClusterID)
  local CurNum, DefaultNum, bStatic = self:GetNPCMonsterManager():GetMonsterCountByClusterID(ClusterID)
  return CurNum, DefaultNum, bStatic
end

function s_BW_NPCM_Manager:IsPatrolMonsterExist(ClusterID)
  if self.ServerDataSystem:IsMonsterInCD(ClusterID) then
    return false
  end
  local ClusterTableRowData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_PatrolMonsterClusterTable, ClusterID)
  if nil == ClusterTableRowData then
    _SP.Logger.LogError("s_BW_NPCM_Manager:IsPatrolMonsterExist, ClusterTableRowData is nil, ClusterID=%s", tostring(ClusterID))
    return false
  end
  local Time = ClusterTableRowData.Time or 0
  local Weather = ClusterTableRowData.Weather or 0
  if 0 == Time and 0 == Weather then
    return true
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil == InstanceSystem then
    _SP.Logger.LogError("s_BW_NPCM_Manager:IsPatrolMonsterExist, InstanceSystem is nil, ClusterID=%s", tostring(ClusterID))
    return false
  end
  return InstanceSystem:IsEnvironmentMatched(Time, Weather)
end

function s_BW_NPCM_Manager:OnMonsterCDChangeDelegate(ClusterID, bIsOK)
  _SP.Logger.Log("s_BW_NPCM_Manager:OnMonsterCDChangeDelegate %s, %s", tostring(ClusterID), tostring(bIsOK))
  self:RefreshClusterInstanceStatic(ClusterID)
  self.OnPatrolMonsterRefresh:Broadcast(ClusterID, bIsOK, false)
end

function s_BW_NPCM_Manager:OnInstanceStateChanged(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local InstanceIdsStr = table.concat(InstanceIDs, ",")
  if InstanceState == UE.ESPLEInstancesState.Active then
    for _, ID in pairs(InstanceIDs) do
      self.CachedStaticClusterStreamingList[ID] = true
      self:RefreshClusterInstanceStatic(ID)
      self.OnPatrolMonsterRefresh:Broadcast(ID, true, true)
    end
  elseif InstanceState == UE.ESPLEInstancesState.Deactive then
    for _, ID in pairs(InstanceIDs) do
      self.CachedStaticClusterStreamingList[ID] = nil
      self:RefreshClusterInstanceStatic(ID)
      self.OnPatrolMonsterRefresh:Broadcast(ID, false, true)
    end
  end
end

function s_BW_NPCM_Manager:OnDynamicInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.DynamicSystemNameIndex then
    return
  end
  for _, InstanceID in pairs(InstanceIDs) do
    local ClusterID = self.DynamicInstanceID2ClusterID[InstanceID]
    if InstanceState == UE.ESPLEInstancesState.Active then
      _SP.Logger.Log(string.format("s_BW_NPCM_Manager:Dynamic OnDynamicInstanceStateChange, Active, ClusterID=%s InstanceID=%s", tostring(ClusterID), tostring(InstanceID)))
      self.CachedDynamicInstanceStateList[InstanceID] = InstanceState
    elseif InstanceState == UE.ESPLEInstancesState.Deactive then
      _SP.Logger.Log(string.format("s_BW_NPCM_Manager:Dynamic OnDynamicInstanceStateChange, Deactivate, ClusterID=%s InstanceID=%s", tostring(ClusterID), tostring(InstanceID)))
      self.CachedDynamicInstanceStateList[InstanceID] = nil
    end
    if nil ~= ClusterID then
      self:RefreshClusterInstanceDynamic(ClusterID, InstanceID)
    end
  end
end

function s_BW_NPCM_Manager:OnTaskPersistentCreate(Data)
  local SystemType = Data.SystemType
  if nil == SystemType then
    _SP.Logger.Log(string.format("s_BW_NPCM_Manager:Dynamic OnTaskPersistentCreate, ClusterID:%s Type:%s InstanceID:%s, SystemType is nil", tostring(Data.TemplateID), tostring(Data.TaskType), tostring(Data.TaskID)))
    return
  end
  if SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.MonsterAITemplate then
    local TemplateID = Data.TemplateID
    local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(Data.TaskID)), math.floor(tonumber(Data.TaskType)), math.floor(tonumber(Data.Index)))
    local InstanceID = math.floor(tonumber(InstanceIDStr))
    _SP.Logger.Log("s_BW_NPCM_Manager:Dynamic OnTaskPersistentCreate ClusterID:%s InstanceID:%s TaskType:%s", tostring(TemplateID), tostring(InstanceID), tostring(Data.TaskType))
    self.DynamicInstanceID2ClusterID[InstanceID] = TemplateID
    self.TaskID2InstanceID[Data.TaskID] = InstanceID
    self.TaskClusterInstanceList[TemplateID] = Data.StartState
    self:RefreshClusterInstanceDynamic(TemplateID, InstanceID)
  end
end

function s_BW_NPCM_Manager:OnTaskPersistentDestroy(Data)
  local SystemType = Data.SystemType
  if nil == SystemType then
    _SP.Logger.Log(string.format("s_BW_NPCM_Manager:OnTaskPersistentDestroy, ClusterID:%s InstanceID:%s, SystemType is nil", tostring(Data.TemplateID), tostring(Data.TaskID)))
    return
  end
  if SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.MonsterAITemplate then
    local TemplateID = Data.TemplateID
    local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(Data.TaskID)), math.floor(tonumber(Data.TaskType)), math.floor(tonumber(Data.Index)))
    local InstanceID = math.floor(tonumber(InstanceIDStr))
    _SP.Logger.Log("s_BW_NPCM_Manager:Dynamic OnTaskPersistentDestroy ClusterID:%s InstanceID:%s TaskType:%s", tostring(TemplateID), tostring(InstanceID), tostring(Data.TaskType))
    self.TaskClusterInstanceList[TemplateID] = nil
    self.TaskID2InstanceID[Data.TaskID] = nil
    self.PendingRemoveDynamicClusters[TemplateID] = nil
    self:RefreshClusterInstanceDynamic(TemplateID, InstanceID)
    self:GetNPCMonsterManager():DestroyDynamicClusterPermanently(TemplateID)
  end
end

function s_BW_NPCM_Manager:NotifyBattleSuccess(ClusterID, ClusterType)
  _SP.Logger.Log("s_BW_NPCM_Manager:NotifyBattleSuccess ClusterID:%s ClusterType:%s", tostring(ClusterID), tostring(ClusterType))
  if ClusterType == UE.ENPCMonsterClusterType.Task then
    self:GetNPCMonsterManager():ClearDynamicClusterAliveMonsterInstanceIDs(ClusterID)
  end
  self.OnClusterDestroyedDelegate:Broadcast(ClusterID, ClusterType)
end

function s_BW_NPCM_Manager:GetAssassinatableNPCIDs()
  return self:GetNPCMonsterManager():GetAssassinatableNPCIDs()
end

function s_BW_NPCM_Manager:GetMonsterSocketTransformByNPCID(npcID, socketName)
  return self:GetNPCMonsterManager():GetMonsterSocketTransformByNPCID(npcID, socketName)
end

function s_BW_NPCM_Manager:GetClusterTransform(ClusterID)
  return self:GetNPCMonsterManager():GetClusterTransform(ClusterID)
end

return s_BW_NPCM_Manager

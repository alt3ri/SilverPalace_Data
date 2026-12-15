local s_BW_NPCFlow_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_NPCFlow_Manager:OnConstruct(WaitingList)
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTickFast)
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnLeaveWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.AssetsPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCFlowAssetsPrepared, self, self.CPPCallBack_OnAssetsPrepared)
  self.NPCFlowPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCFlowPrepared, self, self.CPPCallBack_OnNPCFlowPrepared)
  self.NPCFlowEnemyCountRefreshedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCFlowEnemyCountRefreshed, self, self.CPPCallBack_OnNPCFlowEnemyCountRefreshed)
  local NPCFlowConfigPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_NPCFlowConfig, "NPCFlowDAPath")
  self:GetNPCFlowManager():SetNPCFlowConfigPath(NPCFlowConfigPath)
  if WaitingList then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("NPCFlow_Manager")
  end
  self:GetNPCFlowManager():PrepareSystemAssets()
  self.NPCMarkRecords = {}
  self.WidgetComponentToNPCInstance = {}
  self.OnSplineEnemyAllKilledDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSplineEnemyRefreshCountChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SCSplineEnemyLimitFullHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EXPOSE_GET_LINE_DATA.cmd, self, self.OnSplineEnemyLimitFullRsp)
  self.SCSplineEnemyLimitResetHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EXPOSE_LINE_RESET_NTF.cmd, self, self.OnSplineEnemyLimitResetRsp)
  self.SCSplineEnemyLimitUpdateHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EXPOSE_LINE_UPDATE_NTF.cmd, self, self.OnSplineEnemyLimitUpdateRsp)
  self.SCRegionEnemyLimitFullHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EXPOSE_GET_REGION_COUNT.cmd, self, self.OnRegionEnemyLimitFullRsp)
  self.SCRegionEnemyLimitResetHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EXPOSE_REGION_COUNT_RESET.cmd, self, self.OnRegionEnemyLimitResetRsp)
  self.SCRegionEnemyLimitUpdateHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EXPOSE_REGION_COUNT_CHANGE.cmd, self, self.OnRegionEnemyLimitUpdateRsp)
end

function s_BW_NPCFlow_Manager:OnInitialize(WaitingList)
  if WaitingList then
    self.WaitingListHandleInitialize = WaitingList:RegisterWaitingList("NPCFlow_ManagerInitialize")
  end
  self:GetNPCFlowManager():InitializeSystem()
  self:GetNPCFlowManager():EnableSystem()
  self.OnNPCMarkExpiredHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnNPCMarkExpired, self, self.CPPCallBack_OnNPCMarkExpired)
  self.OnScaleLevelChangedBindID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnScaleLevelChanged)
  self.GameBigWorldTime = self:GetOtherSubModule("GameBigWorldTime")
  if not self.GameBigWorldTime then
    _SP.Logger.LogWarn("s_BW_NPCFlow_Manager:OnInitialize GameBigWorldTime is nil")
  else
    self:GetNPCFlowManager():SetCurrentTODPeriodAndWeather(self.GameBigWorldTime:GetCurrentGameTimePeriod(), self.GameBigWorldTime:GetCurrentGameWeather())
    self.GameBigWorldTime:RegisterGameTimePeriodChange(self, self.OnGameTimePeriodChange)
  end
  self.SceneWidgetManager = self:GetOtherSubModule("SceneWidgetManager")
  if self.SceneWidgetManager then
    self.NPCMarkWidgetSystem = self.SceneWidgetManager:GetSubModuleSystem("NPCFlowMarkWidgetSystem")
  end
  local MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SubregionDistributeMapping)
  for i, j in pairs(MapDataTable) do
    if j.NPCFlowDistributeID and j.NPCFlowDistributeID > 0 then
      self:GetNPCFlowManager():SetSubRegionDistributeMap(i, j.NPCFlowDistributeID)
    end
  end
  local CurrentWorldID = 0
  local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule then
    CurrentWorldID = WorldRegionModule:GetCurrentWorldID()
  end
  local SplineLimitIDList = {}
  local SplineMonsterLimitDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_LineMonsterLimitData)
  if SplineMonsterLimitDataTable then
    for i, j in pairs(SplineMonsterLimitDataTable) do
      if j.MapCfgID and j.MapCfgID > 0 and j.LimitCount and j.LimitCount > 0 then
        self:GetNPCFlowManager():SetSplineEnemyLimitMap(i, j.MapCfgID, j.LimitCount)
        if j.MapCfgID == CurrentWorldID then
          table.insert(SplineLimitIDList, i)
        end
      end
    end
  end
  local RegionLimitIDList = {}
  local RegionMonsterLimitDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RegionMonsterLimitData)
  if RegionMonsterLimitDataTable then
    for i, j in pairs(RegionMonsterLimitDataTable) do
      if j.MapCfgID and j.MapCfgID > 0 and j.LimitCount and j.LimitCount > 0 then
        self:GetNPCFlowManager():SetRegionEnemyLimitMap(i, j.MapCfgID, j.LimitCount)
        if j.MapCfgID == CurrentWorldID then
          table.insert(RegionLimitIDList, i)
        end
      end
    end
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if self.WorldRegionModule then
    local pos = self.WorldRegionModule:GetCharacterSpawnLocation()
    if nil ~= pos then
      self:GetNPCFlowManager():SetCharacterSpawnLocation(_SP.TypeConversion.toUEVector(pos))
    end
  end
  self:GetNPCFlowManager():OnSystemPostInitialize()
  self:RealScaleLevelChanged()
  self.DynamicInstanceID2SplineID = {}
  self.TaskKeyID2InstanceID = {}
  self.TaskSplineInstanceList = {}
  self.CachedDynamicSplineInstanceStateList = {}
  self.CurrentTaskSplineList = {}
  self.OnTaskPersistentCreateBindID = nil
  self.OnTaskPersistentDestroyBindID = nil
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
    self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
  end
  self.InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= self.InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.SplineEditMode
    self.InstanceStateChangeBindID = self.InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
    self.DynamicSystemNameIndex = UE.ESPLESystemType.SplineTemplateEditMode
    self.InstanceSystem:RegisterDynamicSystemNameIndex(self.DynamicSystemNameIndex)
    self.DynamicInstanceStateChangeBindID = self.InstanceSystem:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnDynamicInstanceStateChange)
  end
  self.BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if self.BattleFieldModule then
    self.OnStartBattleFieldHandle = self.BattleFieldModule:RegisterOnStartBattleField(self, self.OnStartBattleField_PauseNPCFlow)
  else
    _SP.Logger.LogWarn("s_BW_NPCFlow_Manager:OnInitialize BattleFieldModule is nil, NPCFlow \229\176\134\228\184\141\228\188\154\229\156\168\230\136\152\230\150\151\229\188\128\229\167\139\230\151\182\230\154\130\229\129\156")
  end
  self.FlowVisibleCount = 0
  self.CacheRefreshFlowFlag = false
  self:GMAddDebugPanel()
  local SplineEnemyLimitFullReqBody = {line_ids = SplineLimitIDList}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EXPOSE_GET_LINE_DATA, SplineEnemyLimitFullReqBody, false)
  local RegionEnemyLimitFullReqBody = {region_ids = RegionLimitIDList}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EXPOSE_GET_REGION_COUNT, RegionEnemyLimitFullReqBody, false)
end

function s_BW_NPCFlow_Manager:OnCoreTickFast(DeltaTime)
  local NPCFlowManager = self:GetNPCFlowManager()
  if nil == NPCFlowManager then
    return
  end
  local SplineDataManager = NPCFlowManager.SplineDataManager
  if nil == SplineDataManager then
    return
  end
  local SplineDataMap = SplineDataManager.SplineDataMap
  if nil == SplineDataMap then
    return
  end
  for _, SplineRuntimeRoadData in pairs(SplineDataMap) do
    local NotBlockedRatioHistory = SplineRuntimeRoadData.NotBlockedRatioHistory
    if nil ~= NotBlockedRatioHistory and NotBlockedRatioHistory:Num() > 0 then
      local LastNotBlockedRatio = NotBlockedRatioHistory:Get(NotBlockedRatioHistory:Num())
      NotBlockedRatioHistory:Clear()
      NotBlockedRatioHistory:Add(LastNotBlockedRatio)
    end
  end
end

function s_BW_NPCFlow_Manager:OnStartBattleField_PauseNPCFlow()
  self:TryPauseNPCFlow()
end

function s_BW_NPCFlow_Manager:OnSplineEnemyLimitFullRsp(msg)
  if msg and 0 == msg.ret then
    _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:OnSplineEnemyLimitFullRsp"))
    local SplineIDList = UE.TArray(0)
    local CountList = UE.TArray(0)
    if msg.lines then
      for _, ExposeLineData in pairs(msg.lines) do
        SplineIDList:Add(ExposeLineData.line_id)
        CountList:Add(ExposeLineData.expose_count)
      end
    end
    self:GetNPCFlowManager():SetSplineEnemyServerData(SplineIDList, CountList)
  else
    _SP.Logger.LogError("s_BW_NPCFlow_Manager:OnSplineEnemyLimitFullRsp: Unknown error with code ")
  end
end

function s_BW_NPCFlow_Manager:OnSplineEnemyLimitResetRsp()
  _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:OnSplineEnemyLimitResetRsp"))
  self:GetNPCFlowManager():ClearSplineEnemyServerData()
end

function s_BW_NPCFlow_Manager:OnSplineEnemyLimitUpdateRsp(msg)
  if msg then
    _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:OnSplineEnemyLimitUpdateRsp"))
    local SplineIDList = UE.TArray(0)
    local CountList = UE.TArray(0)
    if msg.lines then
      for _, ExposeLineData in pairs(msg.lines) do
        SplineIDList:Add(ExposeLineData.line_id)
        CountList:Add(ExposeLineData.expose_count)
      end
    end
    self:GetNPCFlowManager():SetSplineEnemyServerData(SplineIDList, CountList)
  else
    _SP.Logger.LogError("s_BW_NPCFlow_Manager:OnSplineEnemyLimitUpdateRsp: Unknown error with code ")
  end
end

function s_BW_NPCFlow_Manager:OnRegionEnemyLimitFullRsp(msg)
  if msg and 0 == msg.ret then
    _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:OnRegionEnemyLimitFullRsp"))
    local RegionIDList = UE.TArray(UE.int64)
    local CountList = UE.TArray(0)
    if msg.regions then
      for _, ExposeRegionData in pairs(msg.regions) do
        RegionIDList:Add(ExposeRegionData.region_id)
        CountList:Add(ExposeRegionData.expose_count)
      end
    end
    self:GetNPCFlowManager():SetRegionEnemyServerData(RegionIDList, CountList)
  else
    _SP.Logger.LogError("s_BW_NPCFlow_Manager:OnRegionEnemyLimitFullRsp: Unknown error with code ")
  end
end

function s_BW_NPCFlow_Manager:OnRegionEnemyLimitResetRsp()
  _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:OnRegionEnemyLimitResetRsp"))
  self:GetNPCFlowManager():ClearRegionEnemyServerData()
end

function s_BW_NPCFlow_Manager:OnRegionEnemyLimitUpdateRsp(msg)
  if msg then
    _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:OnRegionEnemyLimitUpdateRsp"))
    local RegionIDList = UE.TArray(UE.int64)
    local CountList = UE.TArray(0)
    if msg.regions then
      for _, ExposeRegionData in pairs(msg.regions) do
        RegionIDList:Add(ExposeRegionData.region_id)
        CountList:Add(ExposeRegionData.expose_count)
      end
    end
    self:GetNPCFlowManager():SetRegionEnemyServerData(RegionIDList, CountList)
  else
    _SP.Logger.LogError("s_BW_NPCFlow_Manager:OnRegionEnemyLimitUpdateRsp: Unknown error with code ")
  end
end

function s_BW_NPCFlow_Manager:GMChangeNPCFlowWeather()
  self.GM_Weather = self.GM_Weather and self.GM_Weather + 1 or 0
  self.GM_Weather = self.GM_Weather % UE.ESPTODWeatherType.Max
  self:OnGameTimePeriodChange(1, self.GM_Weather)
end

function s_BW_NPCFlow_Manager:GMChangeNPCMIEType(NeedAddMIE, MIEType)
  self:GetNPCFlowManager():UnitTest_ApplyMIETypeToClosestNPC(0 ~= tonumber(NeedAddMIE), tonumber(MIEType))
end

function s_BW_NPCFlow_Manager:GMNPCWait()
  self:GetNPCFlowManager():GM_SetWaitCross(true)
end

function s_BW_NPCFlow_Manager:GMNPCWalk()
  self:GetNPCFlowManager():GM_SetWaitCross(false)
end

function s_BW_NPCFlow_Manager:GMAddDebugPanel()
  local InputDataDistance = {
    type = "input",
    hinttext = "input FarShowDistance here",
    width = 500,
    value = "9000"
  }
  local SetFarShowDistance = {
    "NPCFlow",
    "SetFarShowDistance",
    self,
    self.SetFarShowDistance,
    {InputDataDistance}
  }
  local InputDataWeight = {
    type = "input",
    hinttext = "input PerformanceWeight here",
    width = 500,
    value = "1.0"
  }
  local SetPerformanceWeight = {
    "NPCFlow",
    "SetPerformanceWeight",
    self,
    self.SetPerformanceWeight,
    {InputDataWeight}
  }
  local InputDataMaxPart = {
    type = "input",
    hinttext = "input MaxPartNumber here",
    width = 500,
    value = "50"
  }
  local InputDataWarningPart = {
    type = "input",
    hinttext = "input WarningPartNumber here",
    width = 500,
    value = "30"
  }
  local SetPedestrianPoolConfig = {
    "NPCFlow",
    "SetPedestrianPoolConfig",
    self,
    self.SetPedestrianPoolConfig,
    {InputDataMaxPart, InputDataWarningPart}
  }
  local InputDataDataNum = {
    type = "input",
    hinttext = "input MaxDataNum here",
    width = 500,
    value = "130"
  }
  local SetMaxDataNum = {
    "NPCFlow",
    "SetMaxDataNum",
    self,
    self.SetMaxDataNum,
    {InputDataDataNum}
  }
  local InputDataShowNum = {
    type = "input",
    hinttext = "input MaxShowNum here",
    width = 500,
    value = "50"
  }
  local SetMaxShowNum = {
    "NPCFlow",
    "SetMaxShowNum",
    self,
    self.SetMaxShowNum,
    {InputDataShowNum}
  }
  local InputDataMIEParam1 = {
    type = "input",
    hinttext = "input 0 remove or 1 add here",
    width = 500,
    value = "1"
  }
  local InputDataMIEParam2 = {
    type = "input",
    hinttext = "input MIE type here",
    width = 500,
    value = "1"
  }
  local GMChangeNPCMIEType = {
    "NPCFlow",
    "ChangeNPCMIEType",
    self,
    self.GMChangeNPCMIEType,
    {InputDataMIEParam1, InputDataMIEParam2}
  }
  local BoxContent_WaitCrossVisible = {
    "GM_NPC_Wait",
    "GM_NPC_Walk"
  }
  local ScrollBoxInfo_WaitCrossVisible = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_WaitCrossVisible
  }
  local BoxContent_BoxVisible = {
    "DrawNPCBoxVisible",
    "HideNPCBoxVisible"
  }
  local ScrollBoxInfo_BoxVisible = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_BoxVisible
  }
  local BoxContent_PlayerDodgeCheck = {
    "DrawPlayerDodgeCheckAABB",
    "HidePlayerDodgeCheckAABB"
  }
  local ScrollBoxInfo_PlayerDodgeCheck = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_PlayerDodgeCheck
  }
  local BoxContent_CameraFrustum = {
    "DrawNPCCameraFrustum",
    "HideNPCCameraFrustum"
  }
  local ScrollBoxInfo_CameraFrustum = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_CameraFrustum
  }
  local BoxContent_NPCDataSpawnAndDestroy = {
    "DrawNPCDataSpawnAndDestroy",
    "HideNPCDataSpawnAndDestroy"
  }
  local ScrollBoxInfo_NPCDataSpawnAndDestroy = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCDataSpawnAndDestroy
  }
  local BoxContent_NPCDrawTrimSphere = {
    "DrawNPCTrimSphere",
    "HideNPCTrimSphere"
  }
  local ScrollBoxInfo_NPCDrawTrimSphere = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCDrawTrimSphere
  }
  local BoxContent_NPCDrawPredictPlayer2SplineTrace = {
    "DrawNPCPredictPlayer2SplineTrace",
    "HideNPCPredictPlayer2SplineTrace"
  }
  local ScrollBoxInfo_NPCDrawPredictPlayer2SplineTrace = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCDrawPredictPlayer2SplineTrace
  }
  local BoxContent_NPCDebugAdjustNPCNum = {
    "DisplayNPCDebugAdjustNPCNum",
    "HideNPCDebugAdjustNPCNum"
  }
  local ScrollBoxInfo_NPCDebugAdjustNPCNum = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCDebugAdjustNPCNum
  }
  local BoxContent_NPCDrawDetour = {
    "DrawNPCDetour",
    "HideNPCDetour"
  }
  local ScrollBoxInfo_NPCDrawDetour = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCDrawDetour
  }
  local BoxContent_NPCShowScreenData = {
    "DrawNPCScreenData",
    "HideNPCScreenData"
  }
  local ScrollBoxInfo_NPCShowScreenData = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCShowScreenData
  }
  local BoxContent_NPCSplineDetailScreenData = {
    "ShowNPCSplineDetailScreenData",
    "HideNPCSplineDetailScreenData"
  }
  local ScrollBoxInfo_NPCSplineDetailScreenData = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCSplineDetailScreenData
  }
  local BoxContent_NPCDrawWalkStop = {
    "DrawNPCWalkStop",
    "HideNPCWalkStop"
  }
  local ScrollBoxInfo_NPCDrawWalkStop = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCDrawWalkStop
  }
  local BoxContent_NPCDrawMinimap = {
    "DrawNPCMinimap",
    "HideNPCMinimap"
  }
  local ScrollBoxInfo_NPCDrawMinimap = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCDrawMinimap
  }
  local BoxContent_NPCMakeAndDeletePair = {
    "ShowMakeAndDeletePair",
    "HideMakeAndDeletePair"
  }
  local ScrollBoxInfo_NPCMakeAndDeletePair = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCMakeAndDeletePair
  }
  local BoxContent_NPCFlowWolf = {
    "ShowNPCFlowWolf",
    "HideNPCFlowWolf"
  }
  local ScrollBoxInfo_NPCFlowWolf = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCFlowWolf
  }
  local BoxContent_NPCDataInfo = {
    "DrawNPCDataInfo",
    "HideNPCDataInfo"
  }
  local ScrollBoxInfo_NPCDataInfo = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCDataInfo
  }
  local BoxContent_NPCAvatarPoolLog = {
    "ShowAvatarPoolLog",
    "HideAvatarPoolLog"
  }
  local ScrollBoxInfo_NPCAvatarPoolLog = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCAvatarPoolLog
  }
  local BoxContent_NPCSplineDebugDraw = {
    "ShowSplineDebugDraw",
    "HideSplineDebugDraw"
  }
  local ScrollBoxInfo_NPCSplineDebugDraw = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_NPCSplineDebugDraw
  }
  local BoxContent_OcclusionRaycast = {
    "EnableOcclusionRaycast",
    "DisableOcclusionRaycast"
  }
  local ScrollBoxInfo_OcclusionRaycast = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_OcclusionRaycast
  }
  local BoxContent_PVSForOcclusion = {
    "EnablePVSForOcclusion",
    "DisablePVSForOcclusion"
  }
  local ScrollBoxInfo_PVSForOcclusion = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_PVSForOcclusion
  }
  local BoxContent_PVSOcclusionDebug = {
    "EnablePVSOcclusionDebug",
    "DisablePVSOcclusionDebug"
  }
  local ScrollBoxInfo_PVSOcclusionDebug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_PVSOcclusionDebug
  }
  local BoxContent_OcclusionRaycastDebug = {
    "EnableOcclusionRaycastDebug",
    "DisableOcclusionRaycastDebug"
  }
  local ScrollBoxInfo_OcclusionRaycastDebug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_OcclusionRaycastDebug
  }
  local BoxContent_PauseResumeNPCFlow = {
    "PauseNPCFlowComplete",
    "PauseNPCFlowDataOnly",
    "ResumeNPCFlow"
  }
  local ScrollBoxInfo_PauseResumeNPCFlow = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_PauseResumeNPCFlow
  }
  self:GMShowDebugPanel()
end

function s_BW_NPCFlow_Manager:GMShowDebugPanel()
  local OutMaxDataNum, OutMaxShowNum, OutFarShowDistance, OutMiddleShowDistance, OutNearShowDistance, OutPerformanceWeight, OutMaxPartNumber, OutWarningPartNumber = self:GetNPCFlowManager():GetCurrentPerformanceData()
  local PerformanceData = string.format("MaxDataNum:%d, MaxShowNum:%d, FarShowDistance:%.2f, MiddleShowDistance:%.2f, NearShowDistance:%.2f, PerformanceWeight:%.2f, MaxPartNumber:%d, WarningPartNumber:%d", OutMaxDataNum, OutMaxShowNum, OutFarShowDistance, OutMiddleShowDistance, OutNearShowDistance, OutPerformanceWeight, OutMaxPartNumber, OutWarningPartNumber)
end

function s_BW_NPCFlow_Manager:OnScaleLevelComboBoxChanged(element, index)
  _SP.Logger.LogFormat("s_BW_NPCFlow_Manager:OnScaleLevelChanged: ScaleLevel:%d", index)
  self:OnScaleLevelChanged(index)
end

function s_BW_NPCFlow_Manager:OnScaleLevelChanged(ForceScaleLevel)
  self:RealScaleLevelChanged(ForceScaleLevel)
  self:RefreshNPCFlow()
end

function s_BW_NPCFlow_Manager:RealScaleLevelChanged(ForceScaleLevel)
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = ForceScaleLevel and ForceScaleLevel or _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local Config = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig
  local PlatformConfig = Config and Config[ScalePlatform]
  local LevelConfig = PlatformConfig and PlatformConfig[ScaleLevel]
  if nil == LevelConfig then
    _SP.Logger.LogWarn(string.format("[NPCFlow] Missing scale config, Platform=%s, Level=%s", tostring(ScalePlatform), tostring(ScaleLevel)))
    return
  else
    _SP.Logger.LogWarn(string.format("[NPCFlow] Apply scale config, Platform=%s, Level=%s", tostring(ScalePlatform), tostring(ScaleLevel)))
  end
  local Mgr = self:GetNPCFlowManager()
  if nil ~= Mgr then
    Mgr:SetPerformanceConfig(LevelConfig.DensityTypetoConfigID[1], LevelConfig.DensityTypetoConfigID[2], LevelConfig.DensityTypetoConfigID[3], LevelConfig.FarShowDistance, LevelConfig.PerformanceWeight, LevelConfig.MaxPartNumber, LevelConfig.WarningPartNumber)
  end
end

function s_BW_NPCFlow_Manager:OnGameTimePeriodChange(NewTime, NewWeather)
  _SP.Logger.LogFormat("s_BW_NPCFlow_Manager:OnGameTimePeriodChange: NewGameTimePeriod:%d, NewGameWeather:%d", NewTime, NewWeather)
  self:GetNPCFlowManager():SetCurrentTODPeriodAndWeather(NewTime, NewWeather)
  self:RefreshNPCFlow()
end

function s_BW_NPCFlow_Manager:OnDestroyNPCFlow()
  self:GetNPCFlowManager():OnDestroyNPCFlow()
end

function s_BW_NPCFlow_Manager:RefreshNPCFlow()
  if self.FlowVisibleCount < 0 then
    self.CacheRefreshFlowFlag = true
  else
    self:GetNPCFlowManager():RefreshNPCFlow()
  end
  self:GMShowDebugPanel()
end

function s_BW_NPCFlow_Manager:SetFarShowDistance(Distance)
  self:GetNPCFlowManager():SetFarShowDistance(tonumber(Distance))
  self:RefreshNPCFlow()
  _SP.Logger.LogFormat("s_BW_NPCFlow_Manager:OnScaleLevelChanged: GetOverrideEnterBattleID:%d", self:GetOverrideEnterBattleID(tonumber(Distance)))
end

function s_BW_NPCFlow_Manager:SetPerformanceWeight(Weight)
  self:GetNPCFlowManager():SetPerformanceWeight(tonumber(Weight))
  self:RefreshNPCFlow()
end

function s_BW_NPCFlow_Manager:SetPedestrianPoolConfig(MaxPartNumber, WarningPartNumber)
  self:GetNPCFlowManager():SetPedestrianPoolConfig(tonumber(MaxPartNumber), tonumber(WarningPartNumber))
  self:RefreshNPCFlow()
end

function s_BW_NPCFlow_Manager:SetMaxDataNum(DataNum)
  self:GetNPCFlowManager():SetMaxDataNum(tonumber(DataNum))
  self:RefreshNPCFlow()
end

function s_BW_NPCFlow_Manager:SetMaxShowNum(DataNum)
  self:GetNPCFlowManager():SetMaxShowNum(tonumber(DataNum))
  self:RefreshNPCFlow()
end

function s_BW_NPCFlow_Manager:DrawNPCBoxVisible()
  self:GetNPCFlowManager():DrawNPCBoxVisible()
end

function s_BW_NPCFlow_Manager:HideNPCBoxVisible()
  self:GetNPCFlowManager():HideNPCBoxVisible()
end

function s_BW_NPCFlow_Manager:DrawPlayerDodgeCheckAABB()
  self:GetNPCFlowManager():DrawPlayerDodgeCheckAABB()
end

function s_BW_NPCFlow_Manager:HidePlayerDodgeCheckAABB()
  self:GetNPCFlowManager():HidePlayerDodgeCheckAABB()
end

function s_BW_NPCFlow_Manager:DrawNPCCameraFrustum()
  self:GetNPCFlowManager():DrawNPCCameraFrustum()
end

function s_BW_NPCFlow_Manager:HideNPCCameraFrustum()
  self:GetNPCFlowManager():HideNPCCameraFrustum()
end

function s_BW_NPCFlow_Manager:DrawNPCDataSpawnAndDestroy()
  self:GetNPCFlowManager():DrawNPCDataSpawnAndDestroy()
end

function s_BW_NPCFlow_Manager:HideNPCDataSpawnAndDestroy()
  self:GetNPCFlowManager():HideNPCDataSpawnAndDestroy()
end

function s_BW_NPCFlow_Manager:DrawNPCTrimSphere()
  self:GetNPCFlowManager():DrawNPCTrimSphere()
end

function s_BW_NPCFlow_Manager:HideNPCTrimSphere()
  self:GetNPCFlowManager():HideNPCTrimSphere()
end

function s_BW_NPCFlow_Manager:DrawNPCPredictPlayer2SplineTrace()
  self:GetNPCFlowManager():DrawNPCPredictPlayer2SplineTrace()
end

function s_BW_NPCFlow_Manager:HideNPCPredictPlayer2SplineTrace()
  self:GetNPCFlowManager():HideNPCPredictPlayer2SplineTrace()
end

function s_BW_NPCFlow_Manager:DisplayNPCDebugAdjustNPCNum()
  self:GetNPCFlowManager():DisplayNPCDebugAdjustNPCNum()
end

function s_BW_NPCFlow_Manager:HideNPCDebugAdjustNPCNum()
  self:GetNPCFlowManager():HideNPCDebugAdjustNPCNum()
end

function s_BW_NPCFlow_Manager:DrawNPCDetour()
  self:GetNPCFlowManager():DrawNPCDetour()
end

function s_BW_NPCFlow_Manager:HideNPCDetour()
  self:GetNPCFlowManager():HideNPCDetour()
end

function s_BW_NPCFlow_Manager:DrawNPCScreenData()
  self:GetNPCFlowManager():DrawNPCScreenData()
end

function s_BW_NPCFlow_Manager:HideNPCScreenData()
  self:GetNPCFlowManager():HideNPCScreenData()
end

function s_BW_NPCFlow_Manager:ShowNPCSplineDetailScreenData()
  self:GetNPCFlowManager():ShowNPCSplineDetailScreenData()
end

function s_BW_NPCFlow_Manager:HideNPCSplineDetailScreenData()
  self:GetNPCFlowManager():HideNPCSplineDetailScreenData()
end

function s_BW_NPCFlow_Manager:DrawNPCWalkStop()
  self:GetNPCFlowManager():DrawNPCWalkStop()
end

function s_BW_NPCFlow_Manager:HideNPCWalkStop()
  self:GetNPCFlowManager():HideNPCWalkStop()
end

function s_BW_NPCFlow_Manager:DrawNPCMinimap()
  self:GetNPCFlowManager():DrawNPCMinimap()
end

function s_BW_NPCFlow_Manager:HideNPCMinimap()
  self:GetNPCFlowManager():HideNPCMinimap()
end

function s_BW_NPCFlow_Manager:ShowMakeAndDeletePair()
  self:GetNPCFlowManager():SetNPCMakeAndDeletePair(true)
end

function s_BW_NPCFlow_Manager:HideMakeAndDeletePair()
  self:GetNPCFlowManager():SetNPCMakeAndDeletePair(false)
end

function s_BW_NPCFlow_Manager:ShowNPCFlowWolf()
  self:GetNPCFlowManager():SetNPCFlowShowWolf(true)
end

function s_BW_NPCFlow_Manager:HideNPCFlowWolf()
  self:GetNPCFlowManager():SetNPCFlowShowWolf(false)
end

function s_BW_NPCFlow_Manager:DrawNPCDataInfo()
  self:GetNPCFlowManager():SetDrawNPCDataInfo(true)
end

function s_BW_NPCFlow_Manager:HideNPCDataInfo()
  self:GetNPCFlowManager():SetDrawNPCDataInfo(false)
end

function s_BW_NPCFlow_Manager:ShowAvatarPoolLog()
  self:GetNPCFlowManager():SetShowAvatarPoolLog(true)
end

function s_BW_NPCFlow_Manager:HideAvatarPoolLog()
  self:GetNPCFlowManager():SetShowAvatarPoolLog(false)
end

function s_BW_NPCFlow_Manager:ShowSplineDebugDraw()
  self:GetNPCFlowManager():SetSplineDebugDraw(true)
end

function s_BW_NPCFlow_Manager:HideSplineDebugDraw()
  self:GetNPCFlowManager():SetSplineDebugDraw(false)
end

function s_BW_NPCFlow_Manager:DiffNPCIDInAvatarPoolAndNPCDataManager()
  self:GetNPCFlowManager():DiffNPCIDInAvatarPoolAndNPCDataManager()
end

function s_BW_NPCFlow_Manager:EnableOcclusionRaycast()
  self:GetNPCFlowManager():SetSkipOcclusionRaycast(false)
  _SP.Logger.Log("[NPCFlow] OcclusionRaycast Enabled (normal mode)")
end

function s_BW_NPCFlow_Manager:DisableOcclusionRaycast()
  self:GetNPCFlowManager():SetSkipOcclusionRaycast(true)
  _SP.Logger.Log("[NPCFlow] OcclusionRaycast Disabled (skip raycast for performance test)")
end

function s_BW_NPCFlow_Manager:EnablePVSForOcclusion()
  self:GetNPCFlowManager():SetUsePVSForOcclusion(true)
  _SP.Logger.Log("[NPCFlow] PVS Occlusion Enabled (use PVS instead of raycast)")
end

function s_BW_NPCFlow_Manager:DisablePVSForOcclusion()
  self:GetNPCFlowManager():SetUsePVSForOcclusion(false)
  _SP.Logger.Log("[NPCFlow] PVS Occlusion Disabled (use raycast for occlusion)")
end

function s_BW_NPCFlow_Manager:EnablePVSOcclusionDebug()
  self:GetNPCFlowManager():SetDrawPVSOcclusionDebug(true)
  _SP.Logger.Log("[NPCFlow] PVS Occlusion Debug Draw Enabled")
end

function s_BW_NPCFlow_Manager:DisablePVSOcclusionDebug()
  self:GetNPCFlowManager():SetDrawPVSOcclusionDebug(false)
  _SP.Logger.Log("[NPCFlow] PVS Occlusion Debug Draw Disabled")
end

function s_BW_NPCFlow_Manager:EnableOcclusionRaycastDebug()
  self:GetNPCFlowManager():SetDrawOcclusionRaycastDebug(true)
  _SP.Logger.Log("[NPCFlow] Occlusion Raycast Debug Draw Enabled")
end

function s_BW_NPCFlow_Manager:DisableOcclusionRaycastDebug()
  self:GetNPCFlowManager():SetDrawOcclusionRaycastDebug(false)
  _SP.Logger.Log("[NPCFlow] Occlusion Raycast Debug Draw Disabled")
end

function s_BW_NPCFlow_Manager:PauseNPCFlowComplete()
  self:GetNPCFlowManager():PauseNPCFlowComplete()
  _SP.Logger.Log("[NPCFlow] NPCFlow Paused Complete (debug only)")
end

function s_BW_NPCFlow_Manager:PauseNPCFlowDataOnly()
  self:GetNPCFlowManager():PauseNPCFlowDataOnly()
  _SP.Logger.Log("[NPCFlow] NPCFlow Paused Data Only (keep show and debug)")
end

function s_BW_NPCFlow_Manager:ResumeNPCFlow()
  self:GetNPCFlowManager():ResumeNPCFlow()
  _SP.Logger.Log("[NPCFlow] NPCFlow Resumed")
end

function s_BW_NPCFlow_Manager:OnActive()
  self:GetNPCFlowManager():ActivateSystem()
end

function s_BW_NPCFlow_Manager:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  self:GetNPCFlowManager():OnSplineInstanceStateChanged(InstanceState, SystemNameIndex, InstanceIDs)
end

function s_BW_NPCFlow_Manager:OnTaskPersistentCreate(Data)
  local SystemType = Data.SystemType
  if nil == SystemType then
    _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:OnTaskPersistentCreate, Type:%s, ID%s, SystemType is nil", tostring(Data.TaskType), tostring(Data.TaskID)))
    return
  end
  if SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.SplineTemplate then
    local TemplateID = Data.TemplateID
    local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(Data.TaskID)), math.floor(tonumber(Data.TaskType)), math.floor(tonumber(Data.Index)))
    local InstanceID = math.floor(tonumber(InstanceIDStr))
    local TaskKeyID = self:GetTaskKeyID(Data.TaskID, Data.Index)
    _SP.Logger.Log("s_BW_NPCFlow_Manager:OnTaskPersistentCreate, Type:" .. tostring(Data.TaskType) .. ", ID:" .. tostring(InstanceID) .. ", TemplateID:" .. tostring(TemplateID))
    self.DynamicInstanceID2SplineID[InstanceID] = TemplateID
    self.TaskKeyID2InstanceID[TaskKeyID] = InstanceID
    self.TaskSplineInstanceList[TemplateID] = Data.StartState
    self:RefreshSplineInstanceDynamic(TemplateID, InstanceID)
  end
end

function s_BW_NPCFlow_Manager:OnTaskPersistentDestroy(Data)
  local SystemType = Data.SystemType
  if nil == SystemType then
    _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:OnTaskPersistentDestroy, ID%s, SystemType is nil", tostring(Data.TaskID)))
    return
  end
  if SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.SplineTemplate then
    local TemplateID = Data.TemplateID
    local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(Data.TaskID)), math.floor(tonumber(Data.TaskType)), math.floor(tonumber(Data.Index)))
    local InstanceID = math.floor(tonumber(InstanceIDStr))
    local TaskKeyID = self:GetTaskKeyID(Data.TaskID, Data.Index)
    _SP.Logger.Log("s_BW_NPCFlow_Manager:OnTaskPersistentDestroy, Type:" .. tostring(Data.TaskType) .. ", ID:" .. tostring(InstanceID) .. ", TemplateID:" .. tostring(TemplateID))
    self.TaskSplineInstanceList[TemplateID] = nil
    self.TaskKeyID2InstanceID[TaskKeyID] = nil
    self:RefreshSplineInstanceDynamic(TemplateID, InstanceID)
  end
end

function s_BW_NPCFlow_Manager:OnDynamicInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.DynamicSystemNameIndex then
    return
  end
  for _, InstanceID in pairs(InstanceIDs) do
    local SplineID = self.DynamicInstanceID2SplineID[InstanceID]
    if InstanceState == UE.ESPLEInstancesState.Active then
      _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:OnDynamicInstanceStateChange, Active, TaskObjID=%d", InstanceID))
      self.CachedDynamicSplineInstanceStateList[InstanceID] = InstanceState
    elseif InstanceState == UE.ESPLEInstancesState.Deactive then
      _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:OnDynamicInstanceStateChange, Deactivate, TaskObjID=%d", InstanceID))
      self.CachedDynamicSplineInstanceStateList[InstanceID] = nil
    end
    if nil ~= SplineID then
      self:RefreshSplineInstanceDynamic(SplineID, InstanceID)
    end
  end
end

function s_BW_NPCFlow_Manager:RefreshSplineInstanceDynamic(SplineID, InstanceID)
  local StreamingState = self.CachedDynamicSplineInstanceStateList[InstanceID]
  local TaskState = self.TaskSplineInstanceList[SplineID]
  local bShouldExist = nil ~= TaskState and nil ~= StreamingState
  local CurrentSplineInstance = self.CurrentTaskSplineList[SplineID]
  local Mgr = self:GetNPCFlowManager()
  if nil ~= CurrentSplineInstance then
    if not bShouldExist then
      Mgr:RemoveTaskSpline(SplineID)
      self.CurrentTaskSplineList[SplineID] = nil
      _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCFlow_Manager:RefreshSplineInstanceDynamic Remove", SplineID, InstanceID)
    end
  elseif bShouldExist then
    _SP.Logger.Log("~~~~~~~~~~~ s_BW_NPCFlow_Manager:RefreshSplineInstanceDynamic Add", SplineID, InstanceID)
    Mgr:AddTaskSpline(SplineID)
    self.CurrentTaskSplineList[SplineID] = true
  end
end

function s_BW_NPCFlow_Manager:GetOverrideEnterBattleID(NPCID)
  return self:GetNPCFlowManager():GetOverrideEnterBattleID(NPCID)
end

function s_BW_NPCFlow_Manager:OnClear(WaitingList)
  _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.OnScaleLevelChangedBindID)
  self:GetNPCFlowManager():DisableSystem()
  print("s_BW_NPCFlow_Manager:OnClear")
end

function s_BW_NPCFlow_Manager:OnUnInitialize()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
  _SP.CppEventCenter:UnRegisterCppEvent(self.OnNPCMarkExpiredHandle)
  if self.NPCMarkRecords then
    local toRelease = {}
    for NPCInstanceID in pairs(self.NPCMarkRecords) do
      toRelease[#toRelease + 1] = NPCInstanceID
    end
    for _, NPCInstanceID in ipairs(toRelease) do
      self:_ReleaseNPCMarkRecord(NPCInstanceID)
    end
    self.NPCMarkRecords = nil
    self.WidgetComponentToNPCInstance = nil
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.AssetsPreparedID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.NPCFlowPreparedID)
  _SP.CppEventCenter:UnRegisterCppEvent(self.NPCFlowEnemyCountRefreshedID)
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
  _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnLeaveWorldStateHandle)
  if self.BattleFieldModule and self.OnStartBattleFieldHandle then
    self.BattleFieldModule:UnregisterOnStartBattleField(self.OnStartBattleFieldHandle)
    self.OnStartBattleFieldHandle = nil
  end
  if nil ~= self.InstanceSystem then
    if nil ~= self.InstanceStateChangeBindID then
      self.InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
      self.InstanceStateChangeBindID = nil
    end
    self.InstanceSystem:UnregisterDynamicSystemNameIndex(self.DynamicSystemNameIndex)
    if nil ~= self.DynamicInstanceStateChangeBindID then
      self.InstanceSystem:UnRegisterOnDynamicInstanceStateChangeEvent(self.DynamicInstanceStateChangeBindID)
      self.DynamicInstanceStateChangeBindID = nil
    end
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
  self.CachedDynamicSplineInstanceStateList = {}
  self.DynamicInstanceID2SplineID = {}
  self.TaskKeyID2InstanceID = {}
  self.TaskSplineInstanceList = {}
  self.CurrentTaskSplineList = {}
  self:GetNPCFlowManager():DeactivateSystem()
  if self.OnSplineEnemyAllKilledDelegate then
    self.OnSplineEnemyAllKilledDelegate:RemoveAll()
  end
  if self.OnSplineEnemyRefreshCountChangeDelegate then
    self.OnSplineEnemyRefreshCountChangeDelegate:RemoveAll()
  end
  if nil ~= self.SCSplineEnemyLimitFullHandle then
    _SP.NetWork:UnRegisterNetHandler(self.SCSplineEnemyLimitFullHandle)
    self.SCSplineEnemyLimitFullHandle = nil
  end
  if nil ~= self.SCSplineEnemyLimitResetHandle then
    _SP.NetWork:UnRegisterNetHandler(self.SCSplineEnemyLimitResetHandle)
    self.SCSplineEnemyLimitResetHandle = nil
  end
  if nil ~= self.SCSplineEnemyLimitUpdateHandle then
    _SP.NetWork:UnRegisterNetHandler(self.SCSplineEnemyLimitUpdateHandle)
    self.SCSplineEnemyLimitUpdateHandle = nil
  end
  if nil ~= self.SCRegionEnemyLimitFullHandle then
    _SP.NetWork:UnRegisterNetHandler(self.SCRegionEnemyLimitFullHandle)
    self.SCRegionEnemyLimitFullHandle = nil
  end
  if nil ~= self.SCRegionEnemyLimitResetHandle then
    _SP.NetWork:UnRegisterNetHandler(self.SCRegionEnemyLimitResetHandle)
    self.SCRegionEnemyLimitResetHandle = nil
  end
  if nil ~= self.SCRegionEnemyLimitUpdateHandle then
    _SP.NetWork:UnRegisterNetHandler(self.SCRegionEnemyLimitUpdateHandle)
    self.SCRegionEnemyLimitUpdateHandle = nil
  end
end

function s_BW_NPCFlow_Manager:OnEnterWorldState(fromState, toState)
  if fromState.EWS ~= UE.EWorldState.EWS_Normal then
    return
  end
end

function s_BW_NPCFlow_Manager:OnLeaveWorldState(fromState, toState)
  if toState.EWS == UE.EWorldState.EWS_Normal then
    self:OnContinueNPCFlow()
  elseif fromState.EWS == UE.EWorldState.EWS_Fight and toState.EWS ~= UE.EWorldState.EWS_PostFight and toState.EWS ~= UE.EWorldState.EWS_UISystem then
    self:OnContinueNPCFlow()
  elseif fromState.EWS == UE.EWorldState.EWS_PostFight then
    self:OnContinueNPCFlow()
  elseif fromState.EWS == UE.EWorldState.EWS_Die then
    self:OnContinueNPCFlow()
  end
end

function s_BW_NPCFlow_Manager:OnContinueNPCFlow(IsFadeIn)
  local FadeIn = nil == IsFadeIn and true or IsFadeIn
  self:TryContinueNPCFlow(FadeIn)
end

function s_BW_NPCFlow_Manager:TryPauseNPCFlow()
  if not self.FlowVisibleCount then
    return
  end
  local OldFlowVisibleCount = self.FlowVisibleCount
  self.FlowVisibleCount = self.FlowVisibleCount - 1
  if OldFlowVisibleCount >= 0 and self.FlowVisibleCount < 0 then
    self:GetNPCFlowManager():OnPauseNPCFlow(false)
  end
  _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:TryPauseNPCFlow %d", self.FlowVisibleCount))
end

function s_BW_NPCFlow_Manager:TryContinueNPCFlow(IsFadeIn)
  if not self.FlowVisibleCount then
    return
  end
  local FadeIn = nil == IsFadeIn and true or IsFadeIn
  local OldFlowVisibleCount = self.FlowVisibleCount
  self.FlowVisibleCount = self.FlowVisibleCount + 1
  if self.FlowVisibleCount > 0 then
    self.FlowVisibleCount = 0
  end
  if OldFlowVisibleCount < 0 and self.FlowVisibleCount >= 0 then
    if self.CacheRefreshFlowFlag then
      self.CacheRefreshFlowFlag = false
      self:RefreshNPCFlow()
    else
      self:GetNPCFlowManager():OnContinueNPCFlow(FadeIn)
    end
  end
  _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:TryContinueNPCFlow %d", self.FlowVisibleCount))
end

function s_BW_NPCFlow_Manager:ForcePauseNPCFlow()
  self.FlowVisibleCount = -99999
  self:GetNPCFlowManager():OnPauseNPCFlow(false)
  _SP.Logger.Log("s_BW_NPCFlow_Manager:ForcePauseNPCFlow")
end

function s_BW_NPCFlow_Manager:ResetContinueNPCFlow(IsFadeIn)
  local FadeIn = nil == IsFadeIn and true or IsFadeIn
  self.FlowVisibleCount = 0
  if self.CacheRefreshFlowFlag then
    self.CacheRefreshFlowFlag = false
    self:RefreshNPCFlow()
  else
    self:GetNPCFlowManager():OnContinueNPCFlow(FadeIn)
  end
  _SP.Logger.Log("s_BW_NPCFlow_Manager:ResetContinueNPCFlow")
end

function s_BW_NPCFlow_Manager:CPPCallBack_OnAssetsPrepared()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_BW_NPCFlow_Manager:CPPCallBack_OnNPCFlowPrepared()
  if self.WaitingListHandleInitialize then
    self.WaitingListHandleInitialize:OnWaitingOver()
    self.WaitingListHandleInitialize = nil
  end
end

function s_BW_NPCFlow_Manager:CPPCallBack_OnNPCFlowEnemyCountRefreshed(SplineID)
  self.OnSplineEnemyRefreshCountChangeDelegate:Broadcast(SplineID)
  if self:IsSplineEnemyAllKilled(SplineID) then
    self.OnSplineEnemyAllKilledDelegate:Broadcast(SplineID)
  end
end

function s_BW_NPCFlow_Manager:GetNPCFlowManager()
  local NPCFlowManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UNPCFlowManager.StaticClass())
  if nil == NPCFlowManager then
    _SP.Logger.LogWarn(string.format("NPCFlowManager is nil"))
    return nil
  end
  return NPCFlowManager
end

function s_BW_NPCFlow_Manager:IsNPCValid(NPCID)
  return self:GetNPCFlowManager():IsNPCValid(NPCID)
end

function s_BW_NPCFlow_Manager:NPCShowFX(NPCInstanceID, FXID)
  self:GetNPCFlowManager():NPCShowFX(NPCInstanceID, FXID)
end

function s_BW_NPCFlow_Manager:NPCShowHitFX(NPCInstanceID, FXID)
  self:GetNPCFlowManager():NPCShowHitFX(NPCInstanceID, FXID)
end

function s_BW_NPCFlow_Manager:DestroyNPC(NPCID)
  self:GetNPCFlowManager():DestroyNPC(NPCID)
end

function s_BW_NPCFlow_Manager:FlowHide(DangerLocation, IsWithSurpriseAndTurn)
  self:GetNPCFlowManager():FlowHide(DangerLocation, IsWithSurpriseAndTurn)
end

function s_BW_NPCFlow_Manager:StartEscape(DangerLocation, duration)
  self:GetNPCFlowManager():StartEscape(DangerLocation, duration)
end

function s_BW_NPCFlow_Manager:NPCSurprise(DangerLocation, duration)
  self:GetNPCFlowManager():NPCSurprise(DangerLocation, duration)
end

function s_BW_NPCFlow_Manager:NPCTurnBack(DangerLocation, duration)
  self:GetNPCFlowManager():NPCTurnBack(DangerLocation, duration)
end

function s_BW_NPCFlow_Manager:GetNPCLocation(NPCID)
  return self:GetNPCFlowManager():GetNPCLocation(NPCID)
end

function s_BW_NPCFlow_Manager:GetNPCFeetLocation(NPCID)
  return self:GetNPCFlowManager():GetNPCFeetLocation(NPCID)
end

function s_BW_NPCFlow_Manager:GetNPCRotation(NPCID)
  return self:GetNPCFlowManager():GetNPCRotation(NPCID)
end

function s_BW_NPCFlow_Manager:NPCBeAttacked(NPCID)
  self:GetNPCFlowManager():NPCBeAttacked(NPCID)
end

function s_BW_NPCFlow_Manager:NPCBeAttackShow(NPCID)
  self:GetNPCFlowManager():NPCBeAttackShow(NPCID)
end

function s_BW_NPCFlow_Manager:NPCHenShin(NPCID)
  self:GetNPCFlowManager():NPCHenShin(NPCID)
end

function s_BW_NPCFlow_Manager:RandomANPCToDodge(dir)
  self:GetNPCFlowManager():RandomANPCToDodge(false, dir)
end

function s_BW_NPCFlow_Manager:RandomANPCToCrush(dir)
  self:GetNPCFlowManager():RandomANPCToDodge(true, dir)
end

function s_BW_NPCFlow_Manager:SetEnteringBattle(Value)
  self:GetNPCFlowManager():SetEnteringBattle(Value)
end

function s_BW_NPCFlow_Manager:GetNPCFlowCurrentRunningData()
  return self:GetNPCFlowManager():GetNPCFlowCurrentRunningData()
end

function s_BW_NPCFlow_Manager:EnterTimeDilation(DilationFactor)
  self:GetNPCFlowManager():OnEnterTimeDilation(DilationFactor)
end

function s_BW_NPCFlow_Manager:CancelTimeDilation()
  self:GetNPCFlowManager():OnCancelTimeDilation()
end

function s_BW_NPCFlow_Manager:SetTempCameraTransform(NewCameraTransform)
  self:GetNPCFlowManager():SetTempCameraTransform(NewCameraTransform)
end

function s_BW_NPCFlow_Manager:GetClosestWolfNPC()
  return self:GetNPCFlowManager():GetClosestWolfNPC_CPP()
end

function s_BW_NPCFlow_Manager:GetNPCDirectionFromPlayer(NPCID)
  return self:GetNPCFlowManager():GetNPCDirectionFromPlayer(NPCID)
end

function s_BW_NPCFlow_Manager:GetNPCDirectionFromCamera(NPCID)
  return self:GetNPCFlowManager():GetNPCDirectionFromCamera(NPCID)
end

function s_BW_NPCFlow_Manager:GetNPCData(NPCID)
  return self:GetNPCFlowManager():GetNPCData(NPCID)
end

function s_BW_NPCFlow_Manager:GetBeAttackedNPCData()
  return self:GetNPCFlowManager():GetBeAttackedNPCData()
end

function s_BW_NPCFlow_Manager:AllNPCVisible(IsVisible)
  self:GetNPCFlowManager():AllNPCVisible(IsVisible)
end

function s_BW_NPCFlow_Manager:AddWatchSpline(SplineID)
  self:GetNPCFlowManager():AddWatchSpline(SplineID)
end

function s_BW_NPCFlow_Manager:SetDrawDebugScale(scale)
  self:GetNPCFlowManager():SetDrawDebugScale(scale)
end

function s_BW_NPCFlow_Manager:BeginDebugForceWolf()
  self.DebugForceWolf = true
end

function s_BW_NPCFlow_Manager:EndDebugForceWolf()
  self.DebugForceWolf = false
end

function s_BW_NPCFlow_Manager:GetDebugForceWolf()
  return self.DebugForceWolf
end

function s_BW_NPCFlow_Manager:SpawnWolfAtTargetPos(TargetPos)
  self:GetNPCFlowManager():GM_SpawnWolfAtTargetPos(TargetPos)
end

function s_BW_NPCFlow_Manager:ForceNPCFlowLOD(TargetLOD)
  self:GetNPCFlowManager():ForceNPCFlowLOD(TargetLOD)
end

function s_BW_NPCFlow_Manager:RemoveWatchSpline(SplineID)
  self:GetNPCFlowManager():RemoveWatchSpline(SplineID)
end

function s_BW_NPCFlow_Manager:SetNPCMark(NPCInstanceID, MarkType)
  local avatarID = self:GetNPCFlowManager():SetNPCMark(NPCInstanceID, MarkType)
  if avatarID <= 0 then
    return false
  end
  if self.NPCMarkRecords[NPCInstanceID] then
    _SP.Logger.LogFormat("s_BW_NPCFlow_Manager:SetNPCMark, NPCInstanceID %d already has a mark, replacing", NPCInstanceID)
    self:_ReleaseNPCMarkRecord(NPCInstanceID)
  end
  local BattleFieldID, AssetLoadHandle = self:_PreloadBattleFieldForNPCMark(NPCInstanceID)
  local SceneWidgetComponentID
  if self.NPCMarkWidgetSystem then
    local cid = _SP.UIManager:RequestSceneWidgetAssemble(19, UE.ESPActorType.e_at_Pedestrian, avatarID)
    if cid and cid > 0 then
      SceneWidgetComponentID = cid
    end
  end
  self.NPCMarkRecords[NPCInstanceID] = {
    WidgetComponentID = SceneWidgetComponentID,
    MarkType = MarkType,
    BattleFieldID = BattleFieldID,
    AssetLoadHandle = AssetLoadHandle
  }
  if SceneWidgetComponentID then
    self.WidgetComponentToNPCInstance[SceneWidgetComponentID] = NPCInstanceID
    self.NPCMarkWidgetSystem:OnSetMarkType(SceneWidgetComponentID, MarkType)
    self.SceneWidgetManager:SetSceneWidgetLocation(SceneWidgetComponentID, 0, 0, self:GetNPCFlowManager():GetNPCMarkHeightOffset(NPCInstanceID))
    return true
  end
  _SP.Logger.LogWarn("s_BW_NPCFlow_Manager:SetNPCMark, widget assemble failed for NPCInstanceID=%d (avatarID=%d), record kept without widget for proper expire cleanup", NPCInstanceID, avatarID)
  return false
end

function s_BW_NPCFlow_Manager:SetAllNPCMarkVisibility(Visibility)
  for WidgetComponentID, _NPCInstanceID in pairs(self.WidgetComponentToNPCInstance) do
    self.NPCMarkWidgetSystem:SetVisibility(WidgetComponentID, Visibility)
  end
end

function s_BW_NPCFlow_Manager:_PreloadBattleFieldForNPCMark(NPCInstanceID)
  local NPCEnterBattleSM = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if not NPCEnterBattleSM then
    _SP.Logger.LogWarn("s_BW_NPCFlow_Manager:_PreloadBattleFieldForNPCMark, NPCEnterBattle submodule unavailable, NPCInstanceID=%d", NPCInstanceID)
    return 0
  end
  local BattleFieldID, PreSpawnMonsterIDs = NPCEnterBattleSM:GetBattleAssetsInfoByNPCInstance(NPCInstanceID)
  if 0 == BattleFieldID then
    return 0
  end
  local BattleFieldSubModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if not BattleFieldSubModule then
    _SP.Logger.LogWarn("s_BW_NPCFlow_Manager:_PreloadBattleFieldForNPCMark, BattleFieldModule unavailable, NPCInstanceID=%d, BFID=%d", NPCInstanceID, BattleFieldID)
    return 0
  end
  local ExposeSM = _SP.ModuleManager:GetSubModule("ExposeModule")
  if not ExposeSM then
    _SP.Logger.LogWarn("s_BW_NPCFlow_Manager:_PreloadBattleFieldForNPCMark, ExposeModule unavailable, NPCInstanceID: %d", NPCInstanceID)
    return 0
  end
  local EnterBattleConfigID = ExposeSM:GetEnterBattleConfigID(NPCInstanceID)
  local monsterCount = PreSpawnMonsterIDs and PreSpawnMonsterIDs.Num and PreSpawnMonsterIDs:Num() or 0
  _SP.Logger.LogFormat("s_BW_NPCFlow_Manager:_PreloadBattleFieldForNPCMark, LoadBattleFieldAssets BFID=%d, MonsterCount=%d, NPCInstanceID=%d", BattleFieldID, monsterCount, NPCInstanceID)
  local AssetLoadHandle = BattleFieldSubModule:LoadBattleFieldAssets(BattleFieldID, true, PreSpawnMonsterIDs, "NPCFlow_Manager", _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_EXPOSE, EnterBattleConfigID)
  return BattleFieldID, AssetLoadHandle
end

function s_BW_NPCFlow_Manager:_ReleaseNPCMarkRecord(NPCInstanceID)
  local record = self.NPCMarkRecords[NPCInstanceID]
  if not record then
    return
  end
  if record.WidgetComponentID then
    local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
    if SceneWidgetSubModule then
      SceneWidgetSubModule:RequestDestroySceneWidget(record.WidgetComponentID)
    end
    self.WidgetComponentToNPCInstance[record.WidgetComponentID] = nil
  end
  if record.bClaimedByBattle then
    _SP.Logger.LogFormat("s_BW_NPCFlow_Manager:_ReleaseNPCMarkRecord, skip unload (claimed by battle), NPCInstanceID=%d, BFID=%d", NPCInstanceID, record.BattleFieldID or 0)
  elseif record.AssetLoadHandle and record.AssetLoadHandle > 0 then
    local BattleFieldSubModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if BattleFieldSubModule then
      _SP.Logger.LogFormat("s_BW_NPCFlow_Manager:_ReleaseNPCMarkRecord, UnloadBattleFieldAssets Handle=%d BFID=%d, NPCInstanceID=%d", record.AssetLoadHandle, record.BattleFieldID or 0, NPCInstanceID)
      BattleFieldSubModule:UnloadBattleFieldAssets(record.AssetLoadHandle)
    else
      _SP.Logger.LogWarn("s_BW_NPCFlow_Manager:_ReleaseNPCMarkRecord, BattleFieldModule missing, BFID=%d, NPCInstanceID=%d", record.BattleFieldID or 0, NPCInstanceID)
    end
  end
  self.NPCMarkRecords[NPCInstanceID] = nil
end

function s_BW_NPCFlow_Manager:CPPCallBack_OnNPCMarkExpired(NPCInstanceID)
  _SP.Logger.Log(string.format("s_BW_NPCFlow_Manager:CPPCallBack_OnNPCMarkExpired %d", NPCInstanceID))
  self:_ReleaseNPCMarkRecord(NPCInstanceID)
end

function s_BW_NPCFlow_Manager:GetNPCMarkTypeFromWidgetComponent(SceneWidgetComponentID)
  local NPCInstanceID = self.WidgetComponentToNPCInstance[SceneWidgetComponentID]
  local record = NPCInstanceID and self.NPCMarkRecords[NPCInstanceID]
  return record and record.MarkType
end

function s_BW_NPCFlow_Manager:SetNPCBeAttacked(NPCInstanceID)
  self:GetNPCFlowManager():NPCBeAttacked(NPCInstanceID)
end

function s_BW_NPCFlow_Manager:ClearNPCBeAttacked()
  self:GetNPCFlowManager():ClearNPCBeAttacked()
end

function s_BW_NPCFlow_Manager:SetupExposedNPCForBattle(OldNPCID, Location, Rotation, PreHitAnimState)
  local record = self.NPCMarkRecords and self.NPCMarkRecords[OldNPCID]
  if record then
    record.bClaimedByBattle = true
    _SP.Logger.LogFormat("s_BW_NPCFlow_Manager:SetupExposedNPCForBattle, NPCMark claimed by battle, OldNPCID=%d, BFID=%d, Handle=%d", OldNPCID, record.BattleFieldID or 0, record.AssetLoadHandle or 0)
  end
  return self:GetNPCFlowManager():SetupExposedNPCForBattle(OldNPCID, Location, Rotation, PreHitAnimState), record and record.AssetLoadHandle
end

function s_BW_NPCFlow_Manager:UpdateNPCHitAnimation(NPCID, HitRotation, HitAnimState, HenshinAnimState, FadeOutDelayTime)
  self:GetNPCFlowManager():UpdateNPCHitAnimation(NPCID, HitRotation, HitAnimState, HenshinAnimState, FadeOutDelayTime)
end

function s_BW_NPCFlow_Manager:ApplyNPCFaceLine(NPCID)
  self:GetNPCFlowManager():ApplyNPCFaceLine(NPCID)
end

function s_BW_NPCFlow_Manager:TryStartHenshinMotion(NPCID, HenshinAnimState)
  self:GetNPCFlowManager():TryStartHenshinMotion(NPCID, HenshinAnimState)
end

function s_BW_NPCFlow_Manager:DestroyExposedNPC(NPCID)
  self:GetNPCFlowManager():DestroyExposedNPC(NPCID)
end

function s_BW_NPCFlow_Manager:ExposedBattleFinishOld(bSuccess)
  self:GetNPCFlowManager():ExposedBattleFinishOld(bSuccess)
end

function s_BW_NPCFlow_Manager:GetBattleSplineID()
  local BattleSplineID = self:GetNPCFlowManager():GetBattleSplineID()
  if self:IsSplineInEnemyLimitMap(BattleSplineID) then
    return BattleSplineID
  else
    return 0
  end
end

function s_BW_NPCFlow_Manager:HideExposedNPC(NPCID)
  self:GetNPCFlowManager():HideExposedNPC(NPCID)
end

function s_BW_NPCFlow_Manager:ExposedBattleFinish(bSuccess, NPCAnimID, ChestPos)
  self:GetNPCFlowManager():ExposedBattleFinish(bSuccess, NPCAnimID, ChestPos)
end

function s_BW_NPCFlow_Manager:DestroyChestNPC(NPCID, bNeedAnim, ConfessAnimTime)
  self:GetNPCFlowManager():DestroyChestNPC(NPCID, bNeedAnim, ConfessAnimTime)
end

function s_BW_NPCFlow_Manager:CalculateMonsterInitTransform(NPCID, OutLocation, OutRotation)
  return self:GetNPCFlowManager():CalculateMonsterInitTransform(NPCID, OutLocation, OutRotation)
end

function s_BW_NPCFlow_Manager:OnEnterTimeDilation(DilationFactor)
  self:GetNPCFlowManager():OnEnterTimeDilation(DilationFactor)
end

function s_BW_NPCFlow_Manager:OnCancelTimeDilation()
  self:GetNPCFlowManager():OnCancelTimeDilation()
end

function s_BW_NPCFlow_Manager:IsSplineInEnemyLimitMap(SplineID)
  return self:GetNPCFlowManager():IsSplineInEnemyLimitMap(SplineID)
end

function s_BW_NPCFlow_Manager:GetSplineEnemyLimitData(SplineID)
  self:GetNPCFlowManager():GetSplineEnemyLimitData(SplineID)
  local OutCurCount, OutMaxCount = self:GetNPCFlowManager():GetSplineEnemyLimitData(SplineID)
  return OutCurCount, OutMaxCount
end

function s_BW_NPCFlow_Manager:IsSplineEnemyAllKilled(SplineID)
  local CurCount, MaxCount = self:GetSplineEnemyLimitData(SplineID)
  return MaxCount <= CurCount
end

function s_BW_NPCFlow_Manager:GetSubRegionIDBySplineID(SplineID)
  return self:GetNPCFlowManager():GetSubRegionIDBySplineID(SplineID)
end

function s_BW_NPCFlow_Manager:GetTaskKeyID(TaskID, IndexID)
  local TaskKeyIDStr = string.format("%s%02d", math.floor(tonumber(TaskID)), math.floor(tonumber(IndexID)))
  local TaskKeyID = math.floor(tonumber(TaskKeyIDStr))
  return TaskKeyID
end

function s_BW_NPCFlow_Manager:CheckActionDoExposeTarget(TargetTaskID, TargetIndexID)
  local ExposeNPCData = self:GetBeAttackedNPCData()
  if not ExposeNPCData then
    return false
  end
  local CurSplineID = ExposeNPCData.SplineID
  local TargetSplineID = 0
  local TaskKeyID = self:GetTaskKeyID(TargetTaskID, TargetIndexID)
  local TargetInstanceID = self.TaskKeyID2InstanceID[TaskKeyID]
  if TargetInstanceID then
    TargetSplineID = self.DynamicInstanceID2SplineID[TargetInstanceID]
  end
  return CurSplineID == TargetSplineID
end

function s_BW_NPCFlow_Manager:RegisterOnSplineEnemyAllKilledDelegate(LuaObject, Callback)
  return self.OnSplineEnemyAllKilledDelegate:Register(LuaObject, Callback)
end

function s_BW_NPCFlow_Manager:UnRegisterOnSplineEnemyAllKilledDelegate(BindID)
  self.OnSplineEnemyAllKilledDelegate:UnRegister(BindID)
end

function s_BW_NPCFlow_Manager:RegisterOnSplineEnemyRefreshCountChangeDelegate(LuaObject, Callback)
  return self.OnSplineEnemyRefreshCountChangeDelegate:Register(LuaObject, Callback)
end

function s_BW_NPCFlow_Manager:UnRegisterOnSplineEnemyRefreshCountChangeDelegate(BindID)
  self.OnSplineEnemyRefreshCountChangeDelegate:UnRegister(BindID)
end

return s_BW_NPCFlow_Manager

local PerfSightSystem = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
PerfSightSystem.CurrentSceneName = ""
PerfSightSystem.CurrentBattleTag = ""
PerfSightSystem.inited = false
PerfSightSystem.isEnable = true
PerfSightSystem.PerformanceReportInterval = 10.0
PerfSightSystem.PerformanceReportElapsed = 0.0
local JankThresholds = {
  janks = 84,
  big_janks = 125,
  small_janks = 41.666666666666664
}

function PerfSightSystem:IsInited()
  return PerfSightSystem.inited
end

function PerfSightSystem:SetEnable(beEnable)
  if _SP.IsEditor then
    return
  end
  PerfSightSystem.isEnable = beEnable
end

function PerfSightSystem:ResetJankStatistics()
  self.previousFrames = {
    0,
    0,
    0
  }
  self.ExcludeNonUIFrame = true
  self.WasNonUIExcluded = true
  self.JankCounts = {
    janks = 0,
    big_janks = 0,
    small_janks = 0,
    non_ui_janks = 0,
    non_ui_big_janks = 0,
    non_ui_small_janks = 0
  }
end

function PerfSightSystem:GetCurrentSceneName()
  return self.CurrentSceneName
end

function PerfSightSystem:HasCurrentSceneName()
  return self.CurrentSceneName ~= nil and self.CurrentSceneName ~= ""
end

function PerfSightSystem:OnInitialize()
  self.profileName = "g_PerfSightSystem"
  self.Quality = 0
  self:ResetJankStatistics()
  if _SP.IsEditor or not PerfSightSystem.isEnable then
    return
  end
  if not PerfSightSystem.inited then
    local bIsCN = _SP.CPPUtil.IsCNRegion()
    local bIsDebug = _SP.CPPUtil.GetPackageType() ~= "Release"
    _SP.Logger.Log("PerfSightSystem:OnInitialize Init PerfSight Context , isCN : " .. tostring(bIsCN) .. " , isDebug : " .. tostring(bIsDebug))
    self.InitContext(self, bIsCN, bIsDebug)
    PerfSightSystem.inited = true
    if _SP.CPPUtil.IsMobilePlatform() then
      self.SetVersionIden(self, _SP.CPPUtil.GetLastestVersion())
    end
  end
  if self.FastCoreTickHandle == nil then
    self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  end
end

function PerfSightSystem:OnPostInitialize()
  if _SP.IsEditor or not PerfSightSystem.isEnable then
    return
  end
  self.DelegateHandle_StateChange = _SP.SceneManager.OnMainLevelSwitchStateChange:Register(self, self.OnMainLevelSwitchStateChange)
  self.DelegateHandle_LoginRet = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_ACC_LOGIN.cmd, self, self.LoginRet)
  self.DelegateHandle_WorldStateEnter = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnJankWorldStateChange)
  self.DelegateHandle_WorldStateLeave = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnJankWorldStateChange)
end

function PerfSightSystem:OnUnInitialize()
  if _SP.IsEditor then
    return
  end
  self.MarkLevelFin(self, "")
  self:ResetJankStatistics()
  self.Quality = 0
  self.CurrentSceneName = ""
  self.CurrentBattleTag = ""
  if self.DelegateHandle_StateChange ~= nil and -1 ~= self.DelegateHandle_StateChange then
    _SP.SceneManager.OnMainLevelSwitchStateChange:UnRegister(self.DelegateHandle_StateChange)
    self.DelegateHandle_StateChange = nil
  end
  if nil ~= self.FastCoreTickHandle and -1 ~= self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  if nil ~= self.DelegateHandle_LoginRet and -1 ~= self.DelegateHandle_LoginRet then
    _SP.NetWork:UnRegisterNetHandler(self.DelegateHandle_LoginRet)
    self.DelegateHandle_LoginRet = nil
  end
  if nil ~= self.DelegateHandle_WorldStateEnter then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.DelegateHandle_WorldStateEnter)
    self.DelegateHandle_WorldStateEnter = nil
  end
  if nil ~= self.DelegateHandle_WorldStateLeave then
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.DelegateHandle_WorldStateLeave)
    self.DelegateHandle_WorldStateLeave = nil
  end
end

function PerfSightSystem:OnFastCoreTick(delta)
  self.PostFrame(self, delta)
  self:TickForReportJank(delta)
  self:TickForPerformanceReport(delta)
end

function PerfSightSystem:TickForPerformanceReport(delta)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  self.PerformanceReportElapsed = self.PerformanceReportElapsed + (delta or 0)
  if self.PerformanceReportElapsed < self.PerformanceReportInterval then
    return
  end
  self.PerformanceReportElapsed = self.PerformanceReportElapsed % self.PerformanceReportInterval
  local snapshot = UE.FPerfSightLuaExt.GetPerformanceSnapshot()
  if type(snapshot) ~= "table" then
    _SP.Logger.LogError("PerfSightSystem:TickForPerformanceReport snapshot is invalid")
    return
  end
  local stageId = 0
  local battleId = 0
  local currentModule = _SP.ModuleManager.CurrentModule
  if nil ~= currentModule then
    local battleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
    if nil ~= battleAreaSystem and nil ~= battleAreaSystem.SubSystems and nil ~= battleAreaSystem.SubSystems.BattleArea then
      stageId = battleAreaSystem.SubSystems.BattleArea.CurrentPlayBattleAreaID or 0
    end
    local battleFieldModule = currentModule:GetSubModule("BattleFieldModule")
    if nil ~= battleFieldModule then
      battleId = battleFieldModule:GetCurrentBattleFieldID() or 0
    end
  end
  local ping = 999
  if nil ~= _SP.NetWork and nil ~= _SP.NetWork.GetServerLatencyMs then
    ping = _SP.NetWork:GetServerLatencyMs() or 999
  end
  local eventData = _SP.TrackSystem:GetEventDataFromPool()
  eventData.stage_id = stageId
  eventData.battle_id = battleId
  eventData.net_type = snapshot.net_type or 0
  if type(snapshot.battery) == "number" then
    eventData.battery = snapshot.battery
  end
  if "number" == type(snapshot.temperature) then
    eventData.energy_impact = math.floor(snapshot.temperature)
  end
  eventData.ping = ping
  local fps = 0
  if nil ~= delta and delta > 0 then
    fps = math.floor(1.0 / delta + 0.5)
  end
  eventData.fps = fps
  eventData.ram_use = snapshot.ram_use or ""
  eventData.gpu_use = snapshot.gpu_use or ""
  for field, count in pairs(self.JankCounts) do
    eventData[field] = count
  end
  local trackConfig = _SP.TrackSystem.Config
  _SP.TrackSystem:ActiveFunctionalTrack(trackConfig.Event_ID.User_Event, trackConfig.CategoryType.Performance, trackConfig.SubCategoryType.Performance, eventData)
  for field in pairs(self.JankCounts) do
    self.JankCounts[field] = 0
  end
end

function PerfSightSystem:OnJankWorldStateChange(fromState, toState)
  local uiState = UE.EWorldState.EWS_UISystem
  if nil ~= fromState and fromState.EWS == uiState or nil ~= toState and toState.EWS == uiState then
    self.ExcludeNonUIFrame = true
  end
end

function PerfSightSystem:TickForReportJank(delta)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  local inUI = _SP.WorldStateSystem:IsContainsTargetState(UE.EWorldState.EWS_UISystem)
  local boundaryExcluded = self.WasNonUIExcluded or self.ExcludeNonUIFrame
  local excludedDuringFrame = inUI or boundaryExcluded
  self.WasNonUIExcluded = inUI
  self.ExcludeNonUIFrame = false
  local currentTime = delta * 1000
  self:InitPreviousFrames(currentTime)
  local avgPrev = (self.previousFrames[1] + self.previousFrames[2] + self.previousFrames[3]) / 3
  if currentTime > avgPrev * 2 then
    for field, threshold in pairs(JankThresholds) do
      if threshold < currentTime then
        self.JankCounts[field] = self.JankCounts[field] + 1
        if not excludedDuringFrame then
          local nonUIField = "non_ui_" .. field
          self.JankCounts[nonUIField] = self.JankCounts[nonUIField] + 1
        end
      end
    end
    if currentTime > JankThresholds.janks then
      self:ReportJank(currentTime)
    end
  end
  self.previousFrames[1], self.previousFrames[2], self.previousFrames[3] = self.previousFrames[2], self.previousFrames[3], currentTime
end

function PerfSightSystem:InitPreviousFrames(currentTime)
  if 0 == self.previousFrames[3] then
    self.previousFrames = {
      currentTime,
      currentTime,
      currentTime
    }
  end
end

function PerfSightSystem:GetCharacterState()
  local position = {
    X = 0,
    Y = 0,
    Z = 0
  }
  local characterId = 0
  local unqiueCharacterId = 0
  local moveState = UE.ESPMoveState.Count
  local isRide = false
  local isFight = false
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if RoleManager then
    characterId = RoleManager:Ca_GetCurrentCharacterID()
    unqiueCharacterId = RoleManager:Ca_GetCurrentCharacterInstID()
    moveState = RoleManager:Mc_GetCurrentCharacterMoveState()
    isRide = RoleManager:Vr_IsRidingState()
    isFight = RoleManager:IsInFight()
    position.X, position.Y, position.Z = RoleManager:GetCharacterLocation_CPP()
  end
  return characterId, unqiueCharacterId, position, moveState, isRide, isFight
end

function PerfSightSystem:ReportJank(currentTime)
  if _SP.ModuleManager.CurrentModule == nil then
    _SP.Logger.Log("PerfSightSystem:ReportJank CurrentModule is nil")
    return
  end
  local submodule = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  if nil == submodule then
    _SP.Logger.Log("PerfSightSystem:ReportJank WorldRegionModule submodule is nil")
    return
  end
  local mapID = submodule:GetCurrentMapID()
  local characterId, unqiueCharacterId, position, moveState, isRide, isFight = self:GetCharacterState()
  self:BeginTupleWrap("JankReport")
  local server_time = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if nil ~= server_time then
    local time = string.format("%.0f", server_time * 1000)
    self:PostValueS("JankReport", "serverTime", time)
  else
    self:PostValueS("JankReport", "serverTime", "0")
  end
  self:PostValueS("JankReport", "frameTime", string.format("%.0f", currentTime))
  self:PostValueS("JankReport", "mapId", tostring(mapID))
  self:PostValueS("JankReport", "characterId", tostring(characterId))
  self:PostValueS("JankReport", "uniqueCharacterId", tostring(unqiueCharacterId))
  self:PostValueI3("JankReport", "pos", math.floor(position.X), math.floor(position.Y), math.floor(position.Z))
  self:PostValueI1("JankReport", "moveState", moveState)
  self:PostValueI1("JankReport", "isRide", isRide and 1 or 0)
  self:PostValueI1("JankReport", "isFight", isFight and 1 or 0)
  self:PostValueS("JankReport", "hotfixVersion", _SP.VersionUpdateManager.Version)
  self:EndTupleWrap()
end

function PerfSightSystem:LoginRet(msgInfo)
  if 0 == msgInfo.result then
    _SP.Logger.Log("PerfSightSystem:LoginRet UserId : " .. tostring(msgInfo.userid))
    self.SetUserId(self, msgInfo.userid)
    if _SP.CPPUtil.IsMobilePlatform() then
      self.SetVersionIden(self, _SP.CPPUtil.GetLastestVersion())
    end
  end
end

function PerfSightSystem:OnMainLevelSwitchStateChange(SwitchToTargetModuleType, ArriveState, StateWaitingList)
  if ArriveState == UE.ESPGameMainLevelSwitchState.BeforeShowLoading then
    self.MarkLevelFin(self, "")
  elseif ArriveState == UE.ESPGameMainLevelSwitchState.ShowLoading then
    self.MarkLevelLoad(self, "LoadingScene")
  elseif ArriveState == UE.ESPGameMainLevelSwitchState.HideLoading then
  elseif ArriveState == UE.ESPGameMainLevelSwitchState.AfterHideLoading then
    self.MarkLevelFin(self, "LoadingScene")
    if _SP.SceneManager.CurrentSwitcher ~= nil then
      self.MarkLevelLoad(self, _SP.SceneManager.CurrentSwitcher.LoadingInfo.SwitchToMainLevel)
    end
  elseif ArriveState == UE.ESPGameMainLevelSwitchState.SwitchMainLevelOver then
    self.MarkLevelLoadCompleted(self, "")
  end
end

function PerfSightSystem:InitContext(bIsCN, bIsDebug)
  UE.FPerfSightLuaExt.InitContext(bIsCN, bIsDebug)
end

function PerfSightSystem:EnableDebugMode()
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.EnableDebugMode()
end

function PerfSightSystem:SetUserId(UserId)
  UE.FPerfSightLuaExt.SetUserId(UserId)
end

function PerfSightSystem:SetMatchId(DeviceId)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.SetMatchId(DeviceId)
end

function PerfSightSystem:MarkLevelLoad(SceneName)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  self.CurrentSceneName = SceneName
  UE.FPerfSightLuaExt.MarkLevelLoad(self.CurrentSceneName, self.Quality)
end

function PerfSightSystem:MarkLevelLoadCompleted(SceneName)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  if "" ~= SceneName then
    self.CurrentSceneName = SceneName
  end
  UE.FPerfSightLuaExt.MarkLevelLoadCompleted(self.CurrentSceneName)
end

function PerfSightSystem:MarkLevelFin(SceneName)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  if "" ~= SceneName then
    self.CurrentSceneName = SceneName
  end
  if "" == self.CurrentSceneName then
    return
  end
  UE.FPerfSightLuaExt.MarkLevelFin(self.CurrentSceneName)
  self.CurrentSceneName = ""
end

function PerfSightSystem:BeginTag(SceneName, TagNam)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  self.CurrentBattleTag = TagNam
  UE.FPerfSightLuaExt.BeginTag(SceneName, self.CurrentBattleTag)
end

function PerfSightSystem:EndTag(SceneName, TagNam)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  if "" ~= TagNam then
    self.CurrentBattleTag = TagNam
  end
  UE.FPerfSightLuaExt.EndTag(SceneName, self.CurrentBattleTag)
end

function PerfSightSystem:BeginExtTag(SceneName, TagNam)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  if "" ~= TagNam then
    self.CurrentBattleTag = TagNam
  end
  UE.FPerfSightLuaExt.BeginExtTag(SceneName, self.CurrentBattleTag)
end

function PerfSightSystem:EndExtTag(SceneName, TagNam)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  if "" ~= TagNam then
    self.CurrentBattleTag = TagNam
  end
  UE.FPerfSightLuaExt.EndExtTag(SceneName, self.CurrentBattleTag)
end

function PerfSightSystem:PostFrame(Deltatime)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.PostFrame(Deltatime)
end

function PerfSightSystem:PostNetworkLatency(Latency, CustomInfo, IpAddress)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.PostNetworkLatency(Latency, CustomInfo, IpAddress)
end

function PerfSightSystem:GetDeviceLevelByQcc(ConfigName, GpuFamily)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.GetDeviceLevelByQcc(ConfigName, GpuFamily)
end

function PerfSightSystem:SetTargetFrameRate(Target)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.SetTargetFrameRate(Target)
end

function PerfSightSystem:SetCustomizedDeviceClass(DeviceLevel)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.SetCustomizedDeviceClass(DeviceLevel)
end

function PerfSightSystem:SetQuality(Quality)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  self.Quality = Quality
  UE.FPerfSightLuaExt.SetQuality(self.Quality)
end

function PerfSightSystem:PostEvent(Key, Info)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.PostEvent(Key, Info)
end

function PerfSightSystem:SetVersionIden(VersionName)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.SetVersionIden(VersionName)
end

function PerfSightSystem:PostValueF1(Catgory, Key, Value_a)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.PostValueF1(Catgory, Key, Value_a)
end

function PerfSightSystem:PostValueF2(Catgory, Key, Value_a, Value_b)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.PostValueF2(Catgory, Key, Value_a, Value_b)
end

function PerfSightSystem:PostValueF3(Catgory, Key, Value_a, Value_b, Value_c)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.PostValueF3(Catgory, Key, Value_a, Value_b, Value_c)
end

function PerfSightSystem:PostValueI1(Catgory, Key, Value_a)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.PostValueI1(Catgory, Key, Value_a)
end

function PerfSightSystem:PostValueI2(Catgory, Key, Value_a, Value_b)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.PostValueI2(Catgory, Key, Value_a, Value_b)
end

function PerfSightSystem:PostValueI3(Catgory, Key, Value_a, Value_b, Value_c)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.PostValueI3(Catgory, Key, Value_a, Value_b, Value_c)
end

function PerfSightSystem:PostValueS(Catgory, Key, Value_a)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.PostValueS(Catgory, Key, Value_a)
end

function PerfSightSystem:BeginTupleWrap(Key)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.BeginTupleWrap(Key)
end

function PerfSightSystem:EndTupleWrap()
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.EndTupleWrap()
end

function PerfSightSystem:SetPostValueStrMaxLen(Length)
  if PerfSightSystem.inited == false or false == PerfSightSystem.isEnable then
    return
  end
  UE.FPerfSightLuaExt.SetPostValueStrMaxLen(Length)
end

return PerfSightSystem

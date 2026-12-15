local s_AFG_AF_AutoFightSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local AUTO_FIGHT_TEAM_START_INST_ID = 100000
local NUMBER_POP_PERF_LEVEL_NAME = "Gym_Battle_NumberPopPerf"
local NUMBER_POP_PERF_CASE_CVAR = "SP.GymAutoFight.NumberPopPerfCase"
local NUMBER_POP_PERF_DEFAULT_CASE = 20
local NUMBER_POP_PERF_CASES = {
  [10] = true,
  [20] = true,
  [40] = true,
  [80] = true
}
local NUMBER_POP_PERF_MONSTER_ID = 42001
local NUMBER_POP_PERF_MONSTER_LEVEL = 80
local NUMBER_POP_PERF_MONSTER_HP_RATE = 990000
local NUMBER_POP_PERF_CHARACTER_SWITCH_INTERVAL = 10.0
local NUMBER_POP_PERF_TARGET_SECTOR_COUNT = 8
local NUMBER_POP_PERF_TARGET_UPDATE_INTERVAL = 0.2
local NUMBER_POP_PERF_TARGET_YAW_SMOOTH_ALPHA = 0.35
local CONFIG_WARNING_HUD_KEY = 20261022

function s_AFG_AF_AutoFightSystem:IsNumberPopPerfLevel()
  return UE.USPGameLuaFunctionLibrary.GetCurrentLevelName(_SP.GetWorld()) == NUMBER_POP_PERF_LEVEL_NAME
end

function s_AFG_AF_AutoFightSystem:GetNumberPopPerfCase()
  local PerfCase = tonumber(UE.USPFunctionLibrary.GetCVar_CPP(NUMBER_POP_PERF_CASE_CVAR))
  if NUMBER_POP_PERF_CASES[PerfCase] then
    return PerfCase
  end
  return NUMBER_POP_PERF_DEFAULT_CASE
end

function s_AFG_AF_AutoFightSystem:GetNumberPopPerfMonsterCapacity()
  if self:IsNumberPopPerfLevel() and self.NumberPopPerfCase ~= nil then
    return self.NumberPopPerfCase * 2
  end
  return 20
end

function s_AFG_AF_AutoFightSystem:ConfigureNumberPopPerfCase()
  if not self:IsNumberPopPerfLevel() then
    return
  end
  local PerfCase = self:GetNumberPopPerfCase()
  local MonsterDefineID = 99999100 + PerfCase
  local AutoFightID = 99999200 + PerfCase
  local Wave = {}
  for Index = 1, PerfCase do
    Wave[Index] = MonsterDefineID
  end
  self.NumberPopPerfCase = PerfCase
  self.MonsterDefineTableContent[MonsterDefineID] = {
    Monster = NUMBER_POP_PERF_MONSTER_ID,
    MonsterLevel = NUMBER_POP_PERF_MONSTER_LEVEL,
    AttributeScaleID = 0,
    AffixList = {}
  }
  self.AutoFightTableContent[AutoFightID] = {
    ID = AutoFightID,
    IsFight = 1,
    FightCount = 1,
    TeamID = 150590,
    Wave1 = Wave,
    Wave2 = {},
    Wave3 = {},
    Wave4 = {},
    Wave5 = {},
    WorldLevel = 1,
    SortOrder = 0,
    BattleTime = 600.0
  }
  self.AutoFightIDTable = {AutoFightID}
end

function s_AFG_AF_AutoFightSystem:ApplyNumberPopPerfMonsterLimit(InLimit)
  if nil == InLimit then
    return
  end
  local GameInstance = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameInstance then
    return
  end
  local BattleMonsterSystem = GameInstance:GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  if nil ~= BattleMonsterSystem then
    BattleMonsterSystem:SetMaxMonsterNum(InLimit)
  end
end

function s_AFG_AF_AutoFightSystem:RestoreNumberPopPerfHardLock()
  if not self.NumberPopPerfHardLockStateSaved then
    return
  end
  if self.NumberPopPerfPreviousHardLockTarget ~= nil then
    _SP.LockSystem:SetHardLockTarget(self.NumberPopPerfPreviousHardLockTarget)
  else
    local LockTargetSystem = _SP.LockSystem.CPPLockTargetSystem
    if nil ~= LockTargetSystem then
      LockTargetSystem:SetHardLockEnable(false)
    end
  end
  self.NumberPopPerfHardLockStateSaved = false
  self.NumberPopPerfPreviousHardLockTarget = nil
  self.NumberPopPerfTargetSectorIndex = nil
end

function s_AFG_AF_AutoFightSystem:StopNumberPopPerfTargetFollow()
  if self.NumberPopPerfTargetTimer ~= nil then
    self.NumberPopPerfTargetTimer:Reset()
  end
  self:RestoreNumberPopPerfControlRotation()
  self:RestoreNumberPopPerfHardLock()
end

function s_AFG_AF_AutoFightSystem:RestoreNumberPopPerfControlRotation()
  if not self.NumberPopPerfControlRotationStateSaved then
    return
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil ~= GameSystemManager then
    local RoleManagerSystem = GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
    if nil ~= RoleManagerSystem then
      local CurrentCharacter = RoleManagerSystem:Ca_GetCurrentCharacter()
      if nil ~= CurrentCharacter then
        local Controller = CurrentCharacter:GetController()
        if nil ~= Controller then
          Controller:SetControlRotation(self.NumberPopPerfPreviousControlRotation)
        end
      end
    end
  end
  self.NumberPopPerfControlRotationStateSaved = false
  self.NumberPopPerfPreviousControlRotation = nil
end

function s_AFG_AF_AutoFightSystem:UpdateNumberPopPerfAttackTarget()
  if not self.bFighting or not self:IsNumberPopPerfLevel() then
    return
  end
  local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  if nil == RoleManagerSubModule or nil == RoleManagerSubModule.GetCurrentCharacterFeetLocation then
    return
  end
  local CharacterLocationX, CharacterLocationY = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  if nil == CharacterLocationX or nil == CharacterLocationY then
    return
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == GameSystemManager then
    return
  end
  local MonsterManageSystem = GameSystemManager:GetGameSystem(UE.USPMonsterManageSystem.StaticClass())
  if nil == MonsterManageSystem then
    return
  end
  local Candidates = MonsterManageSystem:GetHardLockableMonsters():ToTable()
  if nil == Candidates or 0 == #Candidates then
    return
  end
  local SectorCandidates = {}
  for Index = 1, NUMBER_POP_PERF_TARGET_SECTOR_COUNT do
    SectorCandidates[Index] = {}
  end
  local SectorAngle = 2 * math.pi / NUMBER_POP_PERF_TARGET_SECTOR_COUNT
  local HalfSectorAngle = SectorAngle * 0.5
  for _, MonsterActor in ipairs(Candidates) do
    local MonsterLocation = MonsterActor:K2_GetActorLocation()
    if nil ~= MonsterLocation then
      local DeltaX = MonsterLocation.X - CharacterLocationX
      local DeltaY = MonsterLocation.Y - CharacterLocationY
      if 0 ~= DeltaX or 0 ~= DeltaY then
        local Angle = math.atan(DeltaY, DeltaX)
        if Angle < 0 then
          Angle = Angle + 2 * math.pi
        end
        local SectorIndex = math.floor((Angle + HalfSectorAngle) / SectorAngle) % NUMBER_POP_PERF_TARGET_SECTOR_COUNT + 1
        SectorCandidates[SectorIndex][#SectorCandidates[SectorIndex] + 1] = MonsterActor
      end
    end
  end
  local MaxCount = 0
  local CandidateSectorIndices = {}
  for Index = 1, NUMBER_POP_PERF_TARGET_SECTOR_COUNT do
    local Count = #SectorCandidates[Index]
    if MaxCount < Count then
      MaxCount = Count
      CandidateSectorIndices = {Index}
    elseif Count == MaxCount and Count > 0 then
      CandidateSectorIndices[#CandidateSectorIndices + 1] = Index
    end
  end
  if 0 == MaxCount then
    return
  end
  local PreferredSectorIndex = self.NumberPopPerfTargetSectorIndex
  local TargetSectorIndex = CandidateSectorIndices[1]
  for _, SectorIndex in ipairs(CandidateSectorIndices) do
    if SectorIndex == PreferredSectorIndex then
      TargetSectorIndex = SectorIndex
      break
    end
  end
  self.NumberPopPerfTargetSectorIndex = TargetSectorIndex
  local TargetCandidates = SectorCandidates[TargetSectorIndex]
  local TargetActor = TargetCandidates[1]
  local BestDistanceScore
  for _, CandidateActor in ipairs(TargetCandidates) do
    local CandidateLocation = CandidateActor:K2_GetActorLocation()
    local DistanceScore = 0
    for _, OtherActor in ipairs(TargetCandidates) do
      local OtherLocation = OtherActor:K2_GetActorLocation()
      local DeltaX = CandidateLocation.X - OtherLocation.X
      local DeltaY = CandidateLocation.Y - OtherLocation.Y
      DistanceScore = DistanceScore + DeltaX * DeltaX + DeltaY * DeltaY
    end
    if nil == BestDistanceScore or BestDistanceScore > DistanceScore then
      BestDistanceScore = DistanceScore
      TargetActor = CandidateActor
    end
  end
  local RoleManagerSystem = GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManagerSystem then
    return
  end
  local CurrentCharacter = RoleManagerSystem:Ca_GetCurrentCharacter()
  if nil == CurrentCharacter then
    return
  end
  local Controller = CurrentCharacter:GetController()
  local TargetLocation = TargetActor:K2_GetActorLocation()
  if nil ~= Controller and nil ~= TargetLocation then
    local CurrentRotation = Controller:GetControlRotation()
    if not self.NumberPopPerfControlRotationStateSaved then
      self.NumberPopPerfPreviousControlRotation = CurrentRotation
      self.NumberPopPerfControlRotationStateSaved = true
    end
    local TargetYaw = math.deg(math.atan(TargetLocation.Y - CharacterLocationY, TargetLocation.X - CharacterLocationX))
    local DeltaYaw = TargetYaw - CurrentRotation.Yaw
    while DeltaYaw > 180 do
      DeltaYaw = DeltaYaw - 360
    end
    while DeltaYaw < -180 do
      DeltaYaw = DeltaYaw + 360
    end
    local NewYaw = CurrentRotation.Yaw + DeltaYaw * NUMBER_POP_PERF_TARGET_YAW_SMOOTH_ALPHA
    Controller:SetControlRotation(_SP.BaseType.FRotator:new(CurrentRotation.Pitch, NewYaw, CurrentRotation.Roll))
  end
  if not self.NumberPopPerfHardLockStateSaved then
    self.NumberPopPerfPreviousHardLockTarget = _SP.LockSystem:GetLockedTarget()
    self.NumberPopPerfHardLockStateSaved = true
  end
  if _SP.LockSystem:GetLockedTarget() ~= TargetActor then
    _SP.LockSystem:SetHardLockTarget(TargetActor)
  end
end

function s_AFG_AF_AutoFightSystem:OnConstruct(WaitingList)
  self.CurrentAutoFightID = 0
  self.AutoFightIDTable = {}
  self.AutoFightTableContent = {}
  self.MonsterDefineTableContent = {}
  self.AutoFightInitialTeamTransform = nil
  self.CurrentFightCount = 0
  self.MaxFightCount = 0
  self.StartFightDelayTime = 1.0
  self.bFighting = false
  self.bAutoFightConfigValid = false
  self.AutoFightConfigWarning = nil
  self.ConfigWarningRefreshTime = 0
  self.AutoFightGuideTipsModule = nil
  self.PreviousGuideTipsDisabled = nil
  self.WaitLoadBattleFields = false
  self.WaitLoadTeam = false
  self.WaitExitBattleFinish = false
  self.WaitExitBattleCleanupDelay = false
  self.CurrentBattleFieldAssetLoadHandle = nil
  self.PendingApplyAutoFightTeam = false
  self.ExitBattleCleanupDelayTime = 1.5
  self.TeamAssembleReady = false
  self.bNeedEndBattle = false
  self.BattleAreaID = 2030010101
  self.CPPBattleFieldEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.BattleFieldSystemEvent, self, self.OnBattleFieldEventCallback)
  self.OnWorldStateEnterEventID = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
  self.StartFightTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.StartFightTimer:Bind(self, self.OnStartFightTimerCallback)
  self.ExitBattleCleanupDelayTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.ExitBattleCleanupDelayTimer:Bind(self, self.OnExitBattleCleanupDelayTimerCallback)
  self.BattleTimeLimitTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.BattleTimeLimitTimer:Bind(self, self.OnBattleTimeLimitTimerCallback)
  self.NumberPopPerfCharacterSwitchTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.NumberPopPerfCharacterSwitchTimer:Bind(self, self.OnNumberPopPerfCharacterSwitchTimerCallback)
  self.NumberPopPerfTargetTimer = require(_SP.CommonDefine.LuaFilePath.LuaTimerEvent):New()
  self.NumberPopPerfTargetTimer:Bind(self, self.UpdateNumberPopPerfAttackTarget)
  self.NumberPopPerfHardLockStateSaved = false
  self.NumberPopPerfPreviousHardLockTarget = nil
  self.NumberPopPerfTargetSectorIndex = nil
  self.NumberPopPerfControlRotationStateSaved = false
  self.NumberPopPerfPreviousControlRotation = nil
  local AutoFight_Table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AutoFightSummaryTable)
  if nil ~= AutoFight_Table then
    for k, v in pairs(AutoFight_Table) do
      self.AutoFightTableContent[k] = v
      if v.IsFight > 0 then
        table.insert(self.AutoFightIDTable, k)
      end
    end
    table.sort(self.AutoFightIDTable, function(LeftID, RightID)
      local LeftOrder = self.AutoFightTableContent[LeftID].SortOrder or 0
      local RightOrder = self.AutoFightTableContent[RightID].SortOrder or 0
      if LeftOrder == RightOrder then
        return LeftID < RightID
      end
      return LeftOrder < RightOrder
    end)
  end
  local MonsterDefine_Table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AutoFightMonsterDefineTable)
  if nil ~= MonsterDefine_Table then
    for k, v in pairs(MonsterDefine_Table) do
      self.MonsterDefineTableContent[k] = v
    end
  end
  self:ConfigureNumberPopPerfCase()
end

function s_AFG_AF_AutoFightSystem:OnInitialize(WaitingList)
  self:ToggleBattleReplay(true)
end

function s_AFG_AF_AutoFightSystem:DisableAutoFightGuideTips()
  if self.AutoFightGuideTipsModule ~= nil then
    return
  end
  local GuideTips = self:GetOtherSubModule("GuideModule")
  if nil ~= GuideTips then
    self.AutoFightGuideTipsModule = GuideTips
    self.PreviousGuideTipsDisabled = GuideTips:GetGuideTipsDisabled()
    GuideTips:GuideTipsDisabled_ForAutomationTest()
  end
end

function s_AFG_AF_AutoFightSystem:RestoreAutoFightGuideTips()
  if self.AutoFightGuideTipsModule ~= nil and self.PreviousGuideTipsDisabled == false then
    self.AutoFightGuideTipsModule:GuideTipsEnabled_ForAutomationTest()
  end
  self.AutoFightGuideTipsModule = nil
  self.PreviousGuideTipsDisabled = nil
end

function s_AFG_AF_AutoFightSystem:ValidateAutoFightConfig(BattleMonsterSystem)
  local Errors = {}
  local InvalidAutoFightIDs = {}
  local InvalidMonsterIDs = {}
  if nil == BattleMonsterSystem then
    table.insert(Errors, "\230\128\170\231\137\169\231\179\187\231\187\159\228\184\141\229\143\175\231\148\168\239\188\140\230\151\160\230\179\149\230\160\161\233\170\140\230\128\170\231\137\169\229\174\158\228\190\139 ID\227\128\130")
    for _, AutoFightID in ipairs(self.AutoFightIDTable) do
      InvalidAutoFightIDs[AutoFightID] = true
    end
    return Errors, InvalidAutoFightIDs, InvalidMonsterIDs
  end
  if 0 == #self.AutoFightIDTable then
    table.insert(Errors, "C_AutoFightSummaryTable \228\184\173\230\178\161\230\156\137\229\144\175\231\148\168\231\154\132\230\181\139\232\175\149\231\148\168\228\190\139\239\188\140\232\175\183\230\163\128\230\159\165 IsFight \233\133\141\231\189\174\227\128\130")
    return Errors, InvalidAutoFightIDs, InvalidMonsterIDs
  end
  local ArcheTypeIDs = {}
  for _, AutoFightID in ipairs(self.AutoFightIDTable) do
    local PreviousErrorCount = #Errors
    local AutoFightRow = self.AutoFightTableContent[AutoFightID]
    if nil == AutoFightRow then
      table.insert(Errors, string.format("C_AutoFightSummaryTable \228\184\173\230\137\190\228\184\141\229\136\176\231\148\168\228\190\139 ID=%s\227\128\130", tostring(AutoFightID)))
    else
      local HasMonster = false
      for WaveIndex = 1, 5 do
        local Wave = AutoFightRow["Wave" .. WaveIndex] or {}
        for MonsterIndex, MonsterDefineID in ipairs(Wave) do
          HasMonster = true
          local Position = string.format("\231\148\168\228\190\139 ID=%s\239\188\140Wave%d[%d]\239\188\140\230\128\170\231\137\169\229\174\154\228\185\137 ID=%s\239\188\154", tostring(AutoFightID), WaveIndex, MonsterIndex, tostring(MonsterDefineID))
          local MonsterDefine = self.MonsterDefineTableContent[MonsterDefineID]
          if nil == MonsterDefine then
            table.insert(Errors, Position .. "C_AutoFightMonsterDefineTable \228\184\173\228\184\141\229\173\152\229\156\168\232\175\165\229\174\154\228\185\137\227\128\130")
          else
            local MonsterID = MonsterDefine.Monster
            if type(MonsterID) ~= "number" or MonsterID <= 0 or MonsterID > 2147483647 or 0 ~= MonsterID % 1 then
              InvalidMonsterIDs[tostring(MonsterID)] = true
              table.insert(Errors, Position .. string.format("Monster=%s \228\184\141\230\152\175\230\156\137\230\149\136\231\154\132\230\128\170\231\137\169\229\174\158\228\190\139 ID\227\128\130", tostring(MonsterID)))
            else
              if nil == ArcheTypeIDs[MonsterID] then
                ArcheTypeIDs[MonsterID] = BattleMonsterSystem:GetBattleMonsterArcheTypeIDByInstanceID(MonsterID)
              end
              if nil == ArcheTypeIDs[MonsterID] or ArcheTypeIDs[MonsterID] <= 0 then
                InvalidMonsterIDs[tostring(MonsterID)] = true
                table.insert(Errors, Position .. string.format("\230\128\170\231\137\169\229\174\158\228\190\139 ID=%s \229\156\168 DT_BattleMonsterInstance \228\184\173\228\184\141\229\173\152\229\156\168\230\136\150\229\142\159\229\158\139 ID \230\151\160\230\149\136\227\128\130", tostring(MonsterID)))
              end
            end
          end
        end
      end
      if not HasMonster then
        table.insert(Errors, string.format("\231\148\168\228\190\139 ID=%s\239\188\154Wave1~Wave5 \229\157\135\230\156\170\233\133\141\231\189\174\230\128\170\231\137\169\227\128\130", tostring(AutoFightID)))
      end
    end
    if PreviousErrorCount < #Errors then
      InvalidAutoFightIDs[AutoFightID] = true
    end
  end
  return Errors, InvalidAutoFightIDs, InvalidMonsterIDs
end

function s_AFG_AF_AutoFightSystem:ShowAutoFightConfigErrors(Errors, SkippedCount, InvalidMonsterIDs)
  local Summary = string.format("\227\128\144\232\135\170\229\138\168\229\140\150\230\149\176\229\128\188\230\181\139\232\175\149\233\133\141\231\189\174\233\148\153\232\175\175\227\128\145%d \229\164\132\233\148\153\232\175\175\239\188\140\229\183\178\232\183\179\232\191\135 %d \228\184\170\231\148\168\228\190\139\239\188\140\231\187\167\231\187\173\230\137\167\232\161\140 %d \228\184\170\230\156\137\230\149\136\231\148\168\228\190\139\227\128\130", #Errors, SkippedCount, #self.AutoFightIDTable)
  if 0 == #self.AutoFightIDTable then
    Summary = string.format("\227\128\144\232\135\170\229\138\168\229\140\150\230\149\176\229\128\188\230\181\139\232\175\149\233\133\141\231\189\174\233\148\153\232\175\175\227\128\145%d \229\164\132\233\148\153\232\175\175\239\188\140\230\178\161\230\156\137\229\143\175\230\137\167\232\161\140\231\154\132\230\156\137\230\149\136\231\148\168\228\190\139\227\128\130", #Errors)
  end
  local MonsterIDs = {}
  for MonsterID in pairs(InvalidMonsterIDs) do
    table.insert(MonsterIDs, MonsterID)
  end
  table.sort(MonsterIDs)
  local Preview = {}
  for Index = 1, math.min(#MonsterIDs, 8) do
    table.insert(Preview, MonsterIDs[Index])
  end
  self.AutoFightConfigWarning = Summary .. "\n\232\175\183\228\191\174\230\173\163\233\133\141\231\189\174\229\144\142\233\135\141\230\150\176\232\191\155\229\133\165\229\133\179\229\141\161\239\188\140\232\175\166\231\187\134\228\189\141\231\189\174\232\167\129 Output Log\227\128\130"
  if #Preview > 0 then
    local More = #MonsterIDs > #Preview and string.format(" \231\173\137 %d \228\184\170", #MonsterIDs) or ""
    self.AutoFightConfigWarning = self.AutoFightConfigWarning .. "\n\230\151\160\230\149\136\230\128\170\231\137\169\229\174\158\228\190\139 ID\239\188\154" .. table.concat(Preview, "\227\128\129") .. More
  end
  self.ConfigWarningRefreshTime = 0
  _SP.Logger.LogWarn([[
%s
%s]], Summary, table.concat(Errors, "\n"))
  self:DrawAutoFightConfigWarning(0)
end

function s_AFG_AF_AutoFightSystem:DrawAutoFightConfigWarning(DeltaTime)
  if self.AutoFightConfigWarning == nil then
    return
  end
  self.ConfigWarningRefreshTime = self.ConfigWarningRefreshTime - DeltaTime
  if self.ConfigWarningRefreshTime <= 0 then
    UE.USPGameLuaFunctionLibrary.DrawDebugInfoToHUD(CONFIG_WARNING_HUD_KEY, 1.0, UE.FColor(255, 60, 60, 255), self.AutoFightConfigWarning, true, UE.FVector2D(1.3, 1.3))
    self.ConfigWarningRefreshTime = 0.5
  end
end

function s_AFG_AF_AutoFightSystem:OnActive(WaitingList)
  self:DisableAutoFightGuideTips()
  local GameInstance = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  local BattleMonsterSystem = GameInstance and GameInstance:GetGameSystem(UE.USPBattleMonsterSystem.StaticClass())
  local ConfigErrors, InvalidAutoFightIDs, InvalidMonsterIDs = self:ValidateAutoFightConfig(BattleMonsterSystem)
  local ValidAutoFightIDs = {}
  local SkippedCount = 0
  for _, AutoFightID in ipairs(self.AutoFightIDTable) do
    if InvalidAutoFightIDs[AutoFightID] then
      SkippedCount = SkippedCount + 1
    else
      table.insert(ValidAutoFightIDs, AutoFightID)
    end
  end
  self.AutoFightIDTable = ValidAutoFightIDs
  self.bAutoFightConfigValid = #ValidAutoFightIDs > 0
  if #ConfigErrors > 0 then
    self:ShowAutoFightConfigErrors(ConfigErrors, SkippedCount, InvalidMonsterIDs)
  end
  if not self.bAutoFightConfigValid then
    return
  end
  if nil ~= GameInstance then
    local BattleAreaSystem = GameInstance:GetGameSystem(UE.USPGameBattleAreaSystem.StaticClass())
    if nil ~= BattleAreaSystem then
      BattleAreaSystem:SetBattleAreaSandboxEnabled(true)
      local EmptyStableGrids = UE.TMap(UE.FSPGridIndex(), UE.FSPAISystemStableGrid())
      local EmptyStableGridCells = UE.TArray(UE.FBox2D())
      local AINavConfig = UE.FSPGameBattleAreaAINavConfig()
      AINavConfig.StableGridOrigin = self.ParentSubModule.SubModuleConfig.StableGridConfig.Origin
      AINavConfig.StableGridSize = self.ParentSubModule.SubModuleConfig.StableGridConfig.GridSize
      AINavConfig.StableGridResolution = self.ParentSubModule.SubModuleConfig.StableGridConfig.Resolution
      AINavConfig.StableGridCells = EmptyStableGridCells
      AINavConfig.StableGridsData = ""
      AINavConfig.StableGridsDataUncompressedSize = 0
      AINavConfig.GridBuildingFilterMaxHeight = self.ParentSubModule.SubModuleConfig.StableGridConfig.BuildingFilterMaxHeight
      AINavConfig.GridBuildingFilterMinHeight = self.ParentSubModule.SubModuleConfig.StableGridConfig.InBuildingFilterMinHeight
      AINavConfig.bFaceToPlayer = true
      BattleAreaSystem:RefreshBattleAreaStableGrids(self.BattleAreaID, AINavConfig)
      local SpawnPositions = UE.TArray(UE.FSPGameBattleAreaNormalBornPointConfig())
      local AllSpawnPositions = UE.TArray(UE.AActor)
      UE.UGameplayStatics.GetAllActorsWithTag(_SP.GetWorld(), "SpawnPosition", AllSpawnPositions)
      for i = 1, AllSpawnPositions:Num() do
        local SpawnActor = AllSpawnPositions:Get(i)
        if nil ~= SpawnActor then
          local Location = SpawnActor:K2_GetActorLocation()
          local SpawnPosition = UE.FSPGameBattleAreaNormalBornPointConfig()
          SpawnPosition.NormalBornPointTransform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(Location.X, Location.Y, Location.Z), _SP.BaseType.FRotator:new(0, 0, 0))
          SpawnPosition.MaxTimes = 1
          SpawnPosition.Requirement = UE.ESPMonsterSpawnPositionRequirement.e_mspr_Any
          SpawnPosition.SpawnGroups = UE.TArray(UE.FSPMonsterSpawnGroupID())
          local SpawnGroupID = UE.FSPMonsterSpawnGroupID()
          SpawnGroupID.ID = "None"
          SpawnPosition.SpawnGroups:Add(SpawnGroupID)
          SpawnPosition.SpawnRange = 100
          SpawnPosition.CapsuleRadius = 100
          SpawnPosition.CapsuleHalfHeight = 88
          SpawnPosition.SpawnCD = 0
          SpawnPosition.FixSpawnLocation = true
          SpawnPositions:Add(SpawnPosition)
        end
      end
      local TargetSpawnPositionCount = 10
      if self:IsNumberPopPerfLevel() and nil ~= self.NumberPopPerfCase then
        TargetSpawnPositionCount = self.NumberPopPerfCase
      end
      local MaxPosNum = TargetSpawnPositionCount - SpawnPositions:Num()
      if MaxPosNum > 0 then
        for i = 1, MaxPosNum do
          local SpawnPosition = UE.FSPGameBattleAreaNormalBornPointConfig()
          local radius = math.min(4500, math.max(1000, TargetSpawnPositionCount * 60))
          local angle = (i - 1) * (2 * math.pi / MaxPosNum)
          local x = math.cos(angle) * radius
          local y = math.sin(angle) * radius
          local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(x, y, 50), _SP.BaseType.FRotator:new(0, 0, 0))
          SpawnPosition.NormalBornPointTransform = Transform
          SpawnPosition.MaxTimes = 1
          SpawnPosition.Requirement = UE.ESPMonsterSpawnPositionRequirement.e_mspr_Any
          SpawnPosition.SpawnGroups = UE.TArray(UE.FSPMonsterSpawnGroupID())
          local SpawnGroupID = UE.FSPMonsterSpawnGroupID()
          SpawnGroupID.ID = "None"
          SpawnPosition.SpawnGroups:Add(SpawnGroupID)
          SpawnPosition.SpawnRange = 100
          SpawnPosition.CapsuleRadius = 100
          SpawnPosition.CapsuleHalfHeight = 88
          SpawnPosition.SpawnCD = 0
          SpawnPosition.FixSpawnLocation = true
          SpawnPositions:Add(SpawnPosition)
        end
      end
      BattleAreaSystem:RefreshBattleAreaSpawnPositions(self.BattleAreaID, SpawnPositions)
      local InSpawnTransform = _SP.TypeConversion.NewTransform(self.ParentSubModule.SubModuleConfig.StableGridConfig.Origin, _SP.BaseType.FRotator:new(0, 0, 0))
      BattleAreaSystem:RefreshBattleAreaTransform(self.BattleAreaID, InSpawnTransform)
    end
  end
  local BattleAreaModule = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil ~= BattleAreaModule then
    BattleAreaModule:CreateBattleAreaForDungeon(self.BattleAreaID, -1)
  end
  if #self.AutoFightIDTable > 0 then
    self.CurrentAutoFightID = table.remove(self.AutoFightIDTable, 1)
    local AutoFightTableRow = self.AutoFightTableContent[self.CurrentAutoFightID]
    if nil ~= AutoFightTableRow then
      self.MaxFightCount = AutoFightTableRow.FightCount
    end
  end
  self:ApplyNumberPopPerfMonsterLimit(self:GetNumberPopPerfMonsterCapacity())
  self:BuildDynamicBattleField()
  self:LoadAutoFightBattleFields()
  self:ApplyAutoFightTeam()
  self.WaitingHandle = WaitingList:RegisterWaitingList("AutoFightModule")
end

function s_AFG_AF_AutoFightSystem:OnUnInitialize(WaitingList)
  self:StopNumberPopPerfTargetFollow()
  self:RestoreAutoFightGuideTips()
  if self.NumberPopPerfCharacterSwitchTimer ~= nil then
    self.NumberPopPerfCharacterSwitchTimer:Reset()
    self.NumberPopPerfCharacterSwitchTimer:UnBind()
    self.NumberPopPerfCharacterSwitchTimer = nil
  end
  if nil ~= self.NumberPopPerfTargetTimer then
    self.NumberPopPerfTargetTimer:UnBind()
    self.NumberPopPerfTargetTimer = nil
  end
  self:ApplyNumberPopPerfMonsterLimit(20)
  if nil ~= self.NumberPopPerfCase then
    UE.USPFunctionLibrary.SetCVar_CPP(NUMBER_POP_PERF_CASE_CVAR .. " 20")
  end
  local AdapterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  if nil ~= AdapterSystem then
    AdapterSystem:SetGMAutoOffensiveAssist(false)
    AdapterSystem:SetOffensiveAssistEnabled(false)
    AdapterSystem:SetOffensiveAssistExecuteEnabled(false)
    AdapterSystem:SetOffensiveAssistUltimateEnabled(false)
    AdapterSystem:SetOffensiveAssistSwitchCharacterEnabled(false)
    AdapterSystem:SetDisableOffensiveAssistSwitchCharacterAndUltimate(false)
  end
  local Recorder = self:GetBattleRecorder()
  if nil ~= Recorder then
    Recorder:SetTeamConfigID(0)
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.CPPBattleFieldEventID)
  self.CPPBattleFieldEventID = nil
  _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterEventID)
  self.OnWorldStateEnterEventID = nil
  if nil ~= self.StartFightTimer then
    self.StartFightTimer:UnBind()
    self.StartFightTimer = nil
  end
  if nil ~= self.ExitBattleCleanupDelayTimer then
    self.ExitBattleCleanupDelayTimer:UnBind()
    self.ExitBattleCleanupDelayTimer = nil
  end
  if self.OnTeamRoleCreatedBindID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnTeamRoleCreatedBindID)
    self.OnTeamRoleCreatedBindID = nil
  end
  if self.OnExitBattleFinishBindID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnExitBattleFinishBindID)
    self.OnExitBattleFinishBindID = nil
  end
  self.AutoFightInitialTeamTransform = nil
  self:ToggleBattleReplay(false)
  local BattleAreaModule = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil ~= BattleAreaModule then
    BattleAreaModule:DestroyBattleAreaForDungeon(self.BattleAreaID)
  end
end

function s_AFG_AF_AutoFightSystem:OnClear(WaitingList)
  self:StopNumberPopPerfTargetFollow()
  self:RestoreAutoFightGuideTips()
  if self.NumberPopPerfCharacterSwitchTimer ~= nil then
    self.NumberPopPerfCharacterSwitchTimer:Reset()
    self.NumberPopPerfCharacterSwitchTimer:UnBind()
    self.NumberPopPerfCharacterSwitchTimer = nil
  end
  if nil ~= self.NumberPopPerfTargetTimer then
    self.NumberPopPerfTargetTimer:UnBind()
    self.NumberPopPerfTargetTimer = nil
  end
  self:ApplyNumberPopPerfMonsterLimit(20)
  if nil ~= self.NumberPopPerfCase then
    UE.USPFunctionLibrary.SetCVar_CPP(NUMBER_POP_PERF_CASE_CVAR .. " 20")
  end
  local AdapterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  if nil ~= AdapterSystem then
    AdapterSystem:SetGMAutoOffensiveAssist(false)
    AdapterSystem:SetOffensiveAssistEnabled(false)
    AdapterSystem:SetOffensiveAssistExecuteEnabled(false)
    AdapterSystem:SetOffensiveAssistUltimateEnabled(false)
    AdapterSystem:SetOffensiveAssistSwitchCharacterEnabled(false)
    AdapterSystem:SetDisableOffensiveAssistSwitchCharacterAndUltimate(false)
  end
  local Recorder = self:GetBattleRecorder()
  if nil ~= Recorder then
    Recorder:SetTeamConfigID(0)
  end
  self.CurrentAutoFightID = 0
  self.AutoFightIDTable = {}
  self.AutoFightTableContent = {}
  self.MonsterDefineTableContent = {}
  self.AutoFightInitialTeamTransform = nil
  self.CurrentFightCount = 0
  self.MaxFightCount = 0
  self.StartFightDelayTime = 5.0
  self.bFighting = false
  self.bAutoFightConfigValid = false
  self.AutoFightConfigWarning = nil
  self.ConfigWarningRefreshTime = 0
  self.WaitLoadBattleFields = false
  self.WaitLoadTeam = false
  self.WaitExitBattleFinish = false
  self.WaitExitBattleCleanupDelay = false
  self.PendingApplyAutoFightTeam = false
  self.TeamAssembleReady = false
  if nil ~= self.ExitBattleCleanupDelayTimer then
    self.ExitBattleCleanupDelayTimer:Reset()
  end
  if nil ~= self.BattleTimeLimitTimer then
    self.BattleTimeLimitTimer:UnBind()
    self.BattleTimeLimitTimer = nil
  end
end

function s_AFG_AF_AutoFightSystem:CacheAutoFightInitialTeamTransform()
  if self.AutoFightInitialTeamTransform ~= nil then
    return self.AutoFightInitialTeamTransform
  end
  local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  if nil == RoleManagerSubModule then
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:CacheAutoFightInitialTeamTransform RoleManager is nil.")
    return nil
  end
  local InitialTransform = RoleManagerSubModule:GetCharacterTransform()
  if nil == InitialTransform then
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:CacheAutoFightInitialTeamTransform current character transform is nil.")
    return nil
  end
  self.AutoFightInitialTeamTransform = InitialTransform
  return self.AutoFightInitialTeamTransform
end

function s_AFG_AF_AutoFightSystem:OnCoreTick(DeltaTime)
  self:DrawAutoFightConfigWarning(DeltaTime)
  if self.StartFightTimer ~= nil then
    self.StartFightTimer:TickEvent(DeltaTime)
  end
  if nil ~= self.ExitBattleCleanupDelayTimer then
    self.ExitBattleCleanupDelayTimer:TickEvent(DeltaTime)
  end
  if nil ~= self.BattleTimeLimitTimer then
    self.BattleTimeLimitTimer:TickEvent(DeltaTime)
  end
  if nil ~= self.NumberPopPerfCharacterSwitchTimer then
    self.NumberPopPerfCharacterSwitchTimer:TickEvent(DeltaTime)
  end
  if nil ~= self.NumberPopPerfTargetTimer then
    self.NumberPopPerfTargetTimer:TickEvent(DeltaTime)
  end
  if self.bFighting then
  else
  end
  if self.bNeedEndBattle then
    self.bNeedEndBattle = false
    self:EndAutoFight()
  end
end

function s_AFG_AF_AutoFightSystem:OnNumberPopPerfCharacterSwitchTimerCallback()
  if not self.bFighting or not self:IsNumberPopPerfLevel() then
    return
  end
  local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  if nil == RoleManagerSubModule then
    return
  end
  local CharacterOperator = RoleManagerSubModule:GetSubModuleSystem("CharacterOperatorSystem")
  if nil ~= CharacterOperator then
    if CharacterOperator:GetFunctionState(UE.ERoleFunctionalState.ChangeRole) then
      return
    end
    CharacterOperator:ChangeNextRole(true)
  end
end

function s_AFG_AF_AutoFightSystem:OnBattleFieldEventCallback(EventParam)
  if 0 == EventParam then
    _SP.Logger.Log("s_AFG_AF_AutoFightSystem:OnBattleFieldEventCallback BattleField Config Loaded, Start Build BattleField.")
  elseif 1 == EventParam then
    local NPCEBModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
    if NPCEBModule then
      NPCEBModule:ReleaseManualWaiting_LockInput()
      NPCEBModule:ReleaseManualWaiting_StartBattle(true)
    end
  elseif 2 == EventParam then
    _SP.Logger.Log("s_AFG_AF_AutoFightSystem:OnBattleFieldEventCallback Battle is Finished")
    self.bNeedEndBattle = true
  elseif EventParam >= 255 then
    local assetLoadHandle = EventParam - 255
    if assetLoadHandle == self.CurrentBattleFieldAssetLoadHandle then
      self.WaitLoadBattleFields = false
      self:TryEndWaiting()
      _SP.Logger.Log("s_AFG_AF_AutoFightSystem:OnBattleFieldEventCallback AutoFight Battle Load Finished.")
    end
  end
end

function s_AFG_AF_AutoFightSystem:BuildDynamicBattleField()
  if self.CurrentAutoFightID == nil or self.CurrentAutoFightID <= 0 then
    return
  end
  local battleFieldSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
  if nil == battleFieldSystem then
    return
  end
  local battleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil == battleFieldModule then
    return
  end
  local AutoFightTableRow = self.AutoFightTableContent[self.CurrentAutoFightID]
  if nil == AutoFightTableRow then
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:BuildDynamicBattleField AutoFightTableContent[" .. self.CurrentAutoFightID .. "] is nil")
    return
  end
  local AllWaves = {}
  table.insert(AllWaves, AutoFightTableRow.Wave1)
  table.insert(AllWaves, AutoFightTableRow.Wave2)
  table.insert(AllWaves, AutoFightTableRow.Wave3)
  table.insert(AllWaves, AutoFightTableRow.Wave4)
  table.insert(AllWaves, AutoFightTableRow.Wave5)
  battleFieldModule:ClearBattleFieldConfigData()
  local SpawnDeviceGroupKey = "AutoFightSpawnDevice"
  for i = 1, #AllWaves do
    local SpawnDeviceGroupArray = UE.TArray(UE.FSPSpawnDeviceGroupTableRow())
    local SpawnDeviceGroup = UE.FSPSpawnDeviceGroupTableRow()
    SpawnDeviceGroup.SpawnDeviceGroupKey = SpawnDeviceGroupKey
    SpawnDeviceGroup.WaveIndex = i
    SpawnDeviceGroup.SpawnDeviceID = i
    SpawnDeviceGroup.RoundType = UE.ESPBattleRoundType.e_roundtype_Common
    SpawnDeviceGroup.UseTimes = 0
    local Weights = UE.TArray(UE.FSPBallteMonsterSpawnDeviceWeightItem())
    local MonsterIDs = UE.TArray(UE.FSPMonsterIDStr())
    if nil ~= AllWaves[i] then
      SpawnDeviceGroup.UseTimes = #AllWaves[i]
      if self:IsNumberPopPerfLevel() and 1 == i then
        SpawnDeviceGroup.RoundType = UE.ESPBattleRoundType.e_roundtype_Infinite
        SpawnDeviceGroup.FirstCreateCount = self.NumberPopPerfCase
        SpawnDeviceGroup.SupplementCount = self.NumberPopPerfCase
        SpawnDeviceGroup.UseTimes = 0
      end
      if #AllWaves[i] > 0 then
        for j = 1, #AllWaves[i] do
          local MonsterDefineID = AllWaves[i][j]
          if nil ~= self.MonsterDefineTableContent then
            local MonsterDefineContent = self.MonsterDefineTableContent[MonsterDefineID]
            if nil ~= MonsterDefineContent then
              local MonsterIDStr = UE.FSPMonsterIDStr()
              MonsterIDStr.MonsterLevel = MonsterDefineContent.MonsterLevel
              MonsterIDStr.AttributeScaleID = MonsterDefineContent.AttributeScaleID
              local AffixListArray = UE.TArray(0)
              if nil ~= MonsterDefineContent.AffixList then
                for k = 1, #MonsterDefineContent.AffixList do
                  AffixListArray:Add(MonsterDefineContent.AffixList[k])
                end
              end
              MonsterIDStr.AffixList = AffixListArray
              MonsterIDStr.MonsterID = MonsterDefineContent.Monster
              MonsterIDs:Add(MonsterIDStr)
            end
          end
        end
      end
    end
    battleFieldSystem:AddSpawnDeviceConfig(i, UE.ESPDeviceSpawnRule.Sequence, Weights, MonsterIDs)
    SpawnDeviceGroupArray:Add(SpawnDeviceGroup)
    battleFieldSystem:AddSpawnDeviceGroupConfig(SpawnDeviceGroupKey, i, SpawnDeviceGroupArray)
  end
  local battlefieldsystem_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleFieldSystemTable)
  local BattleFieldConfig = {}
  BattleFieldConfig.ID = self.CurrentAutoFightID
  if nil == AutoFightTableRow.BattleType then
    if nil ~= battlefieldsystem_table and battlefieldsystem_table[self.CurrentAutoFightID] ~= nil then
      BattleFieldConfig.BattleType = battlefieldsystem_table[self.CurrentAutoFightID].BattleType
    else
      BattleFieldConfig.BattleType = _SP.DataManager.DataEnumTypeConfig.BattleTypeEnum.Normal
    end
  else
    BattleFieldConfig.BattleType = AutoFightTableRow.BattleType
  end
  if nil == AutoFightTableRow.BattleSubType then
    if nil ~= battlefieldsystem_table and battlefieldsystem_table[self.CurrentAutoFightID] ~= nil then
      BattleFieldConfig.BattleSubType = battlefieldsystem_table[self.CurrentAutoFightID].BattleSubType
    else
      BattleFieldConfig.BattleSubType = _SP.DataManager.DataEnumTypeConfig.BattleSubTypeEnum.Default
    end
  else
    BattleFieldConfig.BattleSubType = AutoFightTableRow.BattleSubType
  end
  BattleFieldConfig.BattleMode = _SP.DataManager.DataEnumTypeConfig.BattleModeEnum.Default
  if nil == AutoFightTableRow.AITemplate then
    if nil ~= battlefieldsystem_table and battlefieldsystem_table[self.CurrentAutoFightID] ~= nil then
      BattleFieldConfig.AITemplate = battlefieldsystem_table[self.CurrentAutoFightID].AITemplate
    else
      BattleFieldConfig.AITemplate = 1002
    end
  else
    BattleFieldConfig.AITemplate = AutoFightTableRow.AITemplate
  end
  if nil == AutoFightTableRow.AITemplateParamID then
    if nil ~= battlefieldsystem_table and battlefieldsystem_table[self.CurrentAutoFightID] ~= nil then
      BattleFieldConfig.AITemplateParamID = battlefieldsystem_table[self.CurrentAutoFightID].AITemplateParamID
    else
      BattleFieldConfig.AITemplateParamID = 1002
    end
  else
    BattleFieldConfig.AITemplateParamID = 0
  end
  if nil == AutoFightTableRow.DataAssetPath then
    if nil ~= battlefieldsystem_table and battlefieldsystem_table[self.CurrentAutoFightID] ~= nil then
      BattleFieldConfig.DataAssetPath = battlefieldsystem_table[self.CurrentAutoFightID].DataAssetPath
    else
      BattleFieldConfig.DataAssetPath = "/Game/LogicRes/Configs/DataAsset/DA_DefaultBattleFieldConfig.DA_DefaultBattleFieldConfig"
    end
  else
    BattleFieldConfig.DataAssetPath = AutoFightTableRow.DataAssetPath
  end
  if nil == AutoFightTableRow.WaveRule then
    if nil ~= battlefieldsystem_table and battlefieldsystem_table[self.CurrentAutoFightID] ~= nil then
      BattleFieldConfig.WaveRule = battlefieldsystem_table[self.CurrentAutoFightID].WaveRule
    else
      BattleFieldConfig.WaveRule = _SP.DataManager.DataEnumTypeConfig.BattleLevelWaveRuleEnum.ByRound
    end
  else
    BattleFieldConfig.WaveRule = AutoFightTableRow.WaveRule
  end
  BattleFieldConfig.SpawnDeviceGroupKey = SpawnDeviceGroupKey
  BattleFieldConfig.GroupAI = 0
  BattleFieldConfig.TODIntense = 0
  BattleFieldConfig.BattleAudio = 0
  BattleFieldConfig.SpecialID = 0
  BattleFieldConfig.AffixIDList = {}
  BattleFieldConfig.AttributeScaleID = -1
  BattleFieldConfig.MonsterLevelID = -1
  BattleFieldConfig.DistrictLevelEnabled = 0
  BattleFieldConfig.DisableModernMode = false
  battleFieldModule:AddBattleFieldConfigData(self.CurrentAutoFightID, BattleFieldConfig)
end

function s_AFG_AF_AutoFightSystem:LoadAutoFightBattleFields()
  if self.CurrentAutoFightID == nil or self.CurrentAutoFightID <= 0 then
    return
  end
  local battleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil == battleFieldModule then
    return
  end
  local AutoFightTableRow = self.AutoFightTableContent[self.CurrentAutoFightID]
  if nil == AutoFightTableRow then
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:LoadAutoFightBattleFields AutoFightTableRow[" .. self.CurrentAutoFightID .. "] is nil")
    return
  end
  self.WaitLoadBattleFields = true
  local AllWaves = {}
  table.insert(AllWaves, AutoFightTableRow.Wave1)
  table.insert(AllWaves, AutoFightTableRow.Wave2)
  table.insert(AllWaves, AutoFightTableRow.Wave3)
  table.insert(AllWaves, AutoFightTableRow.Wave4)
  table.insert(AllWaves, AutoFightTableRow.Wave5)
  local PreSpawnMonsterIDs = UE.TArray(0)
  for i = 1, 5 do
    if nil ~= AllWaves[i] and #AllWaves[i] > 0 then
      for j = 1, #AllWaves[i] do
        local MonsterDefineID = AllWaves[i][j]
        local MonsterDefineContent = self.MonsterDefineTableContent[MonsterDefineID]
        if nil ~= MonsterDefineContent and nil ~= MonsterDefineContent.Monster and type(MonsterDefineContent.Monster) == "number" then
          PreSpawnMonsterIDs:Add(MonsterDefineContent.Monster)
        end
      end
    end
  end
  self.CurrentBattleFieldAssetLoadHandle = battleFieldModule:LoadBattleFieldAssets(self.CurrentAutoFightID, false, PreSpawnMonsterIDs, "AutoFight")
end

function s_AFG_AF_AutoFightSystem:StartAutoFight()
  if not self.bAutoFightConfigValid then
    return
  end
  self.CurrentFightCount = self.CurrentFightCount + 1
  self:ClearAutoFightTeamDieState()
  local AdapterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  if nil ~= AdapterSystem then
    AdapterSystem:SetEnableAdaptiveDifficultySuggestPopups(false)
    AdapterSystem:SetGMAutoOffensiveAssist(true)
    AdapterSystem:SetDefenseAssistEnabled(false)
    AdapterSystem:SetOffensiveAssistEnabled(true)
    AdapterSystem:SetOffensiveAssistExecuteEnabled(true)
    AdapterSystem:SetOffensiveAssistUltimateEnabled(true)
    AdapterSystem:SetOffensiveAssistSwitchCharacterEnabled(true)
    AdapterSystem:SetDisableOffensiveAssistSwitchCharacterAndUltimate(false)
  end
  local RoleManagerSubModule = self.ParentSubModule:GetOtherSubModule("RoleManager")
  if nil ~= RoleManagerSubModule then
    local CharacterOperatorSystem = RoleManagerSubModule:GetSubModuleSystem("CharacterOperatorSystem")
    if nil ~= CharacterOperatorSystem then
      CharacterOperatorSystem:RefreshBattleAttributesToCharacters()
      CharacterOperatorSystem:InitCharacterAffix()
    end
  end
  local NPCEBModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEBModule then
    local BattleOverrideParam = {
      BattleAssetLoadHandle = self.CurrentBattleFieldAssetLoadHandle,
      BattleAreaID = self.BattleAreaID,
      BattleFieldID = self.CurrentAutoFightID
    }
    if self:IsNumberPopPerfLevel() then
      local MonsterAttributeRateMap = UE.TMap(0, 0)
      MonsterAttributeRateMap:Add(UE.ESPAttributeType.MAXHP, NUMBER_POP_PERF_MONSTER_HP_RATE)
      BattleOverrideParam.MonsterAttributeRateMap = MonsterAttributeRateMap
    end
    NPCEBModule:StartBattleManual(BattleOverrideParam, true, false)
  end
  local AutoFightTableRow = self.AutoFightTableContent[self.CurrentAutoFightID]
  if nil ~= AutoFightTableRow and nil ~= AutoFightTableRow.BattleTime and AutoFightTableRow.BattleTime > 0 then
    self.BattleTimeLimitTimer:Start(false, AutoFightTableRow.BattleTime)
  end
  if self:IsNumberPopPerfLevel() and nil ~= self.NumberPopPerfCharacterSwitchTimer then
    self.NumberPopPerfCharacterSwitchTimer:Reset()
    self.NumberPopPerfCharacterSwitchTimer:Start(true, NUMBER_POP_PERF_CHARACTER_SWITCH_INTERVAL)
  end
  if self:IsNumberPopPerfLevel() and nil ~= self.NumberPopPerfTargetTimer then
    self.NumberPopPerfTargetTimer:Reset()
    self.NumberPopPerfTargetTimer:Start(true, NUMBER_POP_PERF_TARGET_UPDATE_INTERVAL)
  end
  self.bFighting = true
  self.bNeedEndBattle = false
  _SP.Logger.Log("s_AFG_AF_AutoFightSystem Start Round " .. self.CurrentFightCount .. ".")
end

function s_AFG_AF_AutoFightSystem:EndAutoFight()
  self:StopNumberPopPerfTargetFollow()
  if self.NumberPopPerfCharacterSwitchTimer ~= nil then
    self.NumberPopPerfCharacterSwitchTimer:Reset()
  end
  local battleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  if nil ~= battleFieldModule then
    battleFieldModule:EndCurrentBattle()
  end
  local NPCEnterBattle = self:GetOtherSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattle then
    if self.OnExitBattleFinishBindID then
      _SP.CppEventCenter:UnRegisterCppEvent(self.OnExitBattleFinishBindID)
      self.OnExitBattleFinishBindID = nil
    end
    self.WaitExitBattleFinish = true
    self.OnExitBattleFinishBindID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerStateFinish, self, self.OnAfterExitBattleDone)
    NPCEnterBattle:ForceExitBattleRole()
  else
    self.WaitExitBattleFinish = false
  end
  if nil ~= self.StartFightTimer and self.CurrentFightCount >= self.MaxFightCount then
    if #self.AutoFightIDTable > 0 then
      self.CurrentAutoFightID = table.remove(self.AutoFightIDTable, 1)
      local AutoFightTableRow = self.AutoFightTableContent[self.CurrentAutoFightID]
      if nil ~= AutoFightTableRow then
        self.MaxFightCount = AutoFightTableRow.FightCount
      end
      self.CurrentFightCount = 0
      self:BuildDynamicBattleField()
      self:LoadAutoFightBattleFields()
    else
      self.StartFightTimer:UnBind()
      self.StartFightTimer = nil
    end
  end
  local AdapterSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAdaptiveDifficultySystem.StaticClass())
  if nil ~= AdapterSystem then
    AdapterSystem:SetGMAutoOffensiveAssist(false)
    AdapterSystem:SetOffensiveAssistEnabled(false)
    AdapterSystem:SetOffensiveAssistExecuteEnabled(false)
    AdapterSystem:SetOffensiveAssistUltimateEnabled(false)
    AdapterSystem:SetOffensiveAssistSwitchCharacterEnabled(false)
    AdapterSystem:SetDisableOffensiveAssistSwitchCharacterAndUltimate(false)
  end
  if nil ~= self.StartFightTimer then
    self.PendingApplyAutoFightTeam = true
    if self.WaitExitBattleFinish == false then
      self:StartExitBattleCleanupDelay()
    end
  end
  self.bFighting = false
  _SP.Logger.Log("s_AFG_AF_AutoFightSystem End Round " .. self.CurrentFightCount .. ".")
end

function s_AFG_AF_AutoFightSystem:OnStartFightTimerCallback()
  if self.WaitLoadBattleFields or self.WaitLoadTeam or self.WaitExitBattleFinish or self.WaitExitBattleCleanupDelay or self.PendingApplyAutoFightTeam or self.TeamAssembleReady then
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:OnStartFightTimerCallback skip start, auto fight is still waiting.")
    self:TryEndWaiting()
    return
  end
  self:StartAutoFight()
end

function s_AFG_AF_AutoFightSystem:ClearAutoFightTeamDieState()
  local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManagerSubModule and nil ~= RoleManagerSubModule.TryTeamDie then
    RoleManagerSubModule:TryTeamDie(false)
  end
  local WorldStateSystem = _SP.WorldStateSystem
  if nil == WorldStateSystem then
    return
  end
  local bInDieState = false
  if nil ~= WorldStateSystem.GetCurrentWorldState then
    bInDieState = WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Die
  end
  if not bInDieState and nil ~= WorldStateSystem.IsContainsTargetState then
    bInDieState = WorldStateSystem:IsContainsTargetState(UE.EWorldState.EWS_Die)
  end
  if bInDieState and nil ~= WorldStateSystem.OnDieEnd then
    WorldStateSystem:OnDieEnd()
  end
end

function s_AFG_AF_AutoFightSystem:OnWorldStateEnter(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Die and self.bFighting then
    self:ClearAutoFightTeamDieState()
    local battleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= battleFieldModule then
      battleFieldModule:DebugSetDungeonBattleTime(-2)
      battleFieldModule:FinishCurrentBattle()
    end
  end
end

function s_AFG_AF_AutoFightSystem:ApplyAutoFightTeam()
  self.WaitLoadTeam = false
  self.TeamAssembleReady = false
  if _SP.NetWork:IsNetMode() then
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:ApplyAutoFightTeam only supports single player mode.")
    return nil
  end
  if self.CurrentAutoFightID == nil or self.CurrentAutoFightID <= 0 then
    return
  end
  local InitialTeamTransform = self:CacheAutoFightInitialTeamTransform()
  local AutoFightTableRow = self.AutoFightTableContent[self.CurrentAutoFightID]
  if nil == AutoFightTableRow then
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:ApplyAutoFightTeam AutoFightTableContent[" .. self.CurrentAutoFightID .. "] is nil")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:ApplyAutoFightTeam PlayerDetailDataModule is nil.")
    return nil
  end
  local TeamDataSystem = PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  local AutoFightTeamSystem = PlayerDetailDataModule:GetSubModuleSystem("AutoFightTeam")
  if nil == TeamDataSystem or nil == AutoFightTeamSystem then
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:ApplyAutoFightTeam TeamData or AutoFightTeam is nil.")
    return nil
  end
  local TeamIndex = TeamDataSystem:GetCurrentTeamID()
  if nil == TeamIndex or TeamIndex <= 0 then
    TeamIndex = 1
  end
  AutoFightTeamSystem:ClearAll()
  local AutoFightCharacterList = AutoFightTeamSystem:AssembleTeamByID(AutoFightTableRow.TeamID, AUTO_FIGHT_TEAM_START_INST_ID)
  if nil == AutoFightCharacterList or #AutoFightCharacterList <= 0 then
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:ApplyAutoFightTeam assemble team failed, team_id = " .. tostring(AutoFightTableRow.TeamID))
    return nil
  end
  local MaxTeamMember = TeamDataSystem.MaxTeamMember or 4
  if nil ~= TeamDataSystem.Debug_SetLocalTeamCharacterNum then
    TeamDataSystem:Debug_SetLocalTeamCharacterNum(MaxTeamMember)
  end
  local AutoFightInstIDList = {}
  for i = 1, MaxTeamMember do
    local CharacterData = AutoFightCharacterList[i]
    AutoFightInstIDList[i] = nil ~= CharacterData and CharacterData.inst_id or 0
  end
  if self.OnTeamRoleCreatedBindID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnTeamRoleCreatedBindID)
    self.OnTeamRoleCreatedBindID = nil
  end
  local Result = TeamDataSystem:SetTeamCharacterIDList(TeamIndex, AutoFightInstIDList)
  if not Result then
    self.WaitLoadTeam = false
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:ApplyAutoFightTeam set team failed, team_id = " .. tostring(AutoFightTableRow.TeamID))
    return nil
  end
  local Recorder = self:GetBattleRecorder()
  if nil ~= Recorder then
    Recorder:SetTeamConfigID(AutoFightTableRow.TeamID)
  else
    _SP.Logger.LogWarn("s_AFG_AF_AutoFightSystem:ApplyAutoFightTeam Recorder is nil, team_config_id injection skipped")
  end
  TeamDataSystem:ForceStartAssembleCharactersFromLua(InitialTeamTransform)
  self.OnTeamRoleCreatedBindID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerStateFinish, self, self.OnAfterTeamAssembleDone)
  self.WaitLoadTeam = true
end

function s_AFG_AF_AutoFightSystem:OnAfterTeamAssembleDone(StateType)
  if StateType ~= UE.ESPRoleState.TeamUp then
    return
  end
  if not self.WaitLoadTeam then
    return
  end
  if self.OnTeamRoleCreatedBindID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnTeamRoleCreatedBindID)
    self.OnTeamRoleCreatedBindID = nil
  end
  _SP.Logger.Log("s_AFG_AF_AutoFightSystem:OnAfterTeamAssembleDone team assembly completed.")
  self.WaitLoadTeam = false
  self.TeamAssembleReady = true
  self:TryApplyAutoFightBattleReady()
end

function s_AFG_AF_AutoFightSystem:OnAfterExitBattleDone(StateType)
  if StateType ~= UE.ESPRoleState.Battle then
    return
  end
  if self.OnExitBattleFinishBindID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.OnExitBattleFinishBindID)
    self.OnExitBattleFinishBindID = nil
  end
  _SP.Logger.Log("s_AFG_AF_AutoFightSystem:OnAfterExitBattleDone exit battle completed.")
  self.WaitExitBattleFinish = false
  self:StartExitBattleCleanupDelay()
end

function s_AFG_AF_AutoFightSystem:StartExitBattleCleanupDelay()
  if self.WaitExitBattleCleanupDelay then
    return
  end
  self.WaitExitBattleCleanupDelay = true
  if self.ExitBattleCleanupDelayTimer ~= nil then
    self.ExitBattleCleanupDelayTimer:Reset()
    self.ExitBattleCleanupDelayTimer:Start(false, self.ExitBattleCleanupDelayTime)
  else
    self:OnExitBattleCleanupDelayTimerCallback()
  end
end

function s_AFG_AF_AutoFightSystem:OnExitBattleCleanupDelayTimerCallback()
  _SP.Logger.Log("s_AFG_AF_AutoFightSystem:OnExitBattleCleanupDelayTimerCallback exit battle cleanup delay completed.")
  self.WaitExitBattleCleanupDelay = false
  if self.PendingApplyAutoFightTeam then
    self.PendingApplyAutoFightTeam = false
    self:ApplyAutoFightTeam()
    return
  end
  self:TryApplyAutoFightBattleReady()
end

function s_AFG_AF_AutoFightSystem:TryApplyAutoFightBattleReady()
  if self.WaitExitBattleFinish or self.WaitExitBattleCleanupDelay or self.PendingApplyAutoFightTeam or not self.TeamAssembleReady then
    return
  end
  local RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  if nil ~= RoleManagerSubModule then
    local CharacterOperator = RoleManagerSubModule:GetSubModuleSystem("CharacterOperatorSystem")
    if nil ~= CharacterOperator then
      _SP.Logger.Log("s_AFG_AF_AutoFightSystem:TryApplyAutoFightBattleReady refresh battle attributes.")
      CharacterOperator:RefreshBattleAttributesToCharacters()
      CharacterOperator:InitCharacterAffix()
      CharacterOperator:ForceChangeCharacter(1, true)
    end
  end
  self.TeamAssembleReady = false
  self:TryEndWaiting()
end

function s_AFG_AF_AutoFightSystem:TryEndWaiting()
  if not self.bAutoFightConfigValid then
    return
  end
  if self.WaitLoadBattleFields == false and false == self.WaitLoadTeam and false == self.WaitExitBattleFinish and false == self.WaitExitBattleCleanupDelay and false == self.PendingApplyAutoFightTeam and false == self.TeamAssembleReady then
    if self.WaitingHandle ~= nil then
      self.WaitingHandle:OnWaitingOver()
    end
    self.WaitingHandle = nil
    if nil == self.StartFightTimer then
      _SP.Logger.Log("s_AFG_AF_AutoFightSystem:StartFightTimer is nil.")
      return
    end
    if nil == self.StartFightTimer:IsStart() or false == self.StartFightTimer:IsStart() then
      self.StartFightTimer:Start(false, self.StartFightDelayTime)
    end
  end
end

function s_AFG_AF_AutoFightSystem:GetBattleRecorder()
  local SystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == SystemManager then
    return nil
  end
  return SystemManager:GetGameSystem(UE.USPBattleRecorder.StaticClass())
end

function s_AFG_AF_AutoFightSystem:ToggleBattleReplay(Enable)
  local Recorder = self:GetBattleRecorder()
  if Enable then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.Enabled 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.WriteOnEnd 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.FlushInterval 15")
    if Recorder then
      local SessionStamp = os.date("%Y%m%d_%H%M%S")
      Recorder:SetReplaySessionDir("Session_" .. SessionStamp)
    end
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.Enabled 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.WriteOnEnd 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.FlushInterval 0")
    if Recorder then
      Recorder:SetReplaySessionDir("")
    end
  end
end

function s_AFG_AF_AutoFightSystem:OnBattleTimeLimitTimerCallback()
  if self.bFighting then
    self:ClearAutoFightTeamDieState()
    local battleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= battleFieldModule then
      battleFieldModule:DebugSetDungeonBattleTime(-1)
      battleFieldModule:FinishCurrentBattle()
    end
  end
end

return s_AFG_AF_AutoFightSystem

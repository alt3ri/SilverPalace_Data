local BattleTestHandler_Dun_Crematorium01_PV1_0 = _SP.MakeClass("Module/MainModule_CommonBattleTest/BattleTestHandler/BattleTestHandler_Base")
local COMMON_BATTLE_TEST_DEBUG_PANEL_NAME = "Dun_Crematorium01_PV1_0"
local ENTER_LEVEL_SCENARIO_ID = 20059
local MONSTER_DIED_SCENARIO_ID = 20096
local CREMATORIUM_BOSS_ID = 83003
local MONSTER_LIST_BATTLE_FIELD_ID = 22222
local PRELOAD_SCENARIO_IDS = {ENTER_LEVEL_SCENARIO_ID, MONSTER_DIED_SCENARIO_ID}

function BattleTestHandler_Dun_Crematorium01_PV1_0:OnConstruct()
  self.CustomEnterBattle = true
  self.ScenarioSystem = nil
  self.BattleMonsterSubModule = nil
  self.BattleMonsterDiedHandle = nil
  self.ScenarioPlayOverHandle = nil
  self.CurrentManagedScenarioID = nil
  self.bWaitingToStartBattleField = false
  self.MonsterBattleStartHandle = nil
  self.PendingMonsterSpawnCommand = nil
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:OnInitialize(WaitingList)
  local ScenarioSubModule = self:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioSubModule then
    self.ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
  end
  if nil ~= self.ScenarioSystem then
    self.ScenarioPlayOverHandle = self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:Register(self, self.OnScenarioPlayOver)
    for _, ScenarioID in ipairs(PRELOAD_SCENARIO_IDS) do
      self.ScenarioSystem:PrepareAssets({ScenarioInstanceID = ScenarioID, bPrepareCPPAssets = true})
    end
  end
  self.BattleMonsterSubModule = self:GetOtherSubModule("BattleMonsterSubModule")
  if nil ~= self.BattleMonsterSubModule then
    self.BattleMonsterDiedHandle = self.BattleMonsterSubModule:RegisterOnBattleMonsterDied(self, self.OnBattleMonsterDied)
  end
  self:RegisterDebugPanel()
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:OnActive(WaitingList)
  if self.GameFlowSystem ~= nil then
    self.GameFlowSystem:DeferConfiguredBattleFieldStart()
  end
  self.bWaitingToStartBattleField = true
  if true ~= self:PlayScenario(ENTER_LEVEL_SCENARIO_ID) then
    self:StartBattle()
  end
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:StartBattle()
  if self.bWaitingToStartBattleField ~= true then
    return
  end
  self.bWaitingToStartBattleField = false
  local MonsterList = self.BattleTestConfig and self.BattleTestConfig.MonsterList
  local MonsterCount = 0
  if nil ~= MonsterList then
    if type(MonsterList) ~= "table" then
      _SP.Logger.LogWarn("BattleTestHandler_Dun_Crematorium01_PV1_0:StartBattle MonsterList must be an array")
      return
    end
    for Index, MonsterID in pairs(MonsterList) do
      if type(Index) ~= "number" or Index < 1 or 0 ~= Index % 1 or type(MonsterID) ~= "number" or MonsterID < 1 or MonsterID > 2147483647 or 0 ~= MonsterID % 1 then
        _SP.Logger.LogWarn(string.format("BattleTestHandler_Dun_Crematorium01_PV1_0:StartBattle invalid MonsterList entry Index=%s MonsterID=%s", tostring(Index), tostring(MonsterID)))
        return
      end
      MonsterCount = MonsterCount + 1
    end
    for Index = 1, MonsterCount do
      if nil == MonsterList[Index] then
        _SP.Logger.LogWarn(string.format("BattleTestHandler_Dun_Crematorium01_PV1_0:StartBattle MonsterList must be continuous, missing Index=%d", Index))
        return
      end
    end
  end
  local NPCEnterBattle = self:GetOtherSubModule("NPCEnterBattle")
  if nil ~= NPCEnterBattle then
    NPCEnterBattle:ForceEnterBattle()
  end
  if nil ~= self.GameFlowSystem then
    local BattleFieldID = tonumber(self.BattleTestConfig and self.BattleTestConfig.BattleFieldID) or 0
    if (BattleFieldID <= 0 or BattleFieldID == MONSTER_LIST_BATTLE_FIELD_ID) and MonsterCount > 0 then
      self:StartMonsterListBattle(MonsterList, MonsterCount)
    else
      self.GameFlowSystem:ResumeConfiguredBattleFieldStart()
    end
  end
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:StartMonsterListBattle(MonsterList, MonsterCount)
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  local NPCDebugSystem = self.GameFlowSystem:GetNPCDebugSystem()
  if nil == BattleFieldModule or nil == NPCDebugSystem then
    _SP.Logger.LogWarn("BattleTestHandler_Dun_Crematorium01_PV1_0:StartMonsterListBattle missing battle system")
    return
  end
  local SpawnPoints, StableGridOrigin, MonsterSpawnGroups = self.GameFlowSystem:GetBattleSpawnPoints(self:GetOtherSubModule("RoleManager"), self.BattleTestConfig)
  if nil == SpawnPoints then
    _SP.Logger.LogWarn("BattleTestHandler_Dun_Crematorium01_PV1_0:StartMonsterListBattle failed to get spawn points")
    return
  end
  local SpawnLocationsByGroup = {}
  for _, SpawnPoint in ipairs(SpawnPoints) do
    local SpawnGroup = SpawnPoint.ActorTag
    SpawnLocationsByGroup[SpawnGroup] = SpawnLocationsByGroup[SpawnGroup] or {}
    table.insert(SpawnLocationsByGroup[SpawnGroup], _SP.TypeConversion.toUEVector(SpawnPoint.Location))
  end
  local NPCIDs = {}
  local BirthPositions = {}
  local SpawnIndicesByGroup = {}
  for Index = 1, MonsterCount do
    local MonsterID = MonsterList[Index]
    local SpawnGroup = MonsterSpawnGroups[Index]
    local SpawnLocations = SpawnLocationsByGroup[SpawnGroup]
    if nil == SpawnLocations or 0 == #SpawnLocations then
      _SP.Logger.LogWarn(string.format("BattleTestHandler_Dun_Crematorium01_PV1_0:StartMonsterListBattle missing spawn locations MonsterID=%s Index=%d SpawnGroup=%s", tostring(MonsterID), Index, tostring(SpawnGroup)))
      return
    end
    local SpawnIndex = SpawnIndicesByGroup[SpawnGroup] or 1
    NPCIDs[Index] = MonsterID
    BirthPositions[Index] = SpawnLocations[SpawnIndex]
    SpawnIndicesByGroup[SpawnGroup] = SpawnIndex % #SpawnLocations + 1
  end
  local CommandInfo = UE.FSPCommandInfo()
  CommandInfo.CommandType = UE.ENPCDebugCommand.SpawnMonster
  CommandInfo.CommandParam.NPCIDs = NPCIDs
  CommandInfo.CommandParam.bSpawnMonsterInstance = true
  CommandInfo.CommandParam.bSetBirthPosition = true
  CommandInfo.CommandParam.BirthPositions = BirthPositions
  self.GameFlowSystem:LoadNPCDebugSystemData()
  NPCDebugSystem:SetStartGroupAI(true)
  if self.BattleTestConfig.bBuildStableGrids ~= false then
    StableGridOrigin = UE.FVector(-174.74, 4876.85, -8333.0)
    self.GameFlowSystem:SetupStableGrid(StableGridOrigin)
  end
  self.PendingMonsterSpawnCommand = CommandInfo
  if true == self.GameFlowSystem.bNPCDebugBattleStarted then
    self:OnMonsterBattleFieldStarted(MONSTER_LIST_BATTLE_FIELD_ID)
    return
  end
  self.MonsterBattleStartHandle = BattleFieldModule:RegisterOnStartBattleField(self, self.OnMonsterBattleFieldStarted)
  if nil == self.MonsterBattleStartHandle then
    self.PendingMonsterSpawnCommand = nil
    _SP.Logger.LogWarn("BattleTestHandler_Dun_Crematorium01_PV1_0:StartMonsterListBattle failed to register battle start delegate")
    return
  end
  self.GameFlowSystem:StartNPCDebugBattleLevel()
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:OnMonsterBattleFieldStarted(BattleFieldID)
  if BattleFieldID ~= MONSTER_LIST_BATTLE_FIELD_ID or self.PendingMonsterSpawnCommand == nil then
    return
  end
  local NPCDebugSystem = self.GameFlowSystem:GetNPCDebugSystem()
  if nil ~= NPCDebugSystem then
    NPCDebugSystem:HandlePlayerInput(self.PendingMonsterSpawnCommand)
  end
  self.PendingMonsterSpawnCommand = nil
  self:ReleaseMonsterBattleStartDelegate()
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:ReleaseMonsterBattleStartDelegate()
  if self.MonsterBattleStartHandle == nil then
    return
  end
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    BattleFieldModule:UnregisterOnStartBattleField(self.MonsterBattleStartHandle)
  end
  self.MonsterBattleStartHandle = nil
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:RegisterDebugPanel()
  local DebugPanel = require("Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel")
  if nil == DebugPanel then
    return
  end
  DebugPanel:AddButton({
    COMMON_BATTLE_TEST_DEBUG_PANEL_NAME,
    "\232\183\179\232\191\135\229\137\167\230\131\133",
    self,
    self.SkipCurrentScenario
  })
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:SkipCurrentScenario()
  if self.ScenarioSystem == nil or nil == self.CurrentManagedScenarioID then
    return
  end
  self.ScenarioSystem:StopPlayers({
    self.CurrentManagedScenarioID
  })
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:PlayScenario(ScenarioID)
  if self.ScenarioSystem == nil or nil ~= self.CurrentManagedScenarioID then
    return false
  end
  if nil == self.ScenarioSystem:GetScenarioType(ScenarioID) or nil == self:GetOtherSubModule("GameplaySystemDispatcher") then
    return false
  end
  local PlayerParams = self.ScenarioSystem:GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {ScenarioID}
  PlayerParams.PlayReason = "BattleTestHandler_Dun_Crematorium01_PV1_0"
  PlayerParams.LuaObj = self
  
  function PlayerParams.LuaCallBack(Handler)
    Handler:OnScenarioPlayOver(ScenarioID)
  end
  
  self.CurrentManagedScenarioID = ScenarioID
  self.ScenarioSystem:ControllerPlay(PlayerParams)
  return true
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:OnScenarioPlayOver(ScenarioID)
  if ScenarioID ~= self.CurrentManagedScenarioID then
    return
  end
  self.CurrentManagedScenarioID = nil
  if ScenarioID == ENTER_LEVEL_SCENARIO_ID then
    self:StartBattle()
  end
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:OnBattleMonsterDied(MonsterUniqueID, InstanceID, ArchetypeID)
  if ArchetypeID ~= CREMATORIUM_BOSS_ID and InstanceID ~= CREMATORIUM_BOSS_ID then
    return
  end
  if self:PlayScenario(MONSTER_DIED_SCENARIO_ID) == true then
    self:ReleaseBattleMonsterDiedDelegate()
  end
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:ReleaseBattleMonsterDiedDelegate()
  if self.BattleMonsterDiedHandle ~= nil and nil ~= self.BattleMonsterSubModule then
    self.BattleMonsterSubModule:UnregisterOnBattleMonsterDied(self.BattleMonsterDiedHandle)
  end
  self.BattleMonsterDiedHandle = nil
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:ReleaseRuntimeResources()
  self.bWaitingToStartBattleField = false
  if self.GameFlowSystem ~= nil then
    self.GameFlowSystem:CancelConfiguredBattleFieldStartDeferred()
  end
  self:ReleaseBattleMonsterDiedDelegate()
  self:ReleaseMonsterBattleStartDelegate()
  self.PendingMonsterSpawnCommand = nil
  if nil ~= self.ScenarioSystem then
    if nil ~= self.ScenarioPlayOverHandle then
      self.ScenarioSystem.MultiCastDelegate_OnScenarioPlayOver:UnRegister(self.ScenarioPlayOverHandle)
    end
    if nil ~= self.CurrentManagedScenarioID then
      self.ScenarioSystem:StopPlayers({
        self.CurrentManagedScenarioID
      })
    end
    for _, ScenarioID in ipairs(PRELOAD_SCENARIO_IDS) do
      self.ScenarioSystem:TryUnloadAssets(ScenarioID)
    end
  end
  self.ScenarioPlayOverHandle = nil
  self.CurrentManagedScenarioID = nil
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:OnClear(WaitingList)
  self:ReleaseRuntimeResources()
end

function BattleTestHandler_Dun_Crematorium01_PV1_0:OnUnInitialize()
  self:ReleaseRuntimeResources()
  self.ScenarioSystem = nil
  self.BattleMonsterSubModule = nil
  self.GameFlowSystem = nil
  self.BattleTestConfig = nil
end

return BattleTestHandler_Dun_Crematorium01_PV1_0

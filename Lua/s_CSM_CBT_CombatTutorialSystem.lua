local s_CSM_CBT_CombatTutorialSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local CombatTutorialModuleConfig = require("Module/CommonSubModule/SubModule_CombatTutorial/SMC_Common_CombatTutorial")
local entity_CombatTutorialGroup_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_CombatTutorial/EntityClass/entity_CombatTutorialGroup")
local entity_CombatTutorialStep_Class = _SP.MakeClass("Module/CommonSubModule/SubModule_CombatTutorial/EntityClass/entity_CombatTutorialStep")
local EVENT_PARAM_CONFIG_LOAD_FINISH = 0
local EVENT_PARAM_BATTLEFIELD_LOAD_FINISH = 255
local INVALID_MONSTER_INST_ID = -1
local COMBAT_TUTORIAL_TABLE = "C_CombatTutorial"
local COMBAT_STEPS_TABLE = "C_CombatSteps"
local ROLE_MANAGER_MODULE_NAME = "RoleManager"
local CHARACTER_OPERATOR_SYSTEM_NAME = "CharacterOperatorSystem"
local BATTLE_COMMON_MODULE_NAME = "BattleCommon"
local BATTLE_FIELD_MODULE_NAME = "BattleFieldModule"
local GAME_FLOW_MODULE_NAME = "CommonBattleTestGameFlow"
local GAME_FLOW_SYSTEM_NAME = "GameFlow"
local EnableAdaptiveDifficultyID = {320008}
local DisableAdaptiveDifficultyID = {
  320001,
  320002,
  320003,
  320004,
  320005,
  320006,
  320007
}
local DEBUG_KEY_STATE = "CBT_State"
local DEBUG_KEY_STEP = "CBT_Step"
local DEBUG_KEY_QUEST = "CBT_Quest"
local DEBUG_TIME_STATE = 10
local DEBUG_TIME_STEP = 5
local DEBUG_COLOR_STATE = UE.FColor(120, 255, 160, 255)
local DEBUG_COLOR_STEP = UE.FColor(255, 200, 90, 255)
local DEBUG_COLOR_QUEST = UE.FColor(128, 255, 255, 255)
local CombatTargetTypeNameMap

local function GetCombatTargetTypeName(TargetType)
  if nil == CombatTargetTypeNameMap then
    CombatTargetTypeNameMap = {}
    local EnumConfig = nil ~= _SP.DataManager and _SP.DataManager.DataEnumTypeConfig or nil
    for Name, Value in pairs(nil ~= EnumConfig and EnumConfig.ECombatTargetType or {}) do
      CombatTargetTypeNameMap[Value] = Name
    end
  end
  return CombatTargetTypeNameMap[TargetType] or "Unknown(" .. tostring(TargetType) .. ")"
end

function s_CSM_CBT_CombatTutorialSystem:OnConstruct(StateWaitingList)
  _SP.Logger.Log("s_CSM_CBT_CombatTutorialSystem:OnConstruct")
  self.CombatTutorialCPPSystem = _SP.GetSPGameSystem(UE.USPCombatTutorialSystem)
  if self.CombatTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:OnConstruct Get USPCombatTutorialSystem failed, check GlobalCppSystemList in CommonDefine.lua")
  end
  self.CPPSystemEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.CombatTutorialSystemEvent, self, self.OnCombatTutorialEventCallback)
  self.OnCombatTutorialAssetLoad = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCombatTutorialEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCombatTutorialTargetFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCombatTargetTypeEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTutorialConfigLoaded = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bConfigLoadRequested = false
  self.bConfigReady = false
  self.bPendingBattleFieldAssetLoad = false
  self.AdaptiveDifficultyPreviousState = nil
  self.AdaptiveDifficultyPendingState = nil
  self.CoreTickHandle = nil
  self.DungeonID = nil
  self.CombatTutorialPreloadMonsters = UE.TArray(0)
  self.PreloadMonsterInstIDSet = {}
  self.TargetMonsterInstID = nil
  self.PreparedFirstStep = nil
  self.TutorialGroupList = {}
  self.CurrentTutorialGroupIndex = nil
  self.bTutorialRunning = false
  self.bDebugDrawSupported = nil
  self.PendingStartGroupID = nil
  self.PendingGroupEnd = nil
  self.bFinishBattleRequestedByTutorial = false
  self.bBlackScreenActive = false
  self.bWaitingForBlackScreenFadeIn = false
  self.BlackScreenElapsed = nil
  self.BlackScreenStep = nil
  self.BlackScreenTransitionID = nil
end

function s_CSM_CBT_CombatTutorialSystem:OnInitialize()
  _SP.Logger.Log("s_CSM_CBT_CombatTutorialSystem:OnInitialize")
  if self.BattleEndHandle == nil then
    self.DungeonModule = self:GetOtherSubModule("DungeonModule")
    if nil ~= self.DungeonModule then
      self.BattleEndHandle = self.DungeonModule:RegisterCharacterTrialBattleEnd(self, self.OnTutorialBattleEnd)
    end
  end
end

function s_CSM_CBT_CombatTutorialSystem:OnClear(WaitingList)
  self:ForceEndBlackScreen()
  self:RestoreAdaptiveDifficulty()
  if self.CombatTutorialCPPSystem ~= nil then
    self.CombatTutorialCPPSystem:DeactivateSystem()
  end
  self:ResetAllTutorialState()
end

function s_CSM_CBT_CombatTutorialSystem:OnUnInitialize()
  _SP.Logger.Log("s_CSM_CBT_CombatTutorialSystem:OnUnInitialize")
  self:DetachCoreTick()
  self:ForceEndBlackScreen()
  self:EndFightGuide()
  self:RestoreAdaptiveDifficulty()
  if self.DungeonModule ~= nil and nil ~= self.BattleEndHandle then
    self.DungeonModule:UnRegisterCharacterTrialBattleEnd(self.BattleEndHandle)
  end
  self.BattleEndHandle = nil
  self.DungeonModule = nil
  if nil ~= self.CPPSystemEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPSystemEventID)
    self.CPPSystemEventID = nil
  end
  if nil ~= self.CombatTutorialCPPSystem then
    self.CombatTutorialCPPSystem:UnLoadCombatTutorialSystemConfigData()
    self.CombatTutorialCPPSystem:DeactivateSystem()
    self.CombatTutorialCPPSystem = nil
  end
  self.CurrentTutorialGroupIndex = nil
  self.TutorialGroupList = {}
  self.CombatTutorialPreloadMonsters = nil
  self.PreloadMonsterInstIDSet = nil
  self.TargetMonsterInstID = nil
  self.bTutorialRunning = false
  self.bDebugDrawSupported = nil
  self.PendingStartGroupID = nil
  self.bConfigReady = false
  self.bConfigLoadRequested = false
  self.bPendingBattleFieldAssetLoad = false
  self.bFinishBattleRequestedByTutorial = false
  if nil ~= self.OnCombatTutorialAssetLoad then
    self.OnCombatTutorialAssetLoad:RemoveAll()
  end
  self.OnCombatTutorialAssetLoad = nil
  self.OnCombatTutorialEvent = nil
  self.OnCombatTargetTypeEvent = nil
  self.OnCombatTutorialTargetFinish = nil
  self.OnTutorialConfigLoaded = nil
end

function s_CSM_CBT_CombatTutorialSystem:OnCombatTutorialEventCallback(EventParam)
  if EventParam == EVENT_PARAM_CONFIG_LOAD_FINISH then
    self:OnConfigLoadFinished()
    return
  end
  if EventParam >= EVENT_PARAM_BATTLEFIELD_LOAD_FINISH then
    local AssetLoadHandle = EventParam - EVENT_PARAM_BATTLEFIELD_LOAD_FINISH
    if self.OnCombatTutorialAssetLoad ~= nil then
      self.OnCombatTutorialAssetLoad:Broadcast(AssetLoadHandle)
    end
    return
  end
  self:OnCombatTargetType(EventParam)
end

function s_CSM_CBT_CombatTutorialSystem:OnCombatTargetType(TargetType)
  if self.bBlackScreenActive then
    return
  end
  if self.CurrentTutorialGroupIndex == nil or nil == self.TutorialGroupList then
    return
  end
  local Group = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  if nil ~= Group then
    Group:OnCombatTargetType(TargetType)
  end
  if nil ~= self.OnCombatTargetTypeEvent then
    self.OnCombatTargetTypeEvent:Broadcast(TargetType)
  end
end

function s_CSM_CBT_CombatTutorialSystem:ResetPlayerPosition()
  if self.CombatTutorialCPPSystem ~= nil then
    self.CombatTutorialCPPSystem:ResetPlayerPosition()
  end
end

function s_CSM_CBT_CombatTutorialSystem:ResetMonsterPosition()
  if self.CombatTutorialCPPSystem ~= nil then
    self.CombatTutorialCPPSystem:ResetMonsterPosition()
  end
end

function s_CSM_CBT_CombatTutorialSystem:SwitchControlledCharacter(TeamIdx)
  if nil == TeamIdx then
    _SP.Logger.LogWarn("s_CSM_CBT_CombatTutorialSystem:SwitchControlledCharacter TeamIdx is nil")
    return
  end
  local RoleManagerModule = self:GetOtherSubModule(ROLE_MANAGER_MODULE_NAME)
  if nil == RoleManagerModule then
    _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:SwitchControlledCharacter RoleManager module is nil, TeamIdx:" .. tostring(TeamIdx))
    return
  end
  local CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem(CHARACTER_OPERATOR_SYSTEM_NAME)
  if nil == CharacterOperatorSystem then
    _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:SwitchControlledCharacter CharacterOperatorSystem is nil, TeamIdx:" .. tostring(TeamIdx))
    return
  end
  local CurrentRoleIndex = CharacterOperatorSystem:GetCurRoleIndex()
  if CurrentRoleIndex == TeamIdx then
    _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:SwitchControlledCharacter already controlled TeamIdx:%d, skip ForceChangeCharacter", TeamIdx)
    return
  end
  _SP.Logger.Log("s_CSM_CBT_CombatTutorialSystem:SwitchControlledCharacter TeamIdx:" .. tostring(TeamIdx) .. " CurrentRoleIndex:" .. tostring(CurrentRoleIndex))
  CharacterOperatorSystem:ForceChangeCharacter(TeamIdx)
end

function s_CSM_CBT_CombatTutorialSystem:RequestConfigLoad()
  if self.bConfigLoadRequested then
    return
  end
  self.bConfigLoadRequested = true
  if self.CombatTutorialCPPSystem == nil then
    self:OnConfigLoadFinished()
    return
  end
  self.CombatTutorialCPPSystem:AsyncLoadCombatTutorialSystemConfigData(CombatTutorialModuleConfig.Config.SystemConfigPath)
end

function s_CSM_CBT_CombatTutorialSystem:OnConfigLoadFinished()
  self.bConfigReady = self.CombatTutorialCPPSystem ~= nil
  _SP.Logger.Log("s_CSM_CBT_CombatTutorialSystem:OnConfigLoadFinished bConfigReady:" .. tostring(self.bConfigReady))
  if nil ~= self.OnTutorialConfigLoaded then
    self.OnTutorialConfigLoaded:Broadcast()
  end
  if self.bPendingBattleFieldAssetLoad then
    self.bPendingBattleFieldAssetLoad = false
    self:LoadBattleFieldAssets(self.DungeonID)
  end
end

function s_CSM_CBT_CombatTutorialSystem:IsConfigReady()
  return self.bConfigReady == true
end

function s_CSM_CBT_CombatTutorialSystem:RegisterOnTutorialConfigLoaded(luaobj, callback)
  if self.bConfigReady then
    if nil ~= callback then
      callback(luaobj)
    end
    return nil
  end
  return self.OnTutorialConfigLoaded:Register(luaobj, callback)
end

function s_CSM_CBT_CombatTutorialSystem:UnregisterOnTutorialConfigLoaded(bindID)
  if nil ~= bindID and nil ~= self.OnTutorialConfigLoaded then
    self.OnTutorialConfigLoaded:UnRegister(bindID)
  end
end

function s_CSM_CBT_CombatTutorialSystem:HasCombatTutorialConfig(dungeonID)
  local CombatTutorialTable = self:GetCombatTutorialTable()
  return nil ~= CombatTutorialTable and nil ~= dungeonID and dungeonID > 0 and nil ~= CombatTutorialTable[dungeonID]
end

function s_CSM_CBT_CombatTutorialSystem:LoadCombatTutorialByDungeonID(dungeonID, luaobj, callback)
  _SP.Logger.Log("s_CSM_CBT_CombatTutorialSystem:LoadCombatTutorialByDungeonID dungeonID:" .. tostring(dungeonID))
  self.DungeonID = dungeonID
  self:RequestConfigLoad()
  if not self:BuildTutorialGroups(dungeonID) then
    return nil
  end
  if nil == luaobj or nil == callback then
    return nil
  end
  local handle = self.OnCombatTutorialAssetLoad:Register(luaobj, callback)
  if self.bConfigReady then
    self:LoadBattleFieldAssets(self.DungeonID)
  else
    self.bPendingBattleFieldAssetLoad = true
  end
  return handle
end

function s_CSM_CBT_CombatTutorialSystem:LoadBattleFieldAssets(dungeonID)
  if self.CombatTutorialCPPSystem == nil then
    _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:LoadBattleFieldAssets C++ system is nil, cannot preload the battle assets")
    return
  end
  self.CombatTutorialCPPSystem:LoadCombatBattleFieldAssets(dungeonID, self.CombatTutorialPreloadMonsters)
end

function s_CSM_CBT_CombatTutorialSystem:ReleaseCombatTutorialLoadHandle(handle)
  if nil ~= handle and nil ~= self.OnCombatTutorialAssetLoad then
    self.OnCombatTutorialAssetLoad:UnRegister(handle)
  end
end

function s_CSM_CBT_CombatTutorialSystem:ReloadCombatTutorialConfig(cbReloadComplete)
  if self.DungeonID == nil then
    _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:ReloadCombatTutorialConfig DungeonID is nil, call LoadCombatTutorialByDungeonID first")
    if nil ~= cbReloadComplete then
      cbReloadComplete(false)
    end
    return false
  end
  local DungeonID = self.DungeonID
  local LoadedCount = 0
  local TotalCount = 2
  
  local function OnSingleTableLoaded(_, TableName, bSucceed)
    if not bSucceed then
      _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:ReloadCombatTutorialConfig table load failed:" .. tostring(TableName))
      if nil ~= cbReloadComplete then
        cbReloadComplete(false)
      end
      return
    end
    LoadedCount = LoadedCount + 1
    if LoadedCount < TotalCount then
      return
    end
    _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:ReloadCombatTutorialConfig config tables reloaded, dungeonID:%s", tostring(DungeonID))
    if not self:BuildTutorialGroups(DungeonID) then
      if nil ~= cbReloadComplete then
        cbReloadComplete(false)
      end
      return
    end
    if self:IsBattleRunning() then
      self:StartCombatTutorial()
    else
      self:ResetAllTutorialState()
      _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:ReloadCombatTutorialConfig no battle is running, only rebuilt the config and cleared the progress")
    end
    if nil ~= cbReloadComplete then
      cbReloadComplete(true)
    end
  end
  
  _SP.DataManager:UnLoadTable(COMBAT_TUTORIAL_TABLE)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType[COMBAT_TUTORIAL_TABLE], self, OnSingleTableLoaded)
  _SP.DataManager:UnLoadTable(COMBAT_STEPS_TABLE)
  _SP.DataManager:LoadTable(_SP.DataManager.DBConfig.TableType[COMBAT_STEPS_TABLE], self, OnSingleTableLoaded)
  return true
end

function s_CSM_CBT_CombatTutorialSystem:GetCombatTutorialTable()
  return _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[COMBAT_TUTORIAL_TABLE])
end

function s_CSM_CBT_CombatTutorialSystem:GetCombatStepTable()
  return _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[COMBAT_STEPS_TABLE])
end

function s_CSM_CBT_CombatTutorialSystem:BuildTutorialGroups(dungeonID)
  local CombatTutorialTable = self:GetCombatTutorialTable()
  if nil == CombatTutorialTable then
    _SP.Logger.LogCfgError(COMBAT_TUTORIAL_TABLE, nil, nil, "s_CSM_CBT_CombatTutorialSystem:BuildTutorialGroups GetTable returned nil")
    return false
  end
  local DungeonRow = nil ~= dungeonID and CombatTutorialTable[dungeonID] or nil
  if nil == DungeonRow then
    _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:BuildTutorialGroups no combat tutorial config for this dungeon, dungeonID:" .. tostring(dungeonID))
    return false
  end
  local CombatStepTable = self:GetCombatStepTable()
  if nil == CombatStepTable then
    _SP.Logger.LogCfgError(COMBAT_STEPS_TABLE, nil, nil, "s_CSM_CBT_CombatTutorialSystem:BuildTutorialGroups GetTable returned nil")
    return false
  end
  local GroupNames = DungeonRow.CombatGroupName
  if nil == GroupNames or 0 == #GroupNames then
    _SP.Logger.LogCfgError(COMBAT_TUTORIAL_TABLE, dungeonID, "CombatGroupName", "s_CSM_CBT_CombatTutorialSystem:BuildTutorialGroups CombatGroupName is empty")
    return false
  end
  self.TutorialGroupList = {}
  self.CombatTutorialPreloadMonsters = UE.TArray(0)
  self.PreloadMonsterInstIDSet = {}
  self.TargetMonsterInstID = nil
  local GroupIDs = {}
  local GroupIDSeen = {}
  for i = 1, #GroupNames do
    local GroupID = tonumber(GroupNames[i])
    if nil == GroupID or GroupID <= 0 then
      _SP.Logger.LogCfgError(COMBAT_TUTORIAL_TABLE, dungeonID, "CombatGroupName", string.format("s_CSM_CBT_CombatTutorialSystem:BuildTutorialGroups entry %d is not a valid tutorial group ID: %s", i, tostring(GroupNames[i])))
    elseif GroupIDSeen[GroupID] then
      _SP.Logger.LogCfgError(COMBAT_TUTORIAL_TABLE, dungeonID, "CombatGroupName", string.format("s_CSM_CBT_CombatTutorialSystem:BuildTutorialGroups tutorial group %d is configured more than once in CombatGroupName, duplicate ignored", GroupID))
    else
      GroupIDSeen[GroupID] = true
      table.insert(GroupIDs, GroupID)
    end
  end
  table.sort(GroupIDs)
  for _, GroupID in ipairs(GroupIDs) do
    local StepList, AllStepList = self:BuildStepList(CombatStepTable, GroupID)
    if 0 == #AllStepList then
      _SP.Logger.LogCfgError(COMBAT_STEPS_TABLE, GroupID, "GuideGroupID", "s_CSM_CBT_CombatTutorialSystem:BuildTutorialGroups this tutorial group has no usable step (rows carrying only an ID are skipped)")
    else
      local Group = entity_CombatTutorialGroup_Class:New()
      Group:InitWithConfig(GroupID, StepList, self)
      Group.TutorialGroupIndex = #self.TutorialGroupList + 1
      table.insert(self.TutorialGroupList, Group)
      self:CollectTargetMonsterInstID(AllStepList, GroupID)
    end
  end
  if 0 == #self.TutorialGroupList then
    _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:BuildTutorialGroups no tutorial group could be resolved, dungeonID:" .. tostring(dungeonID))
    return false
  end
  self.TargetMonsterInstID = self:GetFirstTargetMonsterInstID(1)
  _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:BuildTutorialGroups dungeonID:%s GroupCount:%d PreloadMonsterCount:%d FirstTargetMonsterInstID:%s", tostring(dungeonID), #self.TutorialGroupList, self.CombatTutorialPreloadMonsters:Length(), tostring(self.TargetMonsterInstID))
  return true
end

local function GetStepSortKey(Step)
  local id = Step.NextTargetID
  if nil == id or 0 == id then
    return math.huge
  end
  return id
end

function s_CSM_CBT_CombatTutorialSystem:BuildStepList(CombatStepTable, GroupID)
  local Steps = {}
  for StepID, StepCfg in pairs(CombatStepTable) do
    if StepCfg.GuideGroupID == GroupID then
      if StepCfg.TargetType == nil then
        _SP.Logger.LogFormat(COMBAT_STEPS_TABLE, StepID, "TargetType", string.format("Tutorial group %d has a row carrying only an ID, skipped", GroupID))
      else
        local Step = entity_CombatTutorialStep_Class:New()
        Step:InitWithConfig(StepID, StepCfg, self)
        table.insert(Steps, Step)
      end
    end
  end
  table.sort(Steps, function(A, B)
    local KeyA, KeyB = GetStepSortKey(A), GetStepSortKey(B)
    if KeyA ~= KeyB then
      return KeyA < KeyB
    end
    return A.TutorialStepID < B.TutorialStepID
  end)
  local ChainSteps, UnreachableSteps = self:ResolveStepChain(Steps, GroupID)
  self:ValidateStepChain(Steps, GroupID, ChainSteps, UnreachableSteps)
  if nil == ChainSteps then
    return Steps, Steps
  end
  return ChainSteps, Steps
end

function s_CSM_CBT_CombatTutorialSystem:ResolveStepChain(Steps, GroupID)
  local StepByID = {}
  for _, Step in ipairs(Steps) do
    StepByID[Step.TutorialStepID] = Step
  end
  local ReferencedSteps = {}
  for _, Step in ipairs(Steps) do
    if not Step:IsGroupTerminator() then
      local NextStep = StepByID[Step.NextTargetID]
      if nil == NextStep then
        return nil, nil
      end
      ReferencedSteps[NextStep] = true
    end
  end
  local HeadStep
  for _, Step in ipairs(Steps) do
    if not ReferencedSteps[Step] and (nil == HeadStep or Step.TutorialStepID < HeadStep.TutorialStepID) then
      HeadStep = Step
    end
  end
  if nil == HeadStep then
    _SP.Logger.LogCfgError(COMBAT_STEPS_TABLE, GroupID, "NextTargetID", string.format("NextTargetID of tutorial group %d forms a closed cycle, no head step found, falling back to ascending NextTargetID order", GroupID))
    return nil, nil
  end
  local ChainSteps = {}
  local VisitedSteps = {}
  local CurrentStep = HeadStep
  while nil ~= CurrentStep do
    if VisitedSteps[CurrentStep] then
      _SP.Logger.LogCfgError(COMBAT_STEPS_TABLE, CurrentStep.TutorialStepID, "NextTargetID", string.format("NextTargetID of tutorial group %d forms a cycle at step %d, falling back to ascending NextTargetID order", GroupID, CurrentStep.TutorialStepID))
      return nil, nil
    end
    VisitedSteps[CurrentStep] = true
    table.insert(ChainSteps, CurrentStep)
    if CurrentStep:IsGroupTerminator() then
      break
    end
    CurrentStep = StepByID[CurrentStep.NextTargetID]
  end
  local UnreachableSteps = {}
  for _, Step in ipairs(Steps) do
    if not VisitedSteps[Step] then
      table.insert(UnreachableSteps, Step)
    end
  end
  return ChainSteps, UnreachableSteps
end

function s_CSM_CBT_CombatTutorialSystem:ValidateStepChain(Steps, GroupID, ChainSteps, UnreachableSteps)
  local TerminatorCount = 0
  for _, Step in ipairs(Steps) do
    if Step:IsGroupTerminator() then
      TerminatorCount = TerminatorCount + 1
    end
  end
  if 0 == TerminatorCount then
    _SP.Logger.LogCfgError(COMBAT_STEPS_TABLE, GroupID, "NextTargetID", string.format("No step in tutorial group %d has NextTargetID 0/empty, the group terminator is missing; the group switches after its last step as a fallback, please add a terminator", GroupID))
  elseif TerminatorCount > 1 then
    _SP.Logger.LogCfgError(COMBAT_STEPS_TABLE, GroupID, "NextTargetID", string.format("Tutorial group %d has %d steps with NextTargetID 0/empty, there should be exactly one group terminator (in chain order the first one reached from the head wins)", GroupID, TerminatorCount))
  end
  if nil ~= ChainSteps then
    if nil ~= UnreachableSteps and #UnreachableSteps > 0 then
      local SkippedStepIDs = {}
      for _, Step in ipairs(UnreachableSteps) do
        table.insert(SkippedStepIDs, Step.TutorialStepID)
      end
      table.sort(SkippedStepIDs)
      _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:ValidateStepChain tutorial group %d skips %d steps through NextTargetID chaining: %s", GroupID, #SkippedStepIDs, table.concat(SkippedStepIDs, ", "))
    end
    return
  end
  local StepIDSet = {}
  for _, Step in ipairs(Steps) do
    StepIDSet[Step.TutorialStepID] = true
  end
  local bChainStyle = false
  for _, Step in ipairs(Steps) do
    if Step.NextTargetID ~= nil and StepIDSet[Step.NextTargetID] then
      bChainStyle = true
      break
    end
  end
  for Index, Step in ipairs(Steps) do
    if Step:IsGroupTerminator() then
      if Index ~= #Steps then
        _SP.Logger.LogCfgError(COMBAT_STEPS_TABLE, Step.TutorialStepID, "NextTargetID", string.format("The terminator (NextTargetID 0/empty) of tutorial group %d is not the last step in ascending order, the group switches early after that step and the following %d steps never run", GroupID, #Steps - Index))
      end
    else
      local NextStep = Steps[Index + 1]
      if bChainStyle and not StepIDSet[Step.NextTargetID] then
        _SP.Logger.LogCfgError(COMBAT_STEPS_TABLE, Step.TutorialStepID, "NextTargetID", string.format("Tutorial group %d: step %d has NextTargetID %d but the group has no step with ID %d, the chain is broken; falling back to ascending NextTargetID order, step skipping will not take effect", GroupID, Step.TutorialStepID, Step.NextTargetID, Step.NextTargetID))
      elseif nil ~= NextStep then
        if not NextStep:IsGroupTerminator() and Step.NextTargetID == NextStep.NextTargetID then
          _SP.Logger.LogCfgError(COMBAT_STEPS_TABLE, Step.TutorialStepID, "NextTargetID", string.format("Tutorial group %d: steps %d and %d share NextTargetID %d, ascending order cannot tell them apart, falling back to StepID order; make NextTargetID unique per step", GroupID, Step.TutorialStepID, NextStep.TutorialStepID, Step.NextTargetID))
        elseif bChainStyle and Step.NextTargetID ~= NextStep.TutorialStepID then
          _SP.Logger.LogCfgError(COMBAT_STEPS_TABLE, Step.TutorialStepID, "NextTargetID", string.format("NextTargetID points to %d but the next step in ascending NextTargetID order is %d; this group is not a complete chain, progression follows ascending order, please check the group links", Step.NextTargetID, NextStep.TutorialStepID))
        end
      end
    end
  end
end

function s_CSM_CBT_CombatTutorialSystem:CollectTargetMonsterInstID(StepList, GroupID)
  for _, Step in ipairs(StepList) do
    local InstID = Step.TargetMonsterInstID
    if nil ~= InstID and nil == self.PreloadMonsterInstIDSet[InstID] then
      self.PreloadMonsterInstIDSet[InstID] = GroupID
      self.CombatTutorialPreloadMonsters:Add(InstID)
    end
  end
end

function s_CSM_CBT_CombatTutorialSystem:GetFirstTargetMonsterInstID(GroupIndex)
  local Group = self.TutorialGroupList ~= nil and self.TutorialGroupList[GroupIndex or 1] or nil
  if nil == Group then
    return nil
  end
  for _, Step in ipairs(Group.TutorialStepList or {}) do
    if not Step:IsSkipped() then
      return Step.TargetMonsterInstID
    end
  end
  return nil
end

function s_CSM_CBT_CombatTutorialSystem:OnTutorialBattleEnd(bCharacterTraining)
  if bCharacterTraining then
    self.TargetMonsterInstID = nil
    self.PreparedFirstStep = nil
    self:EndFightGuide()
  end
end

function s_CSM_CBT_CombatTutorialSystem:PrepareCombatTutorialBattle()
  local GroupIndex = 1
  if self.PendingStartGroupID ~= nil then
    GroupIndex = self:FindTutorialGroupIndex(self.PendingStartGroupID) or 1
  end
  self.TargetMonsterInstID = self:GetFirstTargetMonsterInstID(GroupIndex)
  self.PreparedFirstStep = nil
  _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:PrepareCombatTutorialBattle GroupIndex:%d TargetMonsterInstID:%s", GroupIndex, tostring(self.TargetMonsterInstID))
  local Group = nil ~= self.TutorialGroupList and self.TutorialGroupList[GroupIndex] or nil
  for _, Step in ipairs(nil ~= Group and Group.TutorialStepList or {}) do
    if not Step:IsSkipped() then
      self.PreparedFirstStep = Step
      if nil ~= Step.ResetTeamIdx then
        self:SwitchControlledCharacter(Step.ResetTeamIdx)
      end
      break
    elseif Step:IsGroupTerminator() then
      break
    end
  end
end

function s_CSM_CBT_CombatTutorialSystem:GetCombatTutorialMonsters()
  local Monsters = UE.TArray(0)
  if self.TargetMonsterInstID ~= nil then
    Monsters:Add(self.TargetMonsterInstID)
  end
  return Monsters
end

function s_CSM_CBT_CombatTutorialSystem:GetCurrentTargetInfo()
  local _, Step = self:GetCurrentTutorialGroupAndStep()
  if nil == Step then
    return nil
  end
  return {
    CurrentProgress = Step.CurrentProgress or 0,
    TargetTypeParam = Step.TargetTypeParam or 0,
    TargetQuestID = Step.TargetQuestID,
    QuestHeadlineText = Step.QuestHeadlineText,
    QuestDescText = Step.QuestDescText,
    QuestExtraDescText = Step.QuestExtraDescText,
    ControllerQuestExtraDescText = Step.ControllerQuestExtraDescText,
    MobileQuestExtraDescText = Step.MobileQuestExtraDescText
  }
end

function s_CSM_CBT_CombatTutorialSystem:ForceFinishCombatTutorial()
  for _, Group in ipairs(self.TutorialGroupList or {}) do
    for _, Step in ipairs(Group.TutorialStepList or {}) do
      Step.bIsFinished = true
    end
    Group.bIsFinished = true
  end
  _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:ForceFinishCombatTutorial force finishing every tutorial group, dungeonID:%s GroupCount:%d", tostring(self.DungeonID), self.TutorialGroupList ~= nil and #self.TutorialGroupList or 0)
  self:FinishCombatTutorial()
end

function s_CSM_CBT_CombatTutorialSystem:StartCombatTutorial()
  _SP.Logger.Log("s_CSM_CBT_CombatTutorialSystem:StartCombatTutorial")
  if not self:CheckTutorialGroupListReady("StartCombatTutorial") then
    self.PendingStartGroupID = nil
    return false
  end
  local GroupIndex = self:ConsumePendingStartGroupIndex()
  self:ResetAllTutorialState()
  self:StartTutorialFromGroupIndex(GroupIndex)
  return true
end

function s_CSM_CBT_CombatTutorialSystem:RequestStartFromGroup(groupID)
  if not self:CheckTutorialGroupListReady("RequestStartFromGroup") then
    return false
  end
  local GroupID = nil ~= groupID and groupID > 0 and groupID or nil
  if self:IsBattleRunning() then
    self.PendingStartGroupID = nil
    self:RestartCombatTutorialFromGroup(GroupID)
    return false
  end
  self.PendingStartGroupID = GroupID
  _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:RequestStartFromGroup no battle is running, start group %s recorded and takes effect once the caller starts the battle", tostring(GroupID))
  return true
end

function s_CSM_CBT_CombatTutorialSystem:ConsumePendingStartGroupIndex()
  local GroupID = self.PendingStartGroupID
  self.PendingStartGroupID = nil
  if nil == GroupID then
    return 1
  end
  local GroupIndex = self:FindTutorialGroupIndex(GroupID)
  if nil == GroupIndex then
    _SP.Logger.LogError(string.format("s_CSM_CBT_CombatTutorialSystem:ConsumePendingStartGroupIndex tutorial group %d not found, falling back to the first group, dungeonID:%s", GroupID, tostring(self.DungeonID)))
    return 1
  end
  return GroupIndex
end

function s_CSM_CBT_CombatTutorialSystem:RestartCombatTutorialFromGroup(groupID)
  if not self:CheckTutorialGroupListReady("RestartCombatTutorialFromGroup") then
    return false
  end
  local GroupIndex = 1
  if nil ~= groupID and groupID > 0 then
    GroupIndex = self:FindTutorialGroupIndex(groupID)
    if nil == GroupIndex then
      _SP.Logger.LogError(string.format("s_CSM_CBT_CombatTutorialSystem:RestartCombatTutorialFromGroup tutorial group %d not found, dungeonID:%s", groupID, tostring(self.DungeonID)))
      return false
    end
  end
  _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:RestartCombatTutorialFromGroup GroupID:%s GroupIndex:%d", tostring(groupID), GroupIndex)
  self:ResetAllTutorialState()
  self:StartTutorialFromGroupIndex(GroupIndex)
  return true
end

function s_CSM_CBT_CombatTutorialSystem:CheckTutorialGroupListReady(FuncName)
  if self.TutorialGroupList ~= nil and #self.TutorialGroupList > 0 then
    return true
  end
  _SP.Logger.LogError(string.format("s_CSM_CBT_CombatTutorialSystem:%s TutorialGroupList is empty, call LoadCombatTutorialByDungeonID first", tostring(FuncName)))
  return false
end

function s_CSM_CBT_CombatTutorialSystem:FindTutorialGroupIndex(groupID)
  for Index, Group in ipairs(self.TutorialGroupList or {}) do
    if Group.TutorialGroupID == groupID then
      return Index
    end
  end
  return nil
end

function s_CSM_CBT_CombatTutorialSystem:ResetAllTutorialState()
  self:DetachCoreTick()
  self.PendingGroupEnd = nil
  self:ForceEndBlackScreen()
  self:EndFightGuide()
  for _, Group in ipairs(self.TutorialGroupList or {}) do
    Group:OnReset()
  end
  self.CurrentTutorialGroupIndex = nil
  self.PendingStartGroupID = nil
  self.PreparedFirstStep = nil
  self.bFinishBattleRequestedByTutorial = false
end

function s_CSM_CBT_CombatTutorialSystem:IsBattleRunning()
  local BattleFieldSystem = _SP.GetSPGameSystem(UE.USPBattleFieldSystem.StaticClass())
  return nil ~= BattleFieldSystem and BattleFieldSystem:GetBattleLevelIsRunning()
end

function s_CSM_CBT_CombatTutorialSystem:StartTutorialFromGroupIndex(GroupIndex)
  local PrevInstID = self.TargetMonsterInstID
  local NewInstID = self:GetFirstTargetMonsterInstID(GroupIndex)
  local bHotSwitch = nil ~= PrevInstID and nil ~= NewInstID and PrevInstID ~= NewInstID and self:IsBattleRunning()
  self.TargetMonsterInstID = bHotSwitch and PrevInstID or NewInstID
  if nil ~= self.CombatTutorialCPPSystem then
    self.CombatTutorialCPPSystem:SetTutorialTargetMonster(self.TargetMonsterInstID or INVALID_MONSTER_INST_ID, self:GetDungeonMonsterLevel())
    self.CombatTutorialCPPSystem:ActivateSystem()
    if bHotSwitch then
      self.CombatTutorialCPPSystem:SwitchTutorialTargetMonster(NewInstID)
      self.TargetMonsterInstID = NewInstID
    end
  end
  self:ApplyAdaptiveDifficultyForDungeon()
  if not bHotSwitch then
    self:SpawnTutorialMonsterByInstanceID()
  end
  self.CurrentTutorialGroupIndex = GroupIndex
  self.bTutorialRunning = true
  self:AttachCoreTick()
  if nil ~= self.OnCombatTutorialEvent then
    self.OnCombatTutorialEvent:Broadcast(true)
  end
  local Group = self.TutorialGroupList[GroupIndex]
  if nil ~= Group then
    Group:OnStart()
  end
  self:DebugDrawTutorialState()
end

function s_CSM_CBT_CombatTutorialSystem:FinishCombatTutorial()
  _SP.Logger.Log("s_CSM_CBT_CombatTutorialSystem:FinishCombatTutorial")
  self:DetachCoreTick()
  self.PendingGroupEnd = nil
  self:ForceEndBlackScreen()
  self:RestoreAdaptiveDifficulty()
  self.bTutorialRunning = false
  self:EndFightGuide()
  self:DebugDrawTutorialState()
  if nil ~= self.OnCombatTutorialEvent then
    self.OnCombatTutorialEvent:Broadcast(false)
  end
  if nil ~= self.CombatTutorialCPPSystem then
    self.CombatTutorialCPPSystem:DeactivateSystem()
  end
  self.CurrentTutorialGroupIndex = nil
end

function s_CSM_CBT_CombatTutorialSystem:GetDefaultDelayGroupEndTime()
  if self.CombatTutorialCPPSystem ~= nil and nil ~= self.CombatTutorialCPPSystem.GetDefaultDelayGroupEndTime then
    return self.CombatTutorialCPPSystem:GetDefaultDelayGroupEndTime()
  end
  return 0.0
end

function s_CSM_CBT_CombatTutorialSystem:GetDefaultDelayStepEndTime()
  if self.CombatTutorialCPPSystem ~= nil and nil ~= self.CombatTutorialCPPSystem.GetDefaultDelayStepEndTime then
    return self.CombatTutorialCPPSystem:GetDefaultDelayStepEndTime()
  end
  return 0.0
end

function s_CSM_CBT_CombatTutorialSystem:OnTutorialGroupEnd(Group)
  if self.CurrentTutorialGroupIndex == nil or nil == self.TutorialGroupList then
    return
  end
  if nil ~= self.OnCombatTutorialTargetFinish then
    self.OnCombatTutorialTargetFinish:Broadcast(true)
  end
  local bShouldFinishBattle = self:IsFinalTutorialKillStep(Group)
  local DelayTime = self:GetDefaultDelayGroupEndTime()
  if DelayTime > 0 then
    self.PendingGroupEnd = {
      Group = Group,
      RemainTime = DelayTime,
      bShouldFinishBattle = bShouldFinishBattle
    }
    return
  end
  self:AdvanceToNextTutorialGroup(Group, bShouldFinishBattle)
end

function s_CSM_CBT_CombatTutorialSystem:AdvanceToNextTutorialGroup(Group, bShouldFinishBattle)
  self.CurrentTutorialGroupIndex = self.CurrentTutorialGroupIndex + 1
  if self.CurrentTutorialGroupIndex > #self.TutorialGroupList then
    self:FinishCombatTutorial()
    if bShouldFinishBattle then
      self:TryFinishCurrentBattle(Group)
    end
    return
  end
  local NextGroup = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  if nil ~= NextGroup then
    NextGroup:OnStart()
  end
end

function s_CSM_CBT_CombatTutorialSystem:BeginTutorialStep(Step)
  if nil == Step then
    return
  end
  if Step.bResetPlayerPos then
    if self.TargetMonsterAppliedStep ~= Step and self:IsKillAllMonstersStep(Step) then
      if nil ~= self.CombatTutorialCPPSystem then
        self.CombatTutorialCPPSystem:SetTutorialStepTargetType(Step.TargetType or 0)
      end
      if self.PreparedFirstStep ~= Step then
        self:ApplyStepTargetMonster(Step)
        self.TargetMonsterAppliedStep = Step
      end
    end
    self:StartBlackScreenForStep(Step)
    return
  end
  self:ApplyTutorialStepBegin(Step)
end

function s_CSM_CBT_CombatTutorialSystem:ApplyTutorialStepBegin(Step)
  local bTargetMonsterApplied = self.TargetMonsterAppliedStep == Step
  self.TargetMonsterAppliedStep = nil
  local bFirstStepPrepared = self.PreparedFirstStep == Step
  if nil ~= self.PreparedFirstStep and not bFirstStepPrepared then
    self.PreparedFirstStep = nil
  end
  if nil ~= Step.ResetTeamIdx and not bFirstStepPrepared then
    self:SwitchControlledCharacter(Step.ResetTeamIdx)
  end
  if Step.bResetPlayerPos then
    self:ResetPlayerPosition()
    self:ResetMonsterPosition()
  end
  local KillAllMonsters = nil ~= _SP.DataManager and nil ~= _SP.DataManager.DataEnumTypeConfig and nil ~= _SP.DataManager.DataEnumTypeConfig.ECombatTargetType and _SP.DataManager.DataEnumTypeConfig.ECombatTargetType.KillAllMonsters
  local bKillAllStep = nil ~= KillAllMonsters and nil ~= Step and Step.TargetType == KillAllMonsters
  if not bTargetMonsterApplied then
    if bKillAllStep and nil ~= self.CombatTutorialCPPSystem then
      self.CombatTutorialCPPSystem:SetTutorialStepTargetType(Step.TargetType or 0)
    end
    if not bFirstStepPrepared then
      self:ApplyStepTargetMonster(Step)
    end
  end
  if not bKillAllStep and nil ~= self.CombatTutorialCPPSystem and nil ~= Step then
    self.CombatTutorialCPPSystem:SetTutorialStepTargetType(Step.TargetType or 0)
  end
  self:StartFightGuide(Step.TargetQuestID)
  self:DebugDrawCurrentStep()
end

function s_CSM_CBT_CombatTutorialSystem:StartBlackScreenForStep(Step)
  local fadeInTime = self.CombatTutorialCPPSystem ~= nil and self.CombatTutorialCPPSystem:GetBlackScreenFadeInTime() or 0.2
  self.BlackScreenTransitionID = _SP.UIManager:StartTransition(1, fadeInTime, "CombatTutorialSystem:StartBlackScreen")
  self.BlackScreenElapsed = 0.0
  self.bBlackScreenActive = true
  self.bWaitingForBlackScreenFadeIn = true
  self.BlackScreenStep = Step
end

function s_CSM_CBT_CombatTutorialSystem:OnBlackScreenFadeInComplete()
  local Step = self.BlackScreenStep
  if nil ~= Step then
    self:ApplyTutorialStepBegin(Step)
  end
end

function s_CSM_CBT_CombatTutorialSystem:ForceEndBlackScreen()
  if self.BlackScreenTransitionID then
    _SP.UIManager:EndTransition(self.BlackScreenTransitionID, nil, "CombatTutorialSystem:BlackScreenForceEnd")
    self.BlackScreenTransitionID = nil
  end
  self.bBlackScreenActive = false
  self.bWaitingForBlackScreenFadeIn = false
  self.BlackScreenElapsed = nil
  self.BlackScreenStep = nil
  self.TargetMonsterAppliedStep = nil
end

function s_CSM_CBT_CombatTutorialSystem:PrepareNextStepTargetMonster(Step)
  if nil == Step or Step:IsGroupTerminator() or not self:IsKillAllMonstersStep(Step) then
    return
  end
  local Group = nil ~= self.TutorialGroupList and self.TutorialGroupList[self.CurrentTutorialGroupIndex or 0] or nil
  local StepList = nil ~= Group and Group.TutorialStepList or nil
  if nil == StepList then
    return
  end
  local NextStep
  for Index = (Step.TutorialStepIndex or 0) + 1, #StepList do
    local Candidate = StepList[Index]
    if nil ~= Candidate and not Candidate:IsSkipped() then
      NextStep = Candidate
      break
    end
  end
  if nil == NextStep or nil == NextStep.TargetMonsterInstID or not self:IsKillAllMonstersStep(NextStep) then
    return
  end
  self:ApplyStepTargetMonster(NextStep)
  self.TargetMonsterAppliedStep = NextStep
end

function s_CSM_CBT_CombatTutorialSystem:OnTutorialStepEnd(Step)
  if self.PreparedFirstStep == Step then
    self.PreparedFirstStep = nil
  end
  self:PrepareNextStepTargetMonster(Step)
  if nil ~= self.OnCombatTutorialTargetFinish then
    self.OnCombatTutorialTargetFinish:Broadcast(false)
  end
end

function s_CSM_CBT_CombatTutorialSystem:GetCurrentTutorialGroupAndStep()
  if self.CurrentTutorialGroupIndex == nil or nil == self.TutorialGroupList then
    return nil, nil
  end
  local Group = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  if nil == Group then
    return nil, nil
  end
  return Group, Group:GetCurrentStep()
end

function s_CSM_CBT_CombatTutorialSystem:IsFinalTutorialKillStep(Group)
  if nil == Group or nil == self.TutorialGroupList then
    return false
  end
  if Group.TutorialGroupIndex ~= #self.TutorialGroupList then
    return false
  end
  local Step = Group:GetCurrentStep()
  if nil == Step or not Step:IsGroupTerminator() then
    return false
  end
  return self:IsKillAllMonstersStep(Step)
end

function s_CSM_CBT_CombatTutorialSystem:IsKillAllMonstersStep(Step)
  if nil == Step then
    return false
  end
  local EnumConfig = nil ~= _SP.DataManager and _SP.DataManager.DataEnumTypeConfig or nil
  local TargetTypeConfig = nil ~= EnumConfig and EnumConfig.ECombatTargetType or nil
  local KillAllMonsters = nil ~= TargetTypeConfig and TargetTypeConfig.KillAllMonsters or nil
  return nil ~= KillAllMonsters and Step.TargetType == KillAllMonsters
end

function s_CSM_CBT_CombatTutorialSystem:TryFinishCurrentBattle(Group)
  if self.bFinishBattleRequestedByTutorial then
    return
  end
  local BattleFieldModule = self:GetOtherSubModule(BATTLE_FIELD_MODULE_NAME)
  if nil == BattleFieldModule and nil ~= _SP.ModuleManager then
    BattleFieldModule = _SP.ModuleManager:GetSubModule(BATTLE_FIELD_MODULE_NAME)
  end
  if nil == BattleFieldModule then
    _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:TryFinishCurrentBattle BattleFieldModule is nil")
    return
  end
  if nil == BattleFieldModule.FinishCurrentBattle then
    _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:TryFinishCurrentBattle BattleFieldModule has no FinishCurrentBattle")
    return
  end
  if nil ~= BattleFieldModule.GetBattleLevelIsRunning and not BattleFieldModule:GetBattleLevelIsRunning() then
    _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:TryFinishCurrentBattle battle level is not running, skip FinishCurrentBattle")
    return
  end
  self.bFinishBattleRequestedByTutorial = true
  local Step = nil ~= Group and Group:GetCurrentStep() or nil
  local MonsterInstID = nil ~= Step and Step.TargetMonsterInstID or nil
  if nil == MonsterInstID then
    MonsterInstID = self.TargetMonsterInstID
  end
  local BattleFieldID = nil ~= BattleFieldModule.GetCurrentBattleFieldID and BattleFieldModule:GetCurrentBattleFieldID() or nil
  _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:TryFinishCurrentBattle StepID:%s MonsterInstID:%s BattleFieldID:%s, call FinishCurrentBattle", tostring(nil ~= Step and Step.TutorialStepID), tostring(MonsterInstID), tostring(BattleFieldID))
  BattleFieldModule:FinishCurrentBattle()
end

function s_CSM_CBT_CombatTutorialSystem:ApplyStepTargetMonster(Step)
  local NewInstID = nil ~= Step and Step.TargetMonsterInstID or nil
  if NewInstID == self.TargetMonsterInstID then
    if nil ~= NewInstID and nil ~= Step and self:IsPreviousStepKillAll(Step) and nil ~= self.CombatTutorialCPPSystem then
      self.CombatTutorialCPPSystem:SwitchTutorialTargetMonster(NewInstID)
    end
    return
  end
  if nil == NewInstID then
    return
  end
  if nil == self.CombatTutorialCPPSystem then
    _SP.Logger.LogError("s_CSM_CBT_CombatTutorialSystem:ApplyStepTargetMonster C++ system is nil, cannot switch the target monster to " .. tostring(NewInstID))
    return
  end
  _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:ApplyStepTargetMonster StepID:%s target monster %s -> %s", tostring(nil ~= Step and Step.TutorialStepID), tostring(self.TargetMonsterInstID), tostring(NewInstID))
  self.TargetMonsterInstID = NewInstID
  self.CombatTutorialCPPSystem:SwitchTutorialTargetMonster(NewInstID)
end

function s_CSM_CBT_CombatTutorialSystem:IsPreviousStepKillAll(Step)
  if nil == Step or nil == self.CurrentTutorialGroupIndex then
    return false
  end
  local Group = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  local PreviousStep = nil ~= Group and Group.TutorialStepList[Step.TutorialStepIndex - 1] or nil
  return self:IsKillAllMonstersStep(PreviousStep)
end

function s_CSM_CBT_CombatTutorialSystem:IsPreviousStepMonsterConfigured(Step)
  if nil == Step then
    return false
  end
  local Group = nil ~= self.TutorialGroupList and self.TutorialGroupList[self.CurrentTutorialGroupIndex or 0] or nil
  local StepList = nil ~= Group and Group.TutorialStepList or nil
  if nil == StepList then
    return false
  end
  for Index = (Step.TutorialStepIndex or 1) - 1, 1, -1 do
    local PrevStep = StepList[Index]
    if nil ~= PrevStep and not PrevStep:IsSkipped() then
      return nil ~= PrevStep.TargetMonsterInstID
    end
  end
  return false
end

function s_CSM_CBT_CombatTutorialSystem:SpawnTutorialMonsterByInstanceID()
  local InstID = self.TargetMonsterInstID
  if nil == InstID then
    return
  end
  if nil ~= self.CombatTutorialCPPSystem and self.CombatTutorialCPPSystem:IsTutorialTargetMonsterAlive() then
    _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:SpawnTutorialMonsterByInstanceID target monster %d is already alive, skipping the duplicate spawn", InstID)
    return
  end
  local GameFlowSystem = self:GetGameFlowSystem()
  if nil == GameFlowSystem then
    _SP.Logger.LogFormat("s_CSM_CBT_CombatTutorialSystem:SpawnTutorialMonsterByInstanceID the current module has no %s, target monster %d enters with MonsterInBattleWave from the caller, skipping the explicit spawn by instance ID", GAME_FLOW_MODULE_NAME, InstID)
    return
  end
  local CommandInfo = UE.FSPCommandInfo()
  local CommandParam = CommandInfo.CommandParam
  CommandInfo.CommandType = UE.ENPCDebugCommand.SpawnMonster
  CommandParam.NPCIDs = {InstID}
  CommandParam.bSpawnMonsterInstance = true
  CommandParam.MonsterLevel = self:GetDungeonMonsterLevel()
  CommandParam.bSetBirthPosition = false
  GameFlowSystem:SendNPCDebugSpawnCommand(CommandInfo)
end

function s_CSM_CBT_CombatTutorialSystem:GetGameFlowSystem()
  local GameFlowModule = self:GetOtherSubModule(GAME_FLOW_MODULE_NAME)
  if nil == GameFlowModule then
    return nil
  end
  return GameFlowModule:GetSubModuleSystem(GAME_FLOW_SYSTEM_NAME)
end

function s_CSM_CBT_CombatTutorialSystem:GetDungeonMonsterLevel()
  if self.DungeonID == nil then
    return 1
  end
  local RepeatableDungeonsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable)
  local DungeonRow = nil ~= RepeatableDungeonsTable and RepeatableDungeonsTable[self.DungeonID] or nil
  local MonsterLevel = nil ~= DungeonRow and tonumber(DungeonRow.MonsterLevel) or nil
  return math.max(MonsterLevel or 1, 1)
end

function s_CSM_CBT_CombatTutorialSystem:SetAdaptiveDifficultyEnabled(bEnabled)
  local BattleCommonModule = self:GetOtherSubModule(BATTLE_COMMON_MODULE_NAME)
  if nil == BattleCommonModule then
    _SP.Logger.LogWarn("s_CSM_CBT_CombatTutorialSystem:SetAdaptiveDifficultyEnabled BattleCommonModule is nil")
    return
  end
  local AdaptiveDifficultySystem = BattleCommonModule:GetAdaptiveDifficultySystem()
  if nil == AdaptiveDifficultySystem then
    _SP.Logger.LogWarn("s_CSM_CBT_CombatTutorialSystem:SetAdaptiveDifficultyEnabled AdaptiveDifficultySystem is nil")
    return
  end
  AdaptiveDifficultySystem:SetSystemEnabled(bEnabled)
  if bEnabled then
    AdaptiveDifficultySystem:SetDefenseAssistEnabled(true)
    AdaptiveDifficultySystem:SetOffensiveAssistEnabled(true)
    AdaptiveDifficultySystem:SetOffensiveAssistExecuteEnabled(true)
    AdaptiveDifficultySystem:SetOffensiveAssistUltimateEnabled(true)
    AdaptiveDifficultySystem:SetOffensiveAssistSwitchCharacterEnabled(true)
    AdaptiveDifficultySystem:SetFixedDifficultyLevel(2)
  end
  if AdaptiveDifficultySystem:IsSystemEnabled() ~= bEnabled then
    _SP.Logger.LogWarn("s_CSM_CBT_CombatTutorialSystem:SetAdaptiveDifficultyEnabled state did not apply, expected " .. tostring(bEnabled))
  end
  _SP.Logger.Log("s_CSM_CBT_CombatTutorialSystem:SetAdaptiveDifficultyEnabled " .. tostring(bEnabled))
end

function s_CSM_CBT_CombatTutorialSystem:RestoreAdaptiveDifficulty()
  local PreviousState = self.AdaptiveDifficultyPreviousState
  if nil ~= PreviousState then
    self:SetAdaptiveDifficultyEnabled(PreviousState.Enabled)
    local BattleCommonModule = self:GetOtherSubModule(BATTLE_COMMON_MODULE_NAME)
    local AdaptiveDifficultySystem = nil ~= BattleCommonModule and BattleCommonModule:GetAdaptiveDifficultySystem() or nil
    if nil ~= AdaptiveDifficultySystem then
      AdaptiveDifficultySystem:SetDefenseAssistEnabled(PreviousState.DefenseAssistEnabled)
      AdaptiveDifficultySystem:SetOffensiveAssistEnabled(PreviousState.OffensiveAssistEnabled)
      AdaptiveDifficultySystem:SetOffensiveAssistExecuteEnabled(PreviousState.OffensiveAssistExecuteEnabled)
      AdaptiveDifficultySystem:SetOffensiveAssistUltimateEnabled(PreviousState.OffensiveAssistUltimateEnabled)
      AdaptiveDifficultySystem:SetOffensiveAssistSwitchCharacterEnabled(PreviousState.OffensiveAssistSwitchCharacterEnabled)
      if nil ~= PreviousState.Level then
        AdaptiveDifficultySystem:SetFixedDifficultyLevel(PreviousState.Level)
      end
    end
  end
  self.AdaptiveDifficultyPreviousState = nil
  self.AdaptiveDifficultyPendingState = nil
end

function s_CSM_CBT_CombatTutorialSystem:ApplyAdaptiveDifficultyForDungeon()
  local BattleCommonModule = self:GetOtherSubModule(BATTLE_COMMON_MODULE_NAME)
  local AdaptiveDifficultySystem = nil ~= BattleCommonModule and BattleCommonModule:GetAdaptiveDifficultySystem() or nil
  if nil == AdaptiveDifficultySystem then
    return
  end
  local TargetState
  for _, DungeonID in ipairs(EnableAdaptiveDifficultyID) do
    if tonumber(DungeonID) == tonumber(self.DungeonID) then
      TargetState = true
      break
    end
  end
  if nil == TargetState then
    for _, DungeonID in ipairs(DisableAdaptiveDifficultyID) do
      if tonumber(DungeonID) == tonumber(self.DungeonID) then
        TargetState = false
        break
      end
    end
  end
  if nil == TargetState then
    return
  end
  if nil == self.AdaptiveDifficultyPreviousState then
    self.AdaptiveDifficultyPreviousState = {
      Enabled = AdaptiveDifficultySystem:IsSystemEnabled(),
      DefenseAssistEnabled = AdaptiveDifficultySystem:IsDefenseAssistEnabled(),
      OffensiveAssistEnabled = AdaptiveDifficultySystem:IsOffensiveAssistEnabled(),
      OffensiveAssistExecuteEnabled = AdaptiveDifficultySystem:IsOffensiveAssistExecuteEnabled(),
      OffensiveAssistUltimateEnabled = AdaptiveDifficultySystem:IsOffensiveAssistUltimateEnabled(),
      OffensiveAssistSwitchCharacterEnabled = AdaptiveDifficultySystem:IsOffensiveAssistSwitchCharacterEnabled(),
      Level = AdaptiveDifficultySystem:GetCurrentAdaptiveDifficultyLevel()
    }
  end
  self.AdaptiveDifficultyPendingState = TargetState
  self:SetAdaptiveDifficultyEnabled(TargetState)
end

function s_CSM_CBT_CombatTutorialSystem:RegisterOnCombatTutorialEvent(luaobj, callback)
  return self.OnCombatTutorialEvent:Register(luaobj, callback)
end

function s_CSM_CBT_CombatTutorialSystem:UnregisterOnCombatTutorialEvent(bindID)
  if nil ~= bindID and nil ~= self.OnCombatTutorialEvent then
    self.OnCombatTutorialEvent:UnRegister(bindID)
  end
end

function s_CSM_CBT_CombatTutorialSystem:RegisterOnCombatTutorialTargetFinish(luaobj, callback)
  return self.OnCombatTutorialTargetFinish:Register(luaobj, callback)
end

function s_CSM_CBT_CombatTutorialSystem:UnregisterOnCombatTutorialTargetFinish(bindID)
  if nil ~= bindID and nil ~= self.OnCombatTutorialTargetFinish then
    self.OnCombatTutorialTargetFinish:UnRegister(bindID)
  end
end

function s_CSM_CBT_CombatTutorialSystem:RegisterOnCombatTargetTypeEvent(luaobj, callback)
  return self.OnCombatTargetTypeEvent:Register(luaobj, callback)
end

function s_CSM_CBT_CombatTutorialSystem:UnregisterOnCombatTargetTypeEvent(bindID)
  if nil ~= bindID and nil ~= self.OnCombatTargetTypeEvent then
    self.OnCombatTargetTypeEvent:UnRegister(bindID)
  end
end

function s_CSM_CBT_CombatTutorialSystem:StartFightGuide(GuideId)
  if nil == GuideId then
    return
  end
  local BattleGuideModule = _SP.ModuleManager:GetSubModule("FightGuide")
  if nil == BattleGuideModule then
    return
  end
  BattleGuideModule:StartGuide(tonumber(GuideId))
end

function s_CSM_CBT_CombatTutorialSystem:EndFightGuide()
  local BattleGuideModule = _SP.ModuleManager:GetSubModule("FightGuide")
  if nil == BattleGuideModule or not BattleGuideModule:IsGuideStarted() then
    return
  end
  BattleGuideModule:EndGuide()
end

function s_CSM_CBT_CombatTutorialSystem:AttachCoreTick()
  if self.CoreTickHandle ~= nil then
    return
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_CBT_CombatTutorialSystem:DetachCoreTick()
  if self.CoreTickHandle == nil then
    return
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
end

function s_CSM_CBT_CombatTutorialSystem:OnCoreTick(DeltaTime)
  if self.AdaptiveDifficultyPendingState ~= nil then
    self:SetAdaptiveDifficultyEnabled(self.AdaptiveDifficultyPendingState)
    self.AdaptiveDifficultyPendingState = nil
  end
  if self.bBlackScreenActive then
    self.BlackScreenElapsed = self.BlackScreenElapsed + DeltaTime
    local fadeInTime = nil ~= self.CombatTutorialCPPSystem and self.CombatTutorialCPPSystem:GetBlackScreenFadeInTime() or 0.2
    local blackScreenTime = nil ~= self.CombatTutorialCPPSystem and self.CombatTutorialCPPSystem:GetBlackScreenTime() or 0.6
    local fadeOutTime = nil ~= self.CombatTutorialCPPSystem and self.CombatTutorialCPPSystem:GetBlackScreenFadeOutTime() or 0.2
    if self.bWaitingForBlackScreenFadeIn and fadeInTime <= self.BlackScreenElapsed then
      self.bWaitingForBlackScreenFadeIn = false
      self:OnBlackScreenFadeInComplete()
    end
    if self.BlackScreenTransitionID and self.BlackScreenElapsed >= fadeInTime + blackScreenTime then
      _SP.UIManager:EndTransition(self.BlackScreenTransitionID, fadeOutTime, "CombatTutorialSystem:BlackScreenEnd")
      self.BlackScreenTransitionID = nil
    end
    if self.BlackScreenElapsed >= fadeInTime + blackScreenTime + fadeOutTime then
      self.bBlackScreenActive = false
      self.BlackScreenElapsed = nil
      self.BlackScreenStep = nil
    end
    return
  end
  self:TickTutorialDelay(DeltaTime)
  self:DebugDrawCurrentStep()
end

function s_CSM_CBT_CombatTutorialSystem:TickTutorialDelay(DeltaTime)
  local Pending = self.PendingGroupEnd
  if nil ~= Pending then
    Pending.RemainTime = Pending.RemainTime - DeltaTime
    if Pending.RemainTime <= 0 then
      self.PendingGroupEnd = nil
      self:AdvanceToNextTutorialGroup(Pending.Group, Pending.bShouldFinishBattle)
    end
    return
  end
  if nil == self.CurrentTutorialGroupIndex or nil == self.TutorialGroupList then
    return
  end
  local Group = self.TutorialGroupList[self.CurrentTutorialGroupIndex]
  if nil ~= Group then
    Group:OnTick(DeltaTime)
  end
end

function s_CSM_CBT_CombatTutorialSystem:IsDebugDrawEnabled()
end

function s_CSM_CBT_CombatTutorialSystem:DebugDrawTutorialState()
end

function s_CSM_CBT_CombatTutorialSystem:DebugDrawCurrentStep()
end

return s_CSM_CBT_CombatTutorialSystem

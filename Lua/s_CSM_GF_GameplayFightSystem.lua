local entity_GF_StageAction_ScenarioToBattle = _SP.MakeClass("/Module/CommonSubModule/SubModule_GameplayFight/ModuleSystem/StageAction/entity_GF_StageAction_ScenarioToBattle")
local entity_GF_FightStage = _SP.MakeClass("/Module/CommonSubModule/SubModule_GameplayFight/ModuleSystem/FightStage/entity_GF_FightStage")
local entity_GF_StageAction_BattleField = _SP.MakeClass("/Module/CommonSubModule/SubModule_GameplayFight/ModuleSystem/StageAction/entity_GF_StageAction_BattleField")
local entity_GF_StageAction_Cinematic = _SP.MakeClass("/Module/CommonSubModule/SubModule_GameplayFight/ModuleSystem/StageAction/entity_GF_StageAction_Cinematic")
local GF_SMC = _SP.MakeClass("/Module/CommonSubModule/SubModule_GameplayFight/SMC_Common_GameplayFight"):New()
local s_CSM_GF_GameplayFightSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GF_GameplayFightSystem:OnConstruct(StateWaitingList)
  self.OnGameplayFightFinish = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SingleBattleFieldLoadHandles = {}
  self.SingleBattleFieldAssetHandles = {}
  self.SingleBattleFieldCallbacks = {}
  self.SingleBattleFieldCallbackObjs = {}
  self.GameplayFightBattleFieldHandles = {}
  self.FightStages = {}
  self.FightStagesMap = {}
  self.LoadSessions = {}
  self.NextLoadSessionID = 0
  self.CPPSystemEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.GameplayFightSystemEvent, self, self.OnGameplayFightSystemEventCallback)
  self.GameplayFightCPPSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameplayFightSystem.StaticClass())
  self.GameplayFightCPPSystem:AsyncLoadConfigData(GF_SMC.Config.ConfigDataPath)
  self.ConstructWaitingHandle = StateWaitingList:RegisterWaitingList("GameplayFightConfigLoad")
end

function s_CSM_GF_GameplayFightSystem:OnUnInitialize()
  self:_CleanupPendingAssetLoadDelegates()
  self:_CleanupAllStage()
  if self.GameplayFightCPPSystem ~= nil then
    self.GameplayFightCPPSystem:UnLoadConfigData()
    self.GameplayFightCPPSystem = nil
  end
  if nil ~= self.CPPSystemEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CPPSystemEventID)
    self.CPPSystemEventID = nil
  end
  self.OnGameplayFightFinish = nil
end

function s_CSM_GF_GameplayFightSystem:OnGameplayFightSystemEventCallback(EventParam)
  if 0 == EventParam then
    if self.ConstructWaitingHandle ~= nil then
      self.ConstructWaitingHandle:OnWaitingOver()
    end
    self.ConstructWaitingHandle = nil
  end
end

function s_CSM_GF_GameplayFightSystem:OnCoreTick(DeltaTime)
  if self.CurrentStage ~= nil then
    self.CurrentStage:OnTick(DeltaTime)
  end
end

function s_CSM_GF_GameplayFightSystem:LoadBattleAssets(battleid, obj, callback, LoadOneBattle, PreSpawnMonsterIDs, Tag, BattleType, BattlePlayID)
  if self:IsGameplayFightID(battleid) then
    self:LoadGameplayFightAssets(battleid, obj, callback, Tag, BattleType, BattlePlayID)
    _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:LoadBattleAsset GameplayFightID=" .. tostring(battleid))
  else
    local battleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= battleFieldModule and battleid > 0 then
      local handle
      handle = battleFieldModule:RegisterBattleFieldAssetLoadFinishDelegate(self, self._OnSingleBattleFieldLoaded)
      local assetLoadHandle = battleFieldModule:LoadBattleFieldAssets(battleid, LoadOneBattle, PreSpawnMonsterIDs, Tag, BattleType, BattlePlayID)
      self.SingleBattleFieldCallbackObjs[assetLoadHandle] = obj
      self.SingleBattleFieldCallbacks[assetLoadHandle] = callback
      self.SingleBattleFieldLoadHandles[assetLoadHandle] = handle
      self.SingleBattleFieldAssetHandles[assetLoadHandle] = battleid
      return assetLoadHandle
    end
    _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:LoadBattleAsset BattleFieldID=" .. tostring(battleid))
  end
end

function s_CSM_GF_GameplayFightSystem:_OnSingleBattleFieldLoaded(assetLoadHandle)
  local handle = self.SingleBattleFieldLoadHandles[assetLoadHandle]
  if nil ~= handle then
    local battleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= battleFieldModule then
      battleFieldModule:UnregisterBattleFieldAssetLoadFinishDelegate(handle)
    end
    self.SingleBattleFieldLoadHandles[assetLoadHandle] = nil
    local finishedID = self.SingleBattleFieldAssetHandles[assetLoadHandle]
    local cbObj = self.SingleBattleFieldCallbackObjs[assetLoadHandle]
    local cb = self.SingleBattleFieldCallbacks[assetLoadHandle]
    self.SingleBattleFieldAssetHandles[assetLoadHandle] = nil
    self.SingleBattleFieldCallbackObjs[assetLoadHandle] = nil
    self.SingleBattleFieldCallbacks[assetLoadHandle] = nil
    if cb then
      cb(cbObj, finishedID, assetLoadHandle)
    end
  end
end

function s_CSM_GF_GameplayFightSystem:UnloadBattleAssets(battleid, InBattleAssetLoadHandle)
  if self:IsGameplayFightID(battleid) then
    self:UnloadGameplayFightAssets(battleid)
    _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:UnloadBattleAsset GameplayFightID=" .. tostring(battleid))
  else
    local battleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil ~= battleFieldModule and nil ~= InBattleAssetLoadHandle and InBattleAssetLoadHandle > 0 then
      battleFieldModule:UnloadBattleFieldAssets(InBattleAssetLoadHandle)
    end
    _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:UnloadBattleAsset BattleFieldID=" .. tostring(battleid))
  end
end

function s_CSM_GF_GameplayFightSystem:StartBattle(battleid, InBattleAssetLoadHandle)
  if self:IsGameplayFightID(battleid) then
    self:StartGameplayFight(battleid)
    _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:StartBattle GameplayFightID=" .. tostring(battleid))
  else
    local battleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
    if nil == InBattleAssetLoadHandle or InBattleAssetLoadHandle <= 0 then
      InBattleAssetLoadHandle = self.GameplayFightBattleFieldHandles[battleid]
    end
    if nil ~= battleFieldModule then
      battleFieldModule:StartBattleFieldByHandle(InBattleAssetLoadHandle)
    end
    _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:StartBattle BattleFieldID=" .. tostring(battleid))
  end
end

function s_CSM_GF_GameplayFightSystem:IsGameplayFightID(id)
  return self.GameplayFightCPPSystem ~= nil and self.GameplayFightCPPSystem:HasFightRow(id)
end

function s_CSM_GF_GameplayFightSystem:LoadGameplayFightAssets(fightid, obj, callback, Tag, BattleType, BattlePlayID)
  _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:LoadGameplayFightAssets fightid=" .. tostring(fightid))
  if not self.GameplayFightCPPSystem or not self.GameplayFightCPPSystem:HasFightRow(fightid) then
    _SP.Logger.LogWarn("s_CSM_GF_GameplayFightSystem:LoadGameplayFightAssets no config fightid=" .. tostring(fightid))
    if callback then
      callback(obj)
    end
    return
  end
  local fightConfig = self.GameplayFightCPPSystem:GetFightRow(fightid)
  self.NextLoadSessionID = self.NextLoadSessionID + 1
  local sessionID = self.NextLoadSessionID
  local session = {
    FightID = fightid,
    FightConfig = fightConfig,
    PendingLoadCount = 0,
    bLoadCompleted = false,
    CallbackObj = obj,
    Callback = callback,
    BattleFieldLoadHandles = {},
    ScenarioLoadHandles = {}
  }
  self.LoadSessions[sessionID] = session
  local pendingBattleFields = {}
  local pendingScenarios = {}
  for _, stage in ipairs(fightConfig.Stages) do
    for _, action in ipairs(stage.StageActions) do
      if action.ActionType == UE.EStageActionType.eBattleField then
        if action.ActionParams and action.ActionParams:Num() >= 2 then
          local bf_id = action.ActionParams[2]
          if bf_id then
            pendingBattleFields[bf_id] = true
          end
        end
      elseif action.ActionType == UE.EStageActionType.eScenarioPlayer then
        if action.ActionParams and action.ActionParams:Num() >= 1 then
          local sc_id = action.ActionParams[1]
          if sc_id then
            pendingScenarios[sc_id] = true
          end
        end
      elseif action.ActionType == UE.EStageActionType.eScenarioToBattle and action.ActionParams and action.ActionParams:Num() >= 3 then
        local sc_id = action.ActionParams[1]
        if sc_id then
          pendingScenarios[sc_id] = true
        end
        local bf_id = action.ActionParams[3]
        if bf_id then
          pendingBattleFields[bf_id] = true
        end
      end
    end
  end
  local battleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if battleFieldModule then
    for bf_id, _ in pairs(pendingBattleFields) do
      session.PendingLoadCount = session.PendingLoadCount + 1
      local handle
      handle = battleFieldModule:RegisterBattleFieldAssetLoadFinishDelegate(self, self._OnPendingBattleFieldLoaded)
      local assetLoadHandle = battleFieldModule:LoadBattleFieldAssets(bf_id, false, nil, Tag, BattleType, BattlePlayID)
      session.BattleFieldLoadHandles[assetLoadHandle] = handle
      self.GameplayFightBattleFieldHandles[bf_id] = assetLoadHandle
    end
  end
  local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  local scenarioSystem = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys")
  if scenarioSystem then
    for sc_id, _ in pairs(pendingScenarios) do
      session.PendingLoadCount = session.PendingLoadCount + 1
      local handle
      handle = scenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self._OnPendingScenarioLoaded)
      session.ScenarioLoadHandles[sc_id] = handle
      scenarioSystem:PrepareAssets({ScenarioInstanceID = sc_id})
    end
  end
  self:_OnOneAssetLoadComplete(sessionID)
end

function s_CSM_GF_GameplayFightSystem:_OnOneAssetLoadComplete(sessionID)
  local session = self.LoadSessions[sessionID]
  if nil == session then
    return
  end
  _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:_OnOneAssetLoadComplete sessionID=" .. tostring(sessionID) .. " pending=" .. tostring(session.PendingLoadCount))
  if session.PendingLoadCount <= 0 and not session.bLoadCompleted then
    session.bLoadCompleted = true
    self:_PreCreateStagesAndActions(session.FightConfig, session.FightID)
    if session.Callback then
      session.Callback(session.CallbackObj, session.FightID)
    end
    self.LoadSessions[sessionID] = nil
  end
end

function s_CSM_GF_GameplayFightSystem:_OnPendingBattleFieldLoaded(assetLoadHandle)
  local completedSessionIDs = {}
  for sessionID, session in pairs(self.LoadSessions) do
    local handle = session.BattleFieldLoadHandles[assetLoadHandle]
    if nil ~= handle then
      local battleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
      if battleFieldModule then
        battleFieldModule:UnregisterBattleFieldAssetLoadFinishDelegate(handle)
      end
      session.BattleFieldLoadHandles[assetLoadHandle] = nil
      session.PendingLoadCount = session.PendingLoadCount - 1
      table.insert(completedSessionIDs, sessionID)
    end
  end
  for _, sessionID in ipairs(completedSessionIDs) do
    self:_OnOneAssetLoadComplete(sessionID)
  end
end

function s_CSM_GF_GameplayFightSystem:_OnPendingScenarioLoaded(finishedID)
  local completedSessionIDs = {}
  for sessionID, session in pairs(self.LoadSessions) do
    local handle = session.ScenarioLoadHandles[finishedID]
    if nil ~= handle then
      local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
      local scenarioSystem = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys")
      if scenarioSystem then
        scenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(handle)
      end
      session.ScenarioLoadHandles[finishedID] = nil
      session.PendingLoadCount = session.PendingLoadCount - 1
      table.insert(completedSessionIDs, sessionID)
    end
  end
  for _, sessionID in ipairs(completedSessionIDs) do
    self:_OnOneAssetLoadComplete(sessionID)
  end
end

function s_CSM_GF_GameplayFightSystem:_PreCreateStagesAndActions(fightConfig, fightID)
  local stages = {}
  for stageIndex, stageConfig in ipairs(fightConfig.Stages) do
    local stage = entity_GF_FightStage:New()
    stage:OnInit(stageConfig, self)
    for _, actionConfig in ipairs(stageConfig.StageActions) do
      local action
      local actionType = actionConfig.ActionType
      if actionType == UE.EStageActionType.eBattleField then
        action = entity_GF_StageAction_BattleField:New()
        action:OnInit(actionConfig, self)
      elseif actionType == UE.EStageActionType.eScenarioPlayer then
        action = entity_GF_StageAction_Cinematic:New()
        action:OnInit(actionConfig, self)
      elseif actionType == UE.EStageActionType.eScenarioToBattle then
        action = entity_GF_StageAction_ScenarioToBattle:New()
        action:OnInit(actionConfig, self)
      end
      if nil ~= action then
        table.insert(stage.Actions, action)
      else
        _SP.Logger.LogError(string.format("s_CSM_GF_GameplayFightSystem:_PreCreateStagesAndActions unknown ActionType=%s", tostring(actionConfig.ActionType)))
      end
    end
    table.insert(stages, stage)
    _SP.Logger.Log(string.format("s_CSM_GF_GameplayFightSystem:_PreCreateStagesAndActions created stage %d with %d actions for fightID=%d", stageIndex, #stage.Actions, fightID))
  end
  self.FightStagesMap[fightID] = stages
end

function s_CSM_GF_GameplayFightSystem:UnloadGameplayFightAssets(fightid)
  _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:UnloadGameplayFightAssets fightid=" .. tostring(fightid))
  if not self.GameplayFightCPPSystem or not self.GameplayFightCPPSystem:HasFightRow(fightid) then
    _SP.Logger.LogWarn("s_CSM_GF_GameplayFightSystem:UnloadGameplayFightAssets no config fightid=" .. tostring(fightid))
    return
  end
  local fightConfig = self.GameplayFightCPPSystem:GetFightRow(fightid)
  for _, stage in ipairs(fightConfig.Stages) do
    for _, action in ipairs(stage.StageActions) do
      if action.ActionType == UE.EStageActionType.eBattleField then
        if action.ActionParams and action.ActionParams:Num() >= 2 then
          local bf_id = action.ActionParams[2]
          if bf_id then
            local battleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
            if battleFieldModule then
              battleFieldModule:UnloadBattleFieldAssets(self.GameplayFightBattleFieldHandles[bf_id])
              self.GameplayFightBattleFieldHandles[bf_id] = nil
            end
          end
        end
      elseif action.ActionType == UE.EStageActionType.eScenarioPlayer then
        if action.ActionParams and action.ActionParams:Num() >= 1 then
          local sc_id = action.ActionParams[1]
          if sc_id then
            local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
            local scenarioSystem = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys")
            if scenarioSystem then
              scenarioSystem:TryUnloadAssets(sc_id)
            end
          end
        end
      elseif action.ActionType == UE.EStageActionType.eScenarioToBattle and action.ActionParams and action.ActionParams:Num() >= 3 then
        local sc_id = action.ActionParams[1]
        if sc_id then
          local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
          local scenarioSystem = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys")
          if scenarioSystem then
            scenarioSystem:TryUnloadAssets(sc_id)
          end
        end
        local bf_id = action.ActionParams[3]
        if bf_id then
          local battleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
          if battleFieldModule then
            battleFieldModule:UnloadBattleFieldAssets(self.GameplayFightBattleFieldHandles[bf_id])
            self.GameplayFightBattleFieldHandles[bf_id] = nil
          end
        end
      end
    end
  end
  self.FightStagesMap[fightid] = nil
end

function s_CSM_GF_GameplayFightSystem:CacheCurrentFightParam(battleAreaID, battleAreaParam)
  self.CurrentBattleAreaID = battleAreaID
  self.CurrentFightParam = battleAreaParam
  _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:CacheCurrentFightParam battleAreaID=" .. tostring(battleAreaID) .. " battleLevelID=" .. tostring(battleAreaParam and battleAreaParam.BattleLevelID))
end

function s_CSM_GF_GameplayFightSystem:StartGameplayFight(fightid)
  if self.FightStagesMap[fightid] == nil then
    _SP.Logger.LogError("s_CSM_GF_GameplayFightSystem:StartGameplayFight no pre-created stages for fightid=" .. tostring(fightid))
    return
  end
  self.GameplayFightIsRunning = true
  self.FightStages = self.FightStagesMap[fightid] or {}
  self.FightStagesMap[fightid] = nil
  self:_DoStartStage(1)
end

function s_CSM_GF_GameplayFightSystem:_DoStartStage(index)
  local stage = self.FightStages[index]
  if nil == stage then
    self:_OnAllStagesComplete()
    return
  end
  self.CurrentStageIndex = index
  stage:SetOnStageCompleteCallback(self, self._OnStageComplete)
  self.CurrentStage = stage
  stage:OnStart()
end

function s_CSM_GF_GameplayFightSystem:_OnStageComplete()
  self.CurrentStage = nil
  local nextIndex = self.CurrentStageIndex + 1
  if nil ~= self.FightStages and nextIndex <= #self.FightStages then
    self:_DoStartStage(nextIndex)
  else
    self:_OnAllStagesComplete()
  end
end

function s_CSM_GF_GameplayFightSystem:_OnAllStagesComplete()
  self.CurrentStageIndex = 0
  if self.OnGameplayFightFinish ~= nil then
    self.OnGameplayFightFinish:Broadcast()
  end
  self.GameplayFightIsRunning = false
end

function s_CSM_GF_GameplayFightSystem:_CleanupAllStage()
  if self.CurrentStage ~= nil then
    self.CurrentStage:OnEnd()
    self.CurrentStage = nil
  end
  self.FightStages = {}
  self.FightStagesMap = {}
end

function s_CSM_GF_GameplayFightSystem:_CleanupCurrentStage()
  if self.CurrentStage ~= nil then
    self.CurrentStage:OnEnd()
    self.CurrentStage = nil
  end
end

function s_CSM_GF_GameplayFightSystem:_CleanupPendingAssetLoadDelegates()
  local battleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
  local scenarioSystem = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys")
  if self.LoadSessions then
    for _, session in pairs(self.LoadSessions) do
      if battleFieldModule then
        for bf_id, handle in pairs(session.BattleFieldLoadHandles) do
          if nil ~= handle then
            battleFieldModule:UnregisterBattleFieldAssetLoadFinishDelegate(handle)
            _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:_CleanupPendingAssetLoadDelegates - Cleaned session BattleField handle for bf_id=" .. tostring(bf_id))
          end
        end
      end
      if scenarioSystem then
        for sc_id, handle in pairs(session.ScenarioLoadHandles) do
          if nil ~= handle then
            scenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(handle)
            _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:_CleanupPendingAssetLoadDelegates - Cleaned session Scenario handle for sc_id=" .. tostring(sc_id))
          end
        end
      end
    end
    self.LoadSessions = {}
  end
  if battleFieldModule and self.SingleBattleFieldLoadHandles then
    for bf_id, handle in pairs(self.SingleBattleFieldLoadHandles) do
      if nil ~= handle then
        battleFieldModule:UnregisterBattleFieldAssetLoadFinishDelegate(handle)
        _SP.Logger.Log("s_CSM_GF_GameplayFightSystem:_CleanupPendingAssetLoadDelegates - Cleaned Single BattleField handle for bf_id=" .. tostring(bf_id))
      end
    end
    self.SingleBattleFieldLoadHandles = {}
    self.SingleBattleFieldAssetHandles = {}
  end
end

function s_CSM_GF_GameplayFightSystem:RegisterOnGameplayFightFinish(battleid, luaobj, callback)
  if self:IsGameplayFightID(battleid) then
    if self.OnGameplayFightFinish ~= nil then
      return self.OnGameplayFightFinish:Register(luaobj, callback)
    end
  else
    local battleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if nil ~= battleFieldModule then
      return battleFieldModule:RegisterOnFinishBattleField(luaobj, callback)
    end
  end
  return nil
end

function s_CSM_GF_GameplayFightSystem:UnregisterOnGameplayFightFinish(battleid, bindID)
  if self:IsGameplayFightID(battleid) then
    if self.OnGameplayFightFinish ~= nil then
      self.OnGameplayFightFinish:UnRegister(bindID)
    end
  else
    local battleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if nil ~= battleFieldModule then
      battleFieldModule:UnregisterOnFinishBattleField(bindID)
    end
  end
end

function s_CSM_GF_GameplayFightSystem:CacheBattleOverrideParam(battleAreaID, battleFieldID)
  self.OverrideParamsForWait = {BattleAreaID = battleAreaID, BattleFieldID = battleFieldID}
end

function s_CSM_GF_GameplayFightSystem:IsWaitingToStartBattle()
  return self.OverrideParamsForWait ~= nil
end

function s_CSM_GF_GameplayFightSystem:ReleaseManualWaiting_StartBattle()
  local params = self.OverrideParamsForWait
  self.OverrideParamsForWait = nil
  if params and params.BattleAreaID and params.BattleFieldID then
    local battleArea = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
    if nil ~= battleArea then
      if nil == self.CurrentFightParam then
        self.CurrentFightParam = UE.FSPGameBattleAreaParam()
      end
      self.CurrentBattleAreaID = params.BattleAreaID
      self.CurrentFightParam.BattleLevelID = params.BattleFieldID
      battleArea:StartBattleAreaWithParam(self.CurrentBattleAreaID, self.CurrentFightParam)
      battleArea:NotifyStartBattleField()
      local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
      if nil ~= BattleFieldModule and self.CurrentStageIndex then
        local FollowNextBattle = self.CurrentStageIndex + 1 <= #self.FightStages
        BattleFieldModule:SetIsFollowNextBattle(FollowNextBattle)
      end
    end
  end
end

function s_CSM_GF_GameplayFightSystem:IsGameplayFightRunning()
  return self.GameplayFightIsRunning
end

return s_CSM_GF_GameplayFightSystem

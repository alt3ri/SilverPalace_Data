local s_DT_DTG_DungeonTestGameplaySystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local FAILED_BATTLE_CLEANUP_TIMEOUT = 5.0

local function has_highscore_replay_session(reporter)
  if nil == reporter then
    return false
  end
  if type(reporter.HasReplaySession) ~= "function" then
    return true
  end
  local ok, busy = pcall(reporter.HasReplaySession, reporter)
  return not ok or true == busy
end

function s_DT_DTG_DungeonTestGameplaySystem:OnConstruct()
  self.EnterBattleNPCID = 102103
  self.CurrentState = self.SubModuleConfig.DungeonState.None
  self.OnDungeonStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDungeonResult = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMonsterCountChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.StateStr = {
    [self.SubModuleConfig.DungeonState.None] = "None",
    [self.SubModuleConfig.DungeonState.Loading] = "Loading",
    [self.SubModuleConfig.DungeonState.Ready] = "Ready",
    [self.SubModuleConfig.DungeonState.Fighting] = "Fighting",
    [self.SubModuleConfig.DungeonState.End] = "End",
    [self.SubModuleConfig.DungeonState.Settlement] = "Settlement"
  }
  self.BattleAssetLoadHandle = -1
  self.BattleAreaID = 99960101
  self.bBattleSuccess = true
  self.bForceExit = false
  self.FailedBattleCleanupStage = nil
  self.FailedBattleCleanupNextStep = nil
  self.FailedBattleCleanupWaitTime = nil
  self.FailedBattleCleanupCallbackObject = nil
  self.FailedBattleCleanupCallback = nil
  self.FailedBattleCleanupRoleManagerStateFinishHandle = nil
  self.FailedBattleCleanupWaitLeaveBattleFinish = nil
  self.FailedBattleCleanupResetDungeon = nil
end

function s_DT_DTG_DungeonTestGameplaySystem:OnInitialize(WaitingList)
  local CurrentModuleType = _SP.ModuleManager.CurrentModuleType
  if CurrentModuleType ~= _SP.CommonDefine.ModuleType.DungeonTest then
    return
  end
  _SP.Logger.Log("[DungeonTest]:initialize")
  self.BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if self.BattleFieldModule == nil then
    _SP.Logger.LogWarn("[DungeonTest]:BattleFieldModule is nil")
    return
  end
  self:_RetryHighScoreReplaySession("initialize")
  self:ToggleBattleReplay(true)
  self.BattleFieldAssetLoadHandle = self.BattleFieldModule:RegisterBattleFieldAssetLoadFinishDelegate(self, self.OnBattleFieldAssetLoaded)
  self.BattleStartHandle = self.BattleFieldModule:RegisterOnStartBattleField(self, self.OnBattleStart)
  self.BattleFinishHandle = self.BattleFieldModule:RegisterOnFinishBattleField(self, self.OnBattleFinish)
  self.FunctionalNPCModule = _SP.ModuleManager:GetSubModule("FunctionalNPCModule")
  if nil == self.FunctionalNPCModule then
    _SP.Logger.LogWarn("[DungeonTest]:FunctionalNPCModule is nil")
    return
  end
  self.GlobalTimeModule = _SP.ModuleManager:GetSubModule("GlobalTime")
  if nil == self.GlobalTimeModule then
    _SP.Logger.LogWarn(string.format("[DungeonTest]:GlobalTime is nil"))
    return
  end
  self.NPCEnterBattleModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if nil == self.NPCEnterBattleModule then
    _SP.Logger.LogWarn("[DungeonTest]:NPCEnterBattle is nil")
    return
  end
  self.AllRolesDiedBeginHandle = self.NPCEnterBattleModule:RegisterOnAllCharacterDeadInBattle(self, self.OnAllRolesDiedBegin)
  self.AllRolesDiedEndHandle = self.NPCEnterBattleModule:RegisterOnDefeatInBattle(self, self.OnAllRolesDiedEnd)
  self.LeaveBattleFinishHandle = self.NPCEnterBattleModule:RegisterOnLeaveBattleFinish(self, self.OnLeaveBattleFinish)
  self.BattleAreaSystem = _SP.ModuleManager:GetSubModule("BattleAreaSubModule")
  if nil == self.BattleAreaSystem then
    _SP.Logger.LogWarn("[DungeonTest]:BattleAreaSubModule is nil")
    return
  end
  self.BattleMonsterModule = _SP.ModuleManager:GetSubModule("BattleMonsterSubModule")
  if nil == self.BattleMonsterModule then
    _SP.Logger.LogWarn("[DungeonTest]:BattleMonsterModule is nil")
    return
  end
  self.OnMonsterSpawnHandle = self.BattleMonsterModule:RegisterOnBattleMonsterSpawn(self, self.OnMonsterSpawnOrDie)
  self.OnMonsterDiedHandle = self.BattleMonsterModule:RegisterOnBattleMonsterDied(self, self.OnMonsterSpawnOrDie)
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTickFast)
  self.CurrentDungeonID = 0
end

function s_DT_DTG_DungeonTestGameplaySystem:OnClear(WaitingList)
  self:_PrepareHighScoreReplaySessionExit()
  self:CancelHighScoreReplayCapture()
end

function s_DT_DTG_DungeonTestGameplaySystem:OnUnInitialize()
  self:CancelHighScoreReplayCapture()
  self:_RetryHighScoreReplaySession("uninitialize")
  self.CurrentDungeonID = 0
  self.CurrentState = self.SubModuleConfig.DungeonState.None
  if self.BattleFieldAssetLoadHandle ~= nil then
    self.BattleFieldModule:UnregisterBattleFieldAssetLoadFinishDelegate(self.BattleFieldAssetLoadHandle)
    self.BattleFieldAssetLoadHandle = nil
  end
  if nil ~= self.BattleStartHandle then
    self.BattleFieldModule:UnregisterOnStartBattleField(self.BattleStartHandle)
    self.BattleStartHandle = nil
  end
  if nil ~= self.BattleFinishHandle then
    self.BattleFieldModule:UnregisterOnFinishBattleField(self.BattleFinishHandle)
    self.BattleFinishHandle = nil
  end
  if nil ~= self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
  if nil ~= self.AllRolesDiedBeginHandle then
    self.NPCEnterBattleModule:UnRegisterOnAllCharacterDeadInBattle(self.AllRolesDiedBeginHandle)
    self.AllRolesDiedBeginHandle = nil
  end
  if nil ~= self.AllRolesDiedEndHandle then
    self.NPCEnterBattleModule:UnRegisterOnDefeatInBattle(self.AllRolesDiedEndHandle)
    self.AllRolesDiedEndHandle = nil
  end
  if nil ~= self.OnMonsterSpawnHandle then
    self.BattleMonsterModule:UnregisterOnBattleMonsterSpawn(self.OnMonsterSpawnHandle)
    self.OnMonsterSpawnHandle = nil
  end
  if nil ~= self.OnMonsterDiedHandle then
    self.BattleMonsterModule:UnregisterOnBattleMonsterDied(self.OnMonsterDiedHandle)
    self.OnMonsterDiedHandle = nil
  end
  if nil ~= self.LeaveBattleFinishHandle then
    self.NPCEnterBattleModule:UnBindLeaveBattleFinishCallback(self.LeaveBattleFinishHandle)
    self.LeaveBattleFinishHandle = nil
  end
  self:_UnRegisterFailedBattleCleanupRoleManagerStateFinish()
  self.FailedBattleCleanupStage = nil
  self.FailedBattleCleanupNextStep = nil
  self.FailedBattleCleanupWaitTime = nil
  self.FailedBattleCleanupCallbackObject = nil
  self.FailedBattleCleanupCallback = nil
  self.FailedBattleCleanupWaitLeaveBattleFinish = nil
  self.FailedBattleCleanupResetDungeon = nil
  self:ToggleBattleReplay(false)
end

function s_DT_DTG_DungeonTestGameplaySystem:OnActive()
  local CurrentModuleType = _SP.ModuleManager.CurrentModuleType
  if CurrentModuleType ~= _SP.CommonDefine.ModuleType.DungeonTest then
    return
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:OnCoreTickFast(DeltaTime)
  self:_TickFailedBattleCleanup(DeltaTime)
end

function s_DT_DTG_DungeonTestGameplaySystem:_RegisterFailedBattleCleanupRoleManagerStateFinish()
  self:_UnRegisterFailedBattleCleanupRoleManagerStateFinish()
  self.FailedBattleCleanupRoleManagerStateFinishHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerStateFinish, self, self._OnFailedBattleCleanupRoleManagerStateFinish)
end

function s_DT_DTG_DungeonTestGameplaySystem:_UnRegisterFailedBattleCleanupRoleManagerStateFinish()
  if self.FailedBattleCleanupRoleManagerStateFinishHandle ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.FailedBattleCleanupRoleManagerStateFinishHandle)
    self.FailedBattleCleanupRoleManagerStateFinishHandle = nil
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:_GetRoleManagerModule()
  return _SP.ModuleManager:GetSubModule("RoleManager")
end

function s_DT_DTG_DungeonTestGameplaySystem:_GetAutoFightTeamSystem()
  local PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  return PlayerDetailDataModule and PlayerDetailDataModule:GetSubModuleSystem("AutoFightTeam")
end

function s_DT_DTG_DungeonTestGameplaySystem:_IsRoleManagerInBattleState()
  local RoleManagerModule = self:_GetRoleManagerModule()
  if nil == RoleManagerModule then
    return false
  end
  local state = RoleManagerModule:GetRoleOuterState()
  return state == UE.ESPRoleState.Battle or state == UE.ESPRoleState.HilbertBattle
end

function s_DT_DTG_DungeonTestGameplaySystem:_NeedPrepareCurrentBattleForNewDungeon()
  local DungeonState = self.SubModuleConfig.DungeonState
  return self:_IsRoleManagerInBattleState() or self.CurrentState == DungeonState.Fighting or self.CurrentState == DungeonState.End
end

function s_DT_DTG_DungeonTestGameplaySystem:_ResetCurrentBattleForNewDungeon()
  if self.CurrentEnterBattleNPCData ~= nil then
    self:ClearEnterBattleNPC()
  end
  if nil ~= self.BattleFieldModule and nil ~= self.BattleAssetLoadHandle and self.BattleAssetLoadHandle > 0 then
    self.BattleFieldModule:UnloadBattleFieldAssets(self.BattleAssetLoadHandle)
  end
  self.BattleAssetLoadHandle = -1
  self.bCreateBattleArea = false
  self.bForceExit = false
  self.CurrentDungeonID = 0
  self.bBattleSuccess = true
  if self.CurrentState ~= self.SubModuleConfig.DungeonState.None then
    self:ChangeDungeonState(self.SubModuleConfig.DungeonState.None)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:_CompleteFailedBattleCleanup(success, error_msg)
  local callback_object = self.FailedBattleCleanupCallbackObject
  local callback = self.FailedBattleCleanupCallback
  self:_UnRegisterFailedBattleCleanupRoleManagerStateFinish()
  self.FailedBattleCleanupStage = nil
  self.FailedBattleCleanupNextStep = nil
  self.FailedBattleCleanupWaitTime = nil
  self.FailedBattleCleanupCallbackObject = nil
  self.FailedBattleCleanupCallback = nil
  self.FailedBattleCleanupWaitLeaveBattleFinish = nil
  self.FailedBattleCleanupResetDungeon = nil
  if nil ~= callback then
    callback(callback_object, success, error_msg)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:_RecreateFailedBattleAutoFightTeam()
  if self.FailedBattleCleanupStage == "TeamUp" then
    return
  end
  local AutoFightTeamSystem = self:_GetAutoFightTeamSystem()
  if nil == AutoFightTeamSystem then
    self:_CompleteFailedBattleCleanup(false, "AutoFightTeam system is nil")
    return
  end
  self.FailedBattleCleanupStage = "TeamUp"
  self.FailedBattleCleanupWaitTime = 0
  local success, error_msg = AutoFightTeamSystem:RecreateCurrentTeamWithCurrentData(true, true)
  if not success then
    self:_CompleteFailedBattleCleanup(false, error_msg)
    return
  end
  if nil == self:_GetRoleManagerModule() then
    self:_CompleteFailedBattleCleanup(true)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:_OnFailedBattleExited()
  if self.FailedBattleCleanupResetDungeon then
    self:_ResetCurrentBattleForNewDungeon()
  end
  if self.FailedBattleCleanupNextStep == "Restart" then
    self:_RecreateFailedBattleAutoFightTeam()
  else
    self:_CompleteFailedBattleCleanup(true)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:_TickFailedBattleCleanup(DeltaTime)
  if self.FailedBattleCleanupStage == nil then
    return
  end
  self.FailedBattleCleanupWaitTime = (self.FailedBattleCleanupWaitTime or 0) + (DeltaTime or 0)
  if self.FailedBattleCleanupStage == "ExitBattle" then
    if not self.FailedBattleCleanupWaitLeaveBattleFinish and not self:_IsRoleManagerInBattleState() then
      self:_OnFailedBattleExited()
    elseif self.FailedBattleCleanupWaitTime > FAILED_BATTLE_CLEANUP_TIMEOUT then
      _SP.Logger.LogWarn("[DungeonTest]:wait battle cleanup exit timeout, continue cleanup.")
      self:_OnFailedBattleExited()
    end
  elseif self.FailedBattleCleanupStage == "TeamUp" and self.FailedBattleCleanupWaitTime > FAILED_BATTLE_CLEANUP_TIMEOUT then
    self:_CompleteFailedBattleCleanup(false, "Wait AutoFight team rebuild timeout")
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:_OnFailedBattleCleanupRoleManagerStateFinish(state)
  _SP.Logger.LogWithGFrameNumber("[DungeonTest]:battle cleanup role manager state finish: %s", tostring(state))
  if self.FailedBattleCleanupStage == "ExitBattle" and (state == UE.ESPRoleState.Battle or state == UE.ESPRoleState.HilbertBattle) then
    if not self.FailedBattleCleanupWaitLeaveBattleFinish then
      self:_OnFailedBattleExited()
    end
  elseif self.FailedBattleCleanupStage == "TeamUp" and state == UE.ESPRoleState.TeamUp then
    self:_CompleteFailedBattleCleanup(true)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:_PrepareFailedBattle(next_step, callback_object, callback, exit_reason)
  if self.FailedBattleCleanupStage ~= nil then
    return false, "Failed battle cleanup is already running"
  end
  if self.bBattleSuccess ~= false then
    if nil ~= callback then
      callback(callback_object, true)
    end
    return true, nil
  end
  self.FailedBattleCleanupStage = "ExitBattle"
  self.FailedBattleCleanupNextStep = next_step
  self.FailedBattleCleanupWaitTime = 0
  self.FailedBattleCleanupCallbackObject = callback_object
  self.FailedBattleCleanupCallback = callback
  self.FailedBattleCleanupWaitLeaveBattleFinish = false
  self.FailedBattleCleanupResetDungeon = false
  self:_RegisterFailedBattleCleanupRoleManagerStateFinish()
  local WorldStateManager = _SP.GetSPGameSystem(UE.USPWorldStateManager)
  if nil ~= WorldStateManager then
    WorldStateManager:OnDieEnd()
  end
  if nil ~= self.NPCEnterBattleModule then
    self.NPCEnterBattleModule:ForceExitBattleImmediate(exit_reason)
  end
  if not self:_IsRoleManagerInBattleState() then
    self:_OnFailedBattleExited()
  end
  return true, nil
end

function s_DT_DTG_DungeonTestGameplaySystem:MoveCharacterToDefaultLocation()
  _SP.Logger.Log("[DungeonTest]:move character")
  local TransmitSystemModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil == TransmitSystemModule then
    _SP.Logger.LogWarn("[DungeonTest]:TransmitSystem is nil")
    return
  end
  if not self.bBattleSuccess then
    _SP.GetSPGameSystem(UE.USPWorldStateManager):OnDieEnd()
  end
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(-500, 500, 0), _SP.BaseType.FRotator:new(0, 0, 0))
  local transmitOpts = {bPlayFadeIn = false}
  transmitOpts.bCombatFailure = not self.bBattleSuccess
  transmitOpts.bUseBirdEffect = false
  TransmitSystemModule:TransmitByTransform(Transform, transmitOpts)
end

function s_DT_DTG_DungeonTestGameplaySystem:ChangeDungeonState(NewState)
  _SP.Logger.Log(string.format("[DungeonTest]:state change,[%s]->[%s]", self.StateStr[self.CurrentState], self.StateStr[NewState]))
  local LastState = self.CurrentState
  self.CurrentState = NewState
  self.OnDungeonStateChange:Broadcast(LastState, self.CurrentState)
end

function s_DT_DTG_DungeonTestGameplaySystem:LoadBattleFieldAsset()
  self:ChangeDungeonState(self.SubModuleConfig.DungeonState.Loading)
  if self.BattleAssetLoadHandle < 0 then
    _SP.Logger.Log(string.format("[DungeonTest]:load battle field,id:[%d]", self.CurrentDungeonID))
    self.BattleAssetLoadHandle = self.BattleFieldModule:LoadBattleFieldAssets(self.CurrentDungeonID, false, nil, "DungeonTestGameplay")
  else
    local bIsLoaded, bIsLoading = self.BattleFieldModule:IsBattleFieldAssetsLoaded(self.BattleAssetLoadHandle)
    if bIsLoaded then
      _SP.Logger.Log(string.format("[DungeonTest]:battle field asset has loaded,id:[%d]", self.CurrentDungeonID))
      self:CreateEnterBattleNPC()
      return
    end
    if not bIsLoading then
      _SP.Logger.Log(string.format("[DungeonTest]:load battle field,id:[%d]", self.CurrentDungeonID))
      self.BattleAssetLoadHandle = self.BattleFieldModule:LoadBattleFieldAssets(self.CurrentDungeonID, false, nil, "DungeonTestGameplay")
    else
      _SP.Logger.Log(string.format("[DungeonTest]:battle field asset is loading,id:[%d]", self.CurrentDungeonID))
    end
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:OnBattleFieldAssetLoaded(AssetLoadHandle)
  if AssetLoadHandle == self.BattleAssetLoadHandle then
    _SP.Logger.Log(string.format("[DungeonTest]:battle field load finish,id:[%d] handle[%d]", self.CurrentDungeonID, AssetLoadHandle))
    self:CreateEnterBattleNPC()
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:CreateEnterBattleNPC()
  _SP.Logger.Log("[DungeonTest]:create enter battle npc")
  local NPCData = {
    ID = self.EnterBattleNPCID,
    Position = _SP.BaseType.FVector:new(0, 0, 0),
    Rotation = _SP.BaseType.FRotator:new(0, 0, 0),
    Type = _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.NormalConversationNPC,
    TemplateID = self.EnterBattleNPCID
  }
  self.CurrentEnterBattleNPCData = NPCData
  local Callback = {
    func = self.OnEnterBattleNPCCreate,
    object = self
  }
  self.FunctionalNPCModule:CustomInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData, Callback)
end

function s_DT_DTG_DungeonTestGameplaySystem:OnEnterBattleNPCCreate(NPCID)
  if NPCID == self.EnterBattleNPCID then
    self:ChangeDungeonState(self.SubModuleConfig.DungeonState.Ready)
    self:MoveCharacterToDefaultLocation()
    _SP.Logger.Log("[DungeonTest]:enter battle npc create finish")
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:ClearEnterBattleNPC()
  _SP.Logger.Log("[DungeonTest]:clear npc")
  if self.CurrentEnterBattleNPCData ~= nil then
    self.FunctionalNPCModule:CustomInstanceStateChange(UE.ESPLEInstancesState.Deactive, self.CurrentEnterBattleNPCData)
    self.FunctionalNPCModule:CustomInstanceStateChange(UE.ESPLEInstancesState.Unload, self.CurrentEnterBattleNPCData)
    self.CurrentEnterBattleNPCData = nil
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:ToggleBattleReplay(Enable)
  local reporter = self.HighScoreReplayReporter or _SP.DungeonTestReportSystem
  if self.HighScoreReplaySession ~= nil or has_highscore_replay_session(reporter) then
    _SP.Logger.LogWarn("[DungeonTestHighScore] Replay settings retained until real battle exit; mode toggle deferred")
    return
  end
  if Enable then
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.Enabled 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.WriteOnEnd 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.FlushInterval 15")
  else
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.Enabled 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.WriteOnEnd 0")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), "sp.Replay.FlushInterval 0")
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:OnBattleStart(BattleFieldID)
  if self.CurrentDungeonID == BattleFieldID then
    self:_PrepareHighScoreReplaySessionExit()
    _SP.Logger.Log(string.format("[DungeonTest]:battle start,id:[%d]", BattleFieldID))
    self.bBattleSuccess = true
    self:ClearEnterBattleNPC()
    self:ChangeDungeonState(self.SubModuleConfig.DungeonState.Fighting)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:OnMonsterSpawnOrDie()
  local TotalCount = self.BattleFieldModule:GetMonsterNumOfCurrentBattleLevel() or 0
  local KilledCount = self.BattleFieldModule:GetKilledMonsterNumOfCurrentBattleLevel() or 0
  self.OnMonsterCountChange:Broadcast(TotalCount, KilledCount)
  _SP.Logger.Log(string.format("[DungeonTest]:monster count:[%d/%d]", KilledCount, TotalCount))
end

function s_DT_DTG_DungeonTestGameplaySystem:OnBattleFinish(BattleFieldID)
  if self.CurrentDungeonID == BattleFieldID then
    local current_state = self.CurrentState
    if current_state == self.SubModuleConfig.DungeonState.None or current_state == self.SubModuleConfig.DungeonState.Loading or current_state == self.SubModuleConfig.DungeonState.Ready then
      _SP.Logger.Log(string.format("[DungeonTest]:battle field finish ignored by state,id:[%d],state:[%s]", BattleFieldID, tostring(self.StateStr[current_state])))
      return
    end
    if self.FailedBattleCleanupStage ~= nil then
      _SP.Logger.Log(string.format("[DungeonTest]:battle field finish ignored during cleanup,id:[%d]", BattleFieldID))
      return
    end
    _SP.Logger.Log(string.format("[DungeonTest]:battle field finish,id:[%d]", BattleFieldID))
    self:ChangeDungeonState(self.SubModuleConfig.DungeonState.End)
    self:ClearBattleArea()
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:OnAllRolesDiedBegin()
  _SP.Logger.Log("[DungeonTest]:all roles died begin")
  self:ChangeDungeonState(self.SubModuleConfig.DungeonState.End)
  self.bBattleSuccess = false
end

function s_DT_DTG_DungeonTestGameplaySystem:ClearBattleArea()
  if self.bCreateBattleArea then
    self.BattleAreaSystem:DestroyBattleAreaForDungeon(self.BattleAreaID)
    self.bCreateBattleArea = false
  end
  if self.bForceExit == true then
    self.NPCEnterBattleModule:ForceExitBattleImmediate("DungeonTest")
  else
    self.NPCEnterBattleModule:NormalExitBattle(true)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:OnAllRolesDiedEnd()
  _SP.Logger.Log("[DungeonTest]:all roles died end")
  self:FinishBattle()
end

function s_DT_DTG_DungeonTestGameplaySystem:OnLeaveBattleFinish()
  _SP.Logger.Log("[DungeonTest]:leave battle finish")
  local current_state = self.CurrentState
  if current_state == self.SubModuleConfig.DungeonState.None or current_state == self.SubModuleConfig.DungeonState.Loading or current_state == self.SubModuleConfig.DungeonState.Ready then
    _SP.Logger.Log(string.format("[DungeonTest]:leave battle finish ignored by state,state:[%s]", tostring(self.StateStr[current_state])))
    return
  end
  local b_finish_cleanup = self.FailedBattleCleanupStage == "ExitBattle" and self.FailedBattleCleanupWaitLeaveBattleFinish
  self:FinishBattle()
  if b_finish_cleanup and self.FailedBattleCleanupStage == "ExitBattle" then
    self:_OnFailedBattleExited()
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:FinishBattle()
  _SP.Logger.Log("[DungeonTest]:finish current battle")
  self:_PrepareHighScoreReplaySessionExit()
  self.BattleFieldModule:EndCurrentBattle()
  self:_RetryHighScoreReplaySession("finish")
  if self.bForceExit == false then
    self.OnDungeonResult:Broadcast(self.bBattleSuccess)
    self:ChangeDungeonState(self.SubModuleConfig.DungeonState.Settlement)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:_PrepareHighScoreReplaySessionExit()
  local capture = self.HighScoreReplaySession
  if not capture or capture.session_released == true then
    return
  end
  local reporter = self.HighScoreReplayReporter or _SP.DungeonTestReportSystem
  if not reporter or type(reporter.PrepareReplaySessionExit) ~= "function" then
    return
  end
  local ok, completion = pcall(function()
    local manager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
    local battlefield = manager and manager:GetGameSystem(UE.USPBattleFieldSystem.StaticClass())
    return reporter.PrepareReplaySessionExit(battlefield, capture)
  end)
  if not ok then
    _SP.Logger.LogWarn("[DungeonTestHighScore] Replay exit proof could not be prepared: %s", tostring(completion))
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:_RetryHighScoreReplaySession(reason)
  local capture = self.HighScoreReplaySession
  local reporter = self.HighScoreReplayReporter or _SP.DungeonTestReportSystem
  if capture and capture.session_released == true then
    self.HighScoreReplaySession = nil
    self.HighScoreReplayReporter = nil
    return true
  end
  if not capture and not has_highscore_replay_session(reporter) then
    self.HighScoreReplayReporter = nil
    return true
  end
  if not reporter or type(reporter.RetryReplaySessionRelease) ~= "function" then
    _SP.Logger.LogWarn("[DungeonTestHighScore] Replay cleanup unavailable at %s; ownership retained", tostring(reason))
    return false
  end
  local ok, released, error_message = pcall(reporter.RetryReplaySessionRelease, reporter, capture)
  if ok and released then
    self.HighScoreReplaySession = nil
    self.HighScoreReplayReporter = nil
    return true
  end
  _SP.Logger.LogWarn("[DungeonTestHighScore] Replay cleanup deferred at %s: %s", tostring(reason), tostring(ok and error_message or released))
  return false
end

function s_DT_DTG_DungeonTestGameplaySystem:RefreshBattleAreaID()
  local DungeonBattleFieldModule = _SP.ModuleManager:GetSubModule("DungeonBattleField")
  local ResolvedBattleAreaID = nil ~= DungeonBattleFieldModule and DungeonBattleFieldModule:GetBattleAreaID() or nil
  if nil ~= ResolvedBattleAreaID then
    self.BattleAreaID = ResolvedBattleAreaID
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:StartBattle()
  _SP.Logger.Log("[DungeonTest]:start battle")
  if self.BattleAssetLoadHandle ~= nil and self.BattleAssetLoadHandle > 0 then
    self:_RetryHighScoreReplaySession("start")
    self.HighScoreReplayCapture = nil
    local reporter = _SP.DungeonTestReportSystem
    if reporter and not self.HighScoreReplaySession and not has_highscore_replay_session(reporter) then
      local ok, capture, error_message = pcall(reporter.ArmReplayCapture, reporter, self.CurrentDungeonID)
      if ok and type(capture) == "table" then
        if capture.session_owned == true then
          self.HighScoreReplaySession = capture
          self.HighScoreReplayReporter = reporter
        end
        if true == capture.armed and capture.session_owned == true and true ~= capture.cancelled then
          self.HighScoreReplayCapture = capture
        else
          _SP.Logger.LogWarn("[DungeonTestHighScore] Replay capture was not armed; score reporting continues")
        end
      else
        _SP.Logger.LogWarn("[DungeonTestHighScore] Replay arm failed: %s", tostring(ok and error_message or capture))
      end
    elseif reporter then
      _SP.Logger.LogWarn("[DungeonTestHighScore] Previous replay session is still owned; skipping this battle's capture")
    end
    self:RefreshBattleAreaID()
    self.BattleAreaSystem:CreateBattleAreaForDungeon(self.BattleAreaID, self.CurrentDungeonID)
    self.bCreateBattleArea = true
    self.bForceExit = false
    local BattleOverrideParam = {
      BattleAreaID = self.BattleAreaID,
      BattleFieldID = self.CurrentDungeonID,
      BattleAssetLoadHandle = self.BattleAssetLoadHandle
    }
    self.NPCEnterBattleModule:StartBattle(BattleOverrideParam)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:TakeHighScoreReplayCapture()
  local capture = self.HighScoreReplayCapture
  self.HighScoreReplayCapture = nil
  if type(capture) == "table" and capture.armed == true and true == capture.session_owned and true ~= capture.cancelled then
    return capture
  end
  return nil
end

function s_DT_DTG_DungeonTestGameplaySystem:CancelHighScoreReplayCapture()
  local capture = self:TakeHighScoreReplayCapture()
  local reporter = self.HighScoreReplayReporter or _SP.DungeonTestReportSystem
  if reporter then
    if capture then
      pcall(reporter.CancelReplayCapture, reporter, capture)
    end
    if self.HighScoreReplaySession then
      pcall(reporter.CancelReplayCapture, reporter, self.HighScoreReplaySession)
    end
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:StartDungeon(ID)
  if nil == ID then
    _SP.Logger.LogWarn("[DungeonTest]:start dungeon,invalid dungeon id")
    return
  end
  _SP.Logger.Log(string.format("[DungeonTest]:start dungeon,NewID:[%d],current ID:[%d],current state:[%s]", ID, self.CurrentDungeonID, self.StateStr[self.CurrentState]))
  local bSameBattle = 0 == self.CurrentDungeonID or self.CurrentDungeonID == ID
  if self.CurrentState == self.SubModuleConfig.DungeonState.None then
    self.CurrentDungeonID = ID
    self:LoadBattleFieldAsset()
  elseif self.CurrentState == self.SubModuleConfig.DungeonState.Loading then
  elseif self.CurrentState == self.SubModuleConfig.DungeonState.Ready then
    if not bSameBattle then
      self:ClearEnterBattleNPC()
      self.BattleFieldModule:UnloadBattleFieldAssets(self.BattleAssetLoadHandle)
      self.BattleAssetLoadHandle = -1
      self.CurrentDungeonID = ID
      self:LoadBattleFieldAsset()
    end
  elseif self.CurrentState == self.SubModuleConfig.DungeonState.Fighting then
    self.bForceExit = true
    self:ClearBattleArea()
    if not bSameBattle then
      self.BattleFieldModule:UnloadBattleFieldAssets(self.BattleAssetLoadHandle)
      self.BattleAssetLoadHandle = -1
      self.CurrentDungeonID = ID
    end
    self:LoadBattleFieldAsset()
  elseif self.CurrentState == self.SubModuleConfig.DungeonState.End then
  elseif self.CurrentState == self.SubModuleConfig.DungeonState.Settlement then
    if not bSameBattle then
      self.BattleFieldModule:UnloadBattleFieldAssets(self.BattleAssetLoadHandle)
      self.BattleAssetLoadHandle = -1
      self.CurrentDungeonID = ID
    end
    self:LoadBattleFieldAsset()
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:IsDungeonReady(ID)
  return self.CurrentDungeonID == ID and self.CurrentState == self.SubModuleConfig.DungeonState.Ready
end

function s_DT_DTG_DungeonTestGameplaySystem:PrepareFailedBattleForRestart(callback_object, callback)
  return self:_PrepareFailedBattle("Restart", callback_object, callback, "DungeonTest-Restart")
end

function s_DT_DTG_DungeonTestGameplaySystem:PrepareFailedBattleForSelectDungeon(callback_object, callback)
  return self:_PrepareFailedBattle("SelectDungeon", callback_object, callback, "DungeonTest-SelectDungeon")
end

function s_DT_DTG_DungeonTestGameplaySystem:NeedPrepareCurrentBattleForNewDungeon()
  return self:_NeedPrepareCurrentBattleForNewDungeon()
end

function s_DT_DTG_DungeonTestGameplaySystem:PrepareCurrentBattleForNewDungeon(callback_object, callback)
  if self.FailedBattleCleanupStage ~= nil then
    return false, "Battle cleanup is already running"
  end
  if not self:_NeedPrepareCurrentBattleForNewDungeon() then
    if nil ~= callback then
      callback(callback_object, true)
    end
    return true, nil
  end
  self.FailedBattleCleanupStage = "ExitBattle"
  self.FailedBattleCleanupNextStep = "SelectDungeon"
  self.FailedBattleCleanupWaitTime = 0
  self.FailedBattleCleanupCallbackObject = callback_object
  self.FailedBattleCleanupCallback = callback
  self.FailedBattleCleanupWaitLeaveBattleFinish = true
  self.FailedBattleCleanupResetDungeon = true
  self:_RegisterFailedBattleCleanupRoleManagerStateFinish()
  self.bForceExit = true
  self:ClearBattleArea()
  return true, nil
end

function s_DT_DTG_DungeonTestGameplaySystem:RegisterDungeonStateChange(luaobject, callback, ...)
  if self.OnDungeonStateChange ~= nil then
    return self.OnDungeonStateChange:Register(luaobject, callback, ...)
  end
  return -1
end

function s_DT_DTG_DungeonTestGameplaySystem:UnRegisterDungeonStateChange(BindID)
  if self.OnDungeonStateChange ~= nil then
    self.OnDungeonStateChange:UnRegister(BindID)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:RegisterMonsterCountChange(luaobject, callback, ...)
  if self.OnMonsterCountChange ~= nil then
    return self.OnMonsterCountChange:Register(luaobject, callback, ...)
  end
  return -1
end

function s_DT_DTG_DungeonTestGameplaySystem:UnRegisterMonsterCountChange(BindID)
  if self.OnMonsterCountChange ~= nil then
    self.OnMonsterCountChange:UnRegister(BindID)
  end
end

function s_DT_DTG_DungeonTestGameplaySystem:RegisterDungeonResult(luaobject, callback, ...)
  if self.OnDungeonResult ~= nil then
    return self.OnDungeonResult:Register(luaobject, callback, ...)
  end
  return -1
end

function s_DT_DTG_DungeonTestGameplaySystem:UnRegisterDungeonResult(BindID)
  if self.OnDungeonResult ~= nil then
    self.OnDungeonResult:UnRegister(BindID)
  end
end

return s_DT_DTG_DungeonTestGameplaySystem

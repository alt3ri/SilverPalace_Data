local s_BW_WEE_WorldEnemyEncounter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local BattleState = require("Module/MainModule_BigWorld/SM_BW_WorldEnemyEncounter/SMC_BW_WorldEnemyEncounter").WorldBattleState
local BattleNetWorkState = {
  None = 0,
  Entering = 1,
  InBattle = 2,
  Leaving = 3
}

local function IsBattleAlreadyExistRet(ret)
  local enumCode = _SP.MsgEnum and _SP.MsgEnum.EnmTextCode and _SP.MsgEnum.EnmTextCode.ENM_TEXT_BATTLE_ALEARDY_EXIST or 2900
  return nil ~= ret and ret == enumCode
end

local function IsNetConnectedNotReconnecting()
  local net = _SP.NetWork
  if not net or not net:IsNetMode() then
    return false
  end
  local connectObj = net.ConnectObj
  return net.Established == true and (nil == connectObj or true ~= connectObj.ReConnecting)
end

local BattleStateName = {
  [0] = "None",
  [1] = "Prepare",
  [2] = "Started",
  [3] = "Finish",
  [4] = "Ended"
}
local BattleNetWorkStateName = {
  [0] = "None",
  [1] = "Entering",
  [2] = "InBattle",
  [3] = "Leaving"
}
local _BattleTypeNameCache, _BattleResultNameCache

local function _StripEnumPrefix(name, prefix)
  if not name then
    return "?"
  end
  local short = name:gsub("^" .. prefix, "")
  short = short:gsub("(%w)(%w*)_?", function(a, b)
    return a .. b:lower()
  end)
  return short
end

local function GetBattleTypeName(v)
  if nil == _BattleTypeNameCache then
    _BattleTypeNameCache = _SP.DataManager:CreateReverseLookupTable(_SP.MsgEnum.EBattleType)
  end
  return _StripEnumPrefix(_BattleTypeNameCache[v], "ENM_BATTLE_TYPE_")
end

local function GetBattleResultName(v)
  if nil == _BattleResultNameCache then
    _BattleResultNameCache = _SP.DataManager:CreateReverseLookupTable(_SP.MsgEnum.EBattleResultType)
  end
  return _StripEnumPrefix(_BattleResultNameCache[v], "ENM_BATTLE_RESULT_TYPE_")
end

local function FmtType(v)
  return string.format("%s(%s)", GetBattleTypeName(v), tostring(v))
end

local function FmtResult(v)
  return string.format("%s(%s)", GetBattleResultName(v), tostring(v))
end

local function FmtState(v)
  return BattleStateName[v] or tostring(v)
end

local function FmtNet(v)
  return BattleNetWorkStateName[v] or tostring(v)
end

local function FmtCtx(ctx)
  if not ctx then
    return "<no-ctx>"
  end
  return string.format("Type=%s Flow=%s Field=%s State=%s", FmtType(ctx.BattleType), tostring(ctx.BattleFlowType), tostring(ctx.BattleFieldID), FmtState(ctx.State))
end

local PrepareConditionPool = {}
local FinishConditionPool = {}
local EndConditionPool = {}
local BattlePrepareCondition = {}
BattlePrepareCondition.__index = BattlePrepareCondition

function BattlePrepareCondition:New(Name)
  for _, condition in pairs(PrepareConditionPool) do
    if condition.Name == nil then
      condition.Name = Name
      return condition
    end
  end
  local instance = {Name = Name}
  setmetatable(instance, BattlePrepareCondition)
  table.insert(PrepareConditionPool, instance)
  return instance
end

function BattlePrepareCondition:RegisterOuterEvents()
  local RegisterFuncName = string.format("ConditionRegister_%s", self.Name)
  if self[RegisterFuncName] then
    _SP.Logger.LogFormat("[WEE][Cond] Register Prepare:%s", self.Name)
    self[RegisterFuncName](self)
  else
    _SP.Logger.LogError("[WEE][Cond] Register Prepare:%s FAILED | no ConditionRegister_%s function", self.Name, self.Name)
  end
end

function BattlePrepareCondition:Reset()
  if self.Name then
    local UnRegFuncName = string.format("ConditionUnRegister_%s", self.Name)
    if self[UnRegFuncName] then
      self[UnRegFuncName](self)
    else
      _SP.Logger.LogError("[WEE][Cond] Prepare:Reset | no %s function for Name=%s, skip unregister", UnRegFuncName, tostring(self.Name))
    end
  end
  for k, _ in pairs(self) do
    self[k] = nil
  end
end

local BattleFinishCondition = {}
BattleFinishCondition.__index = BattleFinishCondition

function BattleFinishCondition:New(Name)
  for _, condition in pairs(FinishConditionPool) do
    if condition.Name == nil then
      condition.Name = Name
      condition.Result = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID
      return condition
    end
  end
  local instance = {
    Name = Name,
    Result = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID
  }
  setmetatable(instance, BattleFinishCondition)
  table.insert(FinishConditionPool, instance)
  return instance
end

function BattleFinishCondition:RegisterOuterEvents()
  local RegisterFuncName = string.format("ConditionRegister_%s", self.Name)
  if self[RegisterFuncName] then
    _SP.Logger.LogFormat("[WEE][Cond] Register Finish:%s", self.Name)
    self[RegisterFuncName](self)
  else
    _SP.Logger.LogError("[WEE][Cond] Register Finish:%s FAILED | no ConditionRegister_%s function", self.Name, self.Name)
  end
end

function BattleFinishCondition:GetBattleResult()
  return self.Result
end

function BattleFinishCondition:Reset()
  if self.Name then
    local UnRegFuncName = string.format("ConditionUnRegister_%s", self.Name)
    if self[UnRegFuncName] then
      self[UnRegFuncName](self)
    else
      _SP.Logger.LogError("[WEE][Cond] Finish:Reset | no %s function for Name=%s, skip unregister", UnRegFuncName, tostring(self.Name))
    end
  end
  for k, _ in pairs(self) do
    self[k] = nil
  end
  self.Result = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID
end

local BattleEndCondition = {}
BattleEndCondition.__index = BattleEndCondition

function BattleEndCondition:New(Name)
  for _, condition in pairs(EndConditionPool) do
    if condition.Name == nil then
      condition.Name = Name
      return condition
    end
  end
  local instance = {Name = Name, bCompleted = false}
  setmetatable(instance, BattleEndCondition)
  table.insert(EndConditionPool, instance)
  return instance
end

function BattleEndCondition:RegisterOuterEvents()
  local RegisterFuncName = string.format("ConditionRegister_%s", self.Name)
  if self[RegisterFuncName] then
    _SP.Logger.LogFormat("[WEE][Cond] Register End:%s", self.Name)
    self[RegisterFuncName](self)
  else
    _SP.Logger.LogError("[WEE][Cond] Register End:%s FAILED | no ConditionRegister_%s function", self.Name, self.Name)
  end
end

function BattleEndCondition:Reset()
  if self.Name then
    local UnRegFuncName = string.format("ConditionUnRegister_%s", self.Name)
    if self[UnRegFuncName] then
      self[UnRegFuncName](self)
    else
      _SP.Logger.LogError("[WEE][Cond] End:Reset | no %s function for Name=%s, skip unregister", UnRegFuncName, tostring(self.Name))
    end
  end
  for k, _ in pairs(self) do
    self[k] = nil
  end
end

function BattlePrepareCondition:ConditionRegister_CountDown()
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    _SP.Logger.LogError("[WEE][Cond] Prepare:CountDown register FAILED | BattleFieldModule is nil")
    return
  end
  self.BattleFieldStartHandle = BattleFieldModule:RegisterOnStartBattleField(self, self.ConditionListenerCallback_CountDown)
  if not self.elapsedTime then
    self.elapsedTime = 0.0
  end
end

function BattlePrepareCondition:ConditionUnRegister_CountDown()
  self.elapsedTime = nil
  if self.BattleFieldStartHandle then
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      BattleFieldModule:UnregisterOnStartBattleField(self.BattleFieldStartHandle)
      self.BattleFieldStartHandle = nil
    else
      _SP.Logger.LogError("[WEE][Cond] Prepare:CountDown unregister FAILED | BattleFieldModule is nil")
    end
  end
end

function BattlePrepareCondition:ConditionTick_CountDown(deltaSeconds)
  if self.elapsedTime then
    self.elapsedTime = self.elapsedTime + deltaSeconds
  end
  if not self.BattleFieldStartHandle and self.elapsedTime >= 1.5 then
    self.bCompleted = true
  end
end

function BattlePrepareCondition:ConditionListenerCallback_CountDown()
  if self.BattleFieldStartHandle then
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if nil ~= BattleFieldModule then
      BattleFieldModule:UnregisterOnStartBattleField(self.BattleFieldStartHandle)
      self.BattleFieldStartHandle = nil
    else
      _SP.Logger.LogError("[WEE][Cond] Prepare:CountDown unregister FAILED | BattleFieldModule is nil")
    end
  end
end

local SWITCH_TMP_TEAM_PREPARE_TIMEOUT = 15.0

function BattlePrepareCondition:ConditionRegister_SwitchTmpTeam()
  self.bDidSwitch = false
  self.elapsedTime = 0.0
  local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  local ExtraInfo = WorldEnemyEncounterModule and WorldEnemyEncounterModule:GetCurrentBattleExtraInfo()
  local TmpTeam = ExtraInfo and ExtraInfo.TmpTeam
  if not TmpTeam then
    self.bCompleted = true
    return
  end
  local PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("[WEE][Cond] Prepare:SwitchTmpTeam | PlayerDetailDataModule is nil, proceed with current team")
    self.bCompleted = true
    return
  end
  self.PlayerDetailDataModule = PlayerDetailDataModule
  self.SwitchHandle = PlayerDetailDataModule:RegisterSwitchTempTeamDelegate(self, self.ConditionListenerCallback_SwitchTmpTeam)
  self.bDidSwitch = true
  _SP.Logger.LogFormat("[WEE][Cond] Prepare:SwitchTmpTeam | SwitchTempTeamFromLA src=%s src_ext=%s", tostring(TmpTeam.src), tostring(TmpTeam.src_ext))
  PlayerDetailDataModule:SwitchTempTeamFromLA({
    src = TmpTeam.src,
    src_ext = TmpTeam.src_ext
  })
end

function BattlePrepareCondition:ConditionListenerCallback_SwitchTmpTeam()
  _SP.Logger.Log("[WEE][Cond] Prepare:SwitchTmpTeam | OnSwitchTempTeam received -> completed")
  self.bCompleted = true
end

function BattlePrepareCondition:ConditionTick_SwitchTmpTeam(deltaSeconds)
  self.elapsedTime = (self.elapsedTime or 0.0) + deltaSeconds
  if self.elapsedTime >= SWITCH_TMP_TEAM_PREPARE_TIMEOUT then
    _SP.Logger.LogWarn("[WEE][Cond] Prepare:SwitchTmpTeam | TIMEOUT %.1fs, proceed with current team", self.elapsedTime)
    self.bCompleted = true
  end
end

function BattlePrepareCondition:ConditionUnRegister_SwitchTmpTeam()
  if self.SwitchHandle and self.PlayerDetailDataModule then
    self.PlayerDetailDataModule:UnRegisterSwitchTempTeamDelegate(self.SwitchHandle)
  end
  if self.bDidSwitch and self.PlayerDetailDataModule then
    _SP.Logger.Log("[WEE][Cond] Prepare:SwitchTmpTeam | UnRegister -> SwitchTempTeamToMainTeam")
    self.PlayerDetailDataModule:SwitchTempTeamToMainTeam()
  end
end

function BattleFinishCondition:ConditionRegister_TeamDie()
  self.TeamDieHandle = _SP.ModuleManager:GetSubModule("NPCEnterBattle"):RegisterOnAllCharacterDeadInBattle(self, self.ConditionListenerCallback_TeamDie)
end

function BattleFinishCondition:ConditionUnRegister_TeamDie()
  if self.TeamDieHandle then
    _SP.ModuleManager:GetSubModule("NPCEnterBattle"):UnRegisterOnAllCharacterDeadInBattle(self.TeamDieHandle)
    self.TeamDieHandle = nil
  end
end

function BattleFinishCondition:ConditionListenerCallback_TeamDie()
  self.Result = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL
  _SP.Logger.LogFormat("[WEE][Cond] Finish:TeamDie TRIGGERED -> Result=%s", FmtResult(self.Result))
end

function BattleFinishCondition:ConditionRegister_BattleDataTimeout()
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  local SyncBattleDataSystem = BattleFieldModule and BattleFieldModule:GetSubModuleSystem("SyncBattleDataSystem")
  if not SyncBattleDataSystem then
    _SP.Logger.LogError("[WEE][Cond] Finish:BattleDataTimeout register FAILED | SyncBattleDataSystem is nil")
    return
  end
  self.BattleDataTimeoutHandle = SyncBattleDataSystem.OnBattleDataTimeoutDelegate:Register(self, self.ConditionListenerCallback_BattleDataTimeout)
end

function BattleFinishCondition:ConditionUnRegister_BattleDataTimeout()
  if self.BattleDataTimeoutHandle then
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    local SyncBattleDataSystem = BattleFieldModule and BattleFieldModule:GetSubModuleSystem("SyncBattleDataSystem")
    if SyncBattleDataSystem then
      SyncBattleDataSystem.OnBattleDataTimeoutDelegate:UnRegister(self.BattleDataTimeoutHandle)
    end
    self.BattleDataTimeoutHandle = nil
  end
end

function BattleFinishCondition:ConditionListenerCallback_BattleDataTimeout(BattleFieldID, AssetLoadHandle)
  self.Result = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL
  _SP.Logger.LogFormat("[WEE][Cond] Finish:BattleDataTimeout TRIGGERED -> Result=%s | Field=%s Handle=%s State=%s", FmtResult(self.Result), tostring(BattleFieldID), tostring(AssetLoadHandle), FmtState(State))
end

function BattleFinishCondition:ConditionRegister_BattleFieldFinish()
  local battleId
  local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if WorldEnemyEncounterModule then
    _, _, battleId = WorldEnemyEncounterModule:GetCurrentBattleProtoIdentity()
  else
    _SP.Logger.LogError("[WEE][Cond] Finish:BattleFieldFinish register FAILED | WorldEnemyEncounterModule is nil")
    return
  end
  if not battleId then
    _SP.Logger.LogError("[WEE][Cond] Finish:BattleFieldFinish register FAILED | current battleId is nil")
    return
  end
  local gameplayFight = _SP.ModuleManager:GetSubModule("GameplayFightModule")
  if nil ~= gameplayFight then
    self.BattleFieldEndEventID = gameplayFight:RegisterOnGameplayFightFinish(battleId, self, self.ConditionListenerCallback_BattleFieldFinish)
    _SP.Logger.Log("[WEE][Cond] Finish:BattleFieldFinish register SUCCESS")
  else
    _SP.Logger.LogError("[WEE][Cond] Finish:BattleFieldFinish register FAILED | GameplayFightModule is nil")
  end
end

function BattleFinishCondition:ConditionUnRegister_BattleFieldFinish()
  local battleId
  local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if WorldEnemyEncounterModule then
    _, _, battleId = WorldEnemyEncounterModule:GetCurrentBattleProtoIdentity()
  else
    _SP.Logger.LogError("[WEE][Cond] Finish:BattleFieldFinish register FAILED | WorldEnemyEncounterModule is nil")
    return
  end
  if not battleId then
    _SP.Logger.LogError("[WEE][Cond] Finish:BattleFieldFinish register FAILED | current battleId is nil")
    return
  end
  local gameplayFight = _SP.ModuleManager:GetSubModule("GameplayFightModule")
  if nil ~= gameplayFight and self.BattleFieldEndEventID then
    gameplayFight:UnregisterOnGameplayFightFinish(battleId, self.BattleFieldEndEventID)
    self.BattleFieldEndEventID = nil
  else
    _SP.Logger.LogFormat("[WEE][Cond] Finish:BattleFieldFinish unregister FAILED | GameplayFightModule=%s, EventID=%s", FmtResult(gameplayFight), FmtResult(self.BattleFieldEndEventID))
  end
end

function BattleFinishCondition:ConditionListenerCallback_BattleFieldFinish()
  self.Result = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS
  _SP.Logger.LogFormat("[WEE][Cond] Finish:BattleFieldFinish TRIGGERED -> Result=%s", FmtResult(self.Result))
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil == BattleFieldModule then
    _SP.Logger.LogWarn("[WEE][Cond] Finish:BattleFieldFinish | BattleFieldModule is nil, skip post-process")
    return nil
  end
  local battleFieldSystem = BattleFieldModule:GetSubModuleSystem("BattleFieldSystem")
  if not battleFieldSystem then
    _SP.Logger.LogWarn("[WEE][Cond] Finish:BattleFieldFinish | battleFieldSystem is nil, skip post-process")
    return nil
  end
  self.LastDiedMonsterPosition = battleFieldSystem:GetLastDiedMonsterPosition()
  self.KilledMonsterIDs = BattleFieldModule:GetAllKilledMonsters()
  if BattleFieldModule.GetDungeonBattleTime then
    local rawTime = BattleFieldModule:GetDungeonBattleTime()
    self.CachedPlayTime = math.max(0, math.floor(rawTime))
    _SP.Logger.LogFormat("[WEE][PlayTime] BattleFieldFinish callback | raw=%.3f cached=%d", rawTime, self.CachedPlayTime)
  end
end

function BattleFinishCondition:ConditionRegister_TimeOut()
end

function BattleFinishCondition:ConditionActivate_TimeOut()
  local WorldDungeonGameplayModule = _SP.ModuleManager:GetSubModule("WorldDungeonGameplayModule")
  if not WorldDungeonGameplayModule then
    _SP.Logger.LogError("[WEE][Cond] Finish:TimeOut activate FAILED | WorldDungeonGameplayModule is nil")
    return
  end
  _SP.Logger.Log("[WEE][Cond] Finish:TimeOut Activate -> notify WorldDungeonGameplayModule to start timer")
  WorldDungeonGameplayModule:NotifyActiveGameplaySystemStartTimer()
end

function BattleFinishCondition:ConditionUnRegister_TimeOut()
end

function BattleFinishCondition:ConditionTick_TimeOut(deltaSeconds)
  local WorldDungeonGameplayModule = _SP.ModuleManager:GetSubModule("WorldDungeonGameplayModule")
  if not WorldDungeonGameplayModule then
    _SP.Logger.LogError("[WEE][Cond] Finish:TimeOut tick FAILED | WorldDungeonGameplayModule is nil")
    return
  end
  if WorldDungeonGameplayModule:IsActiveGameplaySystemTimeOut() then
    self.Result = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL
    _SP.Logger.LogFormat("[WEE][Cond] Finish:TimeOut TRIGGERED -> Result=%s", FmtResult(self.Result))
  end
end

function BattleFinishCondition:ConditionRegister_DungeonUIExit()
  _SP.Logger.Log("[WEE][Cond] Finish:DungeonUIExit Register | will set pause param on first Fight world-state")
  self.bPauseParamSet = false
end

function BattleFinishCondition:ConditionTick_DungeonUIExit(deltaSeconds)
  if self.bPauseParamSet then
    return
  end
  local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if CurrentWorldState ~= UE.EWorldState.EWS_Fight then
    return
  end
  local NPCEBModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEBModule and (NPCEBModule:IsAnyEventsRunning() or NPCEBModule:IsRoleTransitioning()) then
    return
  end
  local ConfirmAndPauseModule = _SP.ModuleManager:GetSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule then
    local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    local PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.BigWorldBattle
    local CurBattleFlowType = WorldEnemyEncounterModule:GetCurrentBattleFlowType()
    if CurBattleFlowType == WorldEnemyEncounterModule.SubModuleConfig.BattleFlowType.Horde then
      PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.BigWorldZombieWave
    end
    local DialogParam = {
      PauseType = PauseType,
      LuaObject = self,
      PauseButtonCallback = self.ConditionListenerCallback_PauseButtonCallBack,
      BattlePauseParamFuncLuaObject = WorldEnemyEncounterModule,
      BattlePauseParamFunc = WorldEnemyEncounterModule.GetCurrentBattleProtoIdentity
    }
    self.PauseHandle = ConfirmAndPauseModule:SetPauseParam(DialogParam)
    self.bPauseParamSet = true
    _SP.Logger.Log("[WEE][Cond] Finish:DungeonUIExit | pause param set on Fight world-state")
  end
end

function BattleFinishCondition:ConditionUnRegister_DungeonUIExit()
  if not self.bPauseParamSet then
    self.bPauseParamSet = nil
    return
  end
  local ConfirmAndPauseModule = _SP.ModuleManager:GetSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule and self.PauseHandle then
    ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
  else
    _SP.Logger.LogWarn("[WEE][Cond] Finish:DungeonUIExit unregister | bPauseParamSet was true but ConfirmAndPauseModule now nil, nothing to clear")
  end
  self.bPauseParamSet = nil
end

function BattleFinishCondition:ConditionListenerCallback_PauseButtonCallBack(PauseButtonEnum)
  if PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    self.Result = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL
    _SP.Logger.LogFormat("[WEE][Cond] Finish:DungeonUIExit TRIGGERED (Quit clicked) -> Result=%s", FmtResult(self.Result))
    local ConfirmAndPauseModule = _SP.ModuleManager:GetSubModule("ConfirmAndPause")
    if ConfirmAndPauseModule and self.PauseHandle then
      ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
      self.PauseHandle = nil
    else
      _SP.Logger.LogWarn("[WEE][Cond] Finish:DungeonUIExit clear-param SKIPPED | ConfirmAndPauseModule is nil (callback fired during shutdown?)")
    end
  end
end

function BattleFinishCondition:ConditionRegister_WorldPauseExit()
  _SP.Logger.Log("[WEE][Cond] Finish:WorldPauseExit Register | will set pause param on first Fight world-state")
  self.bPauseParamSet = false
end

function BattleFinishCondition:ConditionTick_WorldPauseExit(deltaSeconds)
  if self.bPauseParamSet then
    return
  end
  local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if CurrentWorldState ~= UE.EWorldState.EWS_Fight then
    return
  end
  local NPCEBModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEBModule and (NPCEBModule:IsAnyEventsRunning() or NPCEBModule:IsRoleTransitioning()) then
    return
  end
  local ConfirmAndPauseModule = _SP.ModuleManager:GetSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule then
    local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    local DialogParam = {
      PauseType = _SP.DataManager.DataEnumTypeConfig.PauseType.BigWorldBattle,
      LuaObject = self,
      PauseButtonCallback = self.ConditionListenerCallback_WorldPauseExit,
      BattlePauseParamFuncLuaObject = WorldEnemyEncounterModule,
      BattlePauseParamFunc = WorldEnemyEncounterModule.GetCurrentBattleProtoIdentity
    }
    self.PauseHandle = ConfirmAndPauseModule:SetPauseParam(DialogParam)
    self.bPauseParamSet = true
    _SP.Logger.Log("[WEE][Cond] Finish:WorldPauseExit | pause param set on Fight world-state")
  end
end

function BattleFinishCondition:ConditionUnRegister_WorldPauseExit()
  if not self.bPauseParamSet then
    self.bPauseParamSet = nil
    return
  end
  local ConfirmAndPauseModule = _SP.ModuleManager:GetSubModule("ConfirmAndPause")
  if ConfirmAndPauseModule and self.PauseHandle then
    ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
    self.PauseHandle = nil
  else
    _SP.Logger.LogWarn("[WEE][Cond] Finish:WorldPauseExit unregister | bPauseParamSet was true but ConfirmAndPauseModule now nil, nothing to clear")
  end
  self.bPauseParamSet = nil
end

function BattleFinishCondition:ConditionListenerCallback_WorldPauseExit(PauseButtonEnum)
  if PauseButtonEnum == _SP.DataManager.DataEnumTypeConfig.PauseButton.Quit then
    self.Result = _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL
    _SP.Logger.LogFormat("[WEE][Cond] Finish:WorldPauseExit TRIGGERED (Quit clicked) -> Result=%s", FmtResult(self.Result))
    local ConfirmAndPauseModule = _SP.ModuleManager:GetSubModule("ConfirmAndPause")
    if ConfirmAndPauseModule and self.PauseHandle then
      ConfirmAndPauseModule:ClearPauseParam(self.PauseHandle)
      self.PauseHandle = nil
    else
      _SP.Logger.LogWarn("[WEE][Cond] Finish:WorldPauseExit clear-param SKIPPED | ConfirmAndPauseModule is nil (callback fired during shutdown?)")
    end
  end
end

function BattleFinishCondition:ConditionRegister_DungeonKillDisplay()
  local BattleMonsterModule = _SP.ModuleManager:GetSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonsterModule then
    self.DungeonKillDisplay_SpawnHandle = BattleMonsterModule:RegisterOnBattleMonsterSpawn(self, self.ConditionListenerCallback_DungeonKillDisplayUpdate)
    self.DungeonKillDisplay_DiedHandle = BattleMonsterModule:RegisterOnBattleMonsterDied(self, self.ConditionListenerCallback_DungeonKillDisplayUpdate)
  end
  self.DungeonKillDisplay_UIDispatcher = _SP.ModuleManager:GetSubModule("DungeonUIDispatcher")
end

function BattleFinishCondition:ConditionUnRegister_DungeonKillDisplay()
  local BattleMonsterModule = _SP.ModuleManager:GetSubModule("BattleMonsterSubModule")
  if nil ~= BattleMonsterModule then
    if self.DungeonKillDisplay_SpawnHandle then
      BattleMonsterModule:UnregisterOnBattleMonsterSpawn(self.DungeonKillDisplay_SpawnHandle)
      self.DungeonKillDisplay_SpawnHandle = nil
    end
    if self.DungeonKillDisplay_DiedHandle then
      BattleMonsterModule:UnregisterOnBattleMonsterDied(self.DungeonKillDisplay_DiedHandle)
      self.DungeonKillDisplay_DiedHandle = nil
    end
  end
  self.DungeonKillDisplay_UIDispatcher = nil
end

function BattleFinishCondition:ConditionListenerCallback_DungeonKillDisplayUpdate()
  if not self.DungeonKillDisplay_UIDispatcher then
    return
  end
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if not BattleFieldModule then
    return
  end
  local killedNum = BattleFieldModule:GetKilledMonsterNumOfCurrentBattleLevel()
  local totalNum = BattleFieldModule:GetMonsterNumOfCurrentBattleLevel()
  self.DungeonKillDisplay_UIDispatcher:DispatchEvent(self.DungeonKillDisplay_UIDispatcher.EventEnum.SetDungeonTargetTextParam, killedNum, totalNum)
end

function BattleEndCondition:_RegisterStateFinishHandle()
  self.ExitBattleFinishHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerStateFinish, self, self.ConditionListenerCallback_ExitBattleFinish)
end

function BattleEndCondition:_UnRegisterStateFinishHandle()
  if self.ExitBattleFinishHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ExitBattleFinishHandle)
    self.ExitBattleFinishHandle = nil
  end
end

function BattleEndCondition:ConditionRegister_ExitBattleFinish()
  self:_RegisterStateFinishHandle()
  self.DefeatHandle = _SP.ModuleManager:GetSubModule("NPCEnterBattle"):RegisterOnDefeatInBattle(self, self.ConditionListenerCallback_Defeat)
  self._ExitWaitTotal = 0
  self._ExitWaitAccum = 0
  _SP.Logger.LogWithGFrameNumber("[WEE][Cond] End:ExitBattleFinish REGISTERED | now waiting for OnRoleManagerStateFinish(StateType==Battle=%s) / Defeat / EWS_Die | CurWorldState=%s", tostring(UE.ESPRoleState.Battle), tostring(_SP.WorldStateSystem:GetCurrentWorldState()))
end

function BattleEndCondition:ConditionUnRegister_ExitBattleFinish()
  self:_UnRegisterStateFinishHandle()
  if self.DefeatHandle then
    _SP.ModuleManager:GetSubModule("NPCEnterBattle"):UnRegisterOnDefeatInBattle(self.DefeatHandle)
    self.DefeatHandle = nil
  end
end

function BattleEndCondition:ConditionListenerCallback_ExitBattleFinish(StateType)
  _SP.Logger.LogWithGFrameNumber("[WEE][Cond] End:ExitBattleFinish StateFinish RECEIVED | StateType=%s (need Battle=%s) bCompleted=%s", tostring(StateType), tostring(UE.ESPRoleState.Battle), tostring(self.bCompleted))
  if StateType ~= UE.ESPRoleState.Battle then
    _SP.Logger.LogWithGFrameNumber("[WEE][Cond] End:ExitBattleFinish StateFinish IGNORED | StateType=%s ~= Battle, condition NOT completed", tostring(StateType))
    return
  end
  _SP.Logger.Log("[WEE][Cond] End:ExitBattleFinish COMPLETED (RoleManagerLeaveBattle event)")
  self.bCompleted = true
end

function BattleEndCondition:ConditionListenerCallback_Defeat()
  _SP.Logger.Log("[WEE][Cond] End:ExitBattleFinish COMPLETED (team defeated)")
  self.bCompleted = true
end

function BattleEndCondition:ConditionTick_ExitBattleFinish(deltaSeconds)
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  local NPCEnterBattle = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if RoleManager and NPCEnterBattle and RoleManager:GetRoleOuterState() == UE.ESPRoleState.Free and not NPCEnterBattle:IsAnyEventsRunning() then
    _SP.Logger.Log("[WEE][Cond] End:ExitBattleFinish COMPLETED (role already free, no NPCEB events running)")
    self.bCompleted = true
    return
  end
  if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Die then
    if not self.bCompleted then
      _SP.Logger.Log("[WEE][Cond] End:ExitBattleFinish COMPLETED (WorldState=Die)")
    end
    self.bCompleted = true
    return
  end
  if not self.bCompleted then
    self._ExitWaitTotal = (self._ExitWaitTotal or 0) + (deltaSeconds or 0)
    self._ExitWaitAccum = (self._ExitWaitAccum or 0) + (deltaSeconds or 0)
    if self._ExitWaitAccum >= 2 then
      self._ExitWaitAccum = 0
      _SP.Logger.LogWithGFrameNumber("[WEE][Cond] End:ExitBattleFinish STILL WAITING %.1fs | WorldState=%s (need StateFinish(Battle)/Defeat/EWS_Die)", self._ExitWaitTotal, tostring(_SP.WorldStateSystem:GetCurrentWorldState()))
    end
  end
end

function BattleEndCondition:ConditionRegister_ExitBattleFinish_BossDelay()
  self:_RegisterStateFinishHandle()
  local NPCEBModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEBModule then
    self.DefeatHandle = NPCEBModule:RegisterOnDefeatInBattle(self, self.ConditionListenerCallback_Defeat)
  else
    _SP.Logger.LogError("[WEE][Cond] ExitBattleFinish_BossDelay Register | NPCEnterBattle is nil, DefeatHandle not registered")
  end
  self.BossDelayElapsed = 0
  self.bBossDelayExitFired = false
  _SP.Logger.LogWithGFrameNumber("[WEE][Cond] End:ExitBattleFinish_BossDelay REGISTERED | BattleResult=%s | will fire NormalExitBattle after 0.5s(real) if SUCCESS, then wait OnRoleManagerStateFinish(Battle)", tostring(self.BattleResult))
end

function BattleEndCondition:ConditionUnRegister_ExitBattleFinish_BossDelay()
  self:_UnRegisterStateFinishHandle()
  if self.DefeatHandle then
    local NPCEBModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
    if NPCEBModule then
      NPCEBModule:UnRegisterOnDefeatInBattle(self.DefeatHandle)
    end
    self.DefeatHandle = nil
  end
end

function BattleEndCondition:ConditionTick_ExitBattleFinish_BossDelay(deltaSeconds, realDeltaSeconds)
  if self.BattleResult ~= _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    if _SP.WorldStateSystem:GetCurrentWorldState() == UE.EWorldState.EWS_Die then
      if not self.bCompleted then
        _SP.Logger.Log("[WEE][Cond] End:ExitBattleFinish_BossDelay COMPLETED (WorldState=Die, non-success result)")
      end
      self.bCompleted = true
    end
    return
  end
  if self.bBossDelayExitFired then
    return
  end
  self.BossDelayElapsed = (self.BossDelayElapsed or 0) + (realDeltaSeconds or deltaSeconds)
  if self.BossDelayElapsed < 0.5 then
    return
  end
  local NPCEBModule = _SP.ModuleManager:GetSubModule("NPCEnterBattle")
  if NPCEBModule then
    NPCEBModule:NormalExitBattle()
    _SP.Logger.LogFormat("[WEE][Cond] End:ExitBattleFinish_BossDelay | 0.5s elapsed (\206\148=%.3fs), NormalExitBattle fired", self.BossDelayElapsed)
  else
    _SP.Logger.LogError("[WEE][Cond] End:ExitBattleFinish_BossDelay | NPCEnterBattle is nil, skip NormalExitBattle")
  end
  self.bBossDelayExitFired = true
end

function BattleEndCondition:ConditionRegister_AliveOrDied()
  local CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil == CharacterInfoFacade then
    _SP.Logger.LogError("[WEE][Cond] End:AliveOrDied register FAILED | CharacterInfoFacade is nil")
    return
  end
  if CharacterInfoFacade:HasAnyHealthyCharacter_CPP() then
    self.bCompleted = true
    _SP.Logger.Log("[WEE][Cond] End:AliveOrDied COMPLETED instantly (team has healthy member)")
  else
    self.DieEndHandle = _SP.ModuleManager:GetSubModule("NPCEnterBattle"):RegisterOnDefeatInBattle(self, self.ConditionListenerCallback_AliveOrDied)
    _SP.Logger.Log("[WEE][Cond] End:AliveOrDied | no healthy member, waiting for OnDefeatInBattle")
  end
end

function BattleEndCondition:ConditionListenerCallback_AliveOrDied()
  _SP.Logger.Log("[WEE][Cond] End:AliveOrDied COMPLETED (defeat event received)")
  self.bCompleted = true
end

function BattleEndCondition:ConditionUnRegister_AliveOrDied()
  if self.DieEndHandle then
    _SP.ModuleManager:GetSubModule("NPCEnterBattle"):UnRegisterOnDefeatInBattle(self.DieEndHandle)
    self.DieEndHandle = nil
  end
end

function s_BW_WEE_WorldEnemyEncounter:OverrideBattleFinishProcess(luaObj, BattleFinishProcessFunc, BattleFinishCompleteQueryFunc)
  if not (luaObj and BattleFinishProcessFunc) or not BattleFinishCompleteQueryFunc then
    _SP.Logger.LogError("[WEE][Override] FinishProcess MainModule FAILED | luaObj/func/query is nil")
    return
  end
  local Layer = self.SubModuleConfig.BattleProcessOverrideLayer.MainModule
  local old = self.BattleFinishProcessOverride[Layer]
  self.BattleFinishProcessOverride[Layer] = {
    luaObj = luaObj,
    func = BattleFinishProcessFunc,
    query = BattleFinishCompleteQueryFunc
  }
  _SP.Logger.LogFormat("[WEE][Override] FinishProcess MainModule SET | luaObj=%s hasQuery=%s%s", tostring(luaObj), tostring(nil ~= BattleFinishCompleteQueryFunc), old and string.format(" | overwrote prev luaObj=%s", tostring(old.luaObj)) or "")
end

function s_BW_WEE_WorldEnemyEncounter:OverrideCurrentBattleFinishProcess(luaObj, BattleFinishProcessFunc, BattleFinishCompleteQueryFunc)
  if not (luaObj and BattleFinishProcessFunc) or not BattleFinishCompleteQueryFunc then
    _SP.Logger.LogError("[WEE][Override] FinishProcess Runtime FAILED | luaObj/func/query is nil")
    return
  end
  if not self:IsInBattle() then
    _SP.Logger.LogWarn("[WEE][Override] FinishProcess Runtime SKIPPED | not in battle")
    return
  end
  local Layer = self.SubModuleConfig.BattleProcessOverrideLayer.Runtime
  local old = self.BattleFinishProcessOverride[Layer]
  self.BattleFinishProcessOverride[Layer] = {
    luaObj = luaObj,
    func = BattleFinishProcessFunc,
    query = BattleFinishCompleteQueryFunc
  }
  _SP.Logger.LogFormat("[WEE][Override] FinishProcess Runtime SET | luaObj=%s(%s) hasQuery=%s%s | %s", tostring(luaObj), luaObj == self and "internal" or "external", tostring(nil ~= BattleFinishCompleteQueryFunc), old and string.format(" | overwrote prev luaObj=%s", tostring(old.luaObj)) or "", FmtCtx(self.CurrentBattleContext))
end

function s_BW_WEE_WorldEnemyEncounter:OverrideBattleEndProcess(luaObj, BattleEndProcessFunc, BattleEndCompleteQueryFunc)
  if not luaObj or not BattleEndProcessFunc then
    _SP.Logger.LogError("[WEE][Override] EndProcess MainModule FAILED | luaObj/func is nil")
    return
  end
  local Layer = self.SubModuleConfig.BattleProcessOverrideLayer.MainModule
  local old = self.BattleEndProcessOverride[Layer]
  self.BattleEndProcessOverride[Layer] = {
    luaObj = luaObj,
    func = BattleEndProcessFunc,
    query = BattleEndCompleteQueryFunc
  }
  _SP.Logger.LogFormat("[WEE][Override] EndProcess MainModule SET | luaObj=%s hasQuery=%s%s", tostring(luaObj), tostring(nil ~= BattleEndCompleteQueryFunc), old and string.format(" | overwrote prev luaObj=%s", tostring(old.luaObj)) or "")
end

function s_BW_WEE_WorldEnemyEncounter:OverrideCurrentBattleEndProcess(luaObj, BattleEndProcessFunc, BattleEndCompleteQueryFunc)
  if not luaObj or not BattleEndProcessFunc then
    _SP.Logger.LogError("[WEE][Override] EndProcess Runtime FAILED | luaObj/func is nil")
    return
  end
  if not self:IsInBattle() then
    _SP.Logger.LogWarn("[WEE][Override] EndProcess Runtime SKIPPED | not in battle")
    return
  end
  local Layer = self.SubModuleConfig.BattleProcessOverrideLayer.Runtime
  local old = self.BattleEndProcessOverride[Layer]
  self.BattleEndProcessOverride[Layer] = {
    luaObj = luaObj,
    func = BattleEndProcessFunc,
    query = BattleEndCompleteQueryFunc
  }
  _SP.Logger.LogFormat("[WEE][Override] EndProcess Runtime SET | luaObj=%s(%s) hasQuery=%s%s | %s", tostring(luaObj), luaObj == self and "internal" or "external", tostring(nil ~= BattleEndCompleteQueryFunc), old and string.format(" | overwrote prev luaObj=%s", tostring(old.luaObj)) or "", FmtCtx(self.CurrentBattleContext))
end

function s_BW_WEE_WorldEnemyEncounter:OverrideProcessOnBattleClear(luaObj, OnClearFunc)
  if not self:IsInBattle() then
    _SP.Logger.LogError("[WEE][Override] OnBattleClear FAILED | not in battle")
    return
  end
  _SP.Logger.LogFormat("[WEE][Override] OnBattleClear SET | luaObj=%s | %s", tostring(luaObj), FmtCtx(self.CurrentBattleContext))
  self:SetFuncOnContextClear(self.CurrentBattleContext, luaObj, OnClearFunc)
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_Horde(BattleOverrideParam)
  BattleOverrideParam = BattleOverrideParam or {}
  if not self:TryAcquireBattleStartSlot() then
    _SP.Logger.LogFormat("[WEE][Start] Horde REJECTED | %s", FmtCtx(self.CurrentBattleContext))
    return false
  end
  local bSuccess, BattleFieldID = self.NPCEnterBattle:StartBattle(BattleOverrideParam)
  if bSuccess then
    local BattlePlayID = BattleOverrideParam.BattlePlayID or 0
    _SP.Logger.LogFormat("[WEE][Start] Horde OK | BattleAreaID=%s Field=%s PlayID=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleFieldID), tostring(BattlePlayID))
    if not self:InitBattleContext(_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_HORDE, BattleFieldID, BattlePlayID) then
      return false
    end
    self:SetBattleContextState(self.CurrentBattleContext, BattleState.Prepare)
    return true
  end
  _SP.Logger.LogFormat("[WEE][Start] Horde FAIL | BattleAreaID=%s (NPCEnterBattle:StartBattle failed)", tostring(BattleOverrideParam.BattleAreaID))
  return false
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_Expose(NPCInstID)
  if not self:TryAcquireBattleStartSlot() then
    _SP.Logger.LogFormat("[WEE][Start] Expose REJECTED | NPCInstID=%s, %s", tostring(NPCInstID), FmtCtx(self.CurrentBattleContext))
    return false
  end
  local bSuccess, BattleFieldID, EnterBattleConfigID = self.NPCEnterBattle:StartBattleWithNPCExpose(NPCInstID)
  if bSuccess then
    _SP.Logger.LogFormat("[WEE][Start] Expose OK | NPCInstID=%s Field=%s PlayID=%s", tostring(NPCInstID), tostring(BattleFieldID), tostring(EnterBattleConfigID))
    local bContextInitialized = self:InitBattleContext(_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_EXPOSE, BattleFieldID, EnterBattleConfigID, nil, nil)
    if not bContextInitialized then
      return false
    end
    self:SetBattleContextState(self.CurrentBattleContext, BattleState.Prepare)
    return true
  end
  _SP.Logger.LogFormat("[WEE][Start] Expose FAIL | NPCInstID=%s", tostring(NPCInstID))
  return false
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_Patrol(NPCInstID, bIsExpose)
  if not self:TryAcquireBattleStartSlot() then
    _SP.Logger.LogFormat("[WEE][Start] Patrol REJECTED | NPCInstID=%s bIsExpose=%s, %s", tostring(NPCInstID), tostring(bIsExpose), FmtCtx(self.CurrentBattleContext))
    return false
  end
  local NPCMonsterSM = _SP.ModuleManager:GetSubModule("NPCMonster")
  if not NPCMonsterSM then
    _SP.Logger.LogError("[WEE][Start] Patrol FAIL | NPCMonster submodule is nil")
    return false
  end
  local bSuccess, BattleFieldID = self.NPCEnterBattle:StartBattleWithPatrol(NPCInstID, bIsExpose)
  if bSuccess then
    local TemplateID, Type = NPCMonsterSM:GetClusterInfoByInstanceID(NPCInstID)
    _SP.Logger.LogFormat("[WEE][Start] Patrol OK | NPCInstID=%s bIsExpose=%s Field=%s TemplateID=%s ClusterType=%s", tostring(NPCInstID), tostring(bIsExpose), tostring(BattleFieldID), tostring(TemplateID), tostring(Type))
    if not self:InitBattleContext(_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_PATROL, BattleFieldID, TemplateID, {TemplateID = TemplateID, ClusterType = Type}, nil) then
      return false
    end
    self:SetBattleContextState(self.CurrentBattleContext, BattleState.Prepare)
    return true
  end
  _SP.Logger.LogFormat("[WEE][Start] Patrol FAIL | NPCInstID=%s bIsExpose=%s", tostring(NPCInstID), tostring(bIsExpose))
  return false
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_PatrolDungeon(ClusterID, ClusterType, BattleOverrideParam)
  BattleOverrideParam = BattleOverrideParam or {}
  if not self:TryAcquireBattleStartSlot() then
    _SP.Logger.LogFormat("[WEE][Start] TryStartBattle_PatrolDungeon REJECTED | ClusterID=%s ClusterType=%s, %s", tostring(ClusterID), tostring(ClusterType), FmtCtx(self.CurrentBattleContext))
    return false
  end
  local bSuccess, BattleFieldID = self.NPCEnterBattle:StartBattleWithPatrolByCluster(ClusterID, ClusterType, BattleOverrideParam)
  if bSuccess then
    if BattleOverrideParam.BattleFieldID and BattleOverrideParam.BattleFieldID > 0 then
      BattleFieldID = BattleOverrideParam.BattleFieldID
    end
    local BattlePlayID = BattleOverrideParam.BattlePlayID or 0
    _SP.Logger.LogFormat("[WEE][Start] TryStartBattle_PatrolDungeon OK (Flow=WorldDungeon) | ClusterID=%s ClusterType=%s Field=%s OverrideMonsterLevel=%s PlayID=%s", tostring(ClusterID), tostring(ClusterType), tostring(BattleFieldID), tostring(BattleOverrideParam.OverrideMonsterLevel), tostring(BattlePlayID))
    if not self:InitBattleContext(_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WORLD_DUNGEON, BattleFieldID, BattlePlayID, {TemplateID = ClusterID, ClusterType = ClusterType}, self.SubModuleConfig.BattleFlowType.WorldDungeon) then
      return false
    end
    self:SetBattleContextState(self.CurrentBattleContext, BattleState.Prepare)
    return true
  end
  _SP.Logger.LogFormat("[WEE][Start] TryStartBattle_PatrolDungeon FAIL | ClusterID=%s ClusterType=%s", tostring(ClusterID), tostring(ClusterType))
  return false
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_WorldBoss(BattleOverrideParam, TimeLimit)
  BattleOverrideParam = BattleOverrideParam or {}
  if not self:TryAcquireBattleStartSlot() then
    _SP.Logger.LogFormat("[WEE][Start] WorldBoss REJECTED | BattleAreaID=%s TimeLimit=%s, %s", tostring(BattleOverrideParam.BattleAreaID), tostring(TimeLimit), FmtCtx(self.CurrentBattleContext))
    return false
  end
  local bSuccess, BattleFieldID = self.NPCEnterBattle:StartBattle(BattleOverrideParam)
  if bSuccess then
    _SP.Logger.LogFormat("[WEE][Start] WorldBoss OK | BattleAreaID=%s Field=%s TimeLimit=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleFieldID), tostring(TimeLimit))
    if not self:InitBattleContext(_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WORLD_BOSS, BattleFieldID) then
      return false
    end
    self:SetBattleContextState(self.CurrentBattleContext, BattleState.Prepare)
    if TimeLimit and TimeLimit > 0 then
      local TimeOutCondition
      for _, condition in pairs(self.CurrentBattleContext.BattleFinishConditions) do
        if condition.Name == "TimeOut" then
          TimeOutCondition = condition
          break
        end
      end
      if not TimeOutCondition then
        _SP.Logger.LogWarn("[WEE][Start] WorldBoss | TimeOut condition not registered, TimeLimit=%s ignored", tostring(TimeLimit))
        return false
      end
      TimeOutCondition.Duration = TimeLimit
    end
    return true
  end
  _SP.Logger.LogFormat("[WEE][Start] WorldBoss FAIL | BattleAreaID=%s", tostring(BattleOverrideParam.BattleAreaID))
  return false
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_WorldDungeon(BattleOverrideParam, bNeedLockInput, bHoldingStartBattle)
  BattleOverrideParam = BattleOverrideParam or {}
  local BattleType = BattleOverrideParam.BattleType
  if nil == BattleType then
    BattleType = _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_WORLD_DUNGEON
  end
  local BattlePlayID = BattleOverrideParam.BattlePlayID or 0
  local bManual = nil ~= bNeedLockInput or nil ~= bHoldingStartBattle
  if not self:TryAcquireBattleStartSlot() then
    _SP.Logger.LogFormat("[WEE][Start] WorldDungeon REJECTED | LockInput=%s Holding=%s, %s", tostring(bNeedLockInput), tostring(bHoldingStartBattle), FmtCtx(self.CurrentBattleContext))
    return false
  end
  _SP.Logger.LogFormat("[WEE][Start] WorldDungeon Routing | BattleAreaID=%s Field=%s OverrideMonsterLevel=%s LockInput=%s Holding=%s Manual=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleOverrideParam.BattleFieldID), tostring(BattleOverrideParam.OverrideMonsterLevel), tostring(bNeedLockInput), tostring(bHoldingStartBattle), tostring(bManual))
  local bSuccess, BattleFieldID
  if bManual then
    bSuccess, BattleFieldID = self.NPCEnterBattle:StartBattleManual(BattleOverrideParam, bNeedLockInput, bHoldingStartBattle)
  else
    bSuccess, BattleFieldID = self.NPCEnterBattle:StartBattle(BattleOverrideParam)
  end
  if bSuccess then
    _SP.Logger.LogFormat("[WEE][Start] WorldDungeon OK | BattleAreaID=%s Field=%s OverrideMonsterLevel=%s LockInput=%s Holding=%s Manual=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleFieldID), tostring(BattleOverrideParam.OverrideMonsterLevel), tostring(bNeedLockInput), tostring(bHoldingStartBattle), tostring(bManual))
    if not self:InitBattleContext(BattleType, BattleFieldID, BattlePlayID) then
      return false
    end
    self:SetBattleContextState(self.CurrentBattleContext, BattleState.Prepare)
    return true
  end
  _SP.Logger.LogFormat("[WEE][Start] WorldDungeon FAIL | BattleAreaID=%s Field=%s LockInput=%s Holding=%s Manual=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleOverrideParam.BattleFieldID), tostring(bNeedLockInput), tostring(bHoldingStartBattle), tostring(bManual))
  return false
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_Boss(BattleOverrideParam, bNeedLockInput, bHoldingStartBattle)
  BattleOverrideParam = BattleOverrideParam or {}
  if not self:TryAcquireBattleStartSlot() then
    _SP.Logger.LogFormat("[WEE][Start] Boss REJECTED | BattleAreaID=%s LockInput=%s Holding=%s, %s", tostring(BattleOverrideParam.BattleAreaID), tostring(bNeedLockInput), tostring(bHoldingStartBattle), FmtCtx(self.CurrentBattleContext))
    return false
  end
  local bSuccess, BattleFieldID = self.NPCEnterBattle:StartBattleManual(BattleOverrideParam, bNeedLockInput, bHoldingStartBattle)
  if bSuccess then
    local BattlePlayID = BattleOverrideParam.BattlePlayID or 0
    _SP.Logger.LogFormat("[WEE][Start] Boss OK | BattleAreaID=%s Field=%s LockInput=%s Holding=%s PlayID=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleFieldID), tostring(bNeedLockInput), tostring(bHoldingStartBattle), tostring(BattlePlayID))
    if not self:InitBattleContext(_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_BOSS, BattleFieldID, BattlePlayID) then
      return false
    end
    self:SetBattleContextState(self.CurrentBattleContext, BattleState.Prepare)
    return true
  end
  _SP.Logger.LogFormat("[WEE][Start] Boss FAIL | BattleAreaID=%s", tostring(BattleOverrideParam.BattleAreaID))
  return false
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_Boss_WithTmpTeam(BattleOverrideParam, bNeedLockInput, bHoldingStartBattle)
  BattleOverrideParam = BattleOverrideParam or {}
  if not self:TryAcquireBattleStartSlot() then
    _SP.Logger.LogFormat("[WEE][Start] Boss_WithTmpTeam REJECTED | %s", FmtCtx(self.CurrentBattleContext))
    return false
  end
  local bCanEnter, BattleFieldID = self.NPCEnterBattle:PreCheckCanEnterBattle(BattleOverrideParam)
  if not bCanEnter then
    _SP.Logger.LogWarn("[WEE][Start] Boss_WithTmpTeam REJECTED | PreCheckCanEnterBattle failed (\230\151\160\230\179\149\232\167\163\230\158\144 BattleFieldID)")
    return false
  end
  if not self:InitBattleContext(_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_BOSS, BattleFieldID, BattleOverrideParam.BattlePlayID, {
    TmpTeam = BattleOverrideParam.TmpTeam,
    PendingEnter = {
      Param = BattleOverrideParam,
      bNeedLockInput = bNeedLockInput,
      bHoldingStartBattle = bHoldingStartBattle
    }
  }, self.SubModuleConfig.BattleFlowType.Boss) then
    return false
  end
  _SP.Logger.LogFormat("[WEE][Start] Boss_WithTmpTeam OK (defer enter to Started) | Field=%s TmpTeam={src=%s src_ext=%s}", tostring(BattleFieldID), tostring(BattleOverrideParam.TmpTeam and BattleOverrideParam.TmpTeam.src), tostring(BattleOverrideParam.TmpTeam and BattleOverrideParam.TmpTeam.src_ext))
  self:SetBattleContextState(self.CurrentBattleContext, BattleState.Prepare)
  return true
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_Task(BattleOverrideParam)
  BattleOverrideParam = BattleOverrideParam or {}
  local SystemFunctionGroupCategory = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupCategory
  local _, missMatch = _SP.SystemFunctionController:GetCurrentGroupsByCategory({
    SystemFunctionGroupCategory.Background,
    SystemFunctionGroupCategory.Floating
  })
  if #missMatch > 0 then
    _SP.Logger.LogFormat("[WEE][Start] Task | missMatch=%d (non-Background UI open), routing through GameplaySystemDispatcher | BattleAreaID=%s BattleFieldID=%s", #missMatch, tostring(BattleOverrideParam.BattleAreaID), tostring(BattleOverrideParam.BattleFieldID))
    local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
    if GameplaySystemDispatcher then
      GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.TaskBattle, {BattleOverrideParam = BattleOverrideParam}, _SP.SystemFunctionController.Config.GameplayExclusivity.Strong)
      GameplaySystemDispatcher:Start()
      return true
    else
      _SP.Logger.LogWarn("[WEE][Start] Task | GameplaySystemDispatcher is nil, fallback to direct start")
    end
  else
    _SP.Logger.LogFormat("[WEE][Start] Task | missMatch=0 (no UI blocking), direct start | BattleAreaID=%s BattleFieldID=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleOverrideParam.BattleFieldID))
  end
  return self:TryStartBattle_Task_Direct(BattleOverrideParam)
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_Task_Direct(BattleOverrideParam)
  BattleOverrideParam = BattleOverrideParam or {}
  if not self:TryAcquireBattleStartSlot() then
    _SP.Logger.LogFormat("[WEE][Start] Task REJECTED | BattleAreaID=%s, %s", tostring(BattleOverrideParam.BattleAreaID), FmtCtx(self.CurrentBattleContext))
    return false
  end
  local bSuccess, BattleFieldID = self.NPCEnterBattle:StartBattle(BattleOverrideParam)
  if bSuccess then
    local BattlePlayID = BattleOverrideParam.BattlePlayID or 0
    _SP.Logger.LogFormat("[WEE][Start] Task OK (mapped to Patrol Flow) | BattleAreaID=%s Field=%s PlayID=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleFieldID), tostring(BattlePlayID))
    if not self:InitBattleContext(_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_PATROL, BattleFieldID, BattlePlayID) then
      return false
    end
    self:SetBattleContextState(self.CurrentBattleContext, BattleState.Prepare)
    return true
  end
  _SP.Logger.LogFormat("[WEE][Start] Task FAIL | BattleAreaID=%s", tostring(BattleOverrideParam.BattleAreaID))
  return false
end

function s_BW_WEE_WorldEnemyEncounter:TryStartBattle_ScenarioBattle(BattleOverrideParam)
  BattleOverrideParam = BattleOverrideParam or {}
  if not self:TryAcquireBattleStartSlot() then
    _SP.Logger.LogFormat("[WEE][Start] ScenarioBattle REJECTED | BattleAreaID=%s, %s", tostring(BattleOverrideParam.BattleAreaID), FmtCtx(self.CurrentBattleContext))
    return false
  end
  local bSuccess, BattleFieldID = self.NPCEnterBattle:StartBattle(BattleOverrideParam)
  if bSuccess then
    _SP.Logger.LogFormat("[WEE][Start] ScenarioBattle OK (mapped to Patrol Flow) | BattleAreaID=%s Field=%s", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleFieldID))
    if not self:InitBattleContext(_SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_PATROL, BattleFieldID) then
      return false
    end
    self:SetBattleContextState(self.CurrentBattleContext, BattleState.Prepare)
    return true
  end
  _SP.Logger.LogFormat("[WEE][Start] ScenarioBattle FAIL | BattleAreaID=%s", tostring(BattleOverrideParam.BattleAreaID))
  return false
end

function s_BW_WEE_WorldEnemyEncounter:CanStartBattle()
  return self.CurrentBattleContext.State == BattleState.None and (self.BattleNetWorkState == BattleNetWorkState.None or self.BattleNetWorkState == BattleNetWorkState.Leaving)
end

function s_BW_WEE_WorldEnemyEncounter:TryAcquireBattleStartSlot()
  if self:CanStartBattle() then
    return true
  end
  local Ctx = self.CurrentBattleContext
  if Ctx.State == BattleState.Finish or Ctx.State == BattleState.Ended then
    if self:HasExternalBattleProcessOverride() then
      _SP.Logger.LogFormat("[WEE][AcquireSlot] REJECTED | external override blocks force-cleanup | %s | Overrides: %s", FmtCtx(Ctx), self:DescribeOverrides())
      return false
    end
    _SP.Logger.LogFormat("[WEE][AcquireSlot] attempting force-cleanup for new battle request | %s | Overrides: %s", FmtCtx(Ctx), self:DescribeOverrides())
    if self:ForceCleanupAfterBattle() then
      return self:CanStartBattle()
    end
  end
  return false
end

function s_BW_WEE_WorldEnemyEncounter:IsInBattle()
  return self.CurrentBattleContext.State ~= BattleState.None
end

function s_BW_WEE_WorldEnemyEncounter:GetCurrentBattleState()
  return self.CurrentBattleContext.State
end

local function PickPositiveInt(primary, fallback, defaultVal)
  if type(primary) == "number" and primary > 0 then
    return primary
  end
  if type(fallback) == "number" and fallback > 0 then
    return fallback
  end
  return defaultVal
end

function s_BW_WEE_WorldEnemyEncounter:GetPendingLeaveBattleUID()
  return self.CachedLeaveBattleReqBody and self.CachedLeaveBattleReqBody.battle_uid or 0
end

function s_BW_WEE_WorldEnemyEncounter:ClearPendingLeaveBattleState()
  self.CachedLeaveBattleReqBody = nil
  self.bPendingLeaveManagedByVerify = false
  self.PreparePendingLeaveWaitElapsed = 0
  self.PreparePendingLeaveTotalElapsed = 0
end

function s_BW_WEE_WorldEnemyEncounter:BroadcastBattleLeaveConfirmed(rspBody, fallbackReqBody)
  if not rspBody or 0 ~= rspBody.ret then
    return
  end
  local battleUID = PickPositiveInt(rspBody.battle_uid, fallbackReqBody and fallbackReqBody.battle_uid, 0)
  local bCtxMatches = self.CurrentBattleContext ~= nil and (self.CurrentBattleContext.BattleUID or 0) == battleUID and (battleUID > 0 or not _SP.NetWork:IsNetMode())
  local ctxBattleType = bCtxMatches and self.CurrentBattleContext.BattleType or nil
  local battleType = PickPositiveInt(rspBody.battle_type, fallbackReqBody and fallbackReqBody.battle_type, PickPositiveInt(ctxBattleType, nil, _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_INVALID))
  local battleResult = PickPositiveInt(rspBody.battle_result, fallbackReqBody and fallbackReqBody.battle_result, _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID)
  local listenerCount = self.OnBattleLeaveConfirmedDelegate and self.OnBattleLeaveConfirmedDelegate.BindIndexInfo and #self.OnBattleLeaveConfirmedDelegate.BindIndexInfo or 0
  _SP.Logger.LogFormat("[WEE][Net\226\134\144] Broadcast OnBattleLeaveConfirmedDelegate | UID=%s Type=%s Result=%s Listeners=%d", tostring(battleUID), FmtType(battleType), FmtResult(battleResult), listenerCount)
  self.OnBattleLeaveConfirmedDelegate:Broadcast(battleType, battleResult, battleUID, _SP.CopyTable(rspBody, {}))
end

function s_BW_WEE_WorldEnemyEncounter:OnCoreTick(deltaSeconds)
  self:NetStateCheck(deltaSeconds)
  local realDeltaSeconds = deltaSeconds
  if self.GlobalTimeModule then
    deltaSeconds = deltaSeconds * self.GlobalTimeModule:QueryCurrentDilationValue()
  end
  if self.CurrentBattleContext.State == BattleState.Prepare then
    if (self.EnterBattleRetryCooldown or 0) > 0 then
      self.EnterBattleRetryCooldown = math.max(0, self.EnterBattleRetryCooldown - realDeltaSeconds)
    end
    if self.BattleNetWorkState == BattleNetWorkState.None then
      if _SP.NetWork:IsNetMode() then
        if self.CachedLeaveBattleReqBody ~= nil then
          local resendInterval = self.SubModuleConfig and self.SubModuleConfig.PreparePendingLeaveResendInterval or 10.0
          local probeTimeout = self.SubModuleConfig and self.SubModuleConfig.PrepareWaitPendingLeaveTimeout or 30.0
          if IsNetConnectedNotReconnecting() then
            self.PreparePendingLeaveWaitElapsed = (self.PreparePendingLeaveWaitElapsed or 0) + realDeltaSeconds
            if not self.bPendingLeaveManagedByVerify then
              self.PreparePendingLeaveTotalElapsed = (self.PreparePendingLeaveTotalElapsed or 0) + realDeltaSeconds
            end
          end
          if not self.bLoggedDeferEnterForPendingLeave then
            self.bLoggedDeferEnterForPendingLeave = true
            _SP.Logger.LogFormat("[WEE][Net] Prepare defer CS_ENTER_BATTLE | waiting pending leave UID=%s, next Type=%s Field=%s PlayID=%s", tostring(self.CachedLeaveBattleReqBody.battle_uid), FmtType(self.CurrentBattleContext.BattleType), tostring(self.CurrentBattleContext.BattleFieldID), tostring(self.CurrentBattleContext.BattlePlayID))
          end
          local bCanProbeEnter = not self.bPendingLeaveManagedByVerify and probeTimeout > 0 and probeTimeout <= (self.PreparePendingLeaveTotalElapsed or 0) and (self.EnterBattleRetryCooldown or 0) <= 0
          if bCanProbeEnter then
            local pendingUID = self.CachedLeaveBattleReqBody.battle_uid
            local totalWaited = self.PreparePendingLeaveTotalElapsed or 0
            self.PreparePendingLeaveWaitElapsed = 0
            self.PreparePendingLeaveTotalElapsed = 0
            _SP.Logger.LogWarn("[WEE][Net] Prepare wait pending leave PROBE_ENTER | totalWaited=%.2fs (threshold=%.2fs) pendingUID=%s kept -> probe CS_ENTER_BATTLE | Type=%s Field=%s PlayID=%s", totalWaited, probeTimeout, tostring(pendingUID), FmtType(self.CurrentBattleContext.BattleType), tostring(self.CurrentBattleContext.BattleFieldID), tostring(self.CurrentBattleContext.BattlePlayID))
            self:Req_ReportEnterBattle(self.CurrentBattleContext.BattleType, self.CurrentBattleContext.BattleFieldID, self.CurrentBattleContext.BattlePlayID)
          elseif resendInterval <= (self.PreparePendingLeaveWaitElapsed or 0) then
            local pendingUID = self.CachedLeaveBattleReqBody.battle_uid
            local waited = self.PreparePendingLeaveWaitElapsed or 0
            local totalWaited = self.PreparePendingLeaveTotalElapsed or 0
            local bWasManagedByVerify = self.bPendingLeaveManagedByVerify == true
            self.bPendingLeaveManagedByVerify = false
            self.PreparePendingLeaveWaitElapsed = 0
            _SP.Logger.LogWarn("[WEE][Net] Prepare pending leave resend | waited=%.2fs total=%.2fs (interval=%.2fs) pendingUID=%s wasVerifyManaged=%s -> resend CS_LEAVE_BATTLE | next Type=%s Field=%s PlayID=%s", waited, totalWaited, resendInterval, tostring(pendingUID), tostring(bWasManagedByVerify), FmtType(self.CurrentBattleContext.BattleType), tostring(self.CurrentBattleContext.BattleFieldID), tostring(self.CurrentBattleContext.BattlePlayID))
            self:CacheLeaveBattleForVerify(self.CachedLeaveBattleReqBody)
            _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LEAVE_BATTLE, self.CachedLeaveBattleReqBody, false)
          end
        elseif (self.EnterBattleRetryCooldown or 0) <= 0 then
          if self.bLoggedDeferEnterForPendingLeave then
            self.bLoggedDeferEnterForPendingLeave = false
            _SP.Logger.LogFormat("[WEE][Net] Prepare resume CS_ENTER_BATTLE | pending leave cleared, Type=%s Field=%s PlayID=%s", FmtType(self.CurrentBattleContext.BattleType), tostring(self.CurrentBattleContext.BattleFieldID), tostring(self.CurrentBattleContext.BattlePlayID))
          end
          self.PreparePendingLeaveWaitElapsed = 0
          self.PreparePendingLeaveTotalElapsed = 0
          self:Req_ReportEnterBattle(self.CurrentBattleContext.BattleType, self.CurrentBattleContext.BattleFieldID, self.CurrentBattleContext.BattlePlayID)
        end
      else
        self:Rsp_OnReceiveEnterBattleRsp({
          ret = 0,
          battle_uid = 0,
          battle_field_id = self.CurrentBattleContext.BattleFieldID,
          battle_type = self.CurrentBattleContext.BattleType
        })
      end
    elseif self.BattleNetWorkState == BattleNetWorkState.Entering and _SP.NetWork:IsNetMode() and not self.bEnterBattleTerminalFailed then
      local enterTimeout = self.SubModuleConfig and self.SubModuleConfig.PrepareEnterBattleResponseTimeout or 10.0
      if IsNetConnectedNotReconnecting() then
        self.PrepareEnteringWaitElapsed = (self.PrepareEnteringWaitElapsed or 0) + realDeltaSeconds
        if enterTimeout > 0 and enterTimeout <= self.PrepareEnteringWaitElapsed then
          local waited = self.PrepareEnteringWaitElapsed
          self.PrepareEnteringWaitElapsed = 0
          _SP.Logger.LogWarn("[WEE][Net] Prepare CS_ENTER_BATTLE response timeout | waited=%.2fs (threshold=%.2fs) pendingLeaveUID=%s -> reset Net Entering->None | Type=%s Field=%s PlayID=%s", waited, enterTimeout, tostring(self:GetPendingLeaveBattleUID()), FmtType(self.CurrentBattleContext.BattleType), tostring(self.CurrentBattleContext.BattleFieldID), tostring(self.CurrentBattleContext.BattlePlayID))
          self:SyncBattleNetWorkState(BattleNetWorkState.None)
        end
      else
        self.PrepareEnteringWaitElapsed = 0
      end
    end
    for _, PrepareCondition in pairs(self.CurrentBattleContext.BattlePrepareConditions) do
      if not PrepareCondition.bCompleted then
        local TickFuncName = string.format("ConditionTick_%s", PrepareCondition.Name)
        if PrepareCondition[TickFuncName] then
          PrepareCondition[TickFuncName](PrepareCondition, deltaSeconds)
        end
        if not PrepareCondition.bCompleted then
          return
        end
      end
    end
    if self.BattleNetWorkState ~= BattleNetWorkState.InBattle then
      return
    end
    _SP.Logger.LogFormat("[WEE] >>>>>> BATTLE STARTED <<<<<< | Type=%s Flow=%s Field=%s (all prepare conds done & Net=InBattle)", FmtType(self.CurrentBattleContext.BattleType), tostring(self.CurrentBattleContext.BattleFlowType), tostring(self.CurrentBattleContext.BattleFieldID))
    self:SetBattleContextState(self.CurrentBattleContext, BattleState.Started)
  elseif self.CurrentBattleContext.State == BattleState.Started then
    self:BattleTick(self.CurrentBattleContext, deltaSeconds)
    for _, FinishCondition in ipairs(self.CurrentBattleContext.BattleFinishConditions) do
      if FinishCondition:GetBattleResult() == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID then
        local TickFuncName = string.format("ConditionTick_%s", FinishCondition.Name)
        if FinishCondition[TickFuncName] then
          FinishCondition[TickFuncName](FinishCondition, deltaSeconds)
        end
      end
      if FinishCondition:GetBattleResult() and FinishCondition:GetBattleResult() ~= _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID then
        if self.BattleNetWorkState == BattleNetWorkState.InBattle then
          self.CurrentBattleContext.FinishedCondition = FinishCondition
          local ClientBattleResult = FinishCondition:GetBattleResult()
          _SP.Logger.LogFormat("[WEE] >>>>>> BATTLE FINISH TRIGGERED <<<<<< | Cond=%s Result=%s Type=%s Flow=%s Field=%s", tostring(FinishCondition.Name), FmtResult(ClientBattleResult), FmtType(self.CurrentBattleContext.BattleType), tostring(self.CurrentBattleContext.BattleFlowType), tostring(self.CurrentBattleContext.BattleFieldID))
          if not FinishCondition.CachedPlayTime then
            local BFM = self:GetOtherSubModule("BattleFieldModule")
            if BFM and BFM.GetDungeonBattleTime then
              local rawTime = BFM:GetDungeonBattleTime()
              FinishCondition.CachedPlayTime = math.max(0, math.floor(rawTime))
              _SP.Logger.LogFormat("[WEE][PlayTime] OnCoreTick fallback | raw=%.3f cached=%d Cond=%s", rawTime, FinishCondition.CachedPlayTime, tostring(FinishCondition.Name))
            else
              _SP.Logger.LogWarn("[WEE][PlayTime] OnCoreTick fallback | BattleFieldModule unavailable")
            end
          else
            _SP.Logger.LogFormat("[WEE][PlayTime] OnCoreTick | using BattleFieldFinish cached=%d", FinishCondition.CachedPlayTime)
          end
          self:ProcessBattleFinish(self.CurrentBattleContext.BattleType, ClientBattleResult, FinishCondition)
          self:SetBattleContextState(self.CurrentBattleContext, BattleState.Finish)
          break
        else
          _SP.Logger.LogWarn("[WEE][State] Cannot transition Started->Finish, Net=%s (expected InBattle), Cond=%s", FmtNet(self.BattleNetWorkState), tostring(FinishCondition.Name))
        end
      end
    end
  elseif self.CurrentBattleContext.State == BattleState.Finish then
    for _, processor in pairs(self.BattleFinishProcessOverride) do
      if processor.query and not processor.query(processor.luaObj) then
        return
      end
    end
    for _, EndCondition in pairs(self.CurrentBattleContext.BattleEndConditions) do
      if not EndCondition.bCompleted then
        local TickFuncName = string.format("ConditionTick_%s", EndCondition.Name)
        if EndCondition[TickFuncName] then
          EndCondition[TickFuncName](EndCondition, deltaSeconds, realDeltaSeconds)
        end
        if not EndCondition.bCompleted then
          return
        end
      end
    end
    self:AdvanceBattleFinishToEnded()
  elseif self.CurrentBattleContext.State == BattleState.Ended then
    for _, processor in pairs(self.BattleEndProcessOverride) do
      if processor.query and not processor.query(processor.luaObj) then
        return
      end
    end
    self:AdvanceBattleEndedToNone()
  end
end

function s_BW_WEE_WorldEnemyEncounter:AdvanceBattleFinishToEnded()
  local Ctx = self.CurrentBattleContext
  local ClientBattleResult = Ctx.FinishedCondition:GetBattleResult()
  local FinishConditionName = Ctx.FinishedCondition.Name
  _SP.Logger.LogFormat("[WEE] >>>>>> BATTLE END BEGIN <<<<<< | Cond=%s Result=%s Type=%s Flow=%s Field=%s", tostring(FinishConditionName), FmtResult(ClientBattleResult), FmtType(Ctx.BattleType), tostring(Ctx.BattleFlowType), tostring(Ctx.BattleFieldID))
  self:ProcessBattleEnd(Ctx.BattleType, ClientBattleResult, FinishConditionName)
  self:SetBattleContextState(Ctx, BattleState.Ended)
end

function s_BW_WEE_WorldEnemyEncounter:AdvanceBattleEndedToNone()
  local Ctx = self.CurrentBattleContext
  _SP.Logger.LogFormat("[WEE] >>>>>> BATTLE CLEARED <<<<<< | Type=%s Flow=%s Field=%s", FmtType(Ctx.BattleType), tostring(Ctx.BattleFlowType), tostring(Ctx.BattleFieldID))
  self:SetBattleContextState(Ctx, BattleState.None)
end

function s_BW_WEE_WorldEnemyEncounter:ResetEnterBattleRetryState()
  self.EnterBattleRetryCount = 0
  self.EnterBattleRetryCooldown = 0
  self.PrepareEnteringWaitElapsed = 0
  self.bEnterBattleTerminalFailed = false
  self.bLoggedDeferEnterForPendingLeave = false
  self.PreparePendingLeaveWaitElapsed = 0
  self.PreparePendingLeaveTotalElapsed = 0
end

function s_BW_WEE_WorldEnemyEncounter:InitBattleContext(BattleType, BattleFieldID, BattlePlayID, ExtraInfo, BattleFlowType)
  local FlowType = BattleFlowType or self.SubModuleConfig.DefaultBattleFlowMapping[BattleType]
  if not FlowType then
    _SP.Logger.LogError("[WEE][Init] BattleContext FAILED | no BattleFlowType mapping for Type=%s", FmtType(BattleType))
    return false
  end
  self.CurrentBattleContext = {
    State = BattleState.None,
    BattleType = BattleType,
    BattleFlowType = FlowType,
    BattleFieldID = BattleFieldID,
    BattleUID = 0,
    FinishedCondition = nil,
    BattlePrepareConditions = {},
    BattleFinishConditions = {},
    BattleEndConditions = {},
    ExtraInfo = ExtraInfo,
    BattlePlayID = BattlePlayID or 0
  }
  self.BattleNetWorkState = BattleNetWorkState.None
  self.BattleNetOwnerUID = 0
  self:ResetEnterBattleRetryState()
  _SP.Logger.LogFormat("[WEE][Init] BattleContext | Type=%s Flow=%s Field=%s PlayID=%s ExplicitFlow=%s ExtraInfo=%s", FmtType(BattleType), tostring(FlowType), tostring(BattleFieldID), tostring(self.CurrentBattleContext.BattlePlayID), nil ~= BattleFlowType and "yes" or "no", ExtraInfo and "yes" or "no")
  return true
end

function s_BW_WEE_WorldEnemyEncounter:SyncBattleNetWorkState(NewNetWorkState, BattleUID)
  local uid = BattleUID or 0
  if NewNetWorkState == BattleNetWorkState.None then
    if uid > 0 then
      if 0 == self.BattleNetOwnerUID then
        _SP.Logger.LogWarn("[WEE][Net] Reset REJECTED | owner=0 (Entering) but response UID=%d \226\128\148 stale leave response", uid)
        return
      end
      if uid ~= self.BattleNetOwnerUID then
        _SP.Logger.LogWarn("[WEE][Net] Reset REJECTED | owner=%d but response UID=%d \226\128\148 stale leave response", self.BattleNetOwnerUID, uid)
        return
      end
    end
    local oldName = FmtNet(self.BattleNetWorkState)
    self.BattleNetWorkState = NewNetWorkState
    self.BattleNetOwnerUID = 0
    _SP.Logger.LogWithGFrameNumber("[WEE][Net] %s -> None (reset, uid=%d)", oldName, uid)
    return
  end
  if NewNetWorkState >= self.BattleNetWorkState then
    _SP.Logger.LogWithGFrameNumber("[WEE][Net] %s -> %s (uid=%d)", FmtNet(self.BattleNetWorkState), FmtNet(NewNetWorkState), uid)
    self.BattleNetWorkState = NewNetWorkState
    if uid > 0 then
      self.BattleNetOwnerUID = uid
    end
  else
    _SP.Logger.LogWarn("[WEE][Net] Sync REJECTED | new state lower than current (current=%s new=%s uid=%d)", FmtNet(self.BattleNetWorkState), FmtNet(NewNetWorkState), uid)
  end
end

function s_BW_WEE_WorldEnemyEncounter:SetBattleContextState(InContext, NewState)
  if InContext and InContext.State ~= NewState then
    if NewState == BattleState.Finish and not InContext.FinishedCondition then
      _SP.Logger.LogError("[WEE][State] Finish REJECTED | FinishedCondition is nil, keeping State=%s", FmtState(InContext.State))
      return
    end
    _SP.Logger.LogWithGFrameNumber("[WEE][State] %s -> %s | Type=%s Flow=%s Field=%s", FmtState(InContext.State), FmtState(NewState), FmtType(InContext.BattleType), tostring(InContext.BattleFlowType), tostring(InContext.BattleFieldID))
    InContext.State = NewState
    if NewState == BattleState.Prepare then
      _SP.Logger.Log("[WEE][State] Prepare entered | will register Finish/Prepare conditions, network request issued in OnCoreTick")
      self:RegisterBattleFinishConditions(InContext.BattleFlowType)
      if self.SubModuleConfig.BattlePrepareConditionDefine[InContext.BattleFlowType] then
        self:RegisterBattlePrepareConditions(InContext.BattleFlowType)
      end
    elseif NewState == BattleState.Started then
      local PendingEnter = InContext.ExtraInfo and InContext.ExtraInfo.PendingEnter
      if PendingEnter then
        if InContext.BattleUID and InContext.BattleUID > 0 then
          PendingEnter.Param.battleUniqueID = InContext.BattleUID
        end
        local bSuccess = self.NPCEnterBattle:StartBattleManual(PendingEnter.Param, PendingEnter.bNeedLockInput, PendingEnter.bHoldingStartBattle)
        if not bSuccess then
          _SP.Logger.LogError("[WEE][State] Started | deferred StartBattleManual FAILED despite PreCheck accepted (2<->5 contract violated) | Field=%s", tostring(InContext.BattleFieldID))
        end
        InContext.ExtraInfo.PendingEnter = nil
      end
      _SP.Logger.LogFormat("[WEE][State] Started entered | activating Finish conditions, broadcasting OnBattleStartedDelegate(Type=%s)", FmtType(InContext.BattleType))
      self:ActiveBattleFinishConditions()
      if _SP.NetWork:IsNetMode() then
        self:Req_ReportStartBattle(InContext.BattleType, InContext.BattleFieldID)
      end
      self.OnBattleStartedDelegate:Broadcast(InContext.BattleType, InContext.BattleFieldID, InContext.BattleUID or 0)
    elseif NewState == BattleState.Finish then
      local ClientBattleResult = InContext.FinishedCondition:GetBattleResult()
      _SP.Logger.LogFormat("[WEE][State] Finish entered | Result=%s Cond=%s | Overrides: %s", FmtResult(ClientBattleResult), tostring(InContext.FinishedCondition.Name), self:DescribeOverrides())
      if _SP.NetWork:IsNetMode() then
        if not InContext.FinishedCondition.LastDiedMonsterPosition then
          _SP.Logger.Log("[WEE][State] Finish | LastDiedMonsterPosition missing, defaulting to (0,0,0)")
        end
        local BattleResultInfo = {
          BattleType = InContext.BattleType,
          BattleResult = ClientBattleResult,
          LastDiedMonsterPosition = InContext.FinishedCondition.LastDiedMonsterPosition or {
            X = 0,
            Y = 0,
            Z = 0
          },
          KilledMonsterIDs = InContext.FinishedCondition.KilledMonsterIDs or _SP.ModuleManager:GetSubModule("BattleFieldModule"):GetAllKilledMonsters()
        }
        local Body = self:PakLeaveBattleBody(BattleResultInfo)
        self:Req_ReportLeaveBattle(Body)
      else
        local FakeRspBody = {
          ret = 0,
          battle_uid = InContext.BattleUID or 0,
          battle_type = InContext.BattleType,
          battle_result = ClientBattleResult,
          battle_field_id = InContext.BattleFieldID,
          extra_info = nil
        }
        _SP.Logger.Log("[WEE][State] Finish | offline mode, simulating SC_LEAVE_BATTLE locally")
        self:Rsp_OnReceiveLeaveBattleRsp(FakeRspBody)
      end
      for _, Condition in pairs(InContext.BattleFinishConditions) do
        if Condition ~= InContext.FinishedCondition then
          Condition:Reset()
        end
      end
      InContext.BattleFinishConditions = {}
      self:RegisterBattleEndConditions(self.CurrentBattleContext.BattleFlowType, ClientBattleResult)
      _SP.Logger.LogFormat("[WEE][State] Finish | broadcasting OnBattleFinishedDelegate(Type=%s, Result=%s)", FmtType(InContext.BattleType), FmtResult(ClientBattleResult))
      self.OnBattleFinishedDelegate:Broadcast(InContext.BattleType, ClientBattleResult)
    elseif NewState == BattleState.Ended then
      _SP.Logger.LogFormat("[WEE][State] Ended entered | waiting for EndProcessor query, then advance to None | Overrides: %s", self:DescribeOverrides())
    elseif NewState == BattleState.None then
      local ClientBattleResult = InContext.FinishedCondition:GetBattleResult()
      local RspBody = InContext.BattleFinishHandle and InContext.BattleFinishHandle.RspBody or nil
      if nil == RspBody then
        local FakeRspBody = {
          ret = 0,
          battle_uid = InContext.BattleUID or 0,
          battle_type = InContext.BattleType,
          battle_result = ClientBattleResult,
          battle_field_id = InContext.BattleFieldID,
          extra_info = nil
        }
        RspBody = FakeRspBody
        _SP.Logger.LogWarn("[WEE][State] None | leave response pending, using battle context for OnBattleEndedDelegate")
      end
      _SP.Logger.LogFormat("[WEE][State] None entered | broadcasting OnBattleEndedDelegate(Type=%s, Result=%s) and clearing context", FmtType(InContext.BattleType), FmtResult(ClientBattleResult))
      self.OnBattleEndedDelegate:Broadcast(InContext.BattleType, ClientBattleResult, RspBody)
      self:ClearBattleContext(self.CurrentBattleContext)
    end
  else
    _SP.Logger.LogError("[WEE][State] Set FAILED | InContext=%s, current=%s, target=%s (no-op)", tostring(nil ~= InContext), InContext and FmtState(InContext.State) or "?", FmtState(NewState))
  end
end

function s_BW_WEE_WorldEnemyEncounter:SetFuncOnContextClear(InContext, luaObj, OnClearFunc)
  if InContext then
    InContext.OnClearFunc = {luaObj = luaObj, func = OnClearFunc}
  end
end

function s_BW_WEE_WorldEnemyEncounter:ClearBattleContext(InContext, bForceClear)
  if InContext then
    local BattleResult = InContext.FinishedCondition and InContext.FinishedCondition:GetBattleResult() or _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID
    local FinishCondName = InContext.FinishedCondition and InContext.FinishedCondition.Name or ""
    _SP.Logger.LogFormat("[WEE][Clear] BattleContext | Type=%s Flow=%s Result=%s Cond=%s ForceClear=%s", FmtType(InContext.BattleType), tostring(InContext.BattleFlowType), FmtResult(BattleResult), tostring(FinishCondName), tostring(bForceClear or false))
    self:OnBattleCleared(InContext.BattleType, BattleResult, FinishCondName)
    if InContext.OnClearFunc and not bForceClear then
      InContext.OnClearFunc.func(InContext.OnClearFunc.luaObj, InContext.BattleType, BattleResult, FinishCondName)
      InContext.OnClearFunc = nil
    end
    if InContext.BattlePrepareConditions then
      for _, Condition in pairs(InContext.BattlePrepareConditions) do
        Condition:Reset()
      end
      InContext.BattlePrepareConditions = {}
    end
    if InContext.FinishedCondition then
      InContext.FinishedCondition:Reset()
      InContext.FinishedCondition = nil
    end
    if InContext.BattleFinishConditions then
      for _, Condition in pairs(InContext.BattleFinishConditions) do
        Condition:Reset()
      end
      InContext.BattleFinishConditions = {}
    end
    if InContext.BattleEndConditions then
      for _, Condition in pairs(InContext.BattleEndConditions) do
        Condition:Reset()
      end
      InContext.BattleEndConditions = {}
    end
    InContext.BattleFinishHandle = nil
    InContext.State = BattleState.None
    self.BattleNetWorkState = BattleNetWorkState.None
    self.BattleNetOwnerUID = 0
    self:ResetEnterBattleRetryState()
  end
  local Layer = self.SubModuleConfig.BattleProcessOverrideLayer
  local oldFinish = self.BattleFinishProcessOverride[Layer.Runtime]
  local oldEnd = self.BattleEndProcessOverride[Layer.Runtime]
  if oldFinish then
    _SP.Logger.LogFormat("[WEE][Override] FinishProcess Runtime CLEARED on ClearBattleContext | luaObj=%s", tostring(oldFinish.luaObj))
  end
  if oldEnd then
    _SP.Logger.LogFormat("[WEE][Override] EndProcess Runtime CLEARED on ClearBattleContext | luaObj=%s", tostring(oldEnd.luaObj))
  end
  self.BattleFinishProcessOverride[Layer.Runtime] = nil
  self.BattleEndProcessOverride[Layer.Runtime] = nil
end

function s_BW_WEE_WorldEnemyEncounter:DescribeOverrides()
  local Layer = self.SubModuleConfig.BattleProcessOverrideLayer
  
  local function desc(proc)
    if not proc then
      return "none"
    end
    local owner = proc.luaObj == self and "self" or "external"
    local q = proc.query and "hasQuery" or "noQuery"
    return string.format("[%s+%s]", owner, q)
  end
  
  return string.format("Finish/Runtime=%s | Finish/MainModule=%s | End/Runtime=%s | End/MainModule=%s", desc(self.BattleFinishProcessOverride[Layer.Runtime]), desc(self.BattleFinishProcessOverride[Layer.MainModule]), desc(self.BattleEndProcessOverride[Layer.Runtime]), desc(self.BattleEndProcessOverride[Layer.MainModule]))
end

function s_BW_WEE_WorldEnemyEncounter:HasExternalBattleProcessOverride()
  local Layer = self.SubModuleConfig.BattleProcessOverrideLayer
  
  local function isExternal(proc)
    return nil ~= proc and proc.luaObj ~= self
  end
  
  return isExternal(self.BattleFinishProcessOverride[Layer.Runtime]) or isExternal(self.BattleEndProcessOverride[Layer.Runtime])
end

function s_BW_WEE_WorldEnemyEncounter:IsBossFinishDelayPending()
  for _, cond in pairs(self.CurrentBattleContext.BattleEndConditions or {}) do
    if cond.Name == "ExitBattleFinish_BossDelay" then
      return cond.BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS and cond.bBossDelayExitFired ~= true
    end
  end
  return false
end

function s_BW_WEE_WorldEnemyEncounter:ForceCleanupAfterBattle()
  local Ctx = self.CurrentBattleContext
  if not Ctx then
    _SP.Logger.LogWarn("[WEE][ForceCleanup] REJECTED | CurrentBattleContext is nil")
    return false
  end
  local State = Ctx.State
  if State ~= BattleState.Finish and State ~= BattleState.Ended then
    _SP.Logger.LogWarn("[WEE][ForceCleanup] REJECTED | State=%s (need Finish/Ended)", FmtState(State))
    return false
  end
  local LastResult = Ctx.FinishedCondition and Ctx.FinishedCondition:GetBattleResult() or _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID
  if LastResult ~= _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    _SP.Logger.LogFormat("[WEE][ForceCleanup] REJECTED | last battle result=%s != Success (Boss-chain hack only force-cleans on win) | %s", FmtResult(LastResult), FmtCtx(Ctx))
    return false
  end
  if self:HasExternalBattleProcessOverride() then
    _SP.Logger.LogFormat("[WEE][ForceCleanup] REJECTED | external Runtime override present | Overrides: %s", self:DescribeOverrides())
    return false
  end
  local bInBossDelayWindow = State == BattleState.Finish and Ctx.BattleFlowType == self.SubModuleConfig.BattleFlowType.Boss and self:IsBossFinishDelayPending()
  _SP.Logger.LogFormat("[WEE][ForceCleanup] BEGIN | State=%s Type=%s Flow=%s BossDelayWindow=%s | Overrides: %s", FmtState(State), FmtType(Ctx.BattleType), tostring(Ctx.BattleFlowType), tostring(bInBossDelayWindow), self:DescribeOverrides())
  if bInBossDelayWindow then
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if BattleFieldModule then
      BattleFieldModule:DestroyBattleMonster()
      BattleFieldModule:DestroyBattleGeneratedObjects()
      _SP.Logger.Log("[WEE][ForceCleanup] Boss 0.5s window | client-side cleanup: monsters + generated objects destroyed")
    else
      _SP.Logger.LogError("[WEE][ForceCleanup] Boss 0.5s window | BattleFieldModule is nil, skip destroy")
    end
    if self.NPCEnterBattle then
      self.NPCEnterBattle:ForceExitBattleImmediate()
      _SP.Logger.Log("[WEE][ForceCleanup] Boss 0.5s window | ForceExitBattleImmediate fired (replaces pending NormalExitBattle)")
    else
      _SP.Logger.LogError("[WEE][ForceCleanup] Boss 0.5s window | NPCEnterBattle is nil, skip ForceExitBattleImmediate")
    end
    for _, cond in pairs(Ctx.BattleEndConditions or {}) do
      if cond.Name == "ExitBattleFinish_BossDelay" then
        cond.bBossDelayExitFired = true
        break
      end
    end
  end
  if State == BattleState.Finish then
    self:AdvanceBattleFinishToEnded()
  end
  self:AdvanceBattleEndedToNone()
  _SP.Logger.Log("[WEE][ForceCleanup] DONE")
  return true
end

function s_BW_WEE_WorldEnemyEncounter:Req_ReportStartBattle(BattleType, BattleFieldID)
  local BattleUID = self.CurrentBattleContext.BattleUID or 0
  local BattleKey = 0
  local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
  if nil ~= BattleFieldModule then
    BattleKey = BattleFieldModule:GetCurrentAssetLoadHandle() or 0
  end
  local Body = {
    battle_uid = BattleUID,
    battle_type = BattleType,
    battle_field_id = BattleFieldID or 0,
    battle_key = BattleKey
  }
  _SP.Logger.LogFormat("[WEE][Net\226\134\146] CS_START_BATTLE | UID=%s Type=%s Field=%d Key=%s", tostring(BattleUID), FmtType(BattleType), BattleFieldID or 0, tostring(BattleKey))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_START_BATTLE, Body, false)
end

function s_BW_WEE_WorldEnemyEncounter:Req_ReportEnterBattle(BattleType, BattleFieldID, BattlePlayID)
  local Body = {
    battle_type = BattleType,
    battle_field_id = BattleFieldID or 0,
    battle_play_id = BattlePlayID
  }
  _SP.Logger.LogFormat("[WEE][Net\226\134\146] CS_ENTER_BATTLE | Type=%s Field=%d PlayID=%s", FmtType(BattleType), BattleFieldID or 0, tostring(BattlePlayID))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ENTER_BATTLE, Body, false)
  self.PrepareEnteringWaitElapsed = 0
  self.bEnterBattleTerminalFailed = false
  self:SyncBattleNetWorkState(BattleNetWorkState.Entering)
end

function s_BW_WEE_WorldEnemyEncounter:PakLeaveBattleBody(BattleResultInfo)
  local worldRegion = self:GetOtherSubModule("WorldRegionModule")
  if nil == worldRegion then
    _SP.Logger.LogWarn("[WEE][Net\226\134\146] CS_LEAVE_BATTLE pack ABORT | WorldRegionModule is nil")
    return nil
  end
  local roleManager = self:GetOtherSubModule("RoleManager")
  if not roleManager then
    _SP.Logger.LogWarn("[WEE][Net\226\134\146] CS_LEAVE_BATTLE pack ABORT | RoleManager is nil")
    return nil
  end
  local battleAttribute = self:GetOtherSubModule("BattleAttribute")
  if not battleAttribute then
    _SP.Logger.LogWarn("[WEE][Net\226\134\146] CS_LEAVE_BATTLE pack ABORT | BattleAttribute is nil")
    return nil
  end
  local BattleType = BattleResultInfo.BattleType
  local BattleResult = BattleResultInfo.BattleResult
  local battle_inst_id, monster_from_type, expose_line_id
  if BattleType == _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_PATROL and self.CurrentBattleContext.ExtraInfo then
    battle_inst_id = self.CurrentBattleContext.ExtraInfo.TemplateID
    monster_from_type = self.CurrentBattleContext.ExtraInfo.ClusterType
  elseif BattleType == _SP.MsgEnum.EBattleType.ENM_BATTLE_TYPE_EXPOSE then
    local NPCFlowModule = self:GetOtherSubModule("NPCFlow")
    if NPCFlowModule then
      local NPCFlowManager = NPCFlowModule.SubSystems.NPCFlowManager
      expose_line_id = NPCFlowManager:GetBattleSplineID()
    end
  end
  local isAlive = self.CharacterInfoFacadeSystem:GetElementTemporalParams_CPP()
  if not isAlive then
    _SP.Logger.LogWarn("[WEE][Net\226\134\146] CS_LEAVE_BATTLE pack ABORT | no alive character (GetElementTemporalParams_CPP returned isAlive=false)")
    return nil
  end
  local cpp_CharacterAttrSnapshot = UE.TArray(UE.FSPCharacterBattleAttributeSnapshot())
  self.CharacterInfoFacadeSystem:GetTeamBattleAttributeSnapshot(cpp_CharacterAttrSnapshot)
  local character_data_list = {}
  for i = 1, cpp_CharacterAttrSnapshot:Num() do
    local character_data = {
      inst_id = cpp_CharacterAttrSnapshot[i].InstID,
      current_hp = math.floor(cpp_CharacterAttrSnapshot[i].HP * 10000),
      permanent_liquid = math.floor(cpp_CharacterAttrSnapshot[i].PermanentLiquid * 10000)
    }
    table.insert(character_data_list, character_data)
  end
  local currentMapID = worldRegion:GetCurrentMapID()
  local lastDiedMonsterPosition = BattleResultInfo.LastDiedMonsterPosition
  local MonsterIDs = BattleResultInfo.KilledMonsterIDs or {}
  local cond = self.CurrentBattleContext and self.CurrentBattleContext.FinishedCondition
  local PlayTime = cond and cond.CachedPlayTime or 0
  local playTimeSource = cond and cond.CachedPlayTime and "cached" or "none"
  local BattleKey = 0
  local AntiCheatData = {}
  local BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if BattleFieldModule then
    if BattleFieldModule.GetDungeonBattleTime and 0 == PlayTime then
      local rawTime = BattleFieldModule:GetDungeonBattleTime()
      PlayTime = math.max(0, math.floor(rawTime))
      playTimeSource = string.format("live(raw=%.3f)", rawTime)
    elseif 0 == PlayTime then
      playTimeSource = "no-module"
    end
    if BattleFieldModule.GetCurrentAssetLoadHandle then
      BattleKey = BattleFieldModule:GetCurrentAssetLoadHandle() or 0
    end
    if BattleFieldModule.GetAntiCheatDataByHandle then
      AntiCheatData = BattleFieldModule:GetAntiCheatDataByHandle(BattleKey) or {}
    end
  elseif 0 == PlayTime then
    playTimeSource = "no-module"
  end
  if 0 == PlayTime then
    _SP.Logger.LogWarn("[WEE][Net\226\134\146] CS_LEAVE_BATTLE | play_time=0 source=%s, BattleDuration may have been reset before pack", playTimeSource)
  end
  local Body = {
    battle_uid = self.CurrentBattleContext.BattleUID or 0,
    battle_type = BattleType,
    battle_field_id = self.CurrentBattleContext.BattleFieldID,
    battle_play_id = self.CurrentBattleContext.BattlePlayID,
    battle_result = BattleResult,
    character_data = character_data_list,
    character_temporary_liquid = _SP.NetWork:BuildLeaveBattleTemporaryLiquid(cpp_CharacterAttrSnapshot, BattleResult),
    battle_end_info = {
      vector3 = {
        x = lastDiedMonsterPosition and math.floor(lastDiedMonsterPosition.X) or 0,
        y = lastDiedMonsterPosition and math.floor(lastDiedMonsterPosition.Y) or 0,
        z = lastDiedMonsterPosition and math.floor(lastDiedMonsterPosition.Z) or 0
      },
      block_id = currentMapID,
      monsters = MonsterIDs,
      play_time = PlayTime
    },
    battle_inst_id = battle_inst_id or 0,
    monster_from_type = monster_from_type or 0,
    expose_line_id = expose_line_id or 0,
    battle_key = BattleKey,
    anti_cheat_data = AntiCheatData
  }
  return Body
end

function s_BW_WEE_WorldEnemyEncounter:Req_ReportLeaveBattle(Body)
  if not Body then
    _SP.Logger.LogError("[WEE][Net\226\134\146] CS_LEAVE_BATTLE FAILED | body is nil (PakLeaveBattleBody returned nil)")
    return
  end
  local endInfo = Body.battle_end_info or {}
  local pos = endInfo.vector3 or {}
  local charSummary = ""
  if Body.character_data then
    for i, cd in ipairs(Body.character_data) do
      if i > 1 then
        charSummary = charSummary .. ","
      end
      charSummary = charSummary .. string.format("%d:hp=%d/liq=%d", cd.inst_id or 0, cd.current_hp or 0, cd.permanent_liquid or 0)
    end
  end
  _SP.Logger.LogFormat("[WEE][Net\226\134\146] CS_LEAVE_BATTLE | UID=%s Type=%s Field=%d PlayID=%s Result=%s Key=%s AntiCheatCount=%d PlayTime=%d BlockID=%s MonsterPos=(%s,%s,%s) Monsters=%d InstID=%s FromType=%s Chars=[%s]", tostring(Body.battle_uid), FmtType(Body.battle_type), Body.battle_field_id or 0, tostring(Body.battle_play_id), FmtResult(Body.battle_result), tostring(Body.battle_key), Body.anti_cheat_data and #Body.anti_cheat_data or 0, endInfo.play_time or 0, tostring(endInfo.block_id), tostring(pos.x), tostring(pos.y), tostring(pos.z), endInfo.monsters and #endInfo.monsters or 0, tostring(Body.battle_inst_id), tostring(Body.monster_from_type), charSummary)
  self:CacheLeaveBattleForVerify(Body)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LEAVE_BATTLE, Body, false)
  self.CachedLeaveBattleReqBody = Body
  self.bPendingLeaveManagedByVerify = false
  self.PreparePendingLeaveWaitElapsed = 0
  self.PreparePendingLeaveTotalElapsed = 0
  self:SyncBattleNetWorkState(BattleNetWorkState.Leaving, Body.battle_uid)
end

function s_BW_WEE_WorldEnemyEncounter:CacheLeaveBattleForVerify(Body)
  if not Body then
    return
  end
  local BattleCommon = _SP.ModuleManager and _SP.ModuleManager:GetSubModule("BattleCommon")
  if BattleCommon and BattleCommon.CacheLeaveBattleReqForVerify then
    BattleCommon:CacheLeaveBattleReqForVerify(Body)
  end
end

function s_BW_WEE_WorldEnemyEncounter:OnEnterBattleRsp(msg)
  local uid = msg and msg.battle_uid or 0
  self:SyncBattleNetWorkState(BattleNetWorkState.InBattle, uid)
end

function s_BW_WEE_WorldEnemyEncounter:OnLeaveBattleRsp(msg)
  local uid = msg and msg.battle_uid or 0
  self:SyncBattleNetWorkState(BattleNetWorkState.None, uid)
end

function s_BW_WEE_WorldEnemyEncounter:RegisterBattlePrepareConditions(BattleFlowType)
  local BattlePrepareConditions = self.SubModuleConfig.BattlePrepareConditionDefine[BattleFlowType]
  if BattlePrepareConditions then
    self.CurrentBattleContext.BattlePrepareConditions = {}
    _SP.Logger.LogFormat("[WEE][Cond] Register Prepare conditions for Flow=%s | count=%d list=[%s]", BattleFlowType, #BattlePrepareConditions, table.concat(BattlePrepareConditions, ","))
    for _, ConditionName in ipairs(BattlePrepareConditions) do
      local Condition = BattlePrepareCondition:New(ConditionName)
      self.CurrentBattleContext.BattlePrepareConditions[#self.CurrentBattleContext.BattlePrepareConditions + 1] = Condition
      Condition:RegisterOuterEvents()
    end
  else
    _SP.Logger.LogWarn("[WEE][Cond] Register Prepare conditions SKIPPED | no config for Flow=%s", tostring(BattleFlowType))
  end
end

function s_BW_WEE_WorldEnemyEncounter:RegisterBattleFinishConditions(BattleFlowType)
  local BattleFinishConditions = self.SubModuleConfig.BattleFinishConditionDefine[BattleFlowType]
  if BattleFinishConditions then
    self.CurrentBattleContext.BattleFinishConditions = {}
    _SP.Logger.LogFormat("[WEE][Cond] Register Finish conditions for Flow=%s | count=%d list=[%s]", BattleFlowType, #BattleFinishConditions, table.concat(BattleFinishConditions, ","))
    for _, ConditionName in ipairs(BattleFinishConditions) do
      local Condition = BattleFinishCondition:New(ConditionName)
      self.CurrentBattleContext.BattleFinishConditions[#self.CurrentBattleContext.BattleFinishConditions + 1] = Condition
      Condition:RegisterOuterEvents()
    end
  else
    _SP.Logger.LogError("[WEE][Cond] Register Finish conditions FAILED | no config for Flow=%s", tostring(BattleFlowType))
  end
end

function s_BW_WEE_WorldEnemyEncounter:ActiveBattleFinishConditions()
  local activated = {}
  for _, Condition in pairs(self.CurrentBattleContext.BattleFinishConditions) do
    local ActivateFuncName = string.format("ConditionActivate_%s", Condition.Name)
    if Condition[ActivateFuncName] then
      Condition[ActivateFuncName](Condition)
      activated[#activated + 1] = Condition.Name
    end
  end
  if #activated > 0 then
    _SP.Logger.LogFormat("[WEE][Cond] Activate Finish conditions | [%s]", table.concat(activated, ","))
  end
end

function s_BW_WEE_WorldEnemyEncounter:RegisterBattleEndConditions(BattleFlowType, FinishBattleResult)
  local BattleEndConditions = self.SubModuleConfig.BattleEndConditionDefine[BattleFlowType]
  if BattleEndConditions then
    self.CurrentBattleContext.BattleEndConditions = {}
    _SP.Logger.LogFormat("[WEE][Cond] Register End conditions for Flow=%s Result=%s | count=%d list=[%s]", BattleFlowType, FmtResult(FinishBattleResult), #BattleEndConditions, table.concat(BattleEndConditions, ","))
    for _, ConditionName in ipairs(BattleEndConditions) do
      local Condition = BattleEndCondition:New(ConditionName)
      Condition.BattleResult = FinishBattleResult
      self.CurrentBattleContext.BattleEndConditions[#self.CurrentBattleContext.BattleEndConditions + 1] = Condition
      Condition:RegisterOuterEvents()
    end
  else
    _SP.Logger.LogWarn("[WEE][Cond] Register End conditions SKIPPED | no config for Flow=%s", tostring(BattleFlowType))
  end
end

function s_BW_WEE_WorldEnemyEncounter:ShouldClearBattleObjects(Phase, BattleFlowType, BattleResult, FinishConditionName)
  local config = self.SubModuleConfig.ClearBattleObjectsConfig
  if not config then
    return false
  end
  local phaseConfig = config[Phase]
  if not phaseConfig then
    return false
  end
  local battleTypeConfig = phaseConfig[BattleFlowType]
  if not battleTypeConfig then
    return false
  end
  local resultConfig = battleTypeConfig[BattleResult]
  if resultConfig then
    if nil ~= resultConfig[FinishConditionName] then
      return resultConfig[FinishConditionName]
    end
    if nil ~= resultConfig["*"] then
      return resultConfig["*"]
    end
  end
  local wildcardResultConfig = battleTypeConfig["*"]
  if wildcardResultConfig then
    if nil ~= wildcardResultConfig[FinishConditionName] then
      return wildcardResultConfig[FinishConditionName]
    end
    if nil ~= wildcardResultConfig["*"] then
      return wildcardResultConfig["*"]
    end
  end
  return false
end

function s_BW_WEE_WorldEnemyEncounter:ProcessBattleFinish(BattleType, BattleResult, FinishedCondition)
  local FinishConditionName = FinishedCondition and FinishedCondition.Name or ""
  _SP.Logger.LogFormat("[WEE][Proc] Finish | Type=%s Flow=%s Result=%s Cond=%s", FmtType(BattleType), tostring(self.CurrentBattleContext.BattleFlowType), FmtResult(BattleResult), tostring(FinishConditionName))
  local BattleFinishProcessor
  local procLayer = "Default"
  if self.BattleFinishProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.Runtime] then
    BattleFinishProcessor = self.BattleFinishProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.Runtime]
    procLayer = "Runtime"
  elseif self.BattleFinishProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.MainModule] then
    BattleFinishProcessor = self.BattleFinishProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.MainModule]
    procLayer = "MainModule"
  else
    BattleFinishProcessor = self.BattleFinishProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.Default]
    procLayer = "Default"
  end
  if BattleFinishProcessor then
    _SP.Logger.LogFormat("[WEE][Proc] Finish | invoking %s-layer FinishProcessor | luaObj=%s hasQuery=%s", procLayer, tostring(BattleFinishProcessor.luaObj), tostring(BattleFinishProcessor.query ~= nil))
    self:UpdateExitBattleReason(BattleResult, FinishConditionName)
    BattleFinishProcessor.func(BattleFinishProcessor.luaObj, BattleType, BattleResult, FinishedCondition.Name)
  else
    _SP.Logger.LogError("[WEE][Proc] Finish FAILED | no FinishProcessor on any layer (Runtime/MainModule/Default)")
  end
  if self:ShouldClearBattleObjects("Finish", self.CurrentBattleContext.BattleFlowType, BattleResult, FinishConditionName) then
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if BattleFieldModule then
      _SP.Logger.LogFormat("[WEE][Proc] Finish | clearing battle monsters/objects (Flow=%s Result=%s Cond=%s)", tostring(self.CurrentBattleContext.BattleFlowType), FmtResult(BattleResult), tostring(FinishConditionName))
      BattleFieldModule:DestroyBattleMonster()
      BattleFieldModule:DestroyBattleGeneratedObjects()
    end
  end
  if BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    local NPCEnterBattleSys = self.NPCEnterBattle:GetSubModuleSystem("NPCEnterBattleManager")
    if NPCEnterBattleSys then
      NPCEnterBattleSys:NotifyBattleSuccessForOuterSys()
    end
  end
end

function s_BW_WEE_WorldEnemyEncounter:UpdateExitBattleReason(BattleResult, FinishedConditionName)
  if not self.NPCEnterBattle then
    _SP.Logger.LogWarn("[WEE] UpdateExitBattleReason failed, NPCEnterBattle is nil")
    return
  end
  local ReasonEnum = UE.ESPEnterExitBattleReason
  local ExitReason = ReasonEnum.Unknown
  if BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    ExitReason = ReasonEnum.BattleFinished
  elseif BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL then
    ExitReason = ReasonEnum.Timeout
  elseif BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL then
    ExitReason = ReasonEnum.TeamDefeated
  elseif BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL then
    if "WorldPauseExit" == FinishedConditionName or "DungeonUIExit" == FinishedConditionName then
      ExitReason = ReasonEnum.PlayerManualExit
    else
      ExitReason = ReasonEnum.SystemForceExit
    end
  end
  self.NPCEnterBattle:SetExitBattleReason(ExitReason)
end

function s_BW_WEE_WorldEnemyEncounter:ProcessBattleFinish_Default(BattleType, BattleResult, FinishedConditionName)
  _SP.Logger.LogFormat("[WEE][Proc] Finish/Default | Type=%s Flow=%s Result=%s Cond=%s", FmtType(BattleType), tostring(self.CurrentBattleContext.BattleFlowType), FmtResult(BattleResult), tostring(FinishedConditionName))
  if not self.NPCEnterBattle then
    _SP.Logger.LogError("[WEE][Proc] Finish/Default FAILED | NPCEnterBattle is nil")
    return
  end
  if BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL then
    _SP.Logger.Log("[WEE][Proc] Finish/Default branch=DeadFail | preparing team-death flow (no immediate action)")
    return
  elseif BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL then
    _SP.Logger.LogFormat("[WEE][Proc] Finish/Default branch=ForceFail | Cond=%s", tostring(FinishedConditionName))
    if "BattleDataTimeout" == FinishedConditionName then
      _SP.Logger.Log("[WEE][Proc] Finish/Default BattleDataTimeout | immediate exit already requested by SyncBattleDataSystem")
      return
    end
    if "WorldPauseExit" == FinishedConditionName then
      local LocationPointModule = self:GetOtherSubModule("LocationPointModule")
      if LocationPointModule then
        local PlayerLocX, PlayerLocY, PlayerLocZ = self.RoleManagerSubModule:GetCurrentCharacterLocation()
        local ID = LocationPointModule:GetNearestTransmitIDByWorldID(_SP.BaseType.FVector:new(PlayerLocX, PlayerLocY, PlayerLocZ), nil, nil, _SP.DataManager.DataEnumTypeConfig.FunctionalNPCType.SavePoint)
        if not ID then
          _SP.Logger.LogError("[WEE][Proc] Finish/Default WorldPauseExit | no nearest SavePoint found, PlayerLoc=(%.2f, %.2f, %.2f) \226\128\148 skip teleport", PlayerLocX, PlayerLocY, PlayerLocZ)
        else
          local TransmitModule = self:GetOtherSubModule("TransmitSystem")
          TransmitModule:TransmitByID(ID)
          self.bWaitingTransmitComplete = true
          self.OnTransmitStateChangeDelegate = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnTransmitStateChanged)
          self:OverrideCurrentBattleEndProcess(self, self.OnTransmitCompleteForceExitBattle, self.IsTransmitCompleteQueryFunc)
          _SP.Logger.LogFormat("[WEE][Proc] Finish/Default WorldPauseExit | teleporting to nearest savepoint ID=%d, PlayerLoc=(%.2f, %.2f, %.2f)", ID, PlayerLocX, PlayerLocY, PlayerLocZ)
        end
      else
        _SP.Logger.LogWarn("[WEE][Proc] Finish/Default WorldPauseExit | LocationPointModule is nil, skipping teleport")
      end
    elseif "DungeonUIExit" == FinishedConditionName then
      _SP.Logger.Log("[WEE][Proc] Finish/Default DungeonUIExit | calling ForceExitBattle")
    end
    self.NPCEnterBattle:ForceExitBattle(string.format("WEE_ForceFail_%s", tostring(FinishedConditionName)))
    return
  elseif BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_TIMEOUT_FAIL then
    _SP.Logger.Log("[WEE][Proc] Finish/Default branch=TimeoutFail | calling ForceExitBattle")
    self.NPCEnterBattle:ForceExitBattle("WEE_TimeoutFail")
    return
  elseif BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    if self.CurrentBattleContext.BattleFlowType == self.SubModuleConfig.BattleFlowType.Expose then
      _SP.Logger.Log("[WEE][Proc] Finish/Default branch=Success Flow=Expose | calling ExposeExitBattle")
      self.NPCEnterBattle:ExposeExitBattle()
    elseif self.CurrentBattleContext.BattleFlowType == self.SubModuleConfig.BattleFlowType.Boss then
      _SP.Logger.Log("[WEE][Proc] Finish/Default branch=Success Flow=Boss | NormalExitBattle deferred to ExitBattleFinish_BossDelay End condition")
    else
      _SP.Logger.LogFormat("[WEE][Proc] Finish/Default branch=Success Flow=%s | calling NormalExitBattle", tostring(self.CurrentBattleContext.BattleFlowType))
      self.NPCEnterBattle:NormalExitBattle()
    end
    return
  else
    _SP.Logger.LogWarn("[WEE][Proc] Finish/Default | unknown Result=%s, no action taken", FmtResult(BattleResult))
    return
  end
end

function s_BW_WEE_WorldEnemyEncounter:ProcessBattleEnd(BattleType, BattleResult, FinishedConditionName)
  _SP.Logger.LogFormat("[WEE][Proc] End | Type=%s Flow=%s Result=%s Cond=%s", FmtType(BattleType), tostring(self.CurrentBattleContext.BattleFlowType), FmtResult(BattleResult), tostring(FinishedConditionName))
  local BattleEndProcessor
  local procLayer = "Default"
  if self.BattleEndProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.Runtime] then
    BattleEndProcessor = self.BattleEndProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.Runtime]
    procLayer = "Runtime"
  elseif self.BattleEndProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.MainModule] then
    BattleEndProcessor = self.BattleEndProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.MainModule]
    procLayer = "MainModule"
  else
    BattleEndProcessor = self.BattleEndProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.Default]
    procLayer = "Default"
  end
  if BattleEndProcessor then
    _SP.Logger.LogFormat("[WEE][Proc] End | invoking %s-layer EndProcessor | luaObj=%s hasQuery=%s", procLayer, tostring(BattleEndProcessor.luaObj), tostring(BattleEndProcessor.query ~= nil))
    BattleEndProcessor.func(BattleEndProcessor.luaObj, BattleType, BattleResult, FinishedConditionName)
  else
    _SP.Logger.LogError("[WEE][Proc] End | no EndProcessor on any layer, falling back to Default")
    self:ProcessBattleEnd_Default(BattleType, BattleResult, FinishedConditionName)
  end
  if self:ShouldClearBattleObjects("End", self.CurrentBattleContext.BattleFlowType, BattleResult, FinishedConditionName) then
    local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
    if BattleFieldModule then
      _SP.Logger.LogFormat("[WEE][Proc] End | clearing battle monsters/objects (Flow=%s Result=%s Cond=%s)", tostring(self.CurrentBattleContext.BattleFlowType), FmtResult(BattleResult), tostring(FinishedConditionName))
      BattleFieldModule:DestroyBattleMonster()
      BattleFieldModule:DestroyBattleGeneratedObjects()
    end
  end
end

function s_BW_WEE_WorldEnemyEncounter:ProcessBattleEnd_Default(BattleType, BattleResult, FinishedConditionName)
  _SP.Logger.LogFormat("[WEE][Proc] End/Default | Type=%s Result=%s Cond=%s", FmtType(BattleType), FmtResult(BattleResult), tostring(FinishedConditionName))
  if self.CharacterInfoFacadeSystem and not self.CharacterInfoFacadeSystem:HasAnyHealthyCharacter_CPP() then
    local Param = {
      ID = _SP.DataManager.DataEnumTypeConfig.CommonFailType.Common,
      BtnParams = {
        {
          Enm = _SP.DataManager.DataEnumTypeConfig.FailButton.Exit,
          Luaobject = self,
          Callback = self.OnRebirthClicked
        }
      }
    }
    self.DeathUIHandle = _SP.SystemFunctionController:SwitchMutexGroup("DeathUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "DeathUI", Param)
    if self.DeathUIHandle then
      _SP.Logger.Log("[WEE][Proc] End/Default branch=TeamDead | DeathUI opened, waiting for rebirth click")
    else
      _SP.Logger.LogWarn("[WEE][Proc] End/Default branch=TeamDead | DeathUI open FAILED")
    end
  else
    _SP.Logger.Log("[WEE][Proc] End/Default branch=TeamAlive | normal end (no extra action)")
  end
end

function s_BW_WEE_WorldEnemyEncounter:BattleEndProcessQuery_Default()
  if self.DeathUIHandle then
    return false
  end
  local Cond = self.CurrentBattleContext.FinishedCondition
  if Cond and self.CachedLeaveBattleReqBody then
    local Result = Cond:GetBattleResult()
    if Result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL or Result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_FORCE_FAIL and (Cond.Name == "WorldPauseExit" or Cond.Name == "DungeonUIExit") then
      return false
    end
  end
  return true
end

function s_BW_WEE_WorldEnemyEncounter:OnRebirthClicked()
  if self.CachedLeaveBattleReqBody then
    _SP.Logger.LogFormat("[WEE][LeaveAck] Rebirth click REJECTED | \231\173\137 SC_LEAVE_BATTLE | UID=%s", tostring(self.CachedLeaveBattleReqBody.battle_uid))
    local PopupModule = self:GetOtherSubModule("Popup")
    local PopupSystem = PopupModule and PopupModule:GetSubModuleSystem("PopupSystem")
    if PopupSystem then
      PopupSystem:ShowToastWidgetByID(self.SubModuleConfig.LeaveAckWaitingToastID)
    end
    return
  end
  _SP.Logger.Log("[WEE][Proc] End/Default | Rebirth button clicked, releasing DeathUI handle")
  self:StartRebirthFadeCover()
  if self.DeathUIHandle then
    self.DeathUIHandle:OnSystemExit()
  end
  self.DeathUIHandle = nil
end

function s_BW_WEE_WorldEnemyEncounter:StartRebirthFadeCover()
  self.RebirthCoverTransitionID = _SP.UIManager:StartTransition(_SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.BlackBoard, 0, "WorldEnemyEncounter:StartRebirthFadeCover")
  if not self.RebirthCoverTransitionID then
    _SP.Logger.LogError("[WEE][Proc] End/Default | rebirth fade cover start FAILED")
    return
  end
  _SP.Logger.Log("[WEE][Proc] End/Default | rebirth fade cover started, wait transmit BeforeFadeOut")
end

function s_BW_WEE_WorldEnemyEncounter:OnRebirthCoverTransmitStateChanged(TransmitState)
  if TransmitState >= UE.ESPTransmitState.BeforeFadeOut then
    _SP.Logger.LogFormat("[WEE][Proc] End/Default | rebirth fade cover released | TransmitState=%s", tostring(TransmitState))
    self:ReleaseRebirthFadeCover()
  end
end

function s_BW_WEE_WorldEnemyEncounter:ReleaseRebirthFadeCover()
  if self.RebirthCoverTransmitDelegate then
    local TransmitModule = self:GetOtherSubModule("TransmitSystem")
    if nil ~= TransmitModule then
      TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.RebirthCoverTransmitDelegate)
    end
    self.RebirthCoverTransmitDelegate = nil
  end
  if self.RebirthCoverTransitionID then
    _SP.UIManager:EndTransition(self.RebirthCoverTransitionID, nil, "WorldEnemyEncounter:ReleaseRebirthFadeCover")
    self.RebirthCoverTransitionID = nil
  end
end

function s_BW_WEE_WorldEnemyEncounter:OnBattleCleared(BattleType, BattleResult, FinishedConditionName)
  _SP.Logger.LogFormat("[WEE][Clear] OnBattleCleared | Type=%s Flow=%s Result=%s Cond=%s", FmtType(BattleType), tostring(self.CurrentBattleContext.BattleFlowType), FmtResult(BattleResult), tostring(FinishedConditionName))
  if self.CurrentBattleContext.BattleFlowType == self.SubModuleConfig.BattleFlowType.Boss and BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    _SP.Logger.Log("[WEE][Clear] OnBattleCleared | Boss success branch (cleanup placeholder)")
  end
end

function s_BW_WEE_WorldEnemyEncounter:OnBattleCleared_Defeat(BattleType, BattleResult, FinishedConditionName)
  _SP.Logger.LogFormat("[WEE][Clear] OnBattleCleared_Defeat | Type=%s Result=%s Cond=%s", FmtType(BattleType), FmtResult(BattleResult), tostring(FinishedConditionName))
  _SP.GetSPGameSystem(UE.USPWorldStateManager):OnDieEnd()
  if self.NPCEnterBattle then
    self.NPCEnterBattle:ForceExitBattleImmediate("WEE-Defeat")
    _SP.Logger.Log("[WEE][Clear] OnBattleCleared_Defeat | NPCEB ForceExitBattleImmediate called, proceeding with reborn logic")
  else
    _SP.Logger.LogError("[WEE][Clear] OnBattleCleared_Defeat FAILED | NPCEnterBattle is nil")
  end
  local FinishHandle = self.CurrentBattleContext and self.CurrentBattleContext.BattleFinishHandle
  local RebornMapID = FinishHandle and FinishHandle.RebornMapID or 0
  local RebornSavePoint = FinishHandle and FinishHandle.RebornSavePoint or 0
  if RebornSavePoint <= 0 then
    _SP.Logger.LogWarn("[WEE][Clear] OnBattleCleared_Defeat | RebornSavePoint=%s invalid (map=%s), skip TransmitByID and release fade cover", tostring(RebornSavePoint), tostring(RebornMapID))
    self:ReleaseRebirthFadeCover()
    return
  end
  local TransmitModule = self:GetOtherSubModule("TransmitSystem")
  if not TransmitModule then
    _SP.Logger.LogError("[WEE][Clear] OnBattleCleared_Defeat FAILED | TransmitSystem is nil")
    self:ReleaseRebirthFadeCover()
    return
  end
  _SP.Logger.LogFormat("[WEE][Clear] OnBattleCleared_Defeat | [NoTravel] TransmitByID request: savepoint=%d map=%d", RebornSavePoint, RebornMapID)
  local transmitOpts = {bPlayFadeIn = true, bCombatFailure = true}
  if TransmitModule:TransmitByID(RebornSavePoint, transmitOpts) == false then
    _SP.Logger.Log("[WEE][Clear] OnBattleCleared_Defeat | TransmitByID rejected, rebirth fade cover released early")
    self:ReleaseRebirthFadeCover()
    return
  end
  _SP.Logger.Log("[WEE][Clear] OnBattleCleared_Defeat | [NoTravel] TransmitByID request issued")
  if self.RebirthCoverTransitionID then
    self.RebirthCoverTransmitDelegate = TransmitModule:RegisterOnTransmitSwitchStateChangeEvent(self, self.OnRebirthCoverTransmitStateChanged)
  end
  return
end

function s_BW_WEE_WorldEnemyEncounter:GM_SetDefeatRebornNoTravel(bValue)
  self.GM_bDefeatRebornNoTravel = bValue and true or false
  _SP.Logger.LogFormat("[WEE][Clear] GM_SetDefeatRebornNoTravel = %s", tostring(self.GM_bDefeatRebornNoTravel))
end

function s_BW_WEE_WorldEnemyEncounter:BattleTick(BattleContext, deltaSeconds)
  if not BattleContext or BattleContext.State == BattleState.Started then
  end
end

function s_BW_WEE_WorldEnemyEncounter:IsTransmitCompleteQueryFunc()
  return not self.bWaitingTransmitComplete
end

function s_BW_WEE_WorldEnemyEncounter:OnTransmitCompleteForceExitBattle()
  _SP.Logger.Log("[WEE][Proc] Finish/Default WorldPauseExit | transmit complete, calling ForceExitBattleImmediate")
  if self.NPCEnterBattle then
    local bExitCompleted = self.RoleManagerSubModule and self.RoleManagerSubModule:GetRoleOuterState() == UE.ESPRoleState.Free and not self.NPCEnterBattle:IsAnyEventsRunning()
    if not bExitCompleted then
      self.NPCEnterBattle:ForceExitBattleImmediate("WEE_WorldPauseExit_TransmitComplete")
    end
  else
    _SP.Logger.LogError("[WEE][Proc] OnTransmitCompleteForceExitBattle FAILED | NPCEnterBattle is nil")
  end
  self.bWaitingTransmitComplete = false
  if self.OnTransmitStateChangeDelegate then
    local TransmitModule = self:GetOtherSubModule("TransmitSystem")
    TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.OnTransmitStateChangeDelegate)
    self.OnTransmitStateChangeDelegate = nil
  end
end

function s_BW_WEE_WorldEnemyEncounter:OnTransmitStateChanged(TransmitState)
  if TransmitState >= UE.ESPTransmitState.OnFadeIn then
    self.bWaitingTransmitComplete = false
  end
end

function s_BW_WEE_WorldEnemyEncounter:Rsp_OnReceiveEnterBattleRsp(rsp)
  local rspBody = rsp
  if not rspBody then
    _SP.Logger.LogError("[WEE][Net\226\134\144] SC_ENTER_BATTLE DROPPED | rsp=nil")
    return
  end
  local rspFieldID = rspBody.battle_field_id or 0
  local curFieldID = self.CurrentBattleContext.BattleFieldID or 0
  local bFieldMatches = not _SP.NetWork:IsNetMode() or 0 == rspFieldID or 0 == curFieldID or rspFieldID == curFieldID
  if 0 == rspBody.ret then
    if self.CurrentBattleContext.State ~= BattleState.Prepare or not bFieldMatches then
      _SP.Logger.LogWarn("[WEE][Net\226\134\144] SC_ENTER_BATTLE IGNORED | stale/mismatched OK rsp: UID=%s Type=%s rspField=%s | curState=%s curField=%s Net=%s", tostring(rspBody.battle_uid), FmtType(rspBody.battle_type), tostring(rspBody.battle_field_id), FmtState(self.CurrentBattleContext.State), tostring(self.CurrentBattleContext.BattleFieldID), FmtNet(self.BattleNetWorkState))
      return
    end
    self:ResetEnterBattleRetryState()
    local newBattleUID = rspBody.battle_uid or 0
    if newBattleUID > 0 and self.CachedLeaveBattleReqBody and self.CachedLeaveBattleReqBody.battle_uid ~= newBattleUID then
      self:ClearPendingLeaveBattleState()
    end
    self.CurrentBattleContext.BattleUID = newBattleUID
    _SP.Logger.LogFormat("[WEE][Net\226\134\144] SC_ENTER_BATTLE OK | UID=%s Type=%s Field=%d", tostring(self.CurrentBattleContext.BattleUID), FmtType(rspBody.battle_type), rspFieldID)
    if self.CurrentBattleContext.BattleUID > 0 then
      local BattleFieldModule = _SP.ModuleManager:GetSubModule("BattleFieldModule")
      if BattleFieldModule then
        BattleFieldModule:SetUniqueBattleID(self.CurrentBattleContext.BattleUID)
      end
    end
    self:OnEnterBattleRsp(rsp)
  elseif 0 ~= rspBody.ret then
    if self.CurrentBattleContext.State ~= BattleState.Prepare or self.BattleNetWorkState ~= BattleNetWorkState.Entering then
      _SP.Logger.LogWarn("[WEE][Net\226\134\144] SC_ENTER_BATTLE ERR IGNORED | stale rsp: code=%s rspUID=%s rspField=%s | curState=%s curField=%s Net=%s", tostring(rspBody.ret), tostring(rspBody.battle_uid), tostring(rspBody.battle_field_id), FmtState(self.CurrentBattleContext.State), tostring(self.CurrentBattleContext.BattleFieldID), FmtNet(self.BattleNetWorkState))
      return
    end
    local maxRetries = self.SubModuleConfig and self.SubModuleConfig.EnterBattleAlreadyExistMaxRetries or 15
    local retryInterval = self.SubModuleConfig and self.SubModuleConfig.EnterBattleAlreadyExistRetryInterval or 1.0
    if IsBattleAlreadyExistRet(rspBody.ret) then
      if self.CachedLeaveBattleReqBody ~= nil then
        self.EnterBattleRetryCooldown = 0
        self.PrepareEnteringWaitElapsed = 0
        self.PreparePendingLeaveWaitElapsed = 0
        self.PreparePendingLeaveTotalElapsed = 0
        _SP.Logger.LogWarn("[WEE][Net\226\134\144] SC_ENTER_BATTLE BUSY_WAIT_LEAVE | code=%s rspUID=%s rspField=%s pendingLeaveUID=%s curField=%s PlayID=%s -> reset Net=None", tostring(rspBody.ret), tostring(rspBody.battle_uid), tostring(rspBody.battle_field_id), tostring(self.CachedLeaveBattleReqBody.battle_uid), tostring(self.CurrentBattleContext.BattleFieldID), tostring(self.CurrentBattleContext.BattlePlayID))
        self:SyncBattleNetWorkState(BattleNetWorkState.None)
        return
      end
      local nextRetry = (self.EnterBattleRetryCount or 0) + 1
      if maxRetries >= nextRetry then
        self.EnterBattleRetryCount = nextRetry
        self.EnterBattleRetryCooldown = retryInterval
        self.PrepareEnteringWaitElapsed = 0
        _SP.Logger.LogWarn("[WEE][Net\226\134\144] SC_ENTER_BATTLE BUSY_RETRY | code=%s rspUID=%s rspField=%s attempt=%d/%d cooldown=%.2fs curField=%s PlayID=%s -> reset Net=None", tostring(rspBody.ret), tostring(rspBody.battle_uid), tostring(rspBody.battle_field_id), nextRetry, maxRetries, retryInterval, tostring(self.CurrentBattleContext.BattleFieldID), tostring(self.CurrentBattleContext.BattlePlayID))
        self:SyncBattleNetWorkState(BattleNetWorkState.None)
        return
      end
    elseif not bFieldMatches then
      _SP.Logger.LogWarn("[WEE][Net\226\134\144] SC_ENTER_BATTLE ERR IGNORED | mismatched field: code=%s rspField=%s curField=%s curState=%s", tostring(rspBody.ret), tostring(rspBody.battle_field_id), tostring(self.CurrentBattleContext.BattleFieldID), FmtState(self.CurrentBattleContext.State))
      return
    end
    self.PrepareEnteringWaitElapsed = 0
    self.bEnterBattleTerminalFailed = true
    _SP.Logger.LogError("[WEE][Net\226\134\144] SC_ENTER_BATTLE ERR | code=%s msg=%s rspUID=%s retries=%d/%d Field=%s PlayID=%s", tostring(rspBody.ret), _SP.NetWork:GetErrorMessage(rspBody.ret), tostring(rspBody.battle_uid), self.EnterBattleRetryCount or 0, maxRetries, tostring(self.CurrentBattleContext.BattleFieldID), tostring(self.CurrentBattleContext.BattlePlayID))
    local toastMessage = _SP.MultiLanguageManager:GetLanguageTransData(rspBody.ret)
    if not toastMessage or "" == toastMessage or string.sub(toastMessage, 1, 10) == "TransInfo(" then
      toastMessage = tostring(rspBody.ret)
    end
    _SP.UIManager:ShowToastWidget(toastMessage)
  end
end

function s_BW_WEE_WorldEnemyEncounter:Rsp_OnReceiveLeaveBattleRsp(rsp)
  local rspBody = rsp
  if not rspBody then
    _SP.Logger.LogError("[WEE][Net\226\134\144] SC_LEAVE_BATTLE DROPPED | rsp=nil")
    return
  end
  local ExtraInfo = rspBody.extra_info
  local RebornMapID = ExtraInfo and tonumber(ExtraInfo.reborn_map_id) or 0
  local RebornSavePoint = ExtraInfo and tonumber(ExtraInfo.reborn_savepoint) or 0
  local BattleCommon = _SP.ModuleManager and _SP.ModuleManager:GetSubModule("BattleCommon")
  local bWillVerifyRetry = nil ~= BattleCommon and nil ~= BattleCommon.WillRetryLeaveBattleForVerify and BattleCommon:WillRetryLeaveBattleForVerify(rspBody)
  local rspBattleUID = rspBody.battle_uid or 0
  local curBattleUID = self.CurrentBattleContext.BattleUID or 0
  local curState = self.CurrentBattleContext.State
  local bMatchesActiveContext = (curState == BattleState.Finish or curState == BattleState.Ended) and rspBattleUID == curBattleUID
  if not bMatchesActiveContext then
    if self.CachedLeaveBattleReqBody and (self.CachedLeaveBattleReqBody.battle_uid == rspBattleUID or 0 == rspBattleUID) then
      if bWillVerifyRetry then
        self.bPendingLeaveManagedByVerify = true
        self.PreparePendingLeaveWaitElapsed = 0
        self.PreparePendingLeaveTotalElapsed = 0
        _SP.Logger.LogWarn("[WEE][Net\226\134\144] SC_LEAVE_BATTLE LATE_KEEP_PENDING | uid=%s pendingUID=%s current=%s state=%s ret=%s waiting verify retry", tostring(rspBody.battle_uid), tostring(self.CachedLeaveBattleReqBody.battle_uid), tostring(self.CurrentBattleContext.BattleUID), FmtState(self.CurrentBattleContext.State), tostring(rspBody.ret))
        return
      end
      local cachedReq = self.CachedLeaveBattleReqBody
      self:ClearPendingLeaveBattleState()
      _SP.Logger.LogFormat("[WEE][Net\226\134\144] SC_LEAVE_BATTLE LATE_TERMINAL | uid=%s pendingUID=%s current=%s state=%s ret=%s pending->false", tostring(rspBody.battle_uid), tostring(cachedReq.battle_uid), tostring(self.CurrentBattleContext.BattleUID), FmtState(self.CurrentBattleContext.State), tostring(rspBody.ret))
      if 0 == rspBody.ret then
        self:BroadcastBattleLeaveConfirmed(rspBody, cachedReq)
      end
      return
    end
    _SP.Logger.LogWarn("[WEE][Net\226\134\144] SC_LEAVE_BATTLE IGNORED | uid=%s current=%s state=%s ret=%s result=%s reborn=(%s,%s) pending=%s", tostring(rspBody.battle_uid), tostring(self.CurrentBattleContext.BattleUID), FmtState(self.CurrentBattleContext.State), tostring(rspBody.ret), FmtResult(rspBody.battle_result), tostring(RebornMapID), tostring(RebornSavePoint), tostring(nil ~= self.CachedLeaveBattleReqBody))
    return
  end
  local bHasRebornInfo = RebornMapID > 0 and RebornSavePoint > 0
  local Cond = self.CurrentBattleContext.FinishedCondition
  local ctxResult = Cond and Cond:GetBattleResult() or _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_INVALID
  local bDeadFail = rspBody.battle_result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL or ctxResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL
  if _SP.NetWork:IsNetMode() and not bHasRebornInfo and bWillVerifyRetry then
    self.bPendingLeaveManagedByVerify = true
    self.PreparePendingLeaveWaitElapsed = 0
    self.PreparePendingLeaveTotalElapsed = 0
    _SP.Logger.LogWarn("[WEE][Net\226\134\144] SC_LEAVE_BATTLE KEEP_PENDING | uid=%s ret=%s verifyRetry=%s result=%s ctxResult=%s reborn=(%s,%s) net=%s pending=%s", tostring(rspBody.battle_uid), tostring(rspBody.ret), tostring(bWillVerifyRetry), FmtResult(rspBody.battle_result), FmtResult(ctxResult), tostring(RebornMapID), tostring(RebornSavePoint), tostring(_SP.NetWork:IsNetMode()), tostring(nil ~= self.CachedLeaveBattleReqBody))
    return
  end
  if 0 == rspBody.ret or bHasRebornInfo then
    _SP.Logger.LogFormat("[WEE][Net\226\134\144] SC_LEAVE_BATTLE ACCEPT | uid=%s ret=%s result=%s ctxResult=%s reborn=(%s,%s) pending=%s->false", tostring(rspBody.battle_uid), tostring(rspBody.ret), FmtResult(rspBody.battle_result), FmtResult(ctxResult), tostring(RebornMapID), tostring(RebornSavePoint), tostring(nil ~= self.CachedLeaveBattleReqBody))
    local cachedReq = self.CachedLeaveBattleReqBody
    self:OnLeaveBattleRsp(rsp)
    self:ClearPendingLeaveBattleState()
    if nil == self.CurrentBattleContext.BattleFinishHandle then
      self.CurrentBattleContext.BattleFinishHandle = {}
    end
    self.CurrentBattleContext.BattleFinishHandle.RspBody = _SP.CopyTable(rspBody, {})
    if 0 == rspBody.ret then
      self:BroadcastBattleLeaveConfirmed(rspBody, cachedReq)
    end
    local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
    if not WorldRegionModule then
      _SP.Logger.LogError("[WEE][Net\226\134\144] SC_LEAVE_BATTLE post-process FAILED | WorldRegionModule is nil")
      return
    end
    if bHasRebornInfo then
      self.CurrentBattleContext.BattleFinishHandle.RebornMapID = RebornMapID
      self.CurrentBattleContext.BattleFinishHandle.RebornSavePoint = RebornSavePoint
      _SP.Logger.LogFormat("[WEE][Net\226\134\144] SC_LEAVE_BATTLE | reborn map=%d savepoint=%d -> wiring OnBattleCleared_Defeat", self.CurrentBattleContext.BattleFinishHandle.RebornMapID, self.CurrentBattleContext.BattleFinishHandle.RebornSavePoint)
      self:SetFuncOnContextClear(self.CurrentBattleContext, self, self.OnBattleCleared_Defeat)
    elseif _SP.NetWork:IsNetMode() and bDeadFail then
      self.CurrentBattleContext.BattleFinishHandle.RebornMapID = 0
      self.CurrentBattleContext.BattleFinishHandle.RebornSavePoint = 0
      _SP.Logger.LogError("[WEE][Net\226\134\144] SC_LEAVE_BATTLE ACCEPT_DEAD_NO_REBORN | uid=%s ret=%s result=%s ctxResult=%s reborn=(%s,%s) -> wiring OnBattleCleared_Defeat without transmit", tostring(rspBody.battle_uid), tostring(rspBody.ret), FmtResult(rspBody.battle_result), FmtResult(ctxResult), tostring(RebornMapID), tostring(RebornSavePoint))
      self:SetFuncOnContextClear(self.CurrentBattleContext, self, self.OnBattleCleared_Defeat)
    elseif not _SP.NetWork:IsNetMode() and rspBody.battle_result == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_DEAD_FAIL then
      _SP.Logger.LogWarn("[WEE][Net\226\134\144] SC_LEAVE_BATTLE OFFLINE_FALLBACK | uid=%s ret=%s result=%s reborn=(%s,%s) map=%s", tostring(rspBody.battle_uid), tostring(rspBody.ret), FmtResult(rspBody.battle_result), tostring(RebornMapID), tostring(RebornSavePoint), tostring(WorldRegionModule:GetCurrentMapID()))
      self.CurrentBattleContext.BattleFinishHandle.RebornMapID = WorldRegionModule:GetCurrentMapID()
      self.CurrentBattleContext.BattleFinishHandle.RebornSavePoint = 0
    else
      _SP.Logger.LogFormat("[WEE][Net\226\134\144] SC_LEAVE_BATTLE ACCEPT_NO_REBORN | uid=%s ret=%s result=%s net=%s", tostring(rspBody.battle_uid), tostring(rspBody.ret), FmtResult(rspBody.battle_result), tostring(_SP.NetWork:IsNetMode()))
    end
  elseif rspBody and 0 ~= rspBody.ret then
    self:OnLeaveBattleRsp(rsp)
    self:ClearPendingLeaveBattleState()
    if bDeadFail then
      if nil == self.CurrentBattleContext.BattleFinishHandle then
        self.CurrentBattleContext.BattleFinishHandle = {}
      end
      self.CurrentBattleContext.BattleFinishHandle.RebornMapID = 0
      self.CurrentBattleContext.BattleFinishHandle.RebornSavePoint = 0
      self:SetFuncOnContextClear(self.CurrentBattleContext, self, self.OnBattleCleared_Defeat)
    end
    _SP.Logger.LogError("[WEE][Net\226\134\144] SC_LEAVE_BATTLE ERROR_DROP | uid=%s ret=%s result=%s ctxResult=%s reborn=(%s,%s) pending->false msg=%s", tostring(rspBody.battle_uid), tostring(rspBody.ret), FmtResult(rspBody.battle_result), FmtResult(ctxResult), tostring(RebornMapID), tostring(RebornSavePoint), _SP.NetWork:GetErrorMessage(rspBody.ret))
  end
end

function s_BW_WEE_WorldEnemyEncounter:OnConstruct(waitingList)
  self.SubModuleConfig = self.SubModuleConfig
  self.OnBattleStartedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBattleFinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBattleEndedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBattleLeaveConfirmedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CurrentBattleContext = {
    State = BattleState.None
  }
  self.BattleNetWorkState = BattleNetWorkState.None
  self.BattleNetOwnerUID = 0
  self.bPendingLeaveManagedByVerify = false
  self:ResetEnterBattleRetryState()
  self.GM_bDefeatRebornNoTravel = false
  self.BattleFinishProcessOverride = {}
  self.BattleEndProcessOverride = {}
  self.BattleFinishProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.Default] = {
    luaObj = self,
    func = self.ProcessBattleFinish_Default,
    query = nil
  }
  self.BattleEndProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.Default] = {
    luaObj = self,
    func = self.ProcessBattleEnd_Default,
    query = self.BattleEndProcessQuery_Default
  }
end

function s_BW_WEE_WorldEnemyEncounter:OnGameSystemActivePrepare_TaskBattle(Params, OutActivePrepareParams)
  _SP.Logger.LogFormat("[WEE][GSD] TaskBattle ActivePrepare | ParamsNum=%d", #Params)
  OutActivePrepareParams.ExecuteAll = true
end

function s_BW_WEE_WorldEnemyEncounter:OnGameSystemActiveStart_TaskBattle(Params)
  _SP.Logger.LogFormat("[WEE][GSD] TaskBattle ActiveStart | ParamsNum=%d", #Params)
  local RealParams = Params[1]
  if not RealParams or not RealParams.BattleOverrideParam then
    _SP.Logger.LogError("[WEE][GSD] TaskBattle ActiveStart FAILED | Params missing BattleOverrideParam, TryExit")
    if self.GameplaySystemHandle then
      self.GameplaySystemHandle:OnSystemActiveFinished()
      self.GameplaySystemHandle:TryExit()
    end
    return
  end
  local BattleOverrideParam = RealParams.BattleOverrideParam
  _SP.Logger.LogFormat("[WEE][GSD] TaskBattle ActiveStart | BattleAreaID=%s BattleFieldID=%s, calling TryStartBattle_Task_Direct", tostring(BattleOverrideParam.BattleAreaID), tostring(BattleOverrideParam.BattleFieldID))
  if not self:TryStartBattle_Task_Direct(BattleOverrideParam) then
    _SP.Logger.LogError("[WEE][GSD] TaskBattle ActiveStart | TryStartBattle_Task_Direct FAILED, TryExit")
    if self.GameplaySystemHandle then
      self.GameplaySystemHandle:OnSystemActiveFinished()
      self.GameplaySystemHandle:TryExit()
    end
    return
  end
  self._GameplaySystemTaskBattleFinishHandle = self.OnBattleEndedDelegate:Register(self, self.OnTaskBattleEndedForGameplaySystem)
  _SP.Logger.Log("[WEE][GSD] TaskBattle ActiveStart | battle started, registered OnBattleEndedDelegate for auto TryExit")
  self.GameplaySystemHandle:OnSystemActiveFinished()
  self.GameplaySystemHandle:TryExit()
end

function s_BW_WEE_WorldEnemyEncounter:OnTaskBattleEndedForGameplaySystem(BattleType, BattleResult)
  _SP.Logger.LogFormat("[WEE][GSD] TaskBattle OnBattleEnded | Type=%s Result=%s, scheduling TryExit", FmtType(BattleType), FmtResult(BattleResult))
  if self._GameplaySystemTaskBattleFinishHandle then
    self.OnBattleEndedDelegate:UnRegister(self._GameplaySystemTaskBattleFinishHandle)
    self._GameplaySystemTaskBattleFinishHandle = nil
  end
end

function s_BW_WEE_WorldEnemyEncounter:OnGameSystemDeActivePrepare_TaskBattle(Params, OutDeActivePrepareParams)
  _SP.Logger.Log("[WEE][GSD] TaskBattle DeActivePrepare")
end

function s_BW_WEE_WorldEnemyEncounter:OnGameSystemDeActiveStart_TaskBattle(Params)
  _SP.Logger.Log("[WEE][GSD] TaskBattle DeActiveStart")
  if self._GameplaySystemTaskBattleFinishHandle then
    self.OnBattleEndedDelegate:UnRegister(self._GameplaySystemTaskBattleFinishHandle)
    self._GameplaySystemTaskBattleFinishHandle = nil
  end
  if nil ~= self.GameplaySystemHandle then
    self.GameplaySystemHandle:OnSystemDeActiveFinished()
  end
end

function s_BW_WEE_WorldEnemyEncounter:OnInitialize(waitingList)
  self.NPCEnterBattle = self:GetOtherSubModule("NPCEnterBattle")
  if self.NPCEnterBattle == nil then
    _SP.Logger.LogError("[WEE][Init] OnInitialize | NPCEnterBattle dependency is nil")
  end
  self.RoleManagerSubModule = self:GetOtherSubModule("RoleManager")
  if nil == self.RoleManagerSubModule then
    _SP.Logger.LogError("[WEE][Init] OnInitialize | RoleManager dependency is nil")
  end
  self.BattleFieldModule = self:GetOtherSubModule("BattleFieldModule")
  if nil == self.BattleFieldModule then
    _SP.Logger.LogError("[WEE][Init] OnInitialize | BattleFieldModule dependency is nil")
  end
  self.GlobalTimeModule = self:GetOtherSubModule("GlobalTime")
  if nil == self.GlobalTimeModule then
    _SP.Logger.LogError("[WEE][Init] OnInitialize | GlobalTime dependency is nil")
  end
  self.CharacterInfoFacadeSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.Rsp_OnReceiveEnterBattleRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ENTER_BATTLE.cmd, self, self.Rsp_OnReceiveEnterBattleRsp)
  self.Rsp_OnReceiveLeaveBattleRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_LEAVE_BATTLE.cmd, self, self.Rsp_OnReceiveLeaveBattleRsp)
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.TaskBattle)
    self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare_TaskBattle)
    self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart_TaskBattle)
    self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare_TaskBattle)
    self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart_TaskBattle)
    _SP.Logger.Log("[WEE][Init] GameplaySystemDispatcher pipeline registered for TaskBattle")
  else
    _SP.Logger.LogWarn("[WEE][Init] GameplaySystemDispatcher is nil, TaskBattle pipeline not registered")
  end
end

function s_BW_WEE_WorldEnemyEncounter:OnInitializeNetworkData(waitingList)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetReconnectingEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self.OnReconnecting)
  self.NetReconnectAckEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.ReconnectAck)
  self.NetOnEstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_BW_WEE_WorldEnemyEncounter:OnActive()
end

function s_BW_WEE_WorldEnemyEncounter:OnClear(waitingList)
end

function s_BW_WEE_WorldEnemyEncounter:OnUnInitialize()
  if self.Rsp_OnReceiveEnterBattleRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.Rsp_OnReceiveEnterBattleRspHandle)
    self.Rsp_OnReceiveEnterBattleRspHandle = nil
  end
  if self.Rsp_OnReceiveLeaveBattleRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.Rsp_OnReceiveLeaveBattleRspHandle)
    self.Rsp_OnReceiveLeaveBattleRspHandle = nil
  end
  self.DeathUIHandle = nil
  self:ReleaseRebirthFadeCover()
  if self.OnTransmitStateChangeDelegate then
    local TransmitModule = self:GetOtherSubModule("TransmitSystem")
    if nil ~= TransmitModule then
      TransmitModule:UnRegisterOnTransmitSwitchStateChangeEvent(self.OnTransmitStateChangeDelegate)
    end
    self.OnTransmitStateChangeDelegate = nil
  end
  if nil ~= self.NetReconnectingEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectingEventID)
    self.NetReconnectingEventID = nil
  end
  if nil ~= self.NetReconnectAckEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetReconnectAckEventID)
    self.NetReconnectAckEventID = nil
  end
  if nil ~= self.NetOnEstablishEventID then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishEventID)
    self.NetOnEstablishEventID = nil
  end
  self.BattleFinishProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.MainModule] = nil
  self.BattleEndProcessOverride[self.SubModuleConfig.BattleProcessOverrideLayer.MainModule] = nil
  if self:IsInBattle() then
    self:ClearBattleContext(self.CurrentBattleContext, true)
  end
  self:ClearPendingLeaveBattleState()
  self:ResetEnterBattleRetryState()
  if self.OnBattleLeaveConfirmedDelegate then
    self.OnBattleLeaveConfirmedDelegate:RemoveAll()
  end
end

function s_BW_WEE_WorldEnemyEncounter:OnReconnecting()
  _SP.Logger.LogFormat("[WEE][Net] Reconnecting | %s", FmtCtx(self.CurrentBattleContext))
end

function s_BW_WEE_WorldEnemyEncounter:ReconnectAck()
  _SP.Logger.LogFormat("[WEE][Net] ReconnectAck | %s", FmtCtx(self.CurrentBattleContext))
end

function s_BW_WEE_WorldEnemyEncounter:OnEstablish()
  _SP.Logger.LogFormat("[WEE][Net] OnEstablish | %s Net=%s PendingLeaveUID=%s", FmtCtx(self.CurrentBattleContext), FmtNet(self.BattleNetWorkState), tostring(self:GetPendingLeaveBattleUID()))
  if self.CachedLeaveBattleReqBody then
    self:CacheLeaveBattleForVerify(self.CachedLeaveBattleReqBody)
    self.PreparePendingLeaveWaitElapsed = 0
    self.PreparePendingLeaveTotalElapsed = 0
    if self.bPendingLeaveManagedByVerify then
      _SP.Logger.LogFormat("[WEE][Net] OnEstablish | pending leave UID=%s managed by 6113 verify retry (Net=%s State=%s), defer immediate CS_LEAVE_BATTLE to VerifyReport backoff", tostring(self.CachedLeaveBattleReqBody.battle_uid), FmtNet(self.BattleNetWorkState), FmtState(self.CurrentBattleContext.State))
    else
      _SP.Logger.LogFormat("[WEE][Net] OnEstablish | leave ack pending (UID=%s Net=%s State=%s)\239\188\140\232\161\165\229\143\145 CS_LEAVE_BATTLE", tostring(self.CachedLeaveBattleReqBody.battle_uid), FmtNet(self.BattleNetWorkState), FmtState(self.CurrentBattleContext.State))
      _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_LEAVE_BATTLE, self.CachedLeaveBattleReqBody, false)
    end
  end
  if self.BattleNetWorkState == BattleNetWorkState.Entering then
    if self.CachedLeaveBattleReqBody ~= nil then
      self:ResetEnterBattleRetryState()
      _SP.Logger.LogFormat("[WEE][Net] OnEstablish | pending leave UID=%s still active, reset Net Entering->None to defer CS_ENTER_BATTLE | %s", tostring(self.CachedLeaveBattleReqBody.battle_uid), FmtCtx(self.CurrentBattleContext))
      self:SyncBattleNetWorkState(BattleNetWorkState.None)
    else
      self:ResetEnterBattleRetryState()
      _SP.Logger.Log("[WEE][Net] OnEstablish | Net=Entering, resending CS_ENTER_BATTLE")
      self:Req_ReportEnterBattle(self.CurrentBattleContext.BattleType, self.CurrentBattleContext.BattleFieldID, self.CurrentBattleContext.BattlePlayID)
    end
  elseif self.CurrentBattleContext.State == BattleState.Prepare and self.CachedLeaveBattleReqBody == nil then
    self:ResetEnterBattleRetryState()
  end
end

function s_BW_WEE_WorldEnemyEncounter:NetStateCheck(deltaTime)
  local enterAutoTimeout = self.SubModuleConfig and self.SubModuleConfig.PrepareEnterBattleResponseTimeout or 10.0
  local bEnteringManagedByPrepare = self.CurrentBattleContext and self.CurrentBattleContext.State == BattleState.Prepare and _SP.NetWork:IsNetMode() and enterAutoTimeout > 0
  local bCheckEntering = self.BattleNetWorkState == BattleNetWorkState.Entering and not self.bEnterBattleTerminalFailed and not bEnteringManagedByPrepare
  if bCheckEntering or self.BattleNetWorkState == BattleNetWorkState.Leaving then
    self.NetStateCheckTimer = (self.NetStateCheckTimer or 0) + deltaTime
  else
    self.NetStateCheckTimer = 0
  end
  if self.NetStateCheckTimer and self.NetStateCheckTimer >= self.SubModuleConfig.NetStateCheckInterval then
    _SP.Logger.LogError("[WEE][Net] STUCK | Net=%s for %.2fs (threshold=%s), unexpected", FmtNet(self.BattleNetWorkState), self.NetStateCheckTimer, tostring(self.SubModuleConfig.NetStateCheckInterval))
    self.NetStateCheckTimer = 0
  end
end

function s_BW_WEE_WorldEnemyEncounter:ProcessBattleEnd_Default_OnRebirthClicked()
  if self.DeathUIHandle then
    self.DeathUIHandle:OnSystemExit()
    self.DeathUIHandle = nil
  end
end

return s_BW_WEE_WorldEnemyEncounter

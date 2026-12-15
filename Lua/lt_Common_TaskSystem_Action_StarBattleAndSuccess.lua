local lt_Common_TaskSystem_Action_StarBattleAndSuccess = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")
local BattlePreloadHelper = require("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_BattlePreloadBase")
local SMC_BW_WorldEnemyEncounter = require("Module/MainModule_BigWorld/SM_BW_WorldEnemyEncounter/SMC_BW_WorldEnemyEncounter")
local BattleState = SMC_BW_WorldEnemyEncounter.WorldBattleState
local RETRY_INTERVAL = 1
local RequestState = {
  Idle = 0,
  Accepted = 1,
  WaitingForBattleSlot = 2,
  Started = 3
}

local function GetWorldEnemyEncounter()
  return _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
end

local function IsTaskBattleInDispatcher()
  local GameplaySystemDispatcher = _SP.ModuleManager:GetSubModule("GameplaySystemDispatcher")
  if nil == GameplaySystemDispatcher then
    return false
  end
  local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.TaskBattle
  return nil ~= SystemFunctionType and GameplaySystemDispatcher:CheckHasSystemStartedOrQueued(SystemFunctionType)
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnConstruct_CallFromBase Error client_param1")
  end
  self.BattlePreloadState = BattlePreloadHelper.NewState(ActionConfig)
  self.BattleActionTickRegistered = false
  self.RetryTimer = nil
  self.RequestState = RequestState.Idle
  self.DelegateHandle_OnBattleStarted = nil
  self.DelegateHandle_OnBattleFieldFinish = nil
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:EnsureBattleActionTick()
  if self.BattleActionTickRegistered == true then
    return
  end
  self.ParentSystem.TickManager:RegisterTickObjectLvA(self)
  self.BattleActionTickRegistered = true
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:StopBattleActionTickIfIdle()
  if BattlePreloadHelper.IsPreloadPending(self.BattlePreloadState) or self.RetryTimer ~= nil then
    return
  end
  if self.BattleActionTickRegistered == true then
    self.ParentSystem.TickManager:UnRegisterTickObjectLvA(self)
    self.BattleActionTickRegistered = false
  end
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:GetBattleOverrideParam()
  return BattlePreloadHelper.MakeBattleOverrideParam(self.BattlePreloadState, false, self)
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:GetExpectedBattleFieldID()
  return BattlePreloadHelper.ResolveBattleFieldID(self.BattlePreloadState.TargetBattleAreaID, self.BattlePreloadState.OverrideBattleFieldID)
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:StartLoading_CallFromBase(...)
  if BattlePreloadHelper.StartPreload(self, self.BattlePreloadState) then
    return
  end
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnBattleFieldAssetLoadFinish(BattleFieldID, AssetLoadHandle)
  if BattlePreloadHelper.HandleLoadFinish(self, self.BattlePreloadState, BattleFieldID, AssetLoadHandle) then
    self:StopBattleActionTickIfIdle()
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:RegisterBattleStartedDelegate(WorldEnemyEncounterModule)
  if self.DelegateHandle_OnBattleStarted == nil then
    self.DelegateHandle_OnBattleStarted = WorldEnemyEncounterModule:RegisterOnWorldBattleStarted(self, self.OnBattleStarted)
  end
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:UnregisterBattleDelegates(WorldEnemyEncounterModule)
  if nil == WorldEnemyEncounterModule then
    return
  end
  if nil ~= self.DelegateHandle_OnBattleStarted then
    WorldEnemyEncounterModule:UnRegisterOnWorldBattleStarted(self.DelegateHandle_OnBattleStarted)
    self.DelegateHandle_OnBattleStarted = nil
  end
  if nil ~= self.DelegateHandle_OnBattleFieldFinish then
    WorldEnemyEncounterModule:UnRegisterOnWorldBattleEnded(self.DelegateHandle_OnBattleFieldFinish)
    self.DelegateHandle_OnBattleFieldFinish = nil
  end
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:WaitForBattleSlot(BattleFieldID)
  if self.RequestState ~= RequestState.WaitingForBattleSlot then
    self:LevelActionLog("lt_Common_TaskSystem_Action_StarBattleAndSuccess:WaitForBattleSlot, ExpectedBattleFieldID:%s, OccupyingBattleFieldID:%s", tostring(self:GetExpectedBattleFieldID()), tostring(BattleFieldID))
  end
  self.RequestState = RequestState.WaitingForBattleSlot
  self.RetryTimer = RETRY_INTERVAL
  self:EnsureBattleActionTick()
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:AdvanceBattleRequest(WorldEnemyEncounterModule)
  if self.RequestState == RequestState.Started then
    return
  end
  local CurrentState = WorldEnemyEncounterModule:GetCurrentBattleState()
  local BattleUID, BattleType, BattleFieldID = WorldEnemyEncounterModule:GetCurrentBattleProtoIdentity()
  local ExpectedBattleFieldID = self:GetExpectedBattleFieldID()
  if CurrentState == BattleState.Started then
    self:OnBattleStarted(BattleType, BattleFieldID, BattleUID)
    return
  end
  if CurrentState ~= BattleState.None then
    if CurrentState == BattleState.Prepare and self.RequestState == RequestState.Accepted and BattleFieldID == ExpectedBattleFieldID then
      self.RetryTimer = RETRY_INTERVAL
    else
      self:WaitForBattleSlot(BattleFieldID)
    end
    return
  end
  if IsTaskBattleInDispatcher() then
    self.RequestState = RequestState.Accepted
    self.RetryTimer = RETRY_INTERVAL
    return
  end
  self.RequestState = RequestState.Idle
  local bAccepted = WorldEnemyEncounterModule:TryStartBattle_Task(self:GetBattleOverrideParam())
  if self.RequestState == RequestState.Started or self.RequestState == RequestState.WaitingForBattleSlot then
    return
  end
  self.RetryTimer = RETRY_INTERVAL
  if bAccepted then
    self.RequestState = RequestState.Accepted
    self:LevelActionLog("lt_Common_TaskSystem_Action_StarBattleAndSuccess:AdvanceBattleRequest accepted, waiting for Started")
  else
    self.RequestState = RequestState.Idle
    _SP.Logger.LogFormat("lt_Common_TaskSystem_Action_StarBattleAndSuccess:AdvanceBattleRequest rejected, will retry after %s seconds", tostring(RETRY_INTERVAL))
  end
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnCoreTick(DeltaTime)
  if BattlePreloadHelper.TickPreloadTimeout(self, self.BattlePreloadState, DeltaTime) then
    self:StopBattleActionTickIfIdle()
    self:OnLoadingOver_Base()
  end
  if self.RetryTimer ~= nil then
    self.RetryTimer = self.RetryTimer - DeltaTime
    if self.RetryTimer <= 0 then
      local WorldEnemyEncounterModule = GetWorldEnemyEncounter()
      if nil ~= WorldEnemyEncounterModule then
        self:AdvanceBattleRequest(WorldEnemyEncounterModule)
      else
        self.RetryTimer = RETRY_INTERVAL
      end
    end
  end
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_StarBattleAndSuccess:StartAction_CallFromBase")
  local WorldEnemyEncounterModule = GetWorldEnemyEncounter()
  if nil == WorldEnemyEncounterModule then
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_StarBattleAndSuccess:StartAction_CallFromBase, Start BattleArea by WorldEnemyEncounterModule, BattleAreaID:%s, OverrideBattleFieldID:%s", tostring(self.BattlePreloadState.TargetBattleAreaID), tostring(self.BattlePreloadState.OverrideBattleFieldID))
  self.RequestState = RequestState.Idle
  self.RetryTimer = 0
  self:RegisterBattleStartedDelegate(WorldEnemyEncounterModule)
  self:EnsureBattleActionTick()
  self:AdvanceBattleRequest(WorldEnemyEncounterModule)
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnBattleStarted(BattleType, BattleFieldID, BattleUID)
  if self.RequestState == RequestState.Started then
    return
  end
  local ExpectedBattleFieldID = self:GetExpectedBattleFieldID()
  if self.RequestState ~= RequestState.Accepted or nil == ExpectedBattleFieldID or BattleFieldID ~= ExpectedBattleFieldID then
    self:WaitForBattleSlot(BattleFieldID)
    return
  end
  self.RequestState = RequestState.Started
  self.RetryTimer = nil
  self:LevelActionLog("lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnBattleStarted confirmed, Type:%s Field:%s UID:%s", tostring(BattleType), tostring(BattleFieldID), tostring(BattleUID))
  local WorldEnemyEncounterModule = GetWorldEnemyEncounter()
  if nil ~= WorldEnemyEncounterModule and nil == self.DelegateHandle_OnBattleFieldFinish then
    self.DelegateHandle_OnBattleFieldFinish = WorldEnemyEncounterModule:RegisterOnWorldBattleEnded(self, self.OnBattleFieldFinish)
  end
  self:StopBattleActionTickIfIdle()
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnBattleFieldFinish(BattleType, BattleResult, BattleInfo)
  if self.RequestState ~= RequestState.Started then
    return
  end
  local ExpectedBattleFieldID = self:GetExpectedBattleFieldID()
  local FinishedBattleFieldID = BattleInfo and BattleInfo.battle_field_id or nil
  if nil == ExpectedBattleFieldID or FinishedBattleFieldID ~= ExpectedBattleFieldID then
    self:LevelActionLog("lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnBattleFieldFinish, Ignore unmatched battle, ExpectedBattleFieldID:%s, FinishedBattleFieldID:%s", tostring(ExpectedBattleFieldID), tostring(FinishedBattleFieldID))
    return
  end
  self:LevelActionLog("lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnBattleFieldFinish [%s]", tostring(BattleResult))
  if BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self.RequestState = RequestState.Idle
    self.RetryTimer = nil
    self:UnregisterBattleDelegates(GetWorldEnemyEncounter())
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_StarBattleAndSuccess:OnUnInitialize_CallFromBase()
  self.RetryTimer = nil
  self.RequestState = RequestState.Idle
  BattlePreloadHelper.ResetState(self, self.BattlePreloadState)
  if self.BattleActionTickRegistered == true then
    self.ParentSystem.TickManager:UnRegisterTickObjectLvA(self)
    self.BattleActionTickRegistered = false
  end
  self:UnregisterBattleDelegates(GetWorldEnemyEncounter())
end

return lt_Common_TaskSystem_Action_StarBattleAndSuccess

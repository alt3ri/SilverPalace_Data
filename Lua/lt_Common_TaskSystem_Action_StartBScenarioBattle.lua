local lt_Common_TaskSystem_Action_StartBScenarioBattle = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")
local BattlePreloadHelper = require("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_BattlePreloadBase")

function lt_Common_TaskSystem_Action_StartBScenarioBattle:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_StartBScenarioBattle:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_StartBScenarioBattle:OnConstruct_CallFromBase Error client_param1")
  end
  self.BattlePreloadState = BattlePreloadHelper.NewState(ActionConfig)
  self.BattleActionTickRegistered = false
end

function lt_Common_TaskSystem_Action_StartBScenarioBattle:EnsureBattleActionTick()
  if self.BattleActionTickRegistered == true then
    return
  end
  self.ParentSystem.TickManager:RegisterTickObjectLvA(self)
  self.BattleActionTickRegistered = true
end

function lt_Common_TaskSystem_Action_StartBScenarioBattle:StopBattleActionTickIfIdle()
  if BattlePreloadHelper.IsPreloadPending(self.BattlePreloadState) then
    return
  end
  if self.BattleActionTickRegistered == true then
    self.ParentSystem.TickManager:UnRegisterTickObjectLvA(self)
    self.BattleActionTickRegistered = false
  end
end

function lt_Common_TaskSystem_Action_StartBScenarioBattle:GetBattleOverrideParam()
  return BattlePreloadHelper.MakeBattleOverrideParam(self.BattlePreloadState, false, self)
end

function lt_Common_TaskSystem_Action_StartBScenarioBattle:StartLoading_CallFromBase(...)
  if BattlePreloadHelper.StartPreload(self, self.BattlePreloadState, true) then
    return
  end
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_StartBScenarioBattle:OnBattleFieldAssetLoadFinish(BattleFieldID, AssetLoadHandle)
  if BattlePreloadHelper.HandleLoadFinish(self, self.BattlePreloadState, BattleFieldID, AssetLoadHandle) then
    self:StopBattleActionTickIfIdle()
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TaskSystem_Action_StartBScenarioBattle:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_StartBScenarioBattle:OnCoreTick(DeltaTime)
  if BattlePreloadHelper.TickPreloadTimeout(self, self.BattlePreloadState, DeltaTime) then
    self:StopBattleActionTickIfIdle()
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TaskSystem_Action_StartBScenarioBattle:StartAction_CallFromBase(...)
  local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil ~= WorldEnemyEncounterModule then
    if WorldEnemyEncounterModule:TryStartBattle_Boss(self:GetBattleOverrideParam(), false, true) then
      self:LevelActionLog("lt_Common_TaskSystem_Action_StartBScenarioBattle:StartAction_CallFromBase, Start BattleArea by WorldEnemyEncounterModule")
      self:OnActionEnd_Base()
    else
      _SP.Logger.LogWarn("lt_Common_TaskSystem_Action_StartBScenarioBattle:StartAction_CallFromBase, Start BattleArea Failed by WorldEnemyEncounterModule")
    end
  end
end

function lt_Common_TaskSystem_Action_StartBScenarioBattle:OnUnInitialize_CallFromBase()
  BattlePreloadHelper.ResetState(self, self.BattlePreloadState)
  if self.BattleActionTickRegistered == true then
    self.ParentSystem.TickManager:UnRegisterTickObjectLvA(self)
    self.BattleActionTickRegistered = false
  end
end

return lt_Common_TaskSystem_Action_StartBScenarioBattle

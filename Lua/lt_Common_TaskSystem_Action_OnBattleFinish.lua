local lt_Common_TaskSystem_Action_OnBattleFinish = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnBattleFinish:OnConstruct_CallFromBase(ActionConfig, ...)
end

function lt_Common_TaskSystem_Action_OnBattleFinish:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnBattleFinish:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnBattleFinish:StartAction_CallFromBase(...)
  local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil ~= WorldEnemyEncounterModule then
    if not WorldEnemyEncounterModule:IsInBattle() then
      _SP.Logger.LogWarn("lt_Common_TaskSystem_Action_OnBattleFinish:StartAction_CallFromBase, Not in battle, which shouldn't happen.")
    end
    self:LevelActionLog("lt_Common_TaskSystem_Action_OnBattleFinish:StartAction_CallFromBase, Start BattleArea by WorldEnemyEncounterModule")
    self.DelegateHandle_OnBattleFieldFinish = WorldEnemyEncounterModule:RegisterOnWorldBattleFinished(self, self.OnBattleFieldFinish)
  else
    self:LevelActionLog("lt_Common_TaskSystem_Action_OnBattleFinish:StartAction_CallFromBase, WorldEnemyEncounterModule is nil. This action should only be used in BigWorld.")
  end
end

function lt_Common_TaskSystem_Action_OnBattleFinish:OnBattleFieldFinish(BattleType, BattleResult)
  if BattleResult == _SP.MsgEnum.EBattleResultType.ENM_BATTLE_RESULT_TYPE_SUCCESS then
    self:OnActionEnd_Base()
    local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if nil ~= WorldEnemyEncounterModule then
      WorldEnemyEncounterModule:UnRegisterOnWorldBattleFinished(self.DelegateHandle_OnBattleFieldFinish)
      self.DelegateHandle_OnBattleFieldFinish = nil
    end
  else
    self:LevelActionLog("lt_Common_TaskSystem_Action_OnBattleFinish:OnBattleFieldFinish, Battle ended with failure, BattleType: %s, BattleResult: %s", tostring(BattleType), tostring(BattleResult))
  end
end

function lt_Common_TaskSystem_Action_OnBattleFinish:OnUnInitialize_CallFromBase()
  if self.DelegateHandle_OnBattleFieldFinish ~= nil then
    local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if nil ~= WorldEnemyEncounterModule then
      WorldEnemyEncounterModule:UnRegisterOnWorldBattleFinished(self.DelegateHandle_OnBattleFieldFinish)
    end
  end
end

return lt_Common_TaskSystem_Action_OnBattleFinish

local lt_Common_TaskSystem_Action_StartBattle = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")
local BattlePreloadHelper = require("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_BattlePreloadBase")

function lt_Common_TaskSystem_Action_StartBattle:OnConstruct_CallFromBase(ActionConfig, ...)
  self.BattlePreloadState = BattlePreloadHelper.NewState(ActionConfig)
  self.BattleActionTickRegistered = false
  self.RetryTimer = nil
end

function lt_Common_TaskSystem_Action_StartBattle:EnsureBattleActionTick()
  if self.BattleActionTickRegistered == true then
    return
  end
  self.ParentSystem.TickManager:RegisterTickObjectLvA(self)
  self.BattleActionTickRegistered = true
end

function lt_Common_TaskSystem_Action_StartBattle:StopBattleActionTickIfIdle()
  if BattlePreloadHelper.IsPreloadPending(self.BattlePreloadState) or self.RetryTimer ~= nil then
    return
  end
  if self.BattleActionTickRegistered == true then
    self.ParentSystem.TickManager:UnRegisterTickObjectLvA(self)
    self.BattleActionTickRegistered = false
  end
end

function lt_Common_TaskSystem_Action_StartBattle:GetBattleOverrideParam()
  return BattlePreloadHelper.MakeBattleOverrideParam(self.BattlePreloadState, true, self)
end

function lt_Common_TaskSystem_Action_StartBattle:StartLoading_CallFromBase(...)
  if BattlePreloadHelper.StartPreload(self, self.BattlePreloadState) then
    return
  end
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_StartBattle:OnBattleFieldAssetLoadFinish(BattleFieldID, AssetLoadHandle)
  if BattlePreloadHelper.HandleLoadFinish(self, self.BattlePreloadState, BattleFieldID, AssetLoadHandle) then
    self:StopBattleActionTickIfIdle()
    self:OnLoadingOver_Base()
  end
end

function lt_Common_TaskSystem_Action_StartBattle:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_StartBattle:OnCoreTick(DeltaTime)
  if BattlePreloadHelper.TickPreloadTimeout(self, self.BattlePreloadState, DeltaTime) then
    self:StopBattleActionTickIfIdle()
    self:OnLoadingOver_Base()
  end
  if self.RetryTimer ~= nil then
    if self.RetryTimer > 0 then
      self.RetryTimer = self.RetryTimer - DeltaTime
    else
      local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
      if nil ~= WorldEnemyEncounterModule then
        if WorldEnemyEncounterModule:TryStartBattle_Task(self:GetBattleOverrideParam()) then
          self.RetryTimer = nil
          self:LevelActionLog("lt_Common_TaskSystem_Action_StartBattle:StartAction_CallFromBase, Start BattleArea by WorldEnemyEncounterModule")
          self:StopBattleActionTickIfIdle()
          self:OnActionEnd_Base()
        else
          self.RetryTimer = 1
          _SP.Logger.LogFormat("lt_Common_TaskSystem_Action_StartBattle:StartAction_CallFromBase, Start BattleArea Failed by WorldEnemyEncounterModule, will retry after %s seconds", tostring(self.RetryTimer))
        end
      end
    end
  end
end

function lt_Common_TaskSystem_Action_StartBattle:StartAction_CallFromBase(...)
  local WorldEnemyEncounterModule = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil ~= WorldEnemyEncounterModule then
    if WorldEnemyEncounterModule:TryStartBattle_Task(self:GetBattleOverrideParam()) then
      self.RetryTimer = nil
      self:LevelActionLog("lt_Common_TaskSystem_Action_StartBattle:StartAction_CallFromBase, Start BattleArea by WorldEnemyEncounterModule")
      self:StopBattleActionTickIfIdle()
      self:OnActionEnd_Base()
    else
      self.RetryTimer = 1
      _SP.Logger.LogWarn("lt_Common_TaskSystem_Action_StartBattle:StartAction_CallFromBase, Start BattleArea Failed by WorldEnemyEncounterModule, will retry after %s seconds", tostring(self.RetryTimer))
      self:EnsureBattleActionTick()
    end
  end
end

function lt_Common_TaskSystem_Action_StartBattle:OnUnInitialize_CallFromBase()
  self.RetryTimer = nil
  BattlePreloadHelper.ResetState(self, self.BattlePreloadState)
  if self.BattleActionTickRegistered == true then
    self.ParentSystem.TickManager:UnRegisterTickObjectLvA(self)
    self.BattleActionTickRegistered = false
  end
end

return lt_Common_TaskSystem_Action_StartBattle

local lt_Common_TaskSystem_Action_OnPatrolMonsterEnterBattle = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OnPatrolMonsterEnterBattle:OnConstruct_CallFromBase(ActionConfig, ...)
  self.ClusterID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_OnPatrolMonsterEnterBattle:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OnPatrolMonsterEnterBattle:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OnPatrolMonsterEnterBattle:StartAction_CallFromBase(...)
  local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
  if nil ~= NPCMonsterModule then
    self:LevelActionLog("lt_Common_TaskSystem_Action_OnPatrolMonsterEnterBattle:StartAction_CallFromBase, Start listening to NPCMonsterModule for cluster destroyed events")
    self.OnClusterEnterBattleDelegateHandle = NPCMonsterModule:RegisterOnClusterEnterBattle(self, self.OnClusterEnterBattle)
  end
end

function lt_Common_TaskSystem_Action_OnPatrolMonsterEnterBattle:OnClusterEnterBattle(ClusterID)
  if ClusterID == self.ClusterID then
    self:OnActionEnd_Base()
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule and self.OnClusterEnterBattleDelegateHandle then
      NPCMonsterModule:UnRegisterOnClusterEnterBattle(self.OnClusterEnterBattleDelegateHandle)
      self.OnClusterEnterBattleDelegateHandle = nil
    end
  end
end

function lt_Common_TaskSystem_Action_OnPatrolMonsterEnterBattle:OnUnInitialize_CallFromBase()
  if self.OnClusterEnterBattleDelegateHandle then
    local NPCMonsterModule = _SP.ModuleManager:GetSubModule("NPCMonster")
    if NPCMonsterModule then
      NPCMonsterModule:UnRegisterOnClusterEnterBattle(self.OnClusterEnterBattleDelegateHandle)
      self.OnClusterEnterBattleDelegateHandle = nil
    end
  end
end

return lt_Common_TaskSystem_Action_OnPatrolMonsterEnterBattle

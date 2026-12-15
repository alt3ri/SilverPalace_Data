local lt_Common_TaskSystem_Action_TriggerPatrolToNextPathPoint = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_TriggerPatrolToNextPathPoint:OnConstruct_CallFromBase(ActionConfig, ...)
  self.ClusterID = math.floor(tonumber(ActionConfig.client_param1))
  self.InstanceID = math.floor(tonumber(ActionConfig.client_param2))
end

function lt_Common_TaskSystem_Action_TriggerPatrolToNextPathPoint:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_TriggerPatrolToNextPathPoint:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_TriggerPatrolToNextPathPoint:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_TriggerPatrolToNextPathPoint:StartAction_CallFromBase, ClusterID: %s, InstanceID: %s", tostring(self.ClusterID), tostring(self.InstanceID))
  local NPCMonster = _SP.ModuleManager:GetSubModule("NPCMonster")
  if not NPCMonster then
    _SP.Logger.LogError("lt_Common_TaskSystem_Action_TriggerPatrolToNextPathPoint:StartAction_CallFromBase NPCMonster nil, ClusterID:%s, InstanceID:%s", tostring(self.ClusterID), tostring(self.InstanceID))
    self:OnActionEnd_Base()
    return
  end
  NPCMonster:TriggerMonsterInstanceNextPathPoint(self.ClusterID, self.InstanceID)
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_TriggerPatrolToNextPathPoint

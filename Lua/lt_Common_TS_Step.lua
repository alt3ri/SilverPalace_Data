local lt_Common_TS_Step = {}
local SubModuleConfig = require("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem")

function lt_Common_TS_Step:OnConstruct(StepID, StepConfig)
  self.StepID = StepID
  self.StepConfig = StepConfig
  self.ParentTaskID = StepConfig.origin_task_id
  self.PostActions = StepConfig.post_id or {}
  self.Actions = _SP.CopyTable(StepConfig.actions, {})
  self.FailedActions = _SP.CopyTable(StepConfig.fail_action, {})
  self.FailedPostActions = StepConfig.post_failaction or {}
  self.Action2Type = {}
  for _, ActionID in ipairs(self.Actions) do
    self.Action2Type[ActionID] = SubModuleConfig.ActionType.StepAction
  end
  for _, ActionID in ipairs(self.PostActions) do
    self.Action2Type[ActionID] = SubModuleConfig.ActionType.PostAction
  end
  for _, ActionID in ipairs(self.FailedActions) do
    self.Action2Type[ActionID] = SubModuleConfig.ActionType.FailedAction
  end
  for _, ActionID in ipairs(self.FailedPostActions) do
    self.Action2Type[ActionID] = SubModuleConfig.ActionType.FailedPostAction
  end
  self.bMarkAsDestroy = false
  self.DestroyReason = nil
  self.ActionStateList = {}
  for k, v in pairs(self.Actions) do
    self.ActionStateList[v] = {
      Progress = 0,
      MaxProgress = 1,
      ProgressType = 1
    }
  end
  self.CurrentState = SubModuleConfig.StepState.None
  self.StateQueue = {}
end

function lt_Common_TS_Step:UpdateActionProgress(ActionID, Progress, MaxProgress)
  self.ActionStateList[ActionID] = self.ActionStateList[ActionID] or {}
  self.ActionStateList[ActionID].Progress = Progress
  self.ActionStateList[ActionID].MaxProgress = MaxProgress
end

function lt_Common_TS_Step:GetLocalActionList()
  local RetTable = {}
  for k, v in pairs(self.StepConfig.actions) do
    local ActionConfig = self.ParentSystem:GetTargetActionConfig(v)
    if ActionConfig.operation_type == false then
      table.insert(RetTable, v)
    end
  end
  return RetTable
end

function lt_Common_TS_Step:GetActionIDInStepIndex(actID)
  for k, v in pairs(self.Actions) do
    if v == actID then
      return k
    end
  end
  return -1
end

function lt_Common_TS_Step:OnLocationActionCreated(LocationActionID)
end

function lt_Common_TS_Step:OnUnInitialize()
end

return lt_Common_TS_Step

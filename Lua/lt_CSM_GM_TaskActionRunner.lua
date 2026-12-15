local lt_CSM_GM_TaskActionRunner = {}
local TaskSystemConfig = require("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem")

function lt_CSM_GM_TaskActionRunner:OnConstruct(Owner, RunnerID, ActionTypeID, Params)
  self.Owner = Owner
  self.RunnerID = RunnerID
  self.ActionTypeID = ActionTypeID
  self.Params = Params or {}
  self.Action = nil
  self.ParentAction = nil
  self.bFinished = false
  self.bFailed = false
  self.bCleaned = false
end

function lt_CSM_GM_TaskActionRunner:Start()
  return self:RunProtected(self.StartInternal)
end

function lt_CSM_GM_TaskActionRunner:StartInternal()
  local ActionPath = TaskSystemConfig.ActionTypeMap[self.ActionTypeID]
  if nil == ActionPath then
    error(string.format("TaskAction type is not configured, ActionTypeID=%s", tostring(self.ActionTypeID)))
  end
  local CurrentModule = _SP.ModuleManager.CurrentModule
  local TaskModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.GameTaskSystem
  local TaskInfoSystem = TaskModule and TaskModule.SubSystems and TaskModule.SubSystems.TaskInfoSystem
  if nil == TaskInfoSystem then
    error("GameTaskSystem.TaskInfoSystem is nil")
  end
  local ActionConfig = {
    target_type = self.ActionTypeID,
    client_param1 = self.Params[1],
    client_param2 = self.Params[2],
    client_param3 = self.Params[3]
  }
  self.ParentAction = {
    ActionID = -self.RunnerID,
    ActionTypeID = self.ActionTypeID,
    ActionType = TaskSystemConfig.ActionType.StepAction,
    CurrentState = TaskSystemConfig.ActionState.None,
    TaskType = 0,
    ParentTaskID = 0,
    ParentStepID = 0,
    ParentSystem = TaskInfoSystem,
    ActionConfig = ActionConfig
  }
  self.Action = _SP.MakeClass(ActionPath).New(ActionConfig, TaskInfoSystem, TaskModule)
  if nil == self.Action then
    error(string.format("Failed to create TaskAction, ActionTypeID=%d, Path=%s", self.ActionTypeID, ActionPath))
  end
  self.Action.ParentAction = self.ParentAction
  self.Action.Delegate_OnActionLoadingOver:Bind(self, self.OnLoadingOver)
  self.Action.Delegate_OnActionCreatingOver:Bind(self, self.OnCreatingOver)
  self.Action.Delegate_OnActionActionOver:Bind(self, self.OnActionOver)
  self.Action:OnConstruct_CallFromParent()
  self.ParentAction.CurrentState = TaskSystemConfig.ActionState.Loading
  self.Action:StartLoading_Base()
end

function lt_CSM_GM_TaskActionRunner:OnLoadingOver()
  self:RunProtected(self.StartCreatingInternal)
end

function lt_CSM_GM_TaskActionRunner:StartCreatingInternal()
  if self.bFinished or self.Action == nil then
    return
  end
  self.ParentAction.CurrentState = TaskSystemConfig.ActionState.Creating
  self.Action:StartCreating_Base()
end

function lt_CSM_GM_TaskActionRunner:OnCreatingOver()
  self:RunProtected(self.StartActionInternal)
end

function lt_CSM_GM_TaskActionRunner:StartActionInternal()
  if self.bFinished or self.Action == nil then
    return
  end
  self.ParentAction.CurrentState = TaskSystemConfig.ActionState.InLevelAction
  self.Action:StartAction_Base()
end

function lt_CSM_GM_TaskActionRunner:OnActionOver()
  if self.bFinished then
    return
  end
  self.bFinished = true
  self.ParentAction.CurrentState = TaskSystemConfig.ActionState.Finished
  self.Owner:OnGMTaskActionFinished(self.RunnerID)
end

function lt_CSM_GM_TaskActionRunner:RunProtected(Func)
  if self.bFinished then
    return false
  end
  local bSuccess, ErrorMessage = xpcall(Func, debug.traceback, self)
  if not bSuccess then
    self.bFinished = true
    self.bFailed = true
    self.Owner:OnGMTaskActionFailed(self.RunnerID, ErrorMessage)
    return false
  end
  return true
end

function lt_CSM_GM_TaskActionRunner:Stop()
  if self.bFinished then
    return
  end
  self.bFinished = true
  if self.ParentAction ~= nil then
    self.ParentAction.CurrentState = TaskSystemConfig.ActionState.PreDestroy
  end
  self:Cleanup()
end

function lt_CSM_GM_TaskActionRunner:Cleanup()
  if self.bCleaned then
    return
  end
  self.bCleaned = true
  local Action = self.Action
  if nil == Action then
    return
  end
  local bSuccess, ErrorMessage = xpcall(Action.OnUnInitialize_Base, debug.traceback, Action)
  if not bSuccess then
    _SP.Logger.LogError("lt_CSM_GM_TaskActionRunner:Cleanup failed, RunnerID=%s, Error=%s", tostring(self.RunnerID), tostring(ErrorMessage))
  end
  Action.Delegate_OnActionLoadingOver:UnBind()
  Action.Delegate_OnActionCreatingOver:UnBind()
  Action.Delegate_OnActionActionOver:UnBind()
  self.Action = nil
  if nil ~= self.ParentAction then
    self.ParentAction.CurrentState = TaskSystemConfig.ActionState.Destroyed
  end
end

return lt_CSM_GM_TaskActionRunner

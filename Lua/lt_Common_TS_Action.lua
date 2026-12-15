local lt_Common_TS_Action = {}
local SubModuleConfig = require("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem")

function lt_Common_TS_Action:OnConstruct(TaskType, ActionID, ActionConfig)
  self.bMarkAsDestroy = false
  self.TaskType = TaskType
  self.ActionID = ActionID
  self.LevelActionName = ActionID
  self.ActionConfig = ActionConfig
  self.bIsNecessary = ActionConfig.necessary
  self.bNeedServer = ActionConfig.operation_type
  self.DestroyType = ActionConfig.destroy_type
  self.DestroyFollowActionID = ActionConfig.destroy_follow_actionid
  self.ActionMapID = ActionConfig.MapID
  self.ActionTypeID = ActionConfig.target_type or SubModuleConfig.DefaultActionType
  self.TimeOutTime_Loading = 120
  self.TimeOutTime_Creating = 120
  self.TimeOutTime_Settlement = 120
  self.CurrentState = SubModuleConfig.ActionState.None
  self.StateQueue = {}
  self.bMarkAsDestroy = false
  self.DestroyReason = nil
end

function lt_Common_TS_Action:MakeActionInstance(LevelActionObj)
  self.ActionInstance = LevelActionObj
  self.ActionInstance.Delegate_OnActionLoadingOver:Bind(self, self.OnActionLoadOver)
  self.ActionInstance.Delegate_OnActionCreatingOver:Bind(self, self.OnActionCreatingOver)
  self.ActionInstance.Delegate_OnActionActionOver:Bind(self, self.OnActionActionOver)
  self.ActionInstance.ParentAction = self
  self.ActionInstance:OnConstruct_CallFromParent()
end

function lt_Common_TS_Action:OnActionTimeout()
  self.ActionInstance:OnTimeOutTimerOn()
end

function lt_Common_TS_Action:OnCoreTick(DeltaTime)
  self.ActionInstance:OnCoreTick_ActionBase(DeltaTime)
end

function lt_Common_TS_Action:StartLoadAction()
  self.ActionInstance:StartLoading_Base()
end

function lt_Common_TS_Action:OnActionLoadOver()
  if self:IsActionStateChanged(SubModuleConfig.ActionState.LoadingFinish) then
    _SP.Logger.LogWithGFrameNumber("s_Common_TS_TaskInfoSystem:LA - OnActionLoadOver State Already Changed ")
    return
  end
  self.ParentSystem:OnActionLoadOver(self.TaskType, self.ActionID)
end

function lt_Common_TS_Action:StartCreating()
  self.ActionInstance:StartCreating_Base()
end

function lt_Common_TS_Action:OnActionCreatingOver()
  self.ParentSystem:OnActionCreatingOver(self.TaskType, self.ActionID)
end

function lt_Common_TS_Action:OnActionReady()
end

function lt_Common_TS_Action:StartAction()
  self.ActionInstance:StartAction_Base()
end

function lt_Common_TS_Action:OnActionActionOver()
  self.ParentSystem:OnActionActionOver(self.TaskType, self.ActionID)
  self.ActionInstance.Delegate_OnActionLoadingOver:UnBind()
  self.ActionInstance.Delegate_OnActionActionOver:UnBind()
  self.ActionInstance.Delegate_OnActionCreatingOver:UnBind()
end

function lt_Common_TS_Action:ActionSettlement()
  self.ActionInstance:ActionSettlement_Base()
end

function lt_Common_TS_Action:OnActionFinished()
end

function lt_Common_TS_Action:OnActionSettlementFinish()
  self.ActionInstance:ActionSettlementOver_Base()
end

function lt_Common_TS_Action:OnActionPreDestroy()
  self.ActionInstance:OnPreDestroy_Base()
end

function lt_Common_TS_Action:OnUnInitialize()
  self.ActionInstance:OnUnInitialize_Base()
  self.ActionInstance.Delegate_OnActionLoadingOver:UnBind()
  self.ActionInstance.Delegate_OnActionCreatingOver:UnBind()
  self.ActionInstance.Delegate_OnActionActionOver:UnBind()
end

function lt_Common_TS_Action:GetActionIns()
  return self.ActionInstance
end

function lt_Common_TS_Action:TryGetCurrentProgress()
  local MaxIndex, Index = self.ActionInstance:TryGetCurrentProgress()
  return MaxIndex, Index
end

function lt_Common_TS_Action:IsActionStateChanged(newState)
  if newState <= self.CurrentState then
    return true
  end
  for _, appendingState in ipairs(self.StateQueue) do
    if appendingState == newState then
      return true
    end
  end
  return false
end

return lt_Common_TS_Action

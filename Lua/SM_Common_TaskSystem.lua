local SM_Common_TaskSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TaskSystem.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem"):New()
SM_Common_TaskSystem.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/SL_Common_TaskSystem"):New()
local TaskInfoUtil = require("Module/CommonSubModule/SubModule_TaskSystem/Util/TaskInfoUtil")

function SM_Common_TaskSystem:OnConstruct(MainModuleConfig)
  self.Delegate_OnTaskActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnTaskReset = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_Common_TaskSystem:OnInitialize(MainModuleConfig)
end

function SM_Common_TaskSystem:NeedAutoTickSystem()
  return true
end

function SM_Common_TaskSystem:NeedAutoTickSubModule()
  return true
end

function SM_Common_TaskSystem:OnCoreTick(DeltaTime)
  if self.bCheckIsInitializeOver == true then
  end
end

function SM_Common_TaskSystem:StartLoadAsset(MainModuleConfig, SubModulePath, WaitingList)
end

function SM_Common_TaskSystem:OnUnInitialize()
  self.Delegate_OnTaskActive = nil
  self.Delegate_OnTaskReset = nil
end

function SM_Common_TaskSystem:ResumeTaskInfoSystem(waitingList)
  self.SubSystems.TaskInfoSystem:ResumeTaskInfoSystem(waitingList)
end

function SM_Common_TaskSystem:PauseTaskInfoSystem(waitingList)
  self.SubSystems.TaskInfoSystem:PauseTaskInfoSystem(waitingList)
end

function SM_Common_TaskSystem:IsTaskProcessing(TaskType, TaskID)
  return self.SubSystems.TaskInfoSystem:IsTaskProcessing(TaskType, TaskID)
end

function SM_Common_TaskSystem:IsTaskFinished(TaskType, TaskID)
  return self.SubSystems.TaskInfoSystem:IsTaskFinished(TaskType, TaskID)
end

function SM_Common_TaskSystem:IsTaskActionFinished(TaskType, ActionID)
  return self.SubSystems.TaskInfoSystem:IsTaskActionFinish(TaskType, ActionID)
end

function SM_Common_TaskSystem:GetTaskState(TaskType, TaskID)
  return self.SubSystems.TaskInfoSystem:GetTaskState(TaskType, TaskID)
end

function SM_Common_TaskSystem:RequestTaskEditorOverviewSnapshot()
  local NotifySystem = self.SubSystems.TaskEditorNotify
  if NotifySystem then
    NotifySystem:RequestOverviewSnapshot()
  end
end

function SM_Common_TaskSystem:RequestTaskEditorTaskSnapshot(TaskType, TaskID)
  local NotifySystem = self.SubSystems.TaskEditorNotify
  if NotifySystem then
    NotifySystem:RequestTaskSnapshot(TaskType, TaskID)
  end
end

function SM_Common_TaskSystem:SetTaskEditorObservedNPCs(NPCIDs)
  local NotifySystem = self.SubSystems.TaskEditorNotify
  if NotifySystem then
    NotifySystem:SetObservedNPCs(NPCIDs)
  end
end

function SM_Common_TaskSystem:CheckIsTaskStateInTask(TaskType, TaskID)
  return self.SubSystems.TaskInfoSystem:CheckIsTaskStateInTask(TaskType, TaskID)
end

function SM_Common_TaskSystem:IsTaskActivate(TaskType, TaskID)
  return self.SubSystems.TaskInfoSystem:IsTaskActivate(TaskType, TaskID)
end

function SM_Common_TaskSystem:IsStepFinished(TaskType, TaskID, StepID)
  return self.SubSystems.TaskInfoSystem:IsTaskStepFinish(TaskType, TaskID, StepID)
end

function SM_Common_TaskSystem:GetTaskCurStepID(TaskType, TaskID)
  return self.SubSystems.TaskInfoSystem:GetTaskCurStepID(TaskType, TaskID)
end

function SM_Common_TaskSystem:GetTaskCurStepIndex(TaskType, TaskID)
  return self.SubSystems.TaskInfoSystem:GetTaskCurStepIndex(TaskType, TaskID)
end

function SM_Common_TaskSystem:GetTaskPersistentState(TaskType, PersistentID)
  local rowData = TaskInfoUtil.GetTaskPersistentRowByID(TaskType, PersistentID)
  if nil ~= rowData then
    if self:IsTaskFinished(TaskType, rowData.TaskID) then
      return self.SubModuleConfig.CommonState.Completed
    end
    local curStepIdx = self:GetTaskCurStepIndex(TaskType, rowData.TaskID)
    local minStepIdx = self:GetTaskStepIndex(TaskType, rowData.TaskID, rowData.StepID_Start)
    local maxStepIdx = self:GetTaskStepIndex(TaskType, rowData.TaskID, rowData.StepID_End)
    if curStepIdx > 0 and minStepIdx > 0 and maxStepIdx > 0 then
      if curStepIdx < minStepIdx then
        return self.SubModuleConfig.CommonState.Pending
      elseif curStepIdx >= minStepIdx and curStepIdx <= maxStepIdx then
        return self.SubModuleConfig.CommonState.Processing
      else
        return self.SubModuleConfig.CommonState.Completed
      end
    end
  end
  return self.SubModuleConfig.CommonState.Pending
end

function SM_Common_TaskSystem:GetTaskStepIndex(TaskType, TaskID, StepID)
  return self.SubSystems.TaskInfoSystem:GetTaskStepIndex(TaskType, TaskID, StepID)
end

function SM_Common_TaskSystem:RequestActivateTask(TaskType, TaskID)
  self.SubSystems.TaskInfoSystem:RequestActivateTask(TaskType, TaskID)
end

function SM_Common_TaskSystem:RequestResetTask(TaskInfoTbl)
  self.SubSystems.TaskInfoSystem:RequestResetTask(TaskInfoTbl)
end

function SM_Common_TaskSystem:RegisterTaskActivateDelegate(luaObject, callback)
  return self.Delegate_OnTaskActive:Register(luaObject, callback)
end

function SM_Common_TaskSystem:UnregisterTaskActivateDelegate(bindID)
  if self.Delegate_OnTaskActive ~= nil then
    self.Delegate_OnTaskActive:UnRegister(bindID)
  end
end

function SM_Common_TaskSystem:RegisterTaskResetDelegate(luaObject, callback)
  return self.Delegate_OnTaskReset:Register(luaObject, callback)
end

function SM_Common_TaskSystem:UnregisterTaskResetDelegate(bindID)
  if self.Delegate_OnTaskReset ~= nil then
    self.Delegate_OnTaskReset:UnRegister(bindID)
  end
end

function SM_Common_TaskSystem:RegisterTaskFinishedDelegate(luaObject, callback)
  if self.SubSystems.TaskInfoSystem == nil then
    return nil
  end
  return self.SubSystems.TaskInfoSystem:RegisterTaskFinishedDelegate(luaObject, callback)
end

function SM_Common_TaskSystem:UnRegisterTaskFinishedDelegate(BindId)
  if self.SubSystems.TaskInfoSystem == nil then
    return
  end
  self.SubSystems.TaskInfoSystem:UnRegisterTaskFinishedDelegate(BindId)
end

function SM_Common_TaskSystem:RegisterTaskStartDelegate(luaObject, callback)
  if self.SubSystems.TaskInfoSystem == nil then
    return nil
  end
  return self.SubSystems.TaskInfoSystem:RegisterTaskStartDelegate(luaObject, callback)
end

function SM_Common_TaskSystem:UnRegisterTaskStartDelegate(BindId)
  if self.SubSystems.TaskInfoSystem == nil then
    return
  end
  self.SubSystems.TaskInfoSystem:UnRegisterTaskStartDelegate(BindId)
end

function SM_Common_TaskSystem:MakeInstanceIDByTask(TaskID, TaskType, Index)
  local TaskSys = self.SubSystems.TaskInfoSystem
  if not TaskSys then
    _SP.Logger.LogError("TaskInfoSystem is nil in SM_Common_TaskSystem:MakeInstanceIDByTask")
    return 0
  end
  return TaskSys:MakeInstanceIDByTask(TaskID, TaskType, Index)
end

function SM_Common_TaskSystem:MakeInstanceIDByPersistData(Data)
  local TaskSys = self.SubSystems.TaskInfoSystem
  if not TaskSys then
    _SP.Logger.LogError("TaskInfoSystem is nil in SM_Common_TaskSystem:MakeInstanceIDByPersistData")
    return 0
  end
  return TaskSys:MakeInstanceIDByPersistData(Data)
end

function SM_Common_TaskSystem:ParseInstanceID(InstanceID)
  local TaskSys = self.SubSystems.TaskInfoSystem
  if not TaskSys then
    _SP.Logger.LogError("TaskInfoSystem is nil in SM_Common_TaskSystem:ParseInstanceID")
    return 0, 0, 0
  end
  return TaskSys:ParseInstanceID(InstanceID)
end

function SM_Common_TaskSystem:GetTaskResetPointData(TaskType, TaskID)
  local TaskSys = self.SubSystems.TaskInfoSystem
  if not TaskSys then
    _SP.Logger.LogError("SM_Common_TaskSystem:GetTaskResetPointData TaskSystem NIL")
    return 0
  end
  return TaskSys:GetTaskResetPointData(TaskType, TaskID)
end

function SM_Common_TaskSystem:GetTaskLocalVar(TaskType, TaskID, VarID)
  local taskVarSys = self.SubSystems.TaskLocalVar
  if nil ~= taskVarSys then
    return taskVarSys:GetTaskLocalVar(TaskType, TaskID, VarID)
  end
  return nil
end

return SM_Common_TaskSystem

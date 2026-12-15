local s_CSM_TS_TaskLocalVar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TaskInfoUtil = require("Module/CommonSubModule/SubModule_TaskSystem/Util/TaskInfoUtil")

function s_CSM_TS_TaskLocalVar:OnConstruct(waitingList)
  self.Handler_TaskLocalVarUpdate = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_LOCAL_VAR_UPDATE_RSP.cmd, self, self.OnRsp_TaskLocalVarUpdate)
end

function s_CSM_TS_TaskLocalVar:OnInitializeNetworkData(waitingList)
end

function s_CSM_TS_TaskLocalVar:OnInitialize(waitingList)
  self.TaskInfoSystem = self:GetSubModuleOtherSystem("TaskInfoSystem")
end

function s_CSM_TS_TaskLocalVar:OnActive()
end

function s_CSM_TS_TaskLocalVar:OnClear(waitingList)
end

function s_CSM_TS_TaskLocalVar:OnUnInitialize()
  if self.Handler_TaskLocalVarUpdate ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.Handler_TaskLocalVarUpdate)
    self.Handler_TaskLocalVarUpdate = nil
  end
end

function s_CSM_TS_TaskLocalVar:GetTaskLocalVar(taskType, taskID, varID)
  local varCfg = TaskInfoUtil.GetTaskLocalVarConfig(taskType, varID)
  if nil == varCfg then
    return nil
  end
  local bSameGroupTask = false
  local mainTaskID = varCfg.TaskID
  local mainTaskType = varCfg.TaskType
  if taskID == varCfg.TaskID then
    bSameGroupTask = true
  else
    local sourceTaskCfg = TaskInfoUtil.GetTaskConfig(taskType, taskID)
    local varTaskCfg = TaskInfoUtil.GetTaskConfig(mainTaskType, mainTaskID)
    if nil == sourceTaskCfg or nil == varTaskCfg or nil == sourceTaskCfg.TaskGroup or nil == varTaskCfg.TaskGroup then
      return nil
    end
    if sourceTaskCfg.TaskGroup == varTaskCfg.TaskGroup then
      bSameGroupTask = true
    end
  end
  if bSameGroupTask then
    local mainTaskObj = self.TaskInfoSystem:GetTargetTaskLuaObject(mainTaskType, mainTaskID)
    if mainTaskObj then
      return mainTaskObj:GetTaskLocalVar(varID)
    end
  end
  return nil
end

function s_CSM_TS_TaskLocalVar:Req_TaskLocalVarUpdate(taskType, taskID, varID, value, persist)
  local varCfg = TaskInfoUtil.GetTaskLocalVarConfig(taskType, varID)
  if nil == varCfg then
    _SP.Logger.LogError(string.format("s_CSM_TS_TaskLocalVar:Req_TaskLocalVarUpdate not find %d ", varID))
    return false
  end
  local sourceTaskCfg = TaskInfoUtil.GetTaskConfig(taskType, taskID)
  local varTaskCfg = TaskInfoUtil.GetTaskConfig(varCfg.TaskType, varCfg.TaskID)
  if nil == sourceTaskCfg or nil == varTaskCfg or nil == sourceTaskCfg.TaskGroup or nil == varTaskCfg.TaskGroup then
    _SP.Logger.LogError(string.format("s_CSM_TS_TaskLocalVar:Req_TaskLocalVarUpdate not find cfg %d - %d", taskID, varCfg.TaskID))
    return false
  end
  if sourceTaskCfg.TaskGroup ~= varTaskCfg.TaskGroup then
    _SP.Logger.LogError(string.format("s_CSM_TS_TaskLocalVar:Req_TaskLocalVarUpdate Group Error %d - %d", sourceTaskCfg.TaskGroup, varTaskCfg.TaskGroup))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TaskLocalVar:Req_TaskLocalVarUpdate Modify task[%d] var[%d] val[%d]", taskID, varID, value)
  if true == persist then
    local msgBody = {
      task_type = varCfg.TaskType,
      task_id = varCfg.TaskID,
      var_id = varID,
      value = value,
      persist = persist
    }
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_LOCAL_VAR_UPDATE_REQ, msgBody, false, nil, nil)
  else
    self:UpdateTaskVar(varCfg.TaskType, varCfg.TaskID, varID, value)
  end
  return true
end

function s_CSM_TS_TaskLocalVar:OnRsp_TaskLocalVarUpdate(msg)
  if 0 ~= msg.result then
    _SP.Logger.LogError(string.format("s_CSM_TS_TaskLocalVar:OnRsp_TaskLocalVarUpdate ErrorCode %d", msg.result))
    return
  end
  self:UpdateTaskVar(msg.task_type, msg.task_id, msg.var_id, msg.value)
end

function s_CSM_TS_TaskLocalVar:UpdateTaskVar(taskType, taskID, varID, value)
  if nil == taskType or nil == taskID or nil == varID or nil == value then
    return
  end
  local taskVarObj = self.TaskInfoSystem:GetTargetTaskLuaObject(taskType, taskID)
  if taskVarObj then
    taskVarObj:SetTaskLocalVar(varID, value)
  end
end

return s_CSM_TS_TaskLocalVar

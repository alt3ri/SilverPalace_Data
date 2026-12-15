local s_Common_TS_TaskArchiveTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function s_Common_TS_TaskArchiveTest:OnConstruct()
  self.TaskInfoSystem = self:GetSubModuleOtherSystem("TaskInfoSystem")
  self.TaskDestroyHandle = self.TaskInfoSystem.MultiCastDelegate_OnTaskDestroy:Register(self, self.OnTaskDestroy)
  self.NetHandler_TaskDebugRollbackRsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_DEBUG_ROLLBACK_RSP.cmd, self, self.OnReceiveTaskDebugRollbackRsp)
  self.NetHandler_Disconnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisconnected)
end

function s_Common_TS_TaskArchiveTest:OnInitializeNetworkData()
  self.GameplayDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
end

function s_Common_TS_TaskArchiveTest:OnUnInitialize()
  self.TaskInfoSystem.MultiCastDelegate_OnTaskDestroy:UnRegister(self.TaskDestroyHandle)
  self.TaskDestroyHandle = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_TaskDebugRollbackRsp)
  self.NetHandler_TaskDebugRollbackRsp = nil
  _SP.NetWork:UnRegisterNetHandler(self.NetHandler_Disconnected)
  self.NetHandler_Disconnected = nil
  self.PendingTaskReload = nil
  self.PendingTaskRollback = nil
  self.GameplayDispatcher = nil
  self.TaskInfoSystem = nil
end

function s_Common_TS_TaskArchiveTest:OnDisconnected()
  self.PendingTaskRollback = nil
end

function s_Common_TS_TaskArchiveTest:OnTaskDestroy(TaskType, TaskID)
  local pending = self.PendingTaskRollback
  if nil ~= pending and pending.TaskType == TaskType and pending.TaskID == TaskID then
    pending.bTaskDestroyed = true
  end
end

function s_Common_TS_TaskArchiveTest:OnCoreTick()
  local reload = self.PendingTaskReload
  if nil == reload then
    return
  end
  local TaskInfoSystem = self.TaskInfoSystem
  if not (TaskInfoSystem.TaskSystemEnable and TaskInfoSystem.bHaveGetTaskList) or TaskInfoSystem.IsDisConnected or TaskInfoSystem.IsRebuildTask or nil ~= TaskInfoSystem.WaitingListHandle_TaskDataInit or not TaskInfoSystem:IsRoleEffective() then
    return
  end
  if TaskInfoSystem:IsTaskFinished(reload.TaskType, reload.TaskID) then
    self.PendingTaskReload = nil
    return
  end
  local task = TaskInfoSystem:GetTargetTaskLuaObject(reload.TaskType, reload.TaskID)
  if nil ~= task then
    if not task.bMarkAsDestroy then
      self.PendingTaskReload = nil
    end
    return
  end
  if nil ~= TaskInfoSystem.AllPreStartTaskInfoList[reload.TaskType][reload.TaskID] then
    return
  end
  self.PendingTaskReload = nil
  self.GameplayDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.LoadTask, {
    bLoad = true,
    TaskPairList = {
      {
        TaskType = reload.TaskType,
        TaskID = reload.TaskID
      }
    }
  })
  _SP.Logger.Log("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\232\175\183\230\177\130\233\135\141\230\150\176\229\138\160\232\189\189\231\155\174\230\160\135\228\187\187\229\138\161\239\188\140\231\177\187\229\158\139=%s\239\188\140\228\187\187\229\138\161=%s", tostring(reload.TaskType), tostring(reload.TaskID))
end

function s_Common_TS_TaskArchiveTest:DebugSimulateTaskStep31107004()
  local taskType, taskID, stepID = 1, 31107, 31107004
  local task = self.TaskInfoSystem:GetTargetTaskLuaObject(taskType, taskID)
  if not (self.TaskInfoSystem.TaskSystemEnable and self.TaskInfoSystem.bHaveGetTaskList) or self.TaskInfoSystem.IsRebuildTask or self.PendingTaskReload ~= nil or nil ~= self.PendingTaskRollback or nil == task or task.bMarkAsDestroy or nil ~= self.TaskInfoSystem.AllPreStartTaskInfoList[taskType][taskID] or task:GetStepIDInTaskIndex(stepID) < 1 then
    return false
  end
  local stepConfig = self.TaskInfoSystem:GetTargetStepConfig(taskType, stepID)
  if nil == stepConfig or nil == stepConfig.actions then
    return false
  end
  local actions = {}
  for _, actionID in ipairs(stepConfig.actions) do
    actions[#actions + 1] = {
      action_id = actionID,
      progress = 0,
      max_progress = 1
    }
  end
  local taskInfo = {
    task_id = taskID,
    task_type = taskType,
    is_activated = task.TaskActiveState,
    current_step = {step_id = stepID, actions = actions}
  }
  _SP.Logger.Log(string.format("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\230\168\161\230\139\159\228\187\187\229\138\161=%d\239\188\140\229\174\162\230\136\183\231\171\175\230\173\165\233\170\164=%s\239\188\140\230\168\161\230\139\159\230\173\165\233\170\164=%d", taskID, tostring(task.CurrentStepID), stepID))
  self.TaskInfoSystem:OnGetTaskProgressNtf({
    updated_data = taskInfo,
    updateType = ProtoCommMacroEnum.EnmTaskActionUpdateType.ETASK_ACTION_UPDATE_TYPE_RESET
  })
  return true
end

function s_Common_TS_TaskArchiveTest:DebugRollbackTaskToSavePoint(TaskType, TaskID)
  if not (self.GameplayDispatcher ~= nil and type(TaskType) == "number" and type(TaskID) == "number" and not (TaskType < 1) and not (TaskID < 1) and 0 == TaskType % 1 and 0 == TaskID % 1 and self.TaskInfoSystem.TaskSystemEnable and self.TaskInfoSystem.bHaveGetTaskList) or self.TaskInfoSystem.IsRebuildTask or nil ~= self.PendingTaskReload or nil ~= self.PendingTaskRollback or not self.TaskInfoSystem:IsRoleEffective() then
    return false
  end
  local task = self.TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == task or task.bMarkAsDestroy then
    return false
  end
  self.PendingTaskRollback = {TaskType = TaskType, TaskID = TaskID}
  _SP.Logger.Log("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\232\175\183\230\177\130\229\155\158\233\128\128\239\188\140\231\177\187\229\158\139=%s\239\188\140\228\187\187\229\138\161=%s\239\188\140\229\174\162\230\136\183\231\171\175\230\173\165\233\170\164=%s", tostring(TaskType), tostring(TaskID), tostring(task.CurrentStepID))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_DEBUG_ROLLBACK_REQ, {task_type = TaskType, task_id = TaskID}, false, nil)
  return true
end

function s_Common_TS_TaskArchiveTest:OnReceiveTaskDebugRollbackRsp(msgInfo)
  local pending = self.PendingTaskRollback
  self.PendingTaskRollback = nil
  if nil == pending then
    _SP.Logger.LogWarn("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\230\148\182\229\136\176\230\156\170\232\175\183\230\177\130\231\154\132\229\155\158\233\128\128\229\147\141\229\186\148")
    return
  end
  if nil == msgInfo or 0 ~= msgInfo.result or msgInfo.task_type ~= pending.TaskType or msgInfo.task_id ~= pending.TaskID then
    _SP.Logger.LogWarn("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\229\155\158\233\128\128\229\164\177\232\180\165\239\188\140\231\177\187\229\158\139=%s\239\188\140\228\187\187\229\138\161=%s\239\188\140\231\187\147\230\158\156=%s\239\188\140\229\147\141\229\186\148\231\177\187\229\158\139=%s\239\188\140\229\147\141\229\186\148\228\187\187\229\138\161=%s", tostring(pending.TaskType), tostring(pending.TaskID), tostring(msgInfo and msgInfo.result), tostring(msgInfo and msgInfo.task_type), tostring(msgInfo and msgInfo.task_id))
    return
  end
  _SP.Logger.Log("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\229\155\158\233\128\128\230\136\144\229\138\159\239\188\140\231\177\187\229\158\139=%s\239\188\140\228\187\187\229\138\161=%s\239\188\140\229\173\152\230\161\163\230\173\165\233\170\164=%s", tostring(msgInfo.task_type), tostring(msgInfo.task_id), tostring(msgInfo.rollback_step_id))
  local task = self.TaskInfoSystem:GetTargetTaskLuaObject(pending.TaskType, pending.TaskID)
  if pending.bTaskDestroyed or nil == task or task.bMarkAsDestroy then
    _SP.Logger.Log("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\231\155\174\230\160\135\228\187\187\229\138\161\229\183\178\232\191\155\229\133\165\233\135\141\229\187\186\230\181\129\231\168\139\239\188\140\230\151\160\233\156\128\233\135\141\229\164\141\233\135\141\232\189\189")
    return
  end
  if not self:ReloadTaskFromServer(pending.TaskType, pending.TaskID) then
    _SP.Logger.LogWarn("\228\187\187\229\138\161\229\173\152\230\161\163\230\181\139\232\175\149\239\188\154\229\174\162\230\136\183\231\171\175\233\135\141\232\189\189\232\162\171\230\139\146\231\187\157\239\188\140\231\177\187\229\158\139=%s\239\188\140\228\187\187\229\138\161=%s", tostring(pending.TaskType), tostring(pending.TaskID))
  end
end

function s_Common_TS_TaskArchiveTest:ReloadTaskFromServer(TaskType, TaskID)
  if not (self.GameplayDispatcher ~= nil and type(TaskType) == "number" and type(TaskID) == "number" and not (TaskType < 1) and not (TaskID < 1) and 0 == TaskType % 1 and 0 == TaskID % 1 and self.TaskInfoSystem.TaskSystemEnable and self.TaskInfoSystem.bHaveGetTaskList and not self.TaskInfoSystem.IsRebuildTask and nil == self.PendingTaskReload and nil == self.TaskInfoSystem.WaitingListHandle_TaskDataInit and self.TaskInfoSystem:IsRoleEffective()) or nil == self.TaskInfoSystem.AllTask[TaskType] or nil == self.TaskInfoSystem.AllPreStartTaskInfoList[TaskType] then
    return false
  end
  local task = self.TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID)
  if nil == task or task.bMarkAsDestroy or nil ~= self.TaskInfoSystem.AllPreStartTaskInfoList[TaskType][TaskID] then
    return false
  end
  self.PendingTaskReload = {TaskType = TaskType, TaskID = TaskID}
  self.TaskInfoSystem:PreDestroyTargetTask(TaskType, TaskID, self.SubModuleConfig.DestroyTaskReason.Reset)
  return true
end

return s_Common_TS_TaskArchiveTest

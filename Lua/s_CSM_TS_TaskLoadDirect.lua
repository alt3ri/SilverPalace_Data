local s_CSM_TS_TaskLoadDirect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TS_TaskLoadDirect:OnConstruct(WaitingList)
  self.UserKey = "TaskLoadDirect"
  self.PendingHandleMap = {}
end

function s_CSM_TS_TaskLoadDirect:OnInitializeNetworkData(WaitingList)
  self.TaskInfoSystem = self:GetSubModuleOtherSystem("TaskInfoSystem")
  self.TaskLoadNet = self:GetSubModuleOtherSystem("TaskLoadNet")
  self.GetTaskDataBindID = self.TaskLoadNet:RegisterGetTaskDataCallback(self.UserKey, self, self.OnGetTaskData)
end

function s_CSM_TS_TaskLoadDirect:OnInitialize(WaitingList)
end

function s_CSM_TS_TaskLoadDirect:OnUnInitialize()
  if self.GetTaskDataBindID ~= nil then
    self.TaskLoadNet:UnregisterGetTaskDataCallback(self.UserKey, self.GetTaskDataBindID)
  end
  self.GetTaskDataBindID = nil
  self.PendingHandleMap = {}
end

function s_CSM_TS_TaskLoadDirect:OnClear(WaitingList)
end

function s_CSM_TS_TaskLoadDirect:RequestLoadTaskDirect(TaskPairList)
  if not TaskPairList then
    _SP.Logger.LogError("TaskLoadDirect:RequestLoadTaskDirect TaskPairList is nil")
    return
  end
  if 0 == #TaskPairList then
    _SP.Logger.LogError("TaskLoadDirect:RequestLoadTaskDirect TaskPairList is empty")
    return
  end
  local ExpandTaskPairList, ExpandTaskPairLog = self:BuildLoadTaskPairList(TaskPairList)
  if 0 == #ExpandTaskPairList then
    _SP.Logger.LogError("TaskLoadDirect:RequestLoadTaskDirect no valid task")
    return
  end
  local HandleID = self.TaskLoadNet:RequestGetTaskData(self.UserKey, ExpandTaskPairList)
  _SP.Logger.LogWithGFrameNumber("TaskLoadDirect:RequestLoadTaskDirect UserKey: %s, HandleID: %s, TaskPairList: %s", tostring(self.UserKey), tostring(HandleID), tostring(ExpandTaskPairLog))
  if HandleID then
    self.PendingHandleMap[HandleID] = true
  end
end

function s_CSM_TS_TaskLoadDirect:BuildLoadTaskPairList(TaskPairList)
  local ExpandTaskPairList = {}
  local AddedTaskPairMap = {}
  local AddedTaskPairKeyList = {}
  for _, TaskPair in ipairs(TaskPairList or {}) do
    local TaskType = TaskPair and TaskPair.TaskType
    local TaskID = TaskPair and TaskPair.TaskID
    if TaskType and TaskID then
      if self.TaskInfoSystem:GetTargetTaskConfig(TaskType, TaskID) then
        self:AppendTaskPairToLoad(ExpandTaskPairList, AddedTaskPairMap, AddedTaskPairKeyList, TaskType, TaskID)
      else
        _SP.Logger.LogError("TaskLoadDirect:BuildLoadTaskPairList Task not found in config, TaskType: %s, TaskID: %s", tostring(TaskType), tostring(TaskID))
      end
    else
      _SP.Logger.LogWarn("TaskLoadDirect:BuildLoadTaskPairList invalid TaskPair TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
    end
  end
  local TaskListLen = #ExpandTaskPairList
  for Index = 1, TaskListLen do
    local TaskPair = ExpandTaskPairList[Index]
    local TaskUIConfig = self.TaskInfoSystem:GetTargetTaskUIConfig(TaskPair.TaskType, TaskPair.TaskID)
    local LoadTaskList = TaskUIConfig and TaskUIConfig.LoadTaskList
    if LoadTaskList then
      for _, LoadTaskID in ipairs(LoadTaskList) do
        if LoadTaskID then
          self:AppendTaskPairToLoad(ExpandTaskPairList, AddedTaskPairMap, AddedTaskPairKeyList, TaskPair.TaskType, LoadTaskID)
        end
      end
    end
  end
  return ExpandTaskPairList, table.concat(AddedTaskPairKeyList, ", ")
end

function s_CSM_TS_TaskLoadDirect:AppendTaskPairToLoad(TaskPairList, AddedTaskPairMap, AddedTaskPairKeyList, TaskType, TaskID)
  local TaskPairKey = tostring(TaskType) .. ":" .. tostring(TaskID)
  if AddedTaskPairMap[TaskPairKey] then
    return
  end
  AddedTaskPairMap[TaskPairKey] = true
  AddedTaskPairKeyList[#AddedTaskPairKeyList + 1] = TaskPairKey
  TaskPairList[#TaskPairList + 1] = {TaskType = TaskType, TaskID = TaskID}
end

function s_CSM_TS_TaskLoadDirect:RequestUnLoadTaskDirect(TaskPairList)
  if not TaskPairList then
    _SP.Logger.LogError("TaskLoadDirect:RequestUnLoadTaskDirect TaskPairList is nil")
    return
  end
  if 0 == #TaskPairList then
    _SP.Logger.LogError("TaskLoadDirect:RequestUnLoadTaskDirect TaskPairList is empty")
    return
  end
  local ExpandTaskPairList, ExpandTaskPairLog = self:BuildLoadTaskPairList(TaskPairList)
  if 0 == #ExpandTaskPairList then
    _SP.Logger.LogError("TaskLoadDirect:RequestUnLoadTaskDirect no valid task")
    return
  end
  _SP.Logger.LogWithGFrameNumber("TaskLoadDirect:RequestUnLoadTaskDirect TaskPairList: %s", tostring(ExpandTaskPairLog))
  for _, TaskPair in ipairs(ExpandTaskPairList) do
    local TaskType = TaskPair and TaskPair.TaskType
    local TaskID = TaskPair and TaskPair.TaskID
    if not TaskType or not TaskID then
      _SP.Logger.LogWarn("TaskLoadDirect:RequestUnLoadTaskDirect invalid TaskPair TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
    else
      local TaskObj = self.TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID)
      if not TaskObj then
        _SP.Logger.LogWithGFrameNumber("TaskLoadDirect:RequestUnLoadTaskDirect task does not exist, TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
      else
        self.TaskInfoSystem:AddUnLoadTask(TaskType, TaskID, TaskObj.CurrentStepID)
        self.TaskInfoSystem:PreDestroyTargetTask(TaskType, TaskID, self.TaskInfoSystem.SubModuleConfig.DestroyTaskReason.UnLoadTask)
      end
    end
  end
end

function s_CSM_TS_TaskLoadDirect:OnGetTaskData(HandleID, Result, TaskMsgList)
  if not self.PendingHandleMap[HandleID] then
    return
  end
  self.PendingHandleMap[HandleID] = nil
  if 0 ~= Result then
    _SP.Logger.LogWarn("TaskLoadDirect:OnGetTaskData request failed, Result: %s", tostring(Result))
    return
  end
  if not TaskMsgList then
    _SP.Logger.LogWarn("TaskLoadDirect:OnGetTaskData TaskMsgList is nil")
    return
  end
  for Index, TaskOneData in ipairs(TaskMsgList) do
    self:HandleTaskOneData(TaskOneData, Index)
  end
end

function s_CSM_TS_TaskLoadDirect:HandleTaskOneData(TaskOneData, Index)
  if not TaskOneData then
    _SP.Logger.LogWarn("TaskLoadDirect:HandleTaskOneData TaskOneData is nil")
    return
  end
  if not TaskOneData.task then
    _SP.Logger.LogWarn("TaskLoadDirect:HandleTaskOneData task is nil")
    return
  end
  if 0 ~= TaskOneData.result then
    local TaskData = TaskOneData.task
    local bFinished = self.TaskInfoSystem:IsTaskFinished(TaskData.task_type, TaskData.task_id)
    if 1 ~= Index and TaskOneData.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_TASK_ID_NOT_FOUND then
      _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TaskLoadDirect:HandleTaskOneData Task not found, Result: %s, TaskType: %s, TaskID: %s, bFinished: %s", tostring(TaskOneData.result), tostring(TaskData.task_type), tostring(TaskData.task_id), tostring(bFinished))
    else
      _SP.Logger.LogError("s_CSM_TS_TaskLoadDirect:HandleTaskOneData failed, Result: %s, TaskType: %s, TaskID: %s, bFinished: %s", tostring(TaskOneData.result), tostring(TaskData.task_type), tostring(TaskData.task_id), tostring(bFinished))
      self:ShowErrorCodeToast(TaskOneData.result)
    end
    return
  end
  if TaskOneData.finished then
    _SP.Logger.LogWithGFrameNumber("TaskLoadDirect:HandleTaskOneData task is finished, TaskID: %s, TaskType: %s", tostring(TaskOneData.task.task_id), tostring(TaskOneData.task.task_type))
    return
  end
  self:LoadTaskData(TaskOneData.task)
end

function s_CSM_TS_TaskLoadDirect:LoadTaskData(TaskData)
  if not TaskData then
    _SP.Logger.LogWarn("TaskLoadDirect:LoadTaskData TaskData is nil")
    return false
  end
  local TaskType = TaskData.task_type
  if not TaskType then
    _SP.Logger.LogWarn("TaskLoadDirect:LoadTaskData TaskType is nil")
    return false
  end
  local TaskID = TaskData.task_id
  if not TaskID then
    _SP.Logger.LogWarn("TaskLoadDirect:LoadTaskData TaskID is nil")
    return false
  end
  if self.TaskInfoSystem:IsTaskFinished(TaskType, TaskID) then
    _SP.Logger.LogWarn("TaskLoadDirect:LoadTaskData task already finished, TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
    return false
  end
  if self.TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID) then
    _SP.Logger.LogWarn("TaskLoadDirect:LoadTaskData task already exists, TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
    return false
  end
  local bCreated = self.TaskInfoSystem:StartCreateTask(TaskType, TaskData)
  if not bCreated then
    _SP.Logger.LogWarn("TaskLoadDirect:LoadTaskData StartCreateTask failed, TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
    return false
  end
  if not self.TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID) then
    _SP.Logger.LogWarn("TaskLoadDirect:LoadTaskData created task object is missing, TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
    return false
  end
  self.TaskInfoSystem:CheckExecuteTask_OnPersistentStart(TaskType, TaskID, true)
  return true
end

function s_CSM_TS_TaskLoadDirect:ShowErrorCodeToast(ErrorCode)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(ErrorCode)
  end
end

return s_CSM_TS_TaskLoadDirect

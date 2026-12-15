local s_CSM_TS_TaskLoad = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TS_TaskLoad:OnConstruct(WaitingList)
  self.UserKey = "TaskLoad"
  self.PendingCreateTaskPairList = nil
  self.PendingUnLoadTaskPairList = nil
  self.TaskGetHandleID = nil
  self.CreateTaskAccTime = 0
  self.CreateTaskMaxTime = 6
  self.UnLoadTaskAccTime = 0
  self.UnLoadTaskMaxTime = 3
end

function s_CSM_TS_TaskLoad:OnInitializeNetworkData(WaitingList)
  self.TaskInfoSystem = self:GetSubModuleOtherSystem("TaskInfoSystem")
  self.GameplayDispatcher = self:GetOtherSubModule("GameplaySystemDispatcher")
  self.TaskLoadNet = self:GetSubModuleOtherSystem("TaskLoadNet")
  self.GetTaskDataBindID = self.TaskLoadNet:RegisterGetTaskDataCallback(self.UserKey, self, self.OnGetTaskData)
  if self.GameplayDispatcher then
    self.DispatcherHandle = self.GameplayDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.LoadTask)
    self.DispatcherHandle:RegistSystemActivePrepare(self, self.OnSystemActivePrepare)
    self.DispatcherHandle:RegistSystemActiveStart(self, self.OnSystemActiveStart)
    self.DispatcherHandle:RegistSystemDeActivePrepare(self, self.OnSystemDeActivePrepare)
    self.DispatcherHandle:RegistSystemDeActiveStart(self, self.OnSystemDeActiveStart)
  end
end

function s_CSM_TS_TaskLoad:OnInitialize(WaitingList)
end

function s_CSM_TS_TaskLoad:OnUnInitialize()
  if self.GetTaskDataBindID ~= nil then
    self.TaskLoadNet:UnregisterGetTaskDataCallback(self.UserKey, self.GetTaskDataBindID)
    self.GetTaskDataBindID = nil
  end
  self.PendingCreateTaskPairList = nil
  self.PendingUnLoadTaskPairList = nil
  self.TaskGetHandleID = nil
  self.CreateTaskAccTime = 0
  self.UnLoadTaskAccTime = 0
end

function s_CSM_TS_TaskLoad:RequestLoadTask(TaskPairList, Exclusivity)
  if not self.GameplayDispatcher then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:RequestLoadTask GameplayDispatcher is nil")
    return
  end
  if not TaskPairList then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:RequestLoadTask TaskPairList is nil")
    return
  end
  if #TaskPairList <= 0 then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:RequestLoadTask TaskPairList is empty")
    return
  end
  local FirstTaskPair = TaskPairList[1]
  if not (FirstTaskPair and FirstTaskPair.TaskID) or not FirstTaskPair.TaskType then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:RequestLoadTask first TaskPair is invalid")
    return
  end
  local ExpandTaskPairList, ExpandTaskPairLog = self:BuildLoadTaskPairList(TaskPairList)
  Exclusivity = Exclusivity or _SP.SystemFunctionController.Config.GameplayExclusivity.Strong
  self.GameplayDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.LoadTask, {bLoad = true, TaskPairList = ExpandTaskPairList}, Exclusivity)
  self.GameplayDispatcher:Start(true)
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TaskLoad:RequestLoadTask, TaskPairList: %s", tostring(ExpandTaskPairLog))
end

function s_CSM_TS_TaskLoad:RequestUnLoadTask(TaskPairList, Exclusivity)
  if not self.GameplayDispatcher then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:RequestUnLoadTask GameplayDispatcher is nil")
    return
  end
  if not TaskPairList or #TaskPairList <= 0 then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:RequestUnLoadTask TaskPairList is nil or empty")
    return
  end
  local FirstTaskPair = TaskPairList[1]
  if not (FirstTaskPair and FirstTaskPair.TaskID) or not FirstTaskPair.TaskType then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:RequestUnLoadTask first TaskPair is invalid")
    return
  end
  local ExpandTaskPairList, ExpandTaskPairLog = self:BuildLoadTaskPairList(TaskPairList)
  Exclusivity = Exclusivity or _SP.SystemFunctionController.Config.GameplayExclusivity.Strong
  self.GameplayDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.LoadTask, {bLoad = false, TaskPairList = ExpandTaskPairList}, Exclusivity)
  self.GameplayDispatcher:Start(true)
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TaskLoad:RequestUnLoadTask, TaskPairList: %s", tostring(ExpandTaskPairLog))
end

function s_CSM_TS_TaskLoad:BuildLoadTaskPairList(TaskPairList)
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
        _SP.Logger.LogError("s_CSM_TS_TaskLoad:BuildLoadTaskPairList Task not found in config, TaskType: %s, TaskID: %s", tostring(TaskType), tostring(TaskID))
      end
    else
      _SP.Logger.LogError("s_CSM_TS_TaskLoad:BuildLoadTaskPairList invalid TaskPair TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
    end
  end
  local TaskListLen = #ExpandTaskPairList
  for i = 1, TaskListLen do
    local TaskPair = ExpandTaskPairList[i]
    local TaskUIConfig
    if self.TaskInfoSystem then
      TaskUIConfig = self.TaskInfoSystem:GetTargetTaskUIConfig(TaskPair.TaskType, TaskPair.TaskID)
    end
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

function s_CSM_TS_TaskLoad:AppendTaskPairToLoad(TaskPairList, AddedTaskPairMap, AddedTaskPairKeyList, TaskType, TaskID)
  local TaskPairKey = tostring(TaskType) .. ":" .. tostring(TaskID)
  if AddedTaskPairMap[TaskPairKey] then
    return
  end
  AddedTaskPairMap[TaskPairKey] = true
  AddedTaskPairKeyList[#AddedTaskPairKeyList + 1] = TaskPairKey
  TaskPairList[#TaskPairList + 1] = {TaskType = TaskType, TaskID = TaskID}
end

function s_CSM_TS_TaskLoad:Req_TaskGet(TaskPairList)
  if not TaskPairList or #TaskPairList <= 0 then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:Req_TaskGet TaskPairList is nil or empty")
    self:FinishActiveAndExit()
    return
  end
  if not self.TaskInfoSystem then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:Req_TaskGet TaskInfoSystem is nil")
    self:FinishActiveAndExit()
    return
  end
  local ValidTaskPairList = {}
  for _, TaskPair in ipairs(TaskPairList) do
    if TaskPair and TaskPair.TaskID and TaskPair.TaskType then
      if not self.TaskInfoSystem:IsTaskFinished(TaskPair.TaskType, TaskPair.TaskID) then
        ValidTaskPairList[#ValidTaskPairList + 1] = {
          TaskID = TaskPair.TaskID,
          TaskType = TaskPair.TaskType
        }
      else
        _SP.Logger.LogWarn("s_CSM_TS_TaskLoad:Req_TaskGet Task already finished, TaskID: %s, TaskType: %s", tostring(TaskPair.TaskID), tostring(TaskPair.TaskType))
      end
    else
      _SP.Logger.LogWarn("s_CSM_TS_TaskLoad:Req_TaskGet invalid TaskPair TaskID: %s, TaskType: %s", tostring(TaskPair and TaskPair.TaskID), tostring(TaskPair and TaskPair.TaskType))
    end
  end
  if #ValidTaskPairList <= 0 then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:Req_TaskGet no valid task")
    self:FinishActiveAndExit()
    return
  end
  self.TaskGetHandleID = self.TaskLoadNet:RequestGetTaskData(self.UserKey, ValidTaskPairList)
  local TaskPairLogList = {}
  for _, TaskPair in ipairs(ValidTaskPairList) do
    TaskPairLogList[#TaskPairLogList + 1] = string.format("%s:%s", tostring(TaskPair.TaskType), tostring(TaskPair.TaskID))
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TaskLoad:Req_TaskGet UserKey: %s, HandleID: %s, TaskPairList: %s", tostring(self.UserKey), tostring(self.TaskGetHandleID), table.concat(TaskPairLogList, ", "))
  if self.TaskGetHandleID == nil then
    self:FinishActiveAndExit()
  end
end

function s_CSM_TS_TaskLoad:OnGetTaskData(HandleID, Result, TaskMsgList)
  if HandleID ~= self.TaskGetHandleID then
    return
  end
  self.TaskGetHandleID = nil
  if 0 ~= Result then
    self:FinishActiveAndExit()
    return
  end
  if nil == TaskMsgList then
    _SP.Logger.LogWarn("s_CSM_TS_TaskLoad:OnGetTaskData TaskMsgList is nil")
    self:FinishActiveAndExit()
    return
  end
  if not self.TaskInfoSystem then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:OnGetTaskData TaskInfoSystem is nil")
    self:FinishActiveAndExit()
    return
  end
  self.CreateTaskAccTime = 0
  for Index, TaskOneData in ipairs(TaskMsgList) do
    self:HandleTaskOneData(TaskOneData, Index)
  end
  if not self:HasPendingCreateTask() then
    self:FinishActiveAndExit()
  end
end

function s_CSM_TS_TaskLoad:OnCoreTick(DeltaTime)
  self:CheckLoadTasks(DeltaTime)
  self:CheckUnLoadTasks(DeltaTime)
end

function s_CSM_TS_TaskLoad:CheckLoadTasks(DeltaTime)
  if not self:HasPendingCreateTask() then
    return
  end
  self.CreateTaskAccTime = self.CreateTaskAccTime + DeltaTime
  if self.CreateTaskAccTime > self.CreateTaskMaxTime then
    self:LogLoadTimeoutTasks()
    self.CreateTaskAccTime = 0
    self:FinishActiveAndExit()
    return
  end
  for _, TaskPair in ipairs(self.PendingCreateTaskPairList) do
    local TaskObj = self.TaskInfoSystem:GetTargetTaskLuaObject(TaskPair.TaskType, TaskPair.TaskID)
    if nil == TaskObj then
      return
    end
    if TaskObj.TaskActiveState and not self.TaskInfoSystem:CheckIsTaskStateInTask(TaskPair.TaskType, TaskPair.TaskID) then
      return
    end
  end
  self.TaskInfoSystem:AdvanceTaskExecute()
  self.PendingCreateTaskPairList = nil
  self.CreateTaskAccTime = 0
  self:FinishActiveAndExit()
end

function s_CSM_TS_TaskLoad:CheckUnLoadTasks(DeltaTime)
  if not self:HasPendingUnLoadTask() then
    return
  end
  self.UnLoadTaskAccTime = self.UnLoadTaskAccTime + DeltaTime
  if self.UnLoadTaskAccTime > self.UnLoadTaskMaxTime then
    self:LogUnLoadTimeoutTasks()
    self.UnLoadTaskAccTime = 0
    self:FinishActiveAndExit()
    return
  end
  local bExistUnLoadingTask = false
  for _, TaskPair in ipairs(self.PendingUnLoadTaskPairList) do
    if self.TaskInfoSystem:GetTargetTaskLuaObject(TaskPair.TaskType, TaskPair.TaskID) then
      bExistUnLoadingTask = true
    else
      self.TaskInfoSystem:AddUnLoadTask(TaskPair.TaskType, TaskPair.TaskID, TaskPair.CurrentStepID)
    end
  end
  if bExistUnLoadingTask then
    return
  end
  self.PendingUnLoadTaskPairList = nil
  self.UnLoadTaskAccTime = 0
  self:FinishActiveAndExit()
end

function s_CSM_TS_TaskLoad:LogLoadTimeoutTasks()
  local TaskDebugPanel = self:GetSubModuleOtherSystem("TaskDebugPanel")
  for _, TaskPair in ipairs(self.PendingCreateTaskPairList) do
    if not self.TaskInfoSystem:CheckIsTaskStateInTask(TaskPair.TaskType, TaskPair.TaskID) then
      _SP.Logger.LogError("s_CSM_TS_TaskLoad:LogLoadTimeoutTasks wait create task timeout, TaskID: %s, TaskType: %s", tostring(TaskPair.TaskID), tostring(TaskPair.TaskType))
      if TaskDebugPanel then
        TaskDebugPanel:LogOneTaskWithProtect(TaskPair.TaskType, TaskPair.TaskID)
      end
    end
  end
end

function s_CSM_TS_TaskLoad:LogUnLoadTimeoutTasks()
  local TaskDebugPanel = self:GetSubModuleOtherSystem("TaskDebugPanel")
  for _, TaskPair in ipairs(self.PendingUnLoadTaskPairList) do
    if self.TaskInfoSystem:GetTargetTaskLuaObject(TaskPair.TaskType, TaskPair.TaskID) ~= nil then
      _SP.Logger.LogError("s_CSM_TS_TaskLoad:LogUnLoadTimeoutTasks wait unload task timeout, TaskID: %s, TaskType: %s", tostring(TaskPair.TaskID), tostring(TaskPair.TaskType))
      if TaskDebugPanel then
        TaskDebugPanel:LogOneTaskWithProtect(TaskPair.TaskType, TaskPair.TaskID)
      end
    end
  end
end

function s_CSM_TS_TaskLoad:HasPendingCreateTask()
  return self.PendingCreateTaskPairList ~= nil and #self.PendingCreateTaskPairList > 0
end

function s_CSM_TS_TaskLoad:HasPendingUnLoadTask()
  return self.PendingUnLoadTaskPairList ~= nil and #self.PendingUnLoadTaskPairList > 0
end

function s_CSM_TS_TaskLoad:HandleTaskOneData(TaskOneData, Index)
  if nil == TaskOneData then
    _SP.Logger.LogWarn("s_CSM_TS_TaskLoad:HandleTaskOneData TaskOneData is nil")
    return
  end
  if nil == TaskOneData.task then
    _SP.Logger.LogWarn("s_CSM_TS_TaskLoad:HandleTaskOneData task is nil")
    return
  end
  if 0 ~= TaskOneData.result then
    local TaskData = TaskOneData.task
    local bFinished = self.TaskInfoSystem:IsTaskFinished(TaskData.task_type, TaskData.task_id)
    if 1 ~= Index and TaskOneData.result == _SP.MsgEnum.EnmTextCode.ENM_TEXT_TASK_ID_NOT_FOUND then
      _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TaskLoad:HandleTaskOneData Task not found, Result: %s, TaskType: %s, TaskID: %s, bFinished: %s", tostring(TaskOneData.result), tostring(TaskData.task_type), tostring(TaskData.task_id), tostring(bFinished))
    else
      _SP.Logger.LogError("s_CSM_TS_TaskLoad:HandleTaskOneData failed, Result: %s, TaskType: %s, TaskID: %s, bFinished: %s", tostring(TaskOneData.result), tostring(TaskData.task_type), tostring(TaskData.task_id), tostring(bFinished))
      self:ShowErrorCodeToast(TaskOneData.result)
    end
    return
  end
  if TaskOneData.finished then
    return
  end
  self:LoadTaskData(TaskOneData.task)
end

function s_CSM_TS_TaskLoad:LoadTaskData(TaskData)
  if nil == TaskData then
    return false
  end
  if nil == self.TaskInfoSystem then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:LoadTaskData TaskInfoSystem is nil")
    return false
  end
  if self.TaskInfoSystem:GetTargetTaskLuaObject(TaskData.task_type, TaskData.task_id) then
    _SP.Logger.LogWarn("s_CSM_TS_TaskLoad:LoadTaskData Task already exists, TaskID: %s, TaskType: %s", tostring(TaskData.task_id), tostring(TaskData.task_type))
    return false
  end
  local TaskType = TaskData.task_type
  local TaskID = TaskData.task_id
  self.TaskInfoSystem:StartCreateTask(TaskType, TaskData)
  if nil == self.TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID) then
    _SP.Logger.LogWarn("s_CSM_TS_TaskLoad:LoadTaskData StartCreateTask failed, TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
    return false
  end
  self.TaskInfoSystem:CheckExecuteTask_OnPersistentStart(TaskType, TaskID, true)
  self:AddPendingCreateTask(TaskType, TaskID)
  return true
end

function s_CSM_TS_TaskLoad:AddPendingCreateTask(TaskType, TaskID)
  self.PendingCreateTaskPairList = self.PendingCreateTaskPairList or {}
  for _, TaskPair in ipairs(self.PendingCreateTaskPairList) do
    if TaskPair.TaskType == TaskType and TaskPair.TaskID == TaskID then
      return
    end
  end
  self.PendingCreateTaskPairList[#self.PendingCreateTaskPairList + 1] = {TaskType = TaskType, TaskID = TaskID}
end

function s_CSM_TS_TaskLoad:AddPendingUnLoadTask(TaskType, TaskID, CurrentStepID)
  if self.PendingUnLoadTaskPairList == nil then
    self.PendingUnLoadTaskPairList = {}
    self.UnLoadTaskAccTime = 0
  end
  for _, TaskPair in ipairs(self.PendingUnLoadTaskPairList) do
    if TaskPair.TaskType == TaskType and TaskPair.TaskID == TaskID then
      return
    end
  end
  self.PendingUnLoadTaskPairList[#self.PendingUnLoadTaskPairList + 1] = {
    TaskType = TaskType,
    TaskID = TaskID,
    CurrentStepID = CurrentStepID
  }
end

function s_CSM_TS_TaskLoad:HandleUnloadTaskList(TaskPairList)
  if not TaskPairList or #TaskPairList <= 0 then
    _SP.Logger.LogWarn("s_CSM_TS_TaskLoad:HandleUnloadTaskList TaskPairList is nil or empty")
    return
  end
  if self.TaskInfoSystem == nil then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:HandleUnloadTaskList TaskInfoSystem is nil")
    return
  end
  for _, TaskPair in ipairs(TaskPairList) do
    local TaskType = TaskPair and TaskPair.TaskType
    local TaskID = TaskPair and TaskPair.TaskID
    if TaskType and TaskID then
      local TaskObj = self.TaskInfoSystem:GetTargetTaskLuaObject(TaskType, TaskID)
      if TaskObj then
        self:AddPendingUnLoadTask(TaskType, TaskID, TaskObj.CurrentStepID)
        self.TaskInfoSystem:PreDestroyTargetTask(TaskType, TaskID, self.TaskInfoSystem.SubModuleConfig.DestroyTaskReason.UnLoadTask)
      end
    else
      _SP.Logger.LogWarn("s_CSM_TS_TaskLoad:HandleUnloadTaskList invalid TaskPair TaskID: %s, TaskType: %s", tostring(TaskID), tostring(TaskType))
    end
  end
end

function s_CSM_TS_TaskLoad:ShowErrorCodeToast(ErrorCode)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(ErrorCode)
  end
end

function s_CSM_TS_TaskLoad:FinishActiveAndExit()
  if not self.DispatcherHandle then
    return
  end
  if not self.DispatcherHandle:IsProcessing() then
    _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TaskLoad:FinishActiveAndExit DispatcherHandle is not processing")
    return
  end
  self.DispatcherHandle:OnSystemActiveFinished()
  self.DispatcherHandle:TryExit()
end

function s_CSM_TS_TaskLoad:OnSystemActivePrepare(Params, OutPrepareParams)
  OutPrepareParams.PlayFadeIn = true
  OutPrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
  OutPrepareParams.FadeInDuration = 0
end

function s_CSM_TS_TaskLoad:OnSystemActiveStart(Params)
  local Param = Params and Params[1]
  if not Param then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:OnSystemActiveStart Param is nil")
    self:FinishActiveAndExit()
    return
  end
  if Param.bLoad == nil or not Param.TaskPairList then
    _SP.Logger.LogError("s_CSM_TS_TaskLoad:OnSystemActiveStart invalid Param")
    self:FinishActiveAndExit()
    return
  end
  self.TaskInfoSystem:DisableMaxTickCount()
  if Param.bLoad then
    self:Req_TaskGet(Param.TaskPairList)
  else
    self:HandleUnloadTaskList(Param.TaskPairList)
    if not self:HasPendingUnLoadTask() then
      self:FinishActiveAndExit()
    end
  end
end

function s_CSM_TS_TaskLoad:OnSystemDeActivePrepare(Params, OutPrepareParams)
  OutPrepareParams.PlayFadeIn = false
  OutPrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
end

function s_CSM_TS_TaskLoad:OnSystemDeActiveStart(Params)
  self.TaskInfoSystem:EnableMaxTickCount()
  self.DispatcherHandle:OnSystemDeActiveFinished()
  _SP.Logger.LogWithGFrameNumber("s_CSM_TS_TaskLoad:OnSystemDeActiveStart")
end

function s_CSM_TS_TaskLoad:OnClear(WaitingList)
end

return s_CSM_TS_TaskLoad

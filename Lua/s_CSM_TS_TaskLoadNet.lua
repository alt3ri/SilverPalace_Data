local s_CSM_TS_TaskLoadNet = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TS_TaskLoadNet:OnConstruct(WaitingList)
  self.HandleIDCounter = 1
  self.GetTaskDataDelegateMap = {}
  self.ReqRecordMap = {}
  self.HandleTaskListMap = {}
  self.HandleTaskMsgListMap = {}
  local TaskGetRspMsgType = _SP.MsgInfo.MsgType.SC_TASK_GET_RSP
  if TaskGetRspMsgType then
    self.NetHandler_TaskGetRsp = _SP.NetWork:RegisterNetHandler(TaskGetRspMsgType.cmd, self, self.OnRecv_TaskGet)
  end
end

function s_CSM_TS_TaskLoadNet:OnInitializeNetworkData(WaitingList)
  self.TaskInfoSystem = self:GetSubModuleOtherSystem("TaskInfoSystem")
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
end

function s_CSM_TS_TaskLoadNet:OnUnInitialize()
  if self.NetHandler_TaskGetRsp then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_TaskGetRsp)
    self.NetHandler_TaskGetRsp = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  self.GetTaskDataDelegateMap = {}
  self.ReqRecordMap = {}
  self.HandleTaskListMap = {}
  self.HandleTaskMsgListMap = {}
end

function s_CSM_TS_TaskLoadNet:RegisterGetTaskDataCallback(UserKey, LuaObject, Callback)
  local GetTaskDataDelegate = self.GetTaskDataDelegateMap[UserKey]
  if not GetTaskDataDelegate then
    GetTaskDataDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self.GetTaskDataDelegateMap[UserKey] = GetTaskDataDelegate
  end
  return GetTaskDataDelegate:Register(LuaObject, Callback)
end

function s_CSM_TS_TaskLoadNet:UnregisterGetTaskDataCallback(UserKey, BindID)
  local GetTaskDataDelegate = self.GetTaskDataDelegateMap[UserKey]
  if GetTaskDataDelegate then
    GetTaskDataDelegate:UnRegister(BindID)
  end
end

function s_CSM_TS_TaskLoadNet:RequestGetTaskData(UserKey, TaskPairList)
  if not UserKey or not self.GetTaskDataDelegateMap[UserKey] then
    _SP.Logger.LogError("TaskLoadNet:RequestGetTaskData invalid or unregistered UserKey: %s", tostring(UserKey))
    return nil
  end
  if not TaskPairList or 0 == #TaskPairList then
    _SP.Logger.LogError("TaskLoadNet:RequestGetTaskData TaskPairList is nil or empty")
    return nil
  end
  local HandleID = self.HandleIDCounter
  self.HandleIDCounter = self.HandleIDCounter + 1
  self.ReqRecordMap[UserKey] = self.ReqRecordMap[UserKey] or {}
  self.ReqRecordMap[UserKey][HandleID] = true
  self.HandleTaskListMap[HandleID] = TaskPairList
  self.HandleTaskMsgListMap[HandleID] = {}
  self:SendTaskGetRequest(HandleID, TaskPairList)
  local TaskPairLogList = {}
  for _, TaskPair in ipairs(TaskPairList) do
    TaskPairLogList[#TaskPairLogList + 1] = string.format("%s:%s", tostring(TaskPair.TaskType), tostring(TaskPair.TaskID))
  end
  _SP.Logger.LogWithGFrameNumber("TaskLoadNet:RequestGetTaskData UserKey: %s, HandleID: %s, TaskPairList: %s", tostring(UserKey), tostring(HandleID), table.concat(TaskPairLogList, ", "))
  return HandleID
end

function s_CSM_TS_TaskLoadNet:SendTaskGetRequest(HandleID, TaskPairList)
  local TaskMsgList = {}
  for _, TaskPair in ipairs(TaskPairList) do
    TaskMsgList[#TaskMsgList + 1] = {
      task_id = TaskPair.TaskID,
      task_type = TaskPair.TaskType
    }
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_GET_REQ, {task = TaskMsgList}, false)
end

function s_CSM_TS_TaskLoadNet:OnRecv_TaskGet(MsgInfo)
  if not MsgInfo then
    _SP.Logger.LogError("TaskLoadNet:OnRecv_TaskGet MsgInfo is nil")
    return
  end
  if 0 ~= MsgInfo.result then
    self:HandleTaskGetError(MsgInfo)
  end
  local TaskMsgInfoMap = {}
  for _, TaskInfo in ipairs(MsgInfo.tasks or {}) do
    local TaskInfoCopy = _SP.DeepCopyTable(TaskInfo, {})
    local TaskData = TaskInfoCopy.task
    local TaskType = TaskData.task_type
    local TaskID = TaskData.task_id
    TaskMsgInfoMap[TaskType] = TaskMsgInfoMap[TaskType] or {}
    TaskMsgInfoMap[TaskType][TaskID] = TaskInfoCopy
  end
  local CompletedRequestList = {}
  for UserKey, HandleMap in pairs(self.ReqRecordMap) do
    for HandleID in pairs(HandleMap) do
      local TaskPairList = self.HandleTaskListMap[HandleID]
      local HandleTaskMsgList = self.HandleTaskMsgListMap[HandleID]
      local bRequestComplete = true
      for Index, TaskPair in ipairs(TaskPairList or {}) do
        local TaskType = TaskPair and TaskPair.TaskType
        local TaskID = TaskPair and TaskPair.TaskID
        local TaskTypeMap = TaskMsgInfoMap[TaskType]
        local TaskInfo = TaskTypeMap and TaskTypeMap[TaskID]
        if TaskInfo then
          HandleTaskMsgList[Index] = TaskInfo
          _SP.Logger.LogWithGFrameNumber("TaskLoadNet:OnRecv_TaskGet UserKey: %s, HandleID: %s, TaskType: %s, TaskID: %s", tostring(UserKey), tostring(HandleID), tostring(TaskType), tostring(TaskID))
        end
        if not HandleTaskMsgList[Index] then
          _SP.Logger.LogWithGFrameNumber("TaskLoadNet:OnRecv_TaskGet has not receive, UserKey: %s, HandleID: %s, TaskType: %s, TaskID: %s", tostring(UserKey), tostring(HandleID), tostring(TaskType), tostring(TaskID))
          bRequestComplete = false
        end
      end
      if bRequestComplete then
        local TaskMsgList = {}
        for Index = 1, #TaskPairList do
          TaskMsgList[#TaskMsgList + 1] = HandleTaskMsgList[Index]
        end
        CompletedRequestList[#CompletedRequestList + 1] = {
          UserKey = UserKey,
          HandleID = HandleID,
          TaskMsgList = TaskMsgList
        }
      end
    end
  end
  for _, RequestInfo in ipairs(CompletedRequestList) do
    self:RemoveTaskGetRequest(RequestInfo.UserKey, RequestInfo.HandleID)
    local GetTaskDataDelegate = self.GetTaskDataDelegateMap[RequestInfo.UserKey]
    if GetTaskDataDelegate then
      GetTaskDataDelegate:Broadcast(RequestInfo.HandleID, MsgInfo.result, RequestInfo.TaskMsgList)
    end
  end
end

function s_CSM_TS_TaskLoadNet:HandleTaskGetError(MsgInfo)
  if not MsgInfo.tasks then
    self:ShowErrorCodeToast(MsgInfo.result)
  end
end

function s_CSM_TS_TaskLoadNet:RemoveTaskGetRequest(UserKey, HandleID)
  local HandleMap = self.ReqRecordMap[UserKey]
  if HandleMap then
    HandleMap[HandleID] = nil
    if nil == next(HandleMap) then
      self.ReqRecordMap[UserKey] = nil
    end
  end
  self.HandleTaskListMap[HandleID] = nil
  self.HandleTaskMsgListMap[HandleID] = nil
end

function s_CSM_TS_TaskLoadNet:OnEstablished()
  for _, HandleMap in pairs(self.ReqRecordMap) do
    for HandleID in pairs(HandleMap) do
      local TaskPairList = self.HandleTaskListMap[HandleID]
      if nil == TaskPairList then
        _SP.Logger.LogError("TaskLoadNet:OnEstablished TaskPairList is nil, HandleID: %s", tostring(HandleID))
      else
        _SP.Logger.LogWithGFrameNumber("TaskLoadNet:OnEstablished resend CS_TASK_GET_REQ, HandleID: %s", tostring(HandleID))
        self:SendTaskGetRequest(HandleID, TaskPairList)
      end
    end
  end
end

function s_CSM_TS_TaskLoadNet:ShowErrorCodeToast(ErrorCode)
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    Popup:ShowErrorCodeToast(ErrorCode)
  end
end

return s_CSM_TS_TaskLoadNet

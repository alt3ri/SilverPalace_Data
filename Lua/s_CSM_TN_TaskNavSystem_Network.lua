local s_CSM_TN_TaskNavSystem_Network = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")

function s_CSM_TN_TaskNavSystem_Network:OnConstruct(waitingList)
  self.bIsDisConnected = false
  self.Timer_CheckInitData = _SP.DeclarationUtil:LuaTimerEvent()
  self.Timer_CheckInitData:Bind(self, self.OnTimerEnd_CheckInitData)
  self.MaxTime_CheckInitData = 5
  self.bLockRequest = false
  self.RequestInfoList = {}
  self.NetWorkHandleList = {}
  self.NetWorkHandleList[#self.NetWorkHandleList + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_TRACK_DATA_RSP.cmd, self, self.OnRsp_InitTrackTaskData)
  self.NetWorkHandleList[#self.NetWorkHandleList + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_TRACK_RSP.cmd, self, self.OnRsp_SetCurTrackTask)
  self.NetWorkHandleList[#self.NetWorkHandleList + 1] = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_TASK_CANCEL_TRACK_RSP.cmd, self, self.OnRsp_CancelTrackTask)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetWorkHandleList[#self.NetWorkHandleList + 1] = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self.NetWorkHandleList[#self.NetWorkHandleList + 1] = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablish)
end

function s_CSM_TN_TaskNavSystem_Network:OnInitializeNetworkData(waitingList)
  if _SP.NetWork:IsNetMode() then
    self:Req_InitTrackTaskData(waitingList)
  end
  self.TaskNavSystem = self:GetSubModuleOtherSystem("TaskNavSystem")
  self.TaskNavSystem_POI = self:GetSubModuleOtherSystem("TaskNavSystem_POI")
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
end

function s_CSM_TN_TaskNavSystem_Network:OnInitialize(waitingList)
end

function s_CSM_TN_TaskNavSystem_Network:OnUnInitialize()
  for _, NewWorkHandle in ipairs(self.NetWorkHandleList) do
    _SP.NetWork:UnRegisterNetHandler(NewWorkHandle)
  end
  self.NetWorkHandleList = {}
  if self.OnLuaCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnLuaCoreTickHandle)
    self.OnLuaCoreTickHandle = nil
  end
end

function s_CSM_TN_TaskNavSystem_Network:OnActive()
end

function s_CSM_TN_TaskNavSystem_Network:OnClear(waitingList)
end

function s_CSM_TN_TaskNavSystem_Network:OnLuaCoreTick(DeltaTime)
  self.Timer_CheckInitData:TickEvent(DeltaTime)
end

function s_CSM_TN_TaskNavSystem_Network:OnTimerEnd_CheckInitData()
  if self.WaitingListHandle_InitTrackTaskData then
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_Network:OnTimerEnd_CheckInitData \232\175\183\230\177\130\232\182\133\230\151\182")
    self.WaitingListHandle_InitTrackTaskData:OnWaitingOver()
    self.WaitingListHandle_InitTrackTaskData = nil
  end
  if self.OnLuaCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnLuaCoreTickHandle)
    self.OnLuaCoreTickHandle = nil
  end
end

function s_CSM_TN_TaskNavSystem_Network:OnDisConnected()
  if self.WaitingListHandle_InitTrackTaskData then
    self.WaitingListHandle_InitTrackTaskData:OnWaitingOver()
    self.WaitingListHandle_InitTrackTaskData = nil
  end
  self.bIsDisConnected = true
  if self.OnLuaCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnLuaCoreTickHandle)
    self.OnLuaCoreTickHandle = nil
  end
  self.bLockRequest = false
end

function s_CSM_TN_TaskNavSystem_Network:OnEstablish()
  self.bIsDisConnected = false
  self.bLockRequest = false
  self:TryRequestNextNetworkInfo()
end

function s_CSM_TN_TaskNavSystem_Network:Req_InitTrackTaskData(waitingList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self.WaitingListHandle_InitTrackTaskData = waitingList:RegisterWaitingList("s_CSM_TN_TaskNavSystem_Network:Req_InitTrackTaskData")
  self.OnLuaCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnLuaCoreTick)
  self.Timer_CheckInitData:Start(false, self.MaxTime_CheckInitData)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_TRACK_DATA_REQ, {}, false, false, nil)
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Network:Req_InitTrackTaskData SendPak : MsgType.CS_TASK_TRACK_DATA_REQ")
end

function s_CSM_TN_TaskNavSystem_Network:Req_SetCurTrackTask(TaskType, TaskID, MapID, bLockSend, bNoCreateInfo)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if self.WorldRegionModule and not MapID then
    MapID = self:GetCurParentWorldID()
  end
  if not (TaskType and TaskID) or not MapID then
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_Network:Req_SetCurTrackTask Failed!!! TaskType is %s, TaskID is %s, MapID is %s", tostring(TaskType), tostring(TaskID), tostring(MapID))
    return
  end
  if not bNoCreateInfo then
    local RequestInfo = {
      FunctionName = "Req_SetCurTrackTask",
      TaskType = TaskType,
      TaskID = TaskID,
      MapID = MapID,
      bLockSend = bLockSend
    }
    self.RequestInfoList[#self.RequestInfoList + 1] = RequestInfo
  end
  if self.bLockRequest then
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem_Network:Req_SetCurTrackTask Failed! bLockRequest is true")
    return
  end
  self.bLockRequest = true
  bLockSend = bLockSend or false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_TRACK_REQ, {
    world_map_id = MapID,
    task = {task_type = TaskType, task_id = TaskID}
  }, bLockSend, false, nil)
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Network:Req_SetCurTrackTask SendPak : MsgType.CS_TASK_TRACK_REQ TaskType is %s, TaskID is %s, MapID is %s", tostring(TaskType), tostring(TaskID), tostring(MapID))
end

function s_CSM_TN_TaskNavSystem_Network:Req_CancelTrackTask(TaskType, TaskID, MapID, bLockSend, bNoCreateInfo)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  if self.WorldRegionModule and not MapID then
    MapID = self:GetCurParentWorldID()
  end
  if not (TaskType and TaskID) or not MapID then
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_Network:Req_CancelTrackTask Failed!!! TaskType is %s, TaskID is %s, MapID is %s", tostring(TaskType), tostring(TaskID), tostring(MapID))
    return
  end
  if not bNoCreateInfo then
    local RequestInfo = {
      FunctionName = "Req_CancelTrackTask",
      TaskType = TaskType,
      TaskID = TaskID,
      MapID = MapID,
      bLockSend = bLockSend
    }
    self.RequestInfoList[#self.RequestInfoList + 1] = RequestInfo
  end
  if self.bLockRequest then
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem_Network:Req_CancelTrackTask Failed! bLockRequest is true")
    return
  end
  self.bLockRequest = true
  bLockSend = bLockSend or false
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_TASK_CANCEL_TRACK_REQ, {
    world_map_id = MapID,
    task = {task_type = TaskType, task_id = TaskID}
  }, bLockSend, false, nil)
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Network:Req_CancelTrackTask SendPak : MsgType.CS_TASK_CANCEL_TRACK_REQ TaskType is %s, TaskID is %s, MapID is %s", tostring(TaskType), tostring(TaskID), tostring(MapID))
end

function s_CSM_TN_TaskNavSystem_Network:OnRsp_InitTrackTaskData(MsgInfo)
  local TrackDataList = MsgInfo.tracked or {}
  local MapSaveTaskIDMap = {}
  for _, TrackData in pairs(TrackDataList) do
    local TaskIdType = TrackData.task
    if TaskIdType.task_type == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
      local MapID = TrackData.world_map_id
      if MapID then
        MapSaveTaskIDMap[MapID] = TaskIdType.task_id
      end
    end
  end
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Network:OnRsp_InitTrackTaskData - MsgType.CS_TASK_TRACK_DATA_REQ")
  local TaskNavSystem = self:GetSubModuleOtherSystem("TaskNavSystem")
  if TaskNavSystem then
    TaskNavSystem:InitMapSaveTaskIDMap(MapSaveTaskIDMap)
  end
  if self.WaitingListHandle_InitTrackTaskData then
    self.WaitingListHandle_InitTrackTaskData:OnWaitingOver()
    self.WaitingListHandle_InitTrackTaskData = nil
  end
  if self.OnLuaCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnLuaCoreTickHandle)
    self.OnLuaCoreTickHandle = nil
  end
  self.Timer_CheckInitData:Reset()
end

function s_CSM_TN_TaskNavSystem_Network:OnRsp_SetCurTrackTask(MsgInfo)
  if self.TaskNavSystem then
    self.TaskNavSystem:ClearWaitingListHandle_InitTrackTask()
  end
  self.bLockRequest = false
  table.remove(self.RequestInfoList, 1)
  if 0 ~= MsgInfo.result then
    if MsgInfo.result == ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_TASK_NOT_PROCESSING then
      _SP.Logger.Log("s_CSM_TN_TaskNavSystem_Network:OnRsp_SetCurTrackTask: Invalid result is %s, error message is %s", tostring(MsgInfo.result), _SP.NetWork:GetErrorMessage(MsgInfo.result))
    else
      local PopupModule = self:GetOtherSubModule("Popup")
      if nil ~= PopupModule then
        PopupModule:ShowErrorCodeToast(MsgInfo.result)
      end
      _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_Network:OnRsp_SetCurTrackTask: Invalid result is %s, error message is %s", tostring(MsgInfo.result), _SP.NetWork:GetErrorMessage(MsgInfo.result))
    end
    self:TryRequestNextNetworkInfo()
    return
  end
  local TaskType = MsgInfo.task.task_type
  local MapID = MsgInfo.world_map_id
  local TaskID = MsgInfo.task.task_id
  if TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
    if self.TaskNavSystem then
      self.TaskNavSystem:OnRsp_SetCurTrackTask(TaskID, MapID)
    end
  else
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_Network:OnRsp_SetCurTrackTask: Invalid TaskType is %s", tostring(TaskType))
  end
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Network:OnRsp_SetCurTrackTask - MsgType.CS_TASK_TRACK_REQ TaskType is %s, TaskID is %s, MapID is %s", tostring(TaskType), tostring(TaskID), tostring(MapID))
  self:TryRequestNextNetworkInfo()
end

function s_CSM_TN_TaskNavSystem_Network:OnRsp_CancelTrackTask(MsgInfo)
  self.bLockRequest = false
  table.remove(self.RequestInfoList, 1)
  if 0 ~= MsgInfo.result then
    local PopupModule = self:GetOtherSubModule("Popup")
    if nil ~= PopupModule then
      PopupModule:ShowErrorCodeToast(MsgInfo.result)
    end
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_Network:OnRsp_CancelTrackTask: Invalid result is %s, error message is %s", tostring(MsgInfo.result), _SP.NetWork:GetErrorMessage(MsgInfo.result))
    self:TryRequestNextNetworkInfo()
    return
  end
  local TaskType = MsgInfo.task.task_type
  local MapID = MsgInfo.world_map_id
  local TaskID = MsgInfo.task.task_id
  if TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
    if self.TaskNavSystem and self.TaskNavSystem:GetCurTrackTaskID() == TaskID then
      self.TaskNavSystem:OnRsp_CancelTrackTask(TaskID, MapID)
    end
  else
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_Network:OnRsp_CancelTrackTask: Invalid TaskType is %s", tostring(TaskType))
  end
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Network:OnRsp_CancelTrackTask - MsgType.CS_TASK_CANCEL_TRACK_REQ TaskType is %s, TaskID is %s, MapID is %s", tostring(TaskType), tostring(TaskID), tostring(MapID))
  self:TryRequestNextNetworkInfo()
end

function s_CSM_TN_TaskNavSystem_Network:GetCurParentWorldID()
  local WorldID = self.WorldRegionModule:GetCurrentWorldID()
  local WorldCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WorldData, WorldID)
  if WorldCfg and WorldCfg.BelongWorldID then
    return WorldCfg.BelongWorldID
  end
  return WorldID
end

function s_CSM_TN_TaskNavSystem_Network:TryRequestNextNetworkInfo()
  local Info = self.RequestInfoList[1]
  if Info then
    local FunctionName = Info.FunctionName
    if FunctionName and type(self[FunctionName]) == "function" then
      if "Req_SetCurTrackTask" == FunctionName then
        self:Req_SetCurTrackTask(Info.TaskType, Info.TaskID, Info.MapID, Info.bLockSend, true)
      elseif "Req_CancelTrackTask" == FunctionName then
        self:Req_CancelTrackTask(Info.TaskType, Info.TaskID, Info.MapID, Info.bLockSend, true)
      end
    end
  end
end

return s_CSM_TN_TaskNavSystem_Network

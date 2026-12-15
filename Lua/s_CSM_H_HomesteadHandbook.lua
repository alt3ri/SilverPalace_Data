local s_CSM_H_HomesteadHandbook = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

function s_CSM_H_HomesteadHandbook:OnConstruct(waitingList)
  self.OnHouseInteriorTaskInfoDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseInteriorTaskClaimDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseInteriorChapterClaimDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnHouseInteriorTaskUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WaitInitNetDataHandle = nil
  self.TaskDataByTaskId = {}
  self.ChapterDataByChapterId = {}
  self.ClaimedMilestoneMapByChapterId = {}
  self.PendingTaskClaimMap = {}
  self.PendingChapterClaimMap = {}
  self.ChapterNameIDByChapterId = {}
  self.bConfigInited = false
  self.bNetDataReady = false
  self.ChapterClaimEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_CHAPTER_CLAIM_RSP.cmd, self, self._OnRspHouseInteriorChapterClaim)
  self.TaskClaimEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_TASK_CLAIM_RSP.cmd, self, self._OnRspHouseInteriorTaskClaim)
  self.TaskInfoEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_TASK_INFO_RSP.cmd, self, self._OnRspHouseInteriorTaskInfo)
  self.TaskUpdateNotifyEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_TASK_UPDATE_NTF.cmd, self, self._OnNtfHouseInteriorTaskUpdate)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if _SP.NetWork:IsNetMode() then
    self.IsDisConnected = false
    self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnDisConnected)
    self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablished)
  end
end

function s_CSM_H_HomesteadHandbook:OnInitialize(waitingList)
end

function s_CSM_H_HomesteadHandbook:OnInitializeNetworkData(waitingList)
  self:_InitConfigData()
  if not _SP.NetWork:IsNetMode() and type(_SP.NetWork.RegisterFakeNetHandler) ~= "function" then
    return
  end
  if nil ~= waitingList and nil == self.WaitInitNetDataHandle then
    self.WaitInitNetDataHandle = waitingList:RegisterWaitingList("WaitHouseInteriorTaskInfo")
  end
  self:_RequestHouseInteriorTaskInfo()
end

function s_CSM_H_HomesteadHandbook:OnActive()
end

function s_CSM_H_HomesteadHandbook:OnClear(waitingList)
end

function s_CSM_H_HomesteadHandbook:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.ChapterClaimEventID)
  _SP.NetWork:UnRegisterNetHandler(self.TaskClaimEventID)
  _SP.NetWork:UnRegisterNetHandler(self.TaskInfoEventID)
  _SP.NetWork:UnRegisterNetHandler(self.TaskUpdateNotifyEventID)
  if _SP.NetWork:IsNetMode() then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
  end
  self:_FinishWaiting()
  if self.OnHouseInteriorTaskInfoDelegate ~= nil then
    self.OnHouseInteriorTaskInfoDelegate:RemoveAll()
  end
  if nil ~= self.OnHouseInteriorTaskClaimDelegate then
    self.OnHouseInteriorTaskClaimDelegate:RemoveAll()
  end
  if nil ~= self.OnHouseInteriorChapterClaimDelegate then
    self.OnHouseInteriorChapterClaimDelegate:RemoveAll()
  end
  if nil ~= self.OnHouseInteriorTaskUpdateDelegate then
    self.OnHouseInteriorTaskUpdateDelegate:RemoveAll()
  end
  self:_ResetDisconnectedData()
end

function s_CSM_H_HomesteadHandbook:_OnDisConnected()
  self.IsDisConnected = true
  self:_FinishWaiting()
end

function s_CSM_H_HomesteadHandbook:_OnEstablished()
  if self.IsDisConnected then
    _SP.Logger.Log("s_CSM_H_HomesteadHandbook: _OnEstablished")
    self.IsDisConnected = false
    self:_ResetDisconnectedData()
    self:_RequestHouseInteriorTaskInfo()
  end
end

function s_CSM_H_HomesteadHandbook:_ResetDisconnectedData()
  self.TaskDataByTaskId = {}
  self.ChapterDataByChapterId = {}
  self.ClaimedMilestoneMapByChapterId = {}
  self.PendingTaskClaimMap = {}
  self.PendingChapterClaimMap = {}
  self.bNetDataReady = false
end

function s_CSM_H_HomesteadHandbook:_FinishWaiting()
  if self.WaitInitNetDataHandle ~= nil then
    self.WaitInitNetDataHandle:OnWaitingOver()
    self.WaitInitNetDataHandle = nil
  end
end

function s_CSM_H_HomesteadHandbook:_RequestHouseInteriorTaskInfo()
  _SP.Logger.Log("s_CSM_H_HomesteadHandbook: _RequestHouseInteriorTaskInfo")
  local reqBody = {}
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_INTERIOR_TASK_INFO_REQ, reqBody, false)
end

function s_CSM_H_HomesteadHandbook:RequestHouseInteriorTaskClaim(TaskId)
  TaskId = tonumber(TaskId) or 0
  if TaskId <= 0 then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook:RequestHouseInteriorTaskClaim invalid TaskId: %s", tostring(TaskId))
    return false
  end
  if self.PendingTaskClaimMap[TaskId] then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook:RequestHouseInteriorTaskClaim request pending. TaskId: %d", TaskId)
    return false
  end
  if not self:IsTaskClaimable(TaskId) then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook:RequestHouseInteriorTaskClaim task is not claimable. TaskId: %d", TaskId)
    return false
  end
  self.PendingTaskClaimMap[TaskId] = true
  _SP.Logger.Log("s_CSM_H_HomesteadHandbook: RequestHouseInteriorTaskClaim TaskId: %d", TaskId)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_INTERIOR_TASK_CLAIM_REQ, {task_id = TaskId}, false)
  return true
end

function s_CSM_H_HomesteadHandbook:RequestHouseInteriorChapterClaim(ChapterId, FinishTaskCount)
  ChapterId = tonumber(ChapterId) or 0
  FinishTaskCount = tonumber(FinishTaskCount) or 0
  if ChapterId <= 0 or FinishTaskCount <= 0 then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook:RequestHouseInteriorChapterClaim invalid param. ChapterId: %s, FinishTaskCount: %s", tostring(ChapterId), tostring(FinishTaskCount))
    return false
  end
  if self.PendingChapterClaimMap[ChapterId] ~= nil then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook:RequestHouseInteriorChapterClaim request pending. ChapterId: %d", ChapterId)
    return false
  end
  if not self:IsChapterMilestoneClaimable(ChapterId, FinishTaskCount) then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook:RequestHouseInteriorChapterClaim milestone is not claimable. ChapterId: %d, FinishTaskCount: %d", ChapterId, FinishTaskCount)
    return false
  end
  self.PendingChapterClaimMap[ChapterId] = FinishTaskCount
  _SP.Logger.Log("s_CSM_H_HomesteadHandbook: RequestHouseInteriorChapterClaim ChapterId: %d, FinishTaskCount: %d", ChapterId, FinishTaskCount)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_INTERIOR_CHAPTER_CLAIM_REQ, {chapter_id = ChapterId, finish_task_count = FinishTaskCount}, false)
  return true
end

function s_CSM_H_HomesteadHandbook:PrintMsgErrorCode(Text, ErrorCode)
  self.ParentSubModule:OnProtocolErrorCode(Text, ErrorCode)
end

function s_CSM_H_HomesteadHandbook:_OnRspHouseInteriorTaskInfo(Msg)
  if 0 ~= Msg.result then
    self:_FinishWaiting()
    self:PrintMsgErrorCode("s_CSM_H_HomesteadHandbook: _OnRspHouseInteriorTaskInfo", Msg.result)
    return
  end
  self:_InitConfigData()
  local TaskList = Msg.task_list or {}
  local ChapterList = Msg.chapter_list or {}
  if #TaskList > ProtoCommMacroEnum.EnmSizeLimit.MAX_HOUSE_INTERIOR_TASK_NUM then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook: _OnRspHouseInteriorTaskInfo task_list overflow. count: %d", #TaskList)
  end
  if #ChapterList > ProtoCommMacroEnum.EnmSizeLimit.MAX_HOUSE_INTERIOR_CHAPTER_NUM then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook: _OnRspHouseInteriorTaskInfo chapter_list overflow. count: %d", #ChapterList)
  end
  self:_ResetDisconnectedData()
  for _, TaskMsgData in pairs(TaskList) do
    self:_UpdateTaskDataFromProto(TaskMsgData)
  end
  for _, ChapterMsgData in pairs(ChapterList) do
    self:_UpdateChapterDataFromProto(ChapterMsgData)
  end
  self.bNetDataReady = true
  self:_FinishWaiting()
  self.OnHouseInteriorTaskInfoDelegate:Broadcast(true)
end

function s_CSM_H_HomesteadHandbook:_OnRspHouseInteriorTaskClaim(Msg)
  if 0 ~= Msg.result then
    self.PendingTaskClaimMap = {}
    self:PrintMsgErrorCode("s_CSM_H_HomesteadHandbook: _OnRspHouseInteriorTaskClaim", Msg.result)
    return
  end
  local TaskMsgDataList = {}
  if Msg.task_list then
    TaskMsgDataList = Msg.task_list
  elseif Msg.task_data then
    TaskMsgDataList = {
      Msg.task_data
    }
  else
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook: _OnRspHouseInteriorTaskClaim task_data is nil")
    return
  end
  local ChangedTaskIDList = {}
  for _, TaskMsgData in pairs(TaskMsgDataList) do
    local TaskId = tonumber(TaskMsgData.task_id) or 0
    if TaskId > 0 then
      ChangedTaskIDList[#ChangedTaskIDList + 1] = TaskId
      self.PendingTaskClaimMap[TaskId] = nil
      self:_UpdateTaskDataFromProto(TaskMsgData)
    end
  end
  if #ChangedTaskIDList > 0 then
    self.OnHouseInteriorTaskClaimDelegate:Broadcast(ChangedTaskIDList)
  end
end

function s_CSM_H_HomesteadHandbook:_OnRspHouseInteriorChapterClaim(Msg)
  local ChapterMsgData = Msg.chapter_data
  local ChapterId = nil ~= ChapterMsgData and tonumber(ChapterMsgData.task_id) or 0
  if 0 ~= Msg.result then
    self.PendingChapterClaimMap = {}
    self:PrintMsgErrorCode("s_CSM_H_HomesteadHandbook: _OnRspHouseInteriorChapterClaim", Msg.result)
    return
  end
  if nil == ChapterMsgData then
    self.PendingChapterClaimMap = {}
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook: _OnRspHouseInteriorChapterClaim chapter_data is nil")
    return
  end
  local FinishTaskCount = self.PendingChapterClaimMap[ChapterId]
  self.PendingChapterClaimMap[ChapterId] = nil
  self:_UpdateChapterDataFromProto(ChapterMsgData)
  if ChapterId > 0 and nil ~= FinishTaskCount then
    self:_MarkChapterMilestoneClaimed(ChapterId, FinishTaskCount)
  end
  self.OnHouseInteriorChapterClaimDelegate:Broadcast(ChapterId, FinishTaskCount)
end

function s_CSM_H_HomesteadHandbook:_OnNtfHouseInteriorTaskUpdate(Msg)
  if nil == Msg then
    return
  end
  local ChangedTaskIdList = {}
  local ChangedChapterIdList = {}
  for _, TaskMsgData in pairs(Msg.changed_task_list or {}) do
    if self:_UpdateTaskDataFromProto(TaskMsgData) then
      ChangedTaskIdList[#ChangedTaskIdList + 1] = TaskMsgData.task_id
    end
  end
  for _, ChapterMsgData in pairs(Msg.changed_chapter_list or {}) do
    if self:_UpdateChapterDataFromProto(ChapterMsgData) then
      ChangedChapterIdList[#ChangedChapterIdList + 1] = ChapterMsgData.task_id
    end
  end
  if #ChangedTaskIdList <= 0 and #ChangedChapterIdList <= 0 then
    return
  end
  self.OnHouseInteriorTaskUpdateDelegate:Broadcast(ChangedTaskIdList, ChangedChapterIdList)
end

function s_CSM_H_HomesteadHandbook:RegisterOnHouseInteriorTaskInfoDelegate(luaObject, callback, ...)
  return self.OnHouseInteriorTaskInfoDelegate:Register(luaObject, callback, ...)
end

function s_CSM_H_HomesteadHandbook:UnRegisterOnHouseInteriorTaskInfoDelegate(bindId)
  self.OnHouseInteriorTaskInfoDelegate:UnRegister(bindId)
end

function s_CSM_H_HomesteadHandbook:RegisterOnHouseInteriorTaskClaimDelegate(luaObject, callback, ...)
  return self.OnHouseInteriorTaskClaimDelegate:Register(luaObject, callback, ...)
end

function s_CSM_H_HomesteadHandbook:UnRegisterOnHouseInteriorTaskClaimDelegate(bindId)
  self.OnHouseInteriorTaskClaimDelegate:UnRegister(bindId)
end

function s_CSM_H_HomesteadHandbook:RegisterOnHouseInteriorChapterClaimDelegate(luaObject, callback, ...)
  return self.OnHouseInteriorChapterClaimDelegate:Register(luaObject, callback, ...)
end

function s_CSM_H_HomesteadHandbook:UnRegisterOnHouseInteriorChapterClaimDelegate(bindId)
  self.OnHouseInteriorChapterClaimDelegate:UnRegister(bindId)
end

function s_CSM_H_HomesteadHandbook:RegisterOnHouseInteriorTaskUpdateDelegate(luaObject, callback, ...)
  return self.OnHouseInteriorTaskUpdateDelegate:Register(luaObject, callback, ...)
end

function s_CSM_H_HomesteadHandbook:UnRegisterOnHouseInteriorTaskUpdateDelegate(bindId)
  self.OnHouseInteriorTaskUpdateDelegate:UnRegister(bindId)
end

function s_CSM_H_HomesteadHandbook:_BuildDynamicRedDot()
  if self.RedDotUIModule then
    for ChapterId, TaskIdList in pairs(self.TaskIdListByChapterId) do
      for _, TaskId in pairs(TaskIdList) do
        local DynamicInfos = {
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Homestead_HandBookChapterTab,
            DynamicId = ChapterId
          },
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Homestead_HandBookTask,
            DynamicId = TaskId
          }
        }
        self.RedDotUIModule:AddMultiLayerDynamicRedDotNode(DynamicInfos)
      end
    end
  end
end

function s_CSM_H_HomesteadHandbook:_InitConfigData()
  if self.bConfigInited then
    return
  end
  self.bConfigInited = true
  self.TaskConfigByTaskId = {}
  self.TaskIdListByChapterId = {}
  self.MilestoneConfigListByChapterId = {}
  local TaskTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorTaskTable)
  if nil == TaskTable then
    _SP.Logger.LogCfgError("P_HouseInteriorTaskTable", nil, nil, "s_CSM_H_HomesteadHandbook:_InitConfigData P_HouseInteriorTaskTable not found")
  else
    for _, TaskTableRow in pairs(TaskTable) do
      local TaskId = tonumber(TaskTableRow.ID) or 0
      local ChapterId = tonumber(TaskTableRow.ChapterID) or 0
      if TaskId <= 0 then
        _SP.Logger.LogCfgError("P_HouseInteriorTaskTable", TaskTableRow.ID, "ID", "s_CSM_H_HomesteadHandbook:_InitConfigData invalid task ID")
      elseif ChapterId <= 0 then
        _SP.Logger.LogCfgError("P_HouseInteriorTaskTable", TaskId, "ChapterID", "s_CSM_H_HomesteadHandbook:_InitConfigData invalid ChapterID")
      else
        self.TaskConfigByTaskId[TaskId] = TaskTableRow
        local TaskIdList = self.TaskIdListByChapterId[ChapterId]
        if nil == TaskIdList then
          TaskIdList = {}
          self.TaskIdListByChapterId[ChapterId] = TaskIdList
        end
        TaskIdList[#TaskIdList + 1] = TaskId
      end
    end
  end
  for _, TaskIdList in pairs(self.TaskIdListByChapterId) do
    table.sort(TaskIdList)
  end
  local ChapterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorChapterTable)
  if nil == ChapterTable then
    _SP.Logger.LogCfgError("P_HouseInteriorChapterTable", nil, nil, "s_CSM_H_HomesteadHandbook:_InitConfigData P_HouseInteriorChapterTable not found")
  else
    for _, ChapterTableRow in pairs(ChapterTable) do
      local ChapterId = tonumber(ChapterTableRow.ChapterID) or 0
      local FinishTaskCount = tonumber(ChapterTableRow.FinishTaskCount) or 0
      if ChapterId <= 0 then
        _SP.Logger.LogCfgError("P_HouseInteriorChapterTable", ChapterTableRow.ID, "ChapterID", "s_CSM_H_HomesteadHandbook:_InitConfigData invalid ChapterID")
      elseif FinishTaskCount <= 0 then
        _SP.Logger.LogCfgError("P_HouseInteriorChapterTable", ChapterTableRow.ID, "FinishTaskCount", "s_CSM_H_HomesteadHandbook:_InitConfigData invalid FinishTaskCount")
      else
        local MilestoneConfigList = self.MilestoneConfigListByChapterId[ChapterId]
        if nil == MilestoneConfigList then
          MilestoneConfigList = {}
          self.MilestoneConfigListByChapterId[ChapterId] = MilestoneConfigList
        end
        if #MilestoneConfigList >= ProtoCommMacroEnum.EnmSizeLimit.MAX_HOUSE_INTERIOR_CHAPTER_MILESTONE_NUM then
          _SP.Logger.LogCfgError("P_HouseInteriorChapterTable", ChapterTableRow.ID, "FinishTaskCount", "s_CSM_H_HomesteadHandbook:_InitConfigData milestone count overflow. ChapterId: %d", ChapterId)
        else
          MilestoneConfigList[#MilestoneConfigList + 1] = {
            ChapterTableRowID = ChapterTableRow.ID,
            FinishTaskCount = FinishTaskCount,
            Rewards = self:_ParseItemRewardList(ChapterTableRow.RewardList),
            bClaimed = false,
            bClaimable = false
          }
        end
      end
    end
  end
  for _, MilestoneConfigList in pairs(self.MilestoneConfigListByChapterId) do
    table.sort(MilestoneConfigList, function(LeftMilestone, RightMilestone)
      return LeftMilestone.FinishTaskCount < RightMilestone.FinishTaskCount
    end)
  end
  self:_BuildDynamicRedDot()
end

function s_CSM_H_HomesteadHandbook:_ParseItemRewardList(RewardStrList)
  local RewardList = {}
  for _, RewardStr in pairs(RewardStrList or {}) do
    local SplitArray = _SP.SPUtil.split(tostring(RewardStr), "=")
    local ItemId = tonumber(SplitArray[1])
    local Count = tonumber(SplitArray[2])
    if nil == ItemId or nil == Count then
      _SP.Logger.LogCfgError("P_HouseInteriorTaskTable", nil, "RewardList", "s_CSM_H_HomesteadHandbook:_ParseItemRewardList invalid reward: %s", tostring(RewardStr))
    else
      RewardList[#RewardList + 1] = {item_id = ItemId, count = Count}
    end
  end
  return RewardList
end

function s_CSM_H_HomesteadHandbook:_CreateTaskDataFromTableConfig(TaskId)
  local TaskTableRow = self.TaskConfigByTaskId[TaskId]
  if nil == TaskTableRow then
    _SP.Logger.LogCfgError("P_HouseInteriorTaskTable", TaskId, nil, "s_CSM_H_HomesteadHandbook:_CreateTaskDataFromTableConfig task config not found")
    return nil
  end
  local NewTaskData = {
    TaskId = TaskId,
    ChapterId = tonumber(TaskTableRow.ChapterID) or 0,
    SubType = TaskTableRow.SubType,
    Args = TaskTableRow.Args or {},
    NeedCount = tonumber(TaskTableRow.NeedCount) or 0,
    Progress = 0,
    bFinished = false,
    bClaimed = false,
    Rewards = self:_ParseItemRewardList(TaskTableRow.RewardList),
    TaskName = TaskTableRow.TaskName
  }
  self.TaskDataByTaskId[TaskId] = NewTaskData
  return NewTaskData
end

function s_CSM_H_HomesteadHandbook:_UpdateTaskDataFromProto(TaskMsgData)
  if nil == TaskMsgData then
    return false
  end
  local TaskId = tonumber(TaskMsgData.task_id) or 0
  if TaskId <= 0 then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook:_UpdateTaskDataFromProto invalid task_id")
    return false
  end
  self:_InitConfigData()
  local TaskData = self.TaskDataByTaskId[TaskId]
  if nil == TaskData then
    TaskData = self:_CreateTaskDataFromTableConfig(TaskId)
  end
  if nil == TaskData then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook:_UpdateTaskDataFromProto task data not exist. TaskId: %d", TaskId)
    return false
  end
  TaskData.Progress = tonumber(TaskMsgData.progress) or 0
  TaskData.bFinished = TaskMsgData.is_finished or false
  TaskData.bClaimed = TaskMsgData.has_claimed or false
  self:_UpdateTaskRewardRedDot(TaskData.TaskId, TaskData.bFinished and not TaskData.bClaimed)
  return true
end

function s_CSM_H_HomesteadHandbook:_UpdateChapterDataFromProto(ChapterMsgData)
  if nil == ChapterMsgData then
    return false
  end
  local ChapterId = tonumber(ChapterMsgData.task_id) or 0
  if ChapterId <= 0 then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook:_UpdateChapterDataFromProto invalid chapter_id")
    return false
  end
  self:_InitConfigData()
  local ChapterData = self.ChapterDataByChapterId[ChapterId]
  if nil == ChapterData then
    ChapterData = self:_CreateChapterDataFromTableConfig(ChapterId)
  end
  if nil == ChapterData then
    _SP.Logger.LogWarn("s_CSM_H_HomesteadHandbook:_UpdateChapterDataFromProto chapter data not exist. ChapterId: %d", ChapterId)
    return false
  end
  ChapterData.Progress = tonumber(ChapterMsgData.progress) or 0
  ChapterData.bFinished = ChapterMsgData.is_finished or false
  ChapterData.bClaimed = ChapterMsgData.has_claimed or false
  if ChapterData.bClaimed then
    for _, MilestoneData in pairs(self.MilestoneConfigListByChapterId[ChapterId] or {}) do
      if MilestoneData.FinishTaskCount <= ChapterData.Progress then
        self:_MarkChapterMilestoneClaimed(ChapterId, MilestoneData.FinishTaskCount)
      end
    end
  end
  self:_UpdateChapterRewardRedDot(ChapterData.ChapterId, ChapterData.bFinished and not ChapterData.bClaimed)
  return true
end

function s_CSM_H_HomesteadHandbook:_CreateChapterDataFromTableConfig(ChapterId)
  if self.MilestoneConfigListByChapterId[ChapterId] == nil then
    _SP.Logger.LogCfgError("P_HouseInteriorChapterTable", ChapterId, "ChapterID", "s_CSM_H_HomesteadHandbook:_CreateChapterDataFromTableConfig chapter config not found")
    return nil
  end
  local Rewards = {}
  for _, MilestoneData in pairs(self.MilestoneConfigListByChapterId[ChapterId]) do
    if nil == self.ChapterNameIDByChapterId[ChapterId] then
      local ChapterTableRowID = MilestoneData.ChapterTableRowID
      local P_ChapterTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseInteriorChapterTable, ChapterTableRowID)
      if P_ChapterTableRow then
        self.ChapterNameIDByChapterId[ChapterId] = P_ChapterTableRow.ChapterName
      end
    end
    for _, Reward in pairs(MilestoneData.Rewards) do
      Rewards[#Rewards + 1] = Reward
    end
  end
  local NewChapterData = {
    ChapterId = ChapterId,
    Progress = 0,
    bFinished = false,
    bClaimed = false,
    Rewards = Rewards,
    TaskIdList = self.TaskIdListByChapterId[ChapterId] or {},
    ChapterName = self.ChapterNameIDByChapterId[ChapterId]
  }
  self.ChapterDataByChapterId[ChapterId] = NewChapterData
  return NewChapterData
end

function s_CSM_H_HomesteadHandbook:_MarkChapterMilestoneClaimed(ChapterId, FinishTaskCount)
  self.ClaimedMilestoneMapByChapterId[ChapterId] = self.ClaimedMilestoneMapByChapterId[ChapterId] or {}
  self.ClaimedMilestoneMapByChapterId[ChapterId][FinishTaskCount] = true
end

function s_CSM_H_HomesteadHandbook:_UpdateTaskRewardRedDot(TaskId, bActive)
  if self.RedDotUIModule == nil then
    return
  end
  self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Homestead_HandBookTask, TaskId, bActive)
end

function s_CSM_H_HomesteadHandbook:_UpdateChapterRewardRedDot(ChapterId, bActive)
  if self.RedDotUIModule == nil then
    return
  end
  self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Homestead_HandBookChapterReward, ChapterId, bActive)
end

function s_CSM_H_HomesteadHandbook:IsNetDataReady()
  return self.bNetDataReady == true
end

function s_CSM_H_HomesteadHandbook:GetTaskDataByTaskId(TaskId)
  return self.TaskDataByTaskId[TaskId]
end

function s_CSM_H_HomesteadHandbook:GetTaskDataMap()
  return self.TaskDataByTaskId
end

function s_CSM_H_HomesteadHandbook:GetChapterDataByChapterId(ChapterId)
  return self.ChapterDataByChapterId[ChapterId]
end

function s_CSM_H_HomesteadHandbook:GetChapterDataMap()
  return self.ChapterDataByChapterId
end

function s_CSM_H_HomesteadHandbook:GetChapterTaskIdList(ChapterId)
  self:_InitConfigData()
  return self.TaskIdListByChapterId[ChapterId]
end

function s_CSM_H_HomesteadHandbook:GetChapterMilestoneList(ChapterId)
  self:_InitConfigData()
  local ResultList = {}
  local ChapterData = self.ChapterDataByChapterId[ChapterId]
  local Progress = nil ~= ChapterData and ChapterData.Progress or 0
  local ClaimedMilestoneMap = self.ClaimedMilestoneMapByChapterId[ChapterId] or {}
  for _, MilestoneConfig in pairs(self.MilestoneConfigListByChapterId[ChapterId] or {}) do
    local bClaimed = ClaimedMilestoneMap[MilestoneConfig.FinishTaskCount] == true
    ResultList[#ResultList + 1] = {
      FinishTaskCount = MilestoneConfig.FinishTaskCount,
      Rewards = MilestoneConfig.Rewards,
      bClaimed = bClaimed,
      bClaimable = not bClaimed and Progress >= MilestoneConfig.FinishTaskCount
    }
  end
  return ResultList
end

function s_CSM_H_HomesteadHandbook:IsTaskClaimable(TaskId)
  local TaskData = self.TaskDataByTaskId[TaskId]
  if nil == TaskData then
    return false
  end
  return TaskData.bFinished and not TaskData.bClaimed
end

function s_CSM_H_HomesteadHandbook:IsChapterMilestoneClaimable(ChapterId, FinishTaskCount)
  self:_InitConfigData()
  if self.ClaimedMilestoneMapByChapterId[ChapterId] ~= nil and self.ClaimedMilestoneMapByChapterId[ChapterId][FinishTaskCount] then
    return false
  end
  local bMilestoneExists = false
  for _, MilestoneConfig in pairs(self.MilestoneConfigListByChapterId[ChapterId] or {}) do
    if MilestoneConfig.FinishTaskCount == FinishTaskCount then
      bMilestoneExists = true
      break
    end
  end
  if not bMilestoneExists then
    return false
  end
  local ChapterData = self.ChapterDataByChapterId[ChapterId]
  local Progress = nil ~= ChapterData and ChapterData.Progress or 0
  return FinishTaskCount <= Progress
end

function s_CSM_H_HomesteadHandbook:IsAnyRewardClaimable()
  for TaskId, _ in pairs(self.TaskDataByTaskId) do
    if self:IsTaskClaimable(TaskId) then
      return true
    end
  end
  for ChapterId, _ in pairs(self.ChapterDataByChapterId) do
    for _, MilestoneData in pairs(self:GetChapterMilestoneList(ChapterId)) do
      if MilestoneData.bClaimable then
        return true
      end
    end
  end
  return false
end

return s_CSM_H_HomesteadHandbook

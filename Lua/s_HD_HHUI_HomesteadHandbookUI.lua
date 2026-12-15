local s_HD_HHUI_HomesteadHandbookUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_HD_HHUI_HomesteadHandbookUI:OnConstruct(waitingList)
  self.HandleProxy = nil
  self.HomesteadModule = nil
  self.HomesteadHandbookSys = nil
  self.TaskClaimBindID = nil
  self.ChapterClaimBindID = nil
  self.HouseInteriorTaskInfoBindID = nil
end

function s_HD_HHUI_HomesteadHandbookUI:OnInitialize(waitingList)
  self.HomesteadModule = self:GetOtherSubModule("Homestead")
  if self.HomesteadModule == nil then
    _SP.Logger.LogWarn("s_HD_HHUI_HomesteadHandbookUI:OnInitialize HomesteadModule unavailable;")
  end
  self.HomesteadHandbookSys = self.HomesteadModule and self.HomesteadModule:GetSubModuleSystem("HomesteadHandbook")
  if nil == self.HomesteadHandbookSys then
    _SP.Logger.LogWarn("s_HD_HHUI_HomesteadHandbookUI:OnInitialize HomesteadHandbookSys unavailable;")
  end
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.HomesteadHandbookUI,
    AudioID = 0,
    WidgetName = "UMG_RenoHB_Panel"
  })
end

function s_HD_HHUI_HomesteadHandbookUI:OnInitializeNetworkData(waitingList)
end

function s_HD_HHUI_HomesteadHandbookUI:OnActive()
end

function s_HD_HHUI_HomesteadHandbookUI:OnClear(waitingList)
end

function s_HD_HHUI_HomesteadHandbookUI:OnUnInitialize()
  self:UnRegisterHomesteadHandbookDelegate()
end

function s_HD_HHUI_HomesteadHandbookUI:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  if self.HomesteadModule == nil or nil == self.HomesteadHandbookSys then
    _SP.Logger.LogError("s_HD_HHUI_HomesteadHandbookUI:OnSystemFunctionLoad HomesteadModule or HomesteadHandbookSys is unavailable")
    self:TryExitSystem()
    return
  end
end

function s_HD_HHUI_HomesteadHandbookUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self:UnRegisterHomesteadHandbookDelegate()
  self:RegisterHomesteadHandbookDelegate()
  s_HD_HHUI_HomesteadHandbookUI.Super.OnSystemFunctionActive(self, Params, SystemFunctionType)
end

function s_HD_HHUI_HomesteadHandbookUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  s_HD_HHUI_HomesteadHandbookUI.Super.OnSystemFunctionDeActive(self, Params, SystemFunctionType)
end

function s_HD_HHUI_HomesteadHandbookUI:OnSystemFunctionUnLoad(Params, SystemFunctionType)
  self:UnRegisterHomesteadHandbookDelegate()
end

function s_HD_HHUI_HomesteadHandbookUI:TryExitSystem()
  if self.HandleProxy == nil then
    return false
  end
  return self.HandleProxy:TryExitSystem()
end

function s_HD_HHUI_HomesteadHandbookUI:RegisterHomesteadHandbookDelegate()
  if self.HomesteadHandbookSys then
    if self.HomesteadHandbookSys.RegisterOnHouseInteriorTaskClaimDelegate then
      self.TaskClaimBindID = self.HomesteadHandbookSys:RegisterOnHouseInteriorTaskClaimDelegate(self, self._OnTaskClaimSuccess)
    end
    if self.HomesteadHandbookSys.RegisterOnHouseInteriorChapterClaimDelegate then
      self.ChapterClaimBindID = self.HomesteadHandbookSys:RegisterOnHouseInteriorChapterClaimDelegate(self, self._OnChapterClaimSuccess)
    end
    if self.HomesteadHandbookSys.RegisterOnHouseInteriorTaskUpdateDelegate then
      self.HouseInteriorTaskInfoBindID = self.HomesteadHandbookSys:RegisterOnHouseInteriorTaskUpdateDelegate(self, self._OnHouseInteriorTaskInfoUpdate)
    end
  end
end

function s_HD_HHUI_HomesteadHandbookUI:UnRegisterHomesteadHandbookDelegate()
  if self.HomesteadHandbookSys then
    if self.TaskClaimBindID ~= nil and self.HomesteadHandbookSys.UnRegisterOnHouseInteriorTaskClaimDelegate then
      self.HomesteadHandbookSys:UnRegisterOnHouseInteriorTaskClaimDelegate(self.TaskClaimBindID)
      self.TaskClaimBindID = nil
    end
    if nil ~= self.ChapterClaimBindID and self.HomesteadHandbookSys.UnRegisterOnHouseInteriorChapterClaimDelegate then
      self.HomesteadHandbookSys:UnRegisterOnHouseInteriorChapterClaimDelegate(self.ChapterClaimBindID)
      self.ChapterClaimBindID = nil
    end
    if nil ~= self.HouseInteriorTaskInfoBindID and self.HomesteadHandbookSys.UnRegisterOnHouseInteriorTaskUpdateDelegate then
      self.HomesteadHandbookSys:UnRegisterOnHouseInteriorTaskUpdateDelegate(self.HouseInteriorTaskInfoBindID)
      self.HouseInteriorTaskInfoBindID = nil
    end
  end
end

function s_HD_HHUI_HomesteadHandbookUI:_OnTaskClaimSuccess(ChangedTaskIdList)
  local ViewMode = self.ParentSubModule and self.ParentSubModule:GetViewModel()
  local RenoHBPanel = ViewMode and ViewMode:GetWidgetLuaObject("UMG_RenoHB_Panel")
  if RenoHBPanel and RenoHBPanel.OnTaskClaimSuccess then
    local ChapterId
    local TaskId = ChangedTaskIdList and ChangedTaskIdList[1] or 0
    if self.HomesteadHandbookSys and self.HomesteadHandbookSys.GetTaskDataByTaskId then
      local TaskData = self.HomesteadHandbookSys:GetTaskDataByTaskId(TaskId) or {}
      ChapterId = TaskData.ChapterId
    end
    RenoHBPanel:OnTaskClaimSuccess(ChangedTaskIdList, ChapterId)
  end
end

function s_HD_HHUI_HomesteadHandbookUI:_OnChapterClaimSuccess(ChapterID)
  local ViewMode = self.ParentSubModule and self.ParentSubModule:GetViewModel()
  local RenoHBPanel = ViewMode and ViewMode:GetWidgetLuaObject("UMG_RenoHB_Panel")
  if RenoHBPanel and RenoHBPanel.OnChapterClaimSuccess then
    RenoHBPanel:OnChapterClaimSuccess(ChapterID)
  end
end

function s_HD_HHUI_HomesteadHandbookUI:_OnHouseInteriorTaskInfoUpdate()
  local ViewMode = self.ParentSubModule and self.ParentSubModule:GetViewModel()
  local RenoHBPanel = ViewMode and ViewMode:GetWidgetLuaObject("UMG_RenoHB_Panel")
  if RenoHBPanel and RenoHBPanel.OnHouseInteriorAllTaskInfoChanged then
    RenoHBPanel:OnHouseInteriorAllTaskInfoChanged()
  end
end

function s_HD_HHUI_HomesteadHandbookUI:GetChapterProgress(ChapterID)
  local CurPro = 0
  local TotalPro = 0
  local TaskIdList = {}
  if self.HomesteadHandbookSys and self.HomesteadHandbookSys.GetChapterTaskIdList then
    TaskIdList = self.HomesteadHandbookSys:GetChapterTaskIdList(ChapterID) or {}
  end
  TotalPro = #TaskIdList
  local ChapterData = self:GetChapterDataById(ChapterID)
  if ChapterData then
    CurPro = ChapterData.Progress or 0
  end
  return CurPro, TotalPro
end

function s_HD_HHUI_HomesteadHandbookUI:GetChapterDataById(ChapterID)
  if self.HomesteadHandbookSys and self.HomesteadHandbookSys.GetChapterDataByChapterId and ChapterID then
    return self.HomesteadHandbookSys:GetChapterDataByChapterId(ChapterID)
  end
end

function s_HD_HHUI_HomesteadHandbookUI:GetChapterDataByShowIndex(ShowIndex)
  if ShowIndex then
    local ChapterIDList = self:GetChapterIDList()
    local ChapterID = ChapterIDList and ChapterIDList[ShowIndex]
    return self:GetChapterDataById(ChapterID)
  end
end

function s_HD_HHUI_HomesteadHandbookUI:GetCutChapterShowIndexById(ChapterID)
  local ChapterIDList = self:GetChapterIDList()
  for i = 1, #(ChapterIDList or {}) do
    if ChapterIDList[i] == ChapterID then
      return i
    end
  end
end

function s_HD_HHUI_HomesteadHandbookUI:GetChapterIDList()
  local ChapterIDList = {}
  local AllChapterMap = self:_GetAllChapterData()
  for ChapterID, _ in pairs(AllChapterMap) do
    ChapterIDList[#ChapterIDList + 1] = ChapterID
  end
  table.sort(ChapterIDList, function(a, b)
    return a < b
  end)
  return ChapterIDList
end

function s_HD_HHUI_HomesteadHandbookUI:GetSelectedIndexInCurrentChapterIdList()
  local ChapterIDList = self:GetChapterIDList()
  local AllChapterMap = self:_GetAllChapterData() or {}
  if #ChapterIDList > 0 then
    local ClaimableIndex, UnFinishIndex
    for i = 1, #ChapterIDList do
      local ChapterID = ChapterIDList[i]
      local ChapterData = AllChapterMap[ChapterID]
      if ChapterData then
        if ChapterData.bClaimed == false and ChapterData.bFinished == true and nil == ClaimableIndex then
          ClaimableIndex = i
        end
        if false == ChapterData.bFinished and nil == UnFinishIndex then
          UnFinishIndex = i
        end
        local TaskDataList = self:_GetTaskDataList(ChapterID) or {}
        local HasClaimableTask
        for j = 1, #TaskDataList do
          local CurTaskData = TaskDataList[j] or {}
          if CurTaskData.bClaimed == false and CurTaskData.bFinished == true and nil == HasClaimableTask then
            HasClaimableTask = true
            break
          end
        end
        if HasClaimableTask and nil == ClaimableIndex then
          ClaimableIndex = i
        end
      end
    end
    if nil ~= ClaimableIndex then
      return ClaimableIndex
    end
    if nil ~= UnFinishIndex then
      return UnFinishIndex
    end
    if nil == UnFinishIndex and nil == ClaimableIndex then
      return #ChapterIDList
    end
  end
  return 1
end

function s_HD_HHUI_HomesteadHandbookUI:GetSortedTaskDataList(ChapterID)
  local TaskDataList = self:_GetTaskDataList(ChapterID)
  table.sort(TaskDataList, function(Left, Right)
    local LeftClaimable = Left.bClaimed == false and Left.bFinished == true
    local RightClaimable = Right.bClaimed == false and Right.bFinished == true
    local LeftInProcess = Left.bClaimed == false and false == Left.bFinished
    local RightInProcess = Right.bClaimed == false and false == Right.bFinished
    local LeftClaimed = Left.bClaimed == true and Left.bFinished == true
    local RightClaimed = Right.bClaimed == true and Right.bFinished == true
    if LeftClaimable ~= RightClaimable then
      return LeftClaimable
    elseif LeftInProcess ~= RightInProcess then
      return LeftInProcess
    elseif LeftClaimed ~= RightClaimed then
      return LeftClaimed
    else
      return (Left.TaskId or 0) < (Right.TaskId or 0)
    end
  end)
  return TaskDataList
end

function s_HD_HHUI_HomesteadHandbookUI:_GetTaskDataList(ChapterID)
  local TaskDataList = {}
  if not self.HomesteadHandbookSys then
    _SP.Logger.Log("s_HD_HHUI_HomesteadHandbookUI:_GetTaskDataList HomesteadHandbookSys is nil")
    return TaskDataList
  end
  if self.HomesteadHandbookSys.GetTaskDataByTaskId then
    local TaskIdList = self.HomesteadHandbookSys:GetChapterTaskIdList(ChapterID) or {}
    for i = 1, #TaskIdList do
      local TaskId = TaskIdList[i]
      if self.HomesteadHandbookSys and self.HomesteadHandbookSys.GetTaskDataByTaskId then
        local TaskData = self.HomesteadHandbookSys:GetTaskDataByTaskId(TaskId)
        if TaskData then
          TaskDataList[#TaskDataList + 1] = TaskData
        end
      end
    end
  end
  return TaskDataList
end

function s_HD_HHUI_HomesteadHandbookUI:CheckChapterAllTaskFinishedAndRewardClaimed(ChapterTabIndex)
  local ChapterIDList = self:GetChapterIDList()
  local ChapterID = ChapterIDList and ChapterIDList[ChapterTabIndex]
  local AllFinishedAndClaimed
  local ChapterData = self:GetChapterDataById(ChapterID)
  local TaskDataList = self:_GetTaskDataList(ChapterID)
  if not ChapterData then
    _SP.Logger.Log("s_HD_HHUI_HomesteadHandbookUI:CheckChapterAllTaskFinishedAndRewardClaimed ChapterData is nil, ChapterID:", tostring(ChapterID))
    return false
  end
  AllFinishedAndClaimed = ChapterData.bClaimed == true and true == ChapterData.bFinished
  if not AllFinishedAndClaimed then
    return AllFinishedAndClaimed
  end
  for i = 1, #(TaskDataList or {}) do
    local TaskData = TaskDataList[i] or {}
    if TaskData.bClaimed ~= true or true ~= TaskData.bFinished then
      return false
    end
  end
  return AllFinishedAndClaimed
end

function s_HD_HHUI_HomesteadHandbookUI:ClaimTaskReward(TaskId)
  if self.HomesteadHandbookSys and self.HomesteadHandbookSys.IsTaskClaimable and self.HomesteadHandbookSys:IsTaskClaimable(TaskId) and self.HomesteadHandbookSys.RequestHouseInteriorTaskClaim then
    self.HomesteadHandbookSys:RequestHouseInteriorTaskClaim(TaskId)
  end
end

function s_HD_HHUI_HomesteadHandbookUI:ClaimChapterReward(ChapterID)
  if self.HomesteadHandbookSys and self.HomesteadHandbookSys.IsChapterMilestoneClaimable then
    local ChapterData = self:GetChapterDataById(ChapterID)
    if ChapterData then
      if self.HomesteadHandbookSys:IsChapterMilestoneClaimable(ChapterID, ChapterData.Progress) and self.HomesteadHandbookSys.RequestHouseInteriorChapterClaim then
        self.HomesteadHandbookSys:RequestHouseInteriorChapterClaim(ChapterID, ChapterData.Progress)
      end
    else
      _SP.Logger.Log("s_HD_HHUI_HomesteadHandbookUI:ClaimChapterReward ChapterData is nil, ChapterID:", tostring(ChapterID))
    end
  end
end

function s_HD_HHUI_HomesteadHandbookUI:_GetAllChapterData()
  if self.HomesteadHandbookSys and self.HomesteadHandbookSys.GetChapterDataMap then
    return self.HomesteadHandbookSys:GetChapterDataMap() or {}
  end
  return {}
end

return s_HD_HHUI_HomesteadHandbookUI

local s_BW_POIT_POITask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TaskType_POITask = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest
local ShowIcon_QuestionMark = 73
local DefaultMapTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.POITask
local PuzzleActionTypePriority = {
  [55] = 1,
  [56] = 2,
  [33] = 3,
  [66] = 4
}

function s_BW_POIT_POITask:OnConstruct()
  self.TaskTagTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TaskTagTable)
  self.POITaskActiveDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.POITaskStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.POITaskDestroyDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.POITaskStateChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.POIActiveTime = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ClientGlobalConfig, "POIActiveTime"))
  self.ActivePOITaskID = nil
  self.POITaskStackList = {}
  self.AccTime = 0
  self.WaitNotifyUITaskIDMap = {}
  self._SilentDeactiveTaskIDMap = {}
  self.LastTrackTaskID = nil
  self.CircleRangeTask = nil
  self.UnlockPOITaskTable = {}
  self.CurrentActionIDMap = {}
  self.CurrentPuzzleProgress = {PuzzleIstID = nil, Progress = nil}
  self._PuzzleIDCache = {}
end

function s_BW_POIT_POITask:OnInitialize()
  self.LocationPointModule = self:GetOtherSubModule("LocationPointModule")
  if self.LocationPointModule then
    self.POITaskRegionSystem = self.LocationPointModule:GetSubModuleSystem("POITaskRegionSystem")
    if self.POITaskRegionSystem then
      self.CharacterChangePOITaskHandle = self.POITaskRegionSystem:BindCharacterPOITaskRegionStateChangeDelegate(self, self.OnActivePOITask)
    end
  end
  self.MapExplorationManger = self:GetOtherSubModule("MapExplorationManger")
  self.SystemNameIndex = UE.ESPLESystemType.POITaskRegion
  self.MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if self.MapModule then
    self.MapSystem = self.MapModule.SubSystems.Map
    self.MapSetTagBindID = self.MapModule:RegisterSystemSetTagNotify(self.SystemNameIndex, self, self.OnSetMapTagNotify)
    self.MapRemoveTagBindID = self.MapModule:RegisterSystemRemoveTagNotify(self.SystemNameIndex, self, self.RemoveMapTagAndTrackNotify)
  end
  local TaskSystem = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if TaskSystem and TaskSystem:GetSubModuleSystem("TaskInfoSystem") then
    self.TaskInfoSystem = TaskSystem:GetSubModuleSystem("TaskInfoSystem")
    if self.TaskInfoSystem then
      self.OnTaskSuccessHandle = self.TaskInfoSystem.MultiCastDelegate_OnTaskSuccess:Register(self, self.OnTaskSuccess)
      self.OnTaskFinishHandle = self.TaskInfoSystem.MultiCastDelegate_OnTaskDestroy:Register(self, self.OnTaskDestroy)
      self.BindID_StepStart = self.TaskInfoSystem.MultiCastDelegate_OnStepStart:Register(self, self.OnStepStart)
      self.BindID_GetTaskList = self.TaskInfoSystem.MultiCastDelegate_OnGetTaskList:Register(self, self.OnGetTaskList)
      self.BindID_TaskStart = self.TaskInfoSystem.MultiCastDelegate_OnTaskStart:Register(self, self.OnTaskStart)
    end
  end
  self.NavModule = self.ParentSubModule:GetOtherSubModule("NavigationSubModule")
  local taskNavSystem = _SP.ModuleManager:GetSubModule("TaskNavModule")
  if taskNavSystem then
    self.TaskResetPuzzleHandle = taskNavSystem:RegisterDelegateOnClickTaskResetPuzzle(self, self.OnTaskResetPuzzle)
  end
  local puzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if puzzleModule then
    self.PuzzleCustomDataHandle = puzzleModule:RegisterPuzzleCustomDataEnvet(self, self.OnPuzzleCustomData)
    self.OnPuzzleStateChangeHandle = puzzleModule:RegisterPuzzleStateChange(self, self.OnPuzzleStateChange)
  end
  self:OnGetTaskList()
end

function s_BW_POIT_POITask:OnActive()
  self:InitActivatePOITask()
end

function s_BW_POIT_POITask:RegisterPOITaskStateChangeDelegate(LuaObject, Callback, ...)
  return self.POITaskStateChangeDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_POIT_POITask:UnRegisterPOITaskStateChangeDelegate(BindId)
  self.POITaskStateChangeDelegate:UnRegister(BindId)
end

function s_BW_POIT_POITask:OnPOITaskStateChangeDelegate(LuaObject, Callback, ...)
end

function s_BW_POIT_POITask:OnTaskStart(TaskType, TaskID)
  if TaskType ~= TaskType_POITask then
    return
  end
  self:AddTaskToUnlockPOITaskTable(TaskID)
  if self.UnlockPOITaskTable[TaskID] ~= nil then
    self:RegisterPOIconToMap(TaskID)
  end
end

function s_BW_POIT_POITask:OnTaskResetPuzzle(taskType, taskID)
  if taskType ~= TaskType_POITask then
    return
  end
end

function s_BW_POIT_POITask:OnPuzzleCustomData(instanceID)
  local puzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if not puzzleModule then
    return
  end
  self:TrackDataReport_POITaskPuzzleFail(instanceID)
end

function s_BW_POIT_POITask:OnGetTaskList()
  self.UnlockPOITaskTable = {}
  self:InitializeUnlockPOITaskTable()
end

function s_BW_POIT_POITask:OnUnInitialize()
  if self.CharacterChangePOITaskHandle then
    self.POITaskRegionSystem:UnBindCharacterPOITaskRegionStateChangeDelegate(self.CharacterChangePOITaskHandle)
    self.CharacterChangePOITaskHandle = nil
  end
  if self.MapSetTagBindID then
    self.MapModule:UnRegisterSystemSetTagNotify(self.SystemNameIndex, self.MapSetTagBindID)
    self.MapSetTagBindID = nil
  end
  if self.MapRemoveTagBindID then
    self.MapModule:UnRegisterSystemRemoveTagNotify(self.SystemNameIndex, self.MapRemoveTagBindID)
    self.MapRemoveTagBindID = nil
  end
  if self.OnTaskFinishHandle then
    self.TaskInfoSystem.MultiCastDelegate_OnTaskDestroy:UnRegister(self.OnTaskFinishHandle)
    self.OnTaskFinishHandle = nil
  end
  if self.OnTaskSuccessHandle then
    self.TaskInfoSystem.MultiCastDelegate_OnTaskSuccess:UnRegister(self.OnTaskSuccessHandle)
    self.OnTaskSuccessHandle = nil
  end
  if self.BindID_StepStart then
    self.TaskInfoSystem.MultiCastDelegate_OnStepStart:UnRegister(self.BindID_StepStart)
    self.BindID_StepStart = nil
  end
  if self.BindID_GetTaskList then
    self.TaskInfoSystem.MultiCastDelegate_OnGetTaskList:UnRegister(self.BindID_GetTaskList)
    self.BindID_GetTaskList = nil
  end
  if self.BindID_TaskStart then
    self.TaskInfoSystem.MultiCastDelegate_OnTaskStart:UnRegister(self.BindID_TaskStart)
    self.BindID_TaskStart = nil
  end
  local taskNavSystem = _SP.ModuleManager:GetSubModule("TaskNavModule")
  if taskNavSystem and self.TaskResetPuzzleHandle then
    taskNavSystem:UnRegisterDelegateOnClickTaskResetPuzzle(self.TaskResetPuzzleHandle)
    self.TaskResetPuzzleHandle = nil
  end
  local puzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if puzzleModule and self.PuzzleCustomDataHandle then
    puzzleModule:UnregisterPuzzleCustomDataEnvet(self.PuzzleCustomDataHandle)
    self.PuzzleCustomDataHandle = nil
  end
end

function s_BW_POIT_POITask:InitializeUnlockPOITaskTable()
  if not self.TaskInfoSystem then
    return
  end
  if self.TaskInfoSystem.AllTask[TaskType_POITask] then
    for taskID, taskInfo in pairs(self.TaskInfoSystem.AllTask[TaskType_POITask]) do
      self:AddTaskToUnlockPOITaskTable(taskID)
    end
  end
end

function s_BW_POIT_POITask:AddTaskToUnlockPOITaskTable(taskID)
  local IsTriggered, showIcon = self:GetPoiTaskTriggerInfo(taskID)
  if IsTriggered then
    self.UnlockPOITaskTable[taskID] = showIcon
  end
end

function s_BW_POIT_POITask:OnSetMapTagNotify(bSetAll, InstanceIds)
  if bSetAll then
    self:RegisterAllPOIIconInMap()
  else
    self:RegisterPOIIconByInstanceID(InstanceIds)
  end
end

function s_BW_POIT_POITask:RegisterPOIIconByInstanceID(InstanceIds)
  for _, InstanceId in ipairs(InstanceIds) do
    local taskID = math.floor(InstanceId / 10000)
    if self.UnlockPOITaskTable[taskID] ~= nil then
      self:RegisterPOIconToMap(taskID)
    elseif self:IsHuntPOITask(taskID) then
      local isTriggered = self:GetPoiTaskTriggerInfo(taskID)
      if isTriggered then
        self:RegisterPOIconToMap(taskID)
      end
    end
  end
end

function s_BW_POIT_POITask:IsHuntPOITask(TaskID)
  local TaskInfo = self:GetPOITaskUIData(TaskID)
  return nil ~= TaskInfo and TaskInfo.POITaskType == _SP.DataManager.DataEnumTypeConfig.POITaskType.Hunt
end

function s_BW_POIT_POITask:RegisterPOIconToMap(taskID)
  local TaskInfo = self:GetPOITaskUIData(taskID)
  if TaskInfo then
    if self.TaskInfoSystem:IsTaskFinished(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, taskID) then
      self:RemoveMapTagAndTrack(TaskInfo)
    else
      self:RegisterPOIInfoToMapWithActive(taskID)
    end
  end
end

function s_BW_POIT_POITask:RegisterAllPOIIconInMap()
  for taskID, v in pairs(self.UnlockPOITaskTable) do
    if nil ~= taskID then
      if self.CircleRangeTask and self.CircleRangeTask == taskID then
        self:RemoveMapTag(taskID)
      else
        self:RegisterPOIconToMap(taskID)
      end
    end
  end
end

function s_BW_POIT_POITask:RemoveMapTagAndTrackNotify(InstanceIds)
  for _, InstanceId in ipairs(InstanceIds) do
    local taskID = math.floor(InstanceId / 10000)
    local TaskInfo = self:GetPOITaskUIData(taskID)
    if TaskInfo then
      self:RemoveMapTagAndTrack(TaskInfo, false)
    end
  end
end

function s_BW_POIT_POITask:OnActivePOITask(bActive, POITaskID, bDestroy)
  _SP.Logger.LogFormat("s_BW_POIT_POITask:OnActivePOITask, TaskID: %q, bActive: %q, bDestroy: %q", POITaskID, bActive, bDestroy)
  if bActive then
    self:AddPOITaskToStack(POITaskID)
  else
    self:RemovePOITaskFromStack(POITaskID, bDestroy)
  end
end

function s_BW_POIT_POITask:CanActivatePOITask(POITaskID)
  local TaskUIInfo = self.TaskInfoSystem:GetTargetTaskUIConfig(TaskType_POITask, POITaskID)
  if not TaskUIInfo then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:CanActivatePOITask, Task not in C_TaskUI_POI, POITaskID: %q", POITaskID)
    return false
  end
  if self.TaskInfoSystem:IsTaskFinished(TaskType_POITask, POITaskID) then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:CanActivatePOITask, Task finished, POITaskID: %q", POITaskID)
    return false
  end
  local TaskObj = self.TaskInfoSystem:GetTaskDataByType(TaskType_POITask, POITaskID)
  if not TaskObj then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:CanActivatePOITask, Task not in TaskData, POITaskID: %q", POITaskID)
    return false
  end
  return true
end

function s_BW_POIT_POITask:ActivePOITask(POITaskID)
  if not self:CanActivatePOITask(POITaskID) then
    return false
  end
  if self.ActivePOITaskID == POITaskID then
    return true
  end
  self.ActivePOITaskID = POITaskID
  self.WaitNotifyUITaskIDMap[POITaskID] = true
  self.AccTime = 0
  self:OnPOITaskStateChange(POITaskID, true)
  self:ReportEvent(POITaskID)
  self:AddPoiPuzzleProgress(POITaskID)
  self:TrackDataReport_POITaskStateChange(POITaskID, true, false)
  return true
end

function s_BW_POIT_POITask:DeActivePOITask(POITaskID, bDestroy)
  if self.ActivePOITaskID ~= POITaskID then
    return
  end
  self.WaitNotifyUITaskIDMap[POITaskID] = true
  if bDestroy and self:_IsDestroyInsideRegionWithoutDie(POITaskID) then
    self._SilentDeactiveTaskIDMap[POITaskID] = true
  end
  self.ActivePOITaskID = nil
  self.AccTime = 0
  self:OnPOITaskStateChange(POITaskID, false)
  if not bDestroy then
    self:TrackDataReport_POITaskStateChange(POITaskID, false, false)
    self.CurrentPuzzleProgress = {PuzzleIstID = nil, Progress = nil}
  end
end

function s_BW_POIT_POITask:_IsDestroyInsideRegionWithoutDie(POITaskID)
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManager and RoleManager:GetFunctionState(UE.ERoleFunctionalState.TeamDie) then
    return false
  end
  return self.LocationPointModule ~= nil and self.LocationPointModule:CheckPlayerInRegionByTaskID(POITaskID) == true
end

function s_BW_POIT_POITask:AddPOITaskToStack(POITaskID)
  if nil == POITaskID or not self:CanActivatePOITask(POITaskID) then
    return
  end
  if self:_IsPOITaskHideInPanel(POITaskID) then
    _SP.Logger.LogFormat("s_BW_POIT_POITask:AddPOITaskToStack, POITaskID: %q hide_inpanel, skip activate", POITaskID)
    return
  end
  for Index = #self.POITaskStackList, 1, -1 do
    if self.POITaskStackList[Index] == POITaskID then
      table.remove(self.POITaskStackList, Index)
    end
  end
  table.insert(self.POITaskStackList, 1, POITaskID)
  self:CheckSwitchTopPOITask()
end

function s_BW_POIT_POITask:RemovePOITaskFromStack(POITaskID, bDestroy, bTaskSuccess)
  if nil == POITaskID then
    return
  end
  for Index = #self.POITaskStackList, 1, -1 do
    if self.POITaskStackList[Index] == POITaskID then
      table.remove(self.POITaskStackList, Index)
    end
  end
  self:CheckSwitchTopPOITask(POITaskID, bDestroy)
  if bTaskSuccess then
    self:TrackDataReport_POITaskStateChange(POITaskID, false, false, true)
    self.CurrentPuzzleProgress = {PuzzleIstID = nil, Progress = nil}
  end
end

function s_BW_POIT_POITask:CheckSwitchTopPOITask(RemovedTaskID, bDestroy)
  local TopTaskID = self.POITaskStackList[1]
  local CurrentTaskID = self.ActivePOITaskID
  if CurrentTaskID == TopTaskID then
    return
  end
  if nil == TopTaskID and CurrentTaskID then
    local bCurrentTaskDestroyed = bDestroy and CurrentTaskID == RemovedTaskID
    self:DeActivePOITask(CurrentTaskID, bCurrentTaskDestroyed)
    return
  end
  if CurrentTaskID then
    local bCurrentTaskDestroyed = bDestroy and CurrentTaskID == RemovedTaskID
    self:DeActivePOITask(CurrentTaskID, bCurrentTaskDestroyed)
  end
  self:ActivePOITask(TopTaskID)
end

function s_BW_POIT_POITask:AddPoiPuzzleProgress(POITaskID)
  self.CurrentPuzzleProgress.PuzzleIstID = self:_GetPOITaskPuzzleID(POITaskID)
  self.CurrentPuzzleProgress.Progress = nil
end

function s_BW_POIT_POITask:_GetPOITaskPuzzleID(POITaskID)
  if not POITaskID or not self.TaskInfoSystem then
    return nil
  end
  local Cached = self._PuzzleIDCache[POITaskID]
  if nil ~= Cached then
    return Cached or nil
  end
  local TaskConfig = self.TaskInfoSystem:GetTargetTaskConfig(TaskType_POITask, POITaskID)
  if not TaskConfig then
    return nil
  end
  local PuzzleID, BestPriority
  if TaskConfig.steps then
    for _, StepID in ipairs(TaskConfig.steps) do
      local StepConfig = self.TaskInfoSystem:GetTargetStepConfig(TaskType_POITask, StepID)
      if StepConfig and StepConfig.actions then
        for _, ActionID in ipairs(StepConfig.actions) do
          local ActionConfig = self.TaskInfoSystem:GetTargetActionConfig(TaskType_POITask, ActionID)
          local Priority = ActionConfig and PuzzleActionTypePriority[ActionConfig.target_type]
          if Priority and (nil == BestPriority or BestPriority > Priority) then
            local ID = math.floor(tonumber(ActionConfig.client_param1 or -1) or -1)
            if ID > 0 then
              PuzzleID = ID
              BestPriority = Priority
            end
          end
        end
      end
      if 1 == BestPriority then
        break
      end
    end
  end
  self._PuzzleIDCache[POITaskID] = PuzzleID or false
  _SP.Logger.Log("[POITaskTrack] _GetPOITaskPuzzleID POITaskID:%s PuzzleID:%s", tostring(POITaskID), tostring(PuzzleID))
  return PuzzleID
end

function s_BW_POIT_POITask:_GetCurrentPuzzleID(POITaskID)
  return self.CurrentPuzzleProgress.PuzzleIstID or self:_GetPOITaskPuzzleID(POITaskID)
end

function s_BW_POIT_POITask:GetPOITaskProgress(POITaskID)
  local puzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  local puzzleID = self:_GetCurrentPuzzleID(POITaskID)
  if not puzzleModule or not puzzleID then
    return
  end
  return puzzleModule:GetPuzzleProgressByInstanceID(puzzleID * 10000)
end

function s_BW_POIT_POITask:GetPOITaskPuzzlePlayDuration(POITaskID)
  local puzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  local puzzleID = self:_GetCurrentPuzzleID(POITaskID)
  if not puzzleModule or not puzzleID then
    return ""
  end
  local duration = puzzleModule:GetPuzzlePlayDuraion(puzzleID)
  if not duration or duration < 0 then
    return ""
  end
  return tostring(math.floor(duration))
end

function s_BW_POIT_POITask:GetPOITaskPuzzleFailReason(instanceID)
  local puzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if not puzzleModule then
    return
  end
  local failReason = puzzleModule:GetPuzzleFailReasonByInstanceID(instanceID)
  return failReason
end

function s_BW_POIT_POITask:ReportEvent(POITaskID)
  local args = {
    tostring(POITaskID)
  }
  _SP.ReporterUtil:ReportEvent(_SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_EnterPoiTaskRange, args)
end

function s_BW_POIT_POITask:RemoveCircleRange(POITaskID)
  local TaskInfo = self:GetPOITaskUIData(POITaskID)
  if TaskInfo then
    self.MapSystem:RemoveTagData(TaskInfo.WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.CircleRange, POITaskID)
  end
end

function s_BW_POIT_POITask:CheckPOIRegionUnlock(TaskUIInfo)
  if not TaskUIInfo then
    return false
  end
  if not TaskUIInfo.SubregionID then
    return false
  end
  if not self.MapExplorationManger then
    return false
  end
  return self.MapExplorationManger:IsSubRegionUnLock(TaskUIInfo.SubregionID)
end

function s_BW_POIT_POITask:_IsPOITaskHideInPanel(POITaskID)
  local TaskUIInfo = self:GetPOITaskUIData(POITaskID)
  return nil ~= TaskUIInfo and TaskUIInfo.hide_inpanel == true
end

function s_BW_POIT_POITask:HandlePOITaskUIChange()
  for POITaskID in pairs(self.WaitNotifyUITaskIDMap) do
    if POITaskID ~= self.ActivePOITaskID and not self:_IsPOITaskHideInPanel(POITaskID) then
      local bSilent = self._SilentDeactiveTaskIDMap[POITaskID] == true
      self.POITaskActiveDelegate:Broadcast(POITaskID, false, bSilent)
      _SP.Logger.LogWithGFrameNumber("s_BW_POIT_POITask:HandlePOITaskUIChange POITaskID: %q, ActivePOITaskID: %q, Active: false, Silent: %q", POITaskID, self.ActivePOITaskID, bSilent)
    end
  end
  for POITaskID in pairs(self.WaitNotifyUITaskIDMap) do
    if POITaskID == self.ActivePOITaskID then
      local TaskUIInfo = self:GetPOITaskUIData(POITaskID)
      if not TaskUIInfo then
        _SP.Logger.LogWarn("s_BW_POIT_POITask:HandlePOITaskUIChange Get Table:C_TaskTaskUITable_POI ID:%d Failed", POITaskID)
      elseif TaskUIInfo.hide_inpanel then
        _SP.Logger.LogWithGFrameNumber("s_BW_POIT_POITask:HandlePOITaskUIChange POITaskID: %q hide_inpanel, skip broadcast", POITaskID)
      else
        if TaskUIInfo.showstartUI and TaskUIInfo.showstartUI > 0 then
          self:PlayPOITaskPopup(POITaskID, false)
        end
        self.POITaskActiveDelegate:Broadcast(POITaskID, true)
        _SP.Logger.LogWithGFrameNumber("s_BW_POIT_POITask:HandlePOITaskUIChange POITaskID: %q, ActivePOITaskID: %q, Active: true", POITaskID, self.ActivePOITaskID)
      end
    end
  end
  _SP.SPUtil.ResetTable(self.WaitNotifyUITaskIDMap)
  _SP.SPUtil.ResetTable(self._SilentDeactiveTaskIDMap)
end

function s_BW_POIT_POITask:AddPOITaskNavigationPoint(TaskID)
  local TrackTaskID = self:GetTrackTaskID()
  if TrackTaskID == TaskID then
    return
  end
  local TaskInfo = self:GetPOITaskUIData(TaskID)
  if not TaskInfo then
    return
  end
  if not self.NavModule then
    return
  end
  if TrackTaskID then
    self:RemovePOITaskNavigationPoint(TrackTaskID)
  end
  local PositionString = _SP.SPUtil.split(TaskInfo.POI_Point, ",")
  local X, Y, Z = tonumber(PositionString[1]), tonumber(PositionString[2]), tonumber(PositionString[3])
  if not (X and Y) or not Z then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:RegisterPOIInfoToMap Invalid POI_Point, TaskID: %q, POI_Point: %s", TaskID, TaskInfo.POI_Point)
    return
  end
  local IsTriggered, ShowIcon = self:GetPoiTaskTriggerInfo(TaskID)
  local NavIconPath
  local TaskTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, ShowIcon)
  NavIconPath = TaskTypeConfig and TaskTypeConfig.TopIconPath or NavIconPath
  self:RegisterPOIInfoToMapWithActive(TaskID)
  local NavParam = self.NavModule:GetNavParam()
  NavParam.WorldID = TaskInfo.WorldID
  NavParam.LocationX = X
  NavParam.LocationY = Y
  NavParam.LocationZ = Z
  NavParam.IconPath = NavIconPath
  local TrackPair = self.NavModule:GetTrackTagPair()
  TrackPair.TrackType = _SP.DataManager.DataEnumTypeConfig.MapTrackType.NPC
  TrackPair.MapID = TaskInfo.WorldID
  TrackPair.TagType = self:GetTaskMapTagType(TaskID)
  TrackPair.TagID = TaskInfo.ID
  self.NavModule:EndNavigation(_SP.DataManager.DataEnumTypeConfig.NavType.POIPoint)
  self.NavModule:SetNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.POIPoint, TaskInfo.ID, NavParam, TrackPair)
end

function s_BW_POIT_POITask:RemovePOITaskNavigationPoint(TaskID)
  if not self.NavModule then
    return
  end
  self.NavModule:RemoveNavigationPoint(_SP.DataManager.DataEnumTypeConfig.NavType.POIPoint, TaskID)
  if TaskID == self.LastTrackTaskID then
    self.LastTrackTaskID = nil
  end
end

function s_BW_POIT_POITask:GetTrackTaskID()
  if not self.NavModule then
    return nil
  end
  local POITaskID = self.NavModule:GetFirstNavPointIDByNavType(_SP.DataManager.DataEnumTypeConfig.NavType.POITask)
  return POITaskID
end

function s_BW_POIT_POITask:GetLastTrackTaskID()
  return self.LastTrackTaskID
end

function s_BW_POIT_POITask:RegisterPOITaskActiveDelegate(LuaObject, Callback, ...)
  if self.POITaskActiveDelegate ~= nil then
    return self.POITaskActiveDelegate:Register(LuaObject, Callback, ...)
  else
    return nil
  end
end

function s_BW_POIT_POITask:UnRegisterPOITaskActiveDelegate(BindId)
  if self.POITaskActiveDelegate ~= nil then
    self.POITaskActiveDelegate:UnRegister(BindId)
  end
end

function s_BW_POIT_POITask:GetCurActivePOITaskID()
  return self.ActivePOITaskID
end

function s_BW_POIT_POITask:OnCoreTick(DeltaTime)
  if next(self.WaitNotifyUITaskIDMap) ~= nil then
    self.AccTime = self.AccTime + DeltaTime
    if self.AccTime >= self.POIActiveTime then
      self:HandlePOITaskUIChange()
      self.AccTime = 0
    end
  end
end

function s_BW_POIT_POITask:OnPOITaskStateChange(POITaskID, bActive)
  if self.TaskInfoSystem:IsTaskFinished(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, POITaskID) == true then
    local TaskInfo = self:GetPOITaskUIData(POITaskID)
    if not TaskInfo then
      _SP.Logger.LogWarn("s_BW_POIT_POITask:OnPOITaskStateChange Get POITask UIConfig Failed, TaskID: %q", POITaskID)
      return
    end
    self:RemoveMapTagAndTrack(TaskInfo)
  else
    self:RegisterPOIInfoToMapWithActive(POITaskID)
  end
end

function s_BW_POIT_POITask:OnTaskSuccess(TaskType, TaskID)
  if TaskType ~= _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    return
  end
  local TaskInfo = self:GetPOITaskUIData(TaskID)
  if not TaskInfo then
    self:RemovePOITaskFromStack(TaskID, true)
    return
  end
  if self.UnlockPOITaskTable[TaskID] then
    self.UnlockPOITaskTable[TaskID] = nil
  end
  self:RemoveMapTagAndTrack(TaskInfo)
  self:RemovePOITaskFromStack(TaskID, true, true)
  local C_TaskTaskUITablePOI_Info = self:GetPOITaskUIData(TaskID)
  if not C_TaskTaskUITablePOI_Info then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:OnTaskSuccess  GetPOITaskUIData  ID:%d  Failed", TaskID)
    return
  end
end

function s_BW_POIT_POITask:OnTaskDestroy(TaskType, TaskID)
  if TaskType ~= _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    return
  end
  self:RemovePOITaskFromStack(TaskID, true)
  local TaskInfo = self:GetPOITaskUIData(TaskID)
  if not TaskInfo then
    return
  end
  self.POITaskDestroyDelegate:Broadcast(TaskInfo.POITaskType, TaskInfo)
  if TaskID == self:GetTrackTaskID() then
    self:RemovePOITaskNavigationPoint(TaskID)
  end
  if TaskID == self.LastTrackTaskID then
    self.LastTrackTaskID = nil
  end
  self.UnlockPOITaskTable[TaskID] = nil
end

function s_BW_POIT_POITask:OnStepStart(TaskType, StepID, TaskID)
  if TaskType ~= _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    return
  end
  local TaskUICfg = self:GetPOITaskUIData(TaskID)
  if not TaskUICfg then
    return
  end
  if not TaskUICfg.POITaskType then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:OnTaskStart Get POITask UIConfig POITaskType is nil, TaskID: %q", TaskID)
    return
  end
  self.POITaskStartDelegate:Broadcast(TaskUICfg.POITaskType, TaskUICfg)
  if TaskUICfg.ShowIcon == nil or TaskUICfg.ShowIcon <= 1 or nil == self.UnlockPOITaskTable[TaskID] then
    return
  end
  local POITaskData = self.TaskInfoSystem:GetTaskDataByType(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TaskID)
  if not POITaskData then
    return
  end
  local CurStepIndex = POITaskData.CurrentStepIndex or 0
  if CurStepIndex > 1 then
    self.UnlockPOITaskTable[TaskID] = TaskUICfg.IconID
    self.POITaskStateChangeDelegate:Broadcast(TaskID)
  end
end

function s_BW_POIT_POITask:RegisterPOIInfoToMapWithActive(TaskID)
  self.CircleRangeTask = nil
  local TaskInfo = self:GetPOITaskUIData(TaskID)
  if not TaskInfo then
    return
  end
  local WorldID = TaskInfo.WorldID
  if not WorldID or WorldID <= 0 then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:RegisterPOIInfoToMapWithActive POITaskInfo WorldID is invalid, TaskID: %q", TaskID)
    return
  end
  local showCircle = nil ~= TaskInfo.NavRange and TaskInfo.NavRange > 0
  local bActive = TaskID == self.ActivePOITaskID
  if bActive then
    if showCircle then
      local addCircle = self:AddCircleRange(TaskID)
      if addCircle then
        self:RemoveMapTag(TaskID)
        self.CircleRangeTask = TaskID
      end
    else
      self:RegisterPOIInfoToMap(TaskInfo)
    end
  else
    self:RegisterPOIInfoToMap(TaskInfo)
    if showCircle then
      if -1 == TaskInfo.NavRangeShowDistance then
        self:AddCircleRange(TaskID)
      else
        self:RemoveCircleRange(TaskID)
      end
    end
    self.CircleRangeTask = nil
  end
  if bActive then
    local CurTrackTaskID = self:GetTrackTaskID()
    if CurTrackTaskID == TaskID then
      local LastTrackTaskID = CurTrackTaskID
      self:RemovePOITaskNavigationPoint(TaskID)
      self.LastTrackTaskID = LastTrackTaskID
    end
  end
end

function s_BW_POIT_POITask:AddCircleRange(TaskID)
  local TaskInfo = self:GetPOITaskUIData(TaskID)
  if not TaskInfo then
    return false
  end
  local TagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.CircleRange
  local TagID = TaskInfo.ID
  if TaskInfo.NavRange ~= nil and TaskInfo.NavRange > 0 then
    local NavPoint = TaskInfo.NavPoint
    if not NavPoint then
      if not TaskInfo.POI_Point then
        return false
      end
      NavPoint = TaskInfo.POI_Point
    end
    local PositionString = _SP.SPUtil.split(NavPoint, ",")
    local NavPointX = tonumber(PositionString[1])
    local NavPointY = tonumber(PositionString[2])
    local NavPointZ = tonumber(PositionString[3])
    if not (NavPointX and NavPointY) or not NavPointZ then
      return false
    end
    local Param = self.MapSystem:GetTagParam()
    Param.SizeX = TaskInfo.NavRange or 0
    Param.SizeY = TaskInfo.NavRange or 0
    Param.LocationX = NavPointX
    Param.LocationY = NavPointY
    Param.LocationZ = NavPointZ
    Param.SubRegionID = TaskInfo.SubregionID or nil
    Param.ExtraTipsType = TaskInfo.ExtraMapTipsType
    Param.SystemIndex = self.SystemNameIndex
    self.MapSystem:SetTagData(TaskInfo.WorldID, TagType, TagID, Param)
    return true
  end
  return false
end

function s_BW_POIT_POITask:RemoveMapTagAndTrack(TaskInfo, bRemoveMapTrack)
  if not TaskInfo then
    return
  end
  local TrackTaskID = self:GetTrackTaskID()
  if TrackTaskID == TaskInfo.ID then
    self:RemovePOITaskNavigationPoint(TaskInfo.ID)
  end
  if TaskInfo.WorldID then
    bRemoveMapTrack = nil == bRemoveMapTrack and true or bRemoveMapTrack
    self.MapSystem:RemoveTagData(TaskInfo.WorldID, self:GetTaskMapTagType(TaskInfo.ID), TaskInfo.ID, bRemoveMapTrack)
    self.MapSystem:RemoveTagData(TaskInfo.WorldID, _SP.DataManager.DataEnumTypeConfig.MapTagType.CircleRange, TaskInfo.ID)
  else
    _SP.Logger.LogWarn("s_BW_POIT_POITask:RemoveMapTagAndTrack TaskInfo WorldID is nil, TaskID: %q", TaskInfo.ID)
  end
end

function s_BW_POIT_POITask:RemoveMapTag(TaskID)
  if TaskID then
    local TaskInfo = self:GetPOITaskUIData(TaskID)
    if TaskInfo then
      self.MapSystem:RemoveTagData(TaskInfo.WorldID, self:GetTaskMapTagType(TaskInfo.ID), TaskInfo.ID, true)
    end
  end
end

function s_BW_POIT_POITask:RegisterPOIInfoToMap(TaskInfo)
  local POIInfo = TaskInfo
  if not POIInfo then
    return
  end
  if not POIInfo.IconID then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:RegisterPOIInfoToMap POITask UIConfig IconID is nil, TaskID: %s", POIInfo.ID)
    return
  end
  if not POIInfo.POI_Point then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:RegisterPOIInfoToMap POITask UIConfig POI_Point is nil, TaskID: %s", POIInfo.ID)
    return
  end
  local PositionString = _SP.SPUtil.split(POIInfo.POI_Point, ",")
  local X, Y, Z = tonumber(PositionString[1]), tonumber(PositionString[2]), tonumber(PositionString[3])
  if not (X and Y) or not Z then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:RegisterPOIInfoToMap POITask UIConfig Invalid, TaskID: %s", POIInfo.ID)
    return
  end
  local WorldID = TaskInfo.WorldID
  if not WorldID or WorldID <= 0 then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:RegisterPOIInfoToMap TaskInfo WorldID is invalid, TaskID: %q", TaskInfo.ID)
    return
  end
  local PoiIconID = self.UnlockPOITaskTable[POIInfo.ID] or POIInfo.IconID
  local Param = self.MapSystem:GetTagParam()
  Param.LocationX = X
  Param.LocationY = Y
  Param.LocationZ = Z
  Param.IconID = PoiIconID
  Param.SubRegionID = TaskInfo.SubregionID or nil
  Param.ExtraTipsType = TaskInfo.ExtraMapTipsType
  Param.SystemIndex = self.SystemNameIndex
  local MapTagType = self:GetTaskMapTagType(POIInfo.ID)
  if TaskInfo.POITaskType == _SP.DataManager.DataEnumTypeConfig.POITaskType.Hunt then
    self.MapModule:SetTagLockWhitelist(WorldID, MapTagType, POIInfo.ID)
  end
  self.MapSystem:SetTagData(WorldID, MapTagType, POIInfo.ID, Param)
end

function s_BW_POIT_POITask:IsPOITaskTriggered(TaskID)
  if not self.TaskInfoSystem then
    return false
  end
  if nil == TaskID or 0 == TaskID then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:IsPOITaskTriggered Invalid TaskID: %q", TaskID)
    return false
  end
  local POITaskData = self.TaskInfoSystem:GetTaskDataByType(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TaskID)
  if not POITaskData then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:IsPOITaskTriggered Get TaskData Failed, TaskID: %q", TaskID)
    return false
  end
  local CurStepIndex = POITaskData.CurrentStepIndex or 0
  if CurStepIndex > 1 then
    return true
  else
    return false
  end
end

function s_BW_POIT_POITask:GetPoiTaskTriggerInfo(TaskID)
  if nil == TaskID or 0 == TaskID then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:GetPoiTaskTriggerInfo Invalid TaskID: %q", TaskID)
    return false, 0
  end
  local TaskUIData = self:GetPOITaskUIData(TaskID)
  if not TaskUIData then
    return false, 0
  end
  local showIcon = TaskUIData and TaskUIData.ShowIcon or 0
  if showIcon and 1 == showIcon then
    return true, TaskUIData.IconID or 0
  elseif showIcon and showIcon > 0 then
    if self:IsPOITaskTriggered(TaskID) then
      return true, TaskUIData.IconID or 0
    else
      return true, showIcon
    end
  elseif self:IsPOITaskTriggered(TaskID) then
    return true, TaskUIData.IconID or 0
  else
    return false, 0
  end
end

function s_BW_POIT_POITask:GetPOITaskUIData(TaskID)
  TaskID = tonumber(TaskID)
  if not TaskID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetTaskUIConfig(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TaskID)
end

function s_BW_POIT_POITask:GetTaskMapTagType(TaskID)
  local TaskConfig = self.TaskInfoSystem:GetTargetTaskConfig(TaskType_POITask, TaskID)
  if not TaskConfig then
    return DefaultMapTagType
  end
  if not TaskConfig.tag then
    return DefaultMapTagType
  end
  return self:GetMapTagByTaskTag(TaskConfig.tag[1])
end

function s_BW_POIT_POITask:GetMapTagByTaskTag(TaskTag)
  if not TaskTag then
    return DefaultMapTagType
  end
  local TaskTagConfig = self.TaskTagTable[TaskTag]
  return TaskTagConfig and TaskTagConfig.MapTagType or DefaultMapTagType
end

function s_BW_POIT_POITask:Debug_TriggerPOITask(POITaskID)
  self:OnActivePOITask(true, POITaskID)
end

function s_BW_POIT_POITask:Debug_UnTriggerPOITask(POITaskID)
  self:OnActivePOITask(false, POITaskID)
end

function s_BW_POIT_POITask:TrackDataReport_POITaskStateChange(POITaskID, bActive, bReset, bFinish)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  local config = _SP.TrackSystem.Config
  local SubCategory
  if nil ~= bFinish and true == bFinish then
    if self.CurrentActionIDMap[POITaskID] then
      event_data.action_id = self.CurrentActionIDMap[POITaskID]
    else
      return
    end
    event_data.mission_id = POITaskID
    event_data.is_first_play = self:IsPOITaskTriggered(POITaskID) and 1 or 0
    SubCategory = config.SubCategoryType.Play_End
    event_data.result = 0
    event_data.message = 1
    event_data.progress_info = self.CurrentPuzzleProgress.Progress or ""
    event_data.duration = self:GetPOITaskPuzzlePlayDuration(POITaskID)
  elseif bActive then
    if not bReset then
      local POITaskActionID = _SP.TrackSystem:UpdateActionID("POITask_StateChange")
      self.CurrentActionIDMap[POITaskID] = POITaskActionID
      event_data.action_id = POITaskActionID
      event_data.mission_id = POITaskID
      event_data.is_first_play = self:IsPOITaskTriggered(POITaskID) and 1 or 0
      SubCategory = config.SubCategoryType.Play_Start
    else
      if self.CurrentActionIDMap[POITaskID] then
        event_data.action_id = self.CurrentActionIDMap[POITaskID]
      else
        return
      end
      event_data.mission_id = POITaskID
      event_data.progress_info = self:GetPOITaskProgress(POITaskID) or ""
      SubCategory = config.SubCategoryType.Play_Reset
    end
  else
    if self.CurrentActionIDMap[POITaskID] then
      event_data.action_id = self.CurrentActionIDMap[POITaskID]
    else
      return
    end
    event_data.mission_id = POITaskID
    SubCategory = config.SubCategoryType.Play_End
    event_data.result = 1
    event_data.message = 1
    event_data.progress_info = self:GetPOITaskProgress(POITaskID) or ""
    event_data.duration = self:GetPOITaskPuzzlePlayDuration(POITaskID)
  end
  _SP.Logger.Log("[POITaskTrack] Report POITaskID:%s SubCategory:%s result:%s progress_info:%s duration:%s", tostring(POITaskID), tostring(SubCategory), tostring(event_data.result), tostring(event_data.progress_info), tostring(event_data.duration))
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.World_POI_Mission, SubCategory, event_data)
end

function s_BW_POIT_POITask:TrackDataReport_POITaskPuzzleFail(instanceID)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  local config = _SP.TrackSystem.Config
  local POITaskID = self.ActivePOITaskID
  if self.CurrentActionIDMap[POITaskID] then
    event_data.action_id = self.CurrentActionIDMap[POITaskID]
  else
    event_data.action_id = _SP.TrackSystem:GetActionID("POITask_StateChange") or -1
  end
  event_data.mission_id = POITaskID
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.World_POI_Mission, config.SubCategoryType.Play_Reset_Passive, event_data)
end

function s_BW_POIT_POITask:PlayPOITaskPopup(TaskID, bSuccess)
  if not self.TaskInfoSystem then
    return
  end
  local TaskUIData = self:GetPOITaskUIData(TaskID)
  if not TaskUIData then
    return
  end
  local MiddlePopupModule = self:GetOtherSubModule("MiddleUpPopModule")
  if not MiddlePopupModule then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:PlayPOITaskPopup MiddleUpPopModule is nil")
    return
  end
  local TaskPopupType = TaskUIData.TaskPopupType or _SP.DataManager.DataEnumTypeConfig.POITaskPopupType.POI_Normal
  if TaskPopupType == _SP.DataManager.DataEnumTypeConfig.POITaskPopupType.POI_Hunt_Battle or TaskPopupType == _SP.DataManager.DataEnumTypeConfig.POITaskPopupType.POI_Hunt_Investigate or TaskPopupType == _SP.DataManager.DataEnumTypeConfig.POITaskPopupType.POI_Hunt_Search then
    if not bSuccess then
      local ShowData = {TaskID}
      MiddlePopupModule:ShowMiddlePopUp(MiddlePopupModule.SubModuleConfig.UMGType.POIHunt, ShowData)
    end
  else
    local ShowData = {TaskID, 0}
    if bSuccess then
      ShowData = {TaskID, 1}
    end
    MiddlePopupModule:ShowMiddlePopUp(MiddlePopupModule.SubModuleConfig.UMGType.POI, ShowData)
  end
end

function s_BW_POIT_POITask:IsTaskInQuestionMarkState(TaskID)
  local IsTriggered, showIcon = self:GetPoiTaskTriggerInfo(TaskID)
  return showIcon == ShowIcon_QuestionMark
end

function s_BW_POIT_POITask:OnPuzzleStateChange(PuzzleID, State)
  local puzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if not puzzleModule then
    return
  end
  if not self.CurrentPuzzleProgress.PuzzleIstID and self.ActivePOITaskID then
    self.CurrentPuzzleProgress.PuzzleIstID = self:_GetPOITaskPuzzleID(self.ActivePOITaskID)
  end
  if self.CurrentPuzzleProgress.PuzzleIstID == PuzzleID and puzzleModule.SubModuleConfig.PuzzleState.Finishing == State then
    local puzzInsID = PuzzleID * 10000
    local progress = puzzleModule:GetPuzzleProgressByInstanceID(puzzInsID)
    self.CurrentPuzzleProgress.Progress = progress
    _SP.Logger.Log("[POITaskTrack] OnPuzzleStateChange Finishing PuzzleID:%s Progress:%s", tostring(PuzzleID), tostring(progress))
  end
end

function s_BW_POIT_POITask:InitActivatePOITask()
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if not WorldRegionModule or not self.TaskInfoSystem then
    _SP.Logger.LogWarn("s_BW_POIT_POITask:InitActivatePOITask WorldRegionModule or TaskInfoSystem is nil")
    return
  end
  local CurWorldID = WorldRegionModule:GetCurrentWorldID()
  local TaskIDList = self.TaskInfoSystem:GetUnFinishedTaskIDList(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest) or {}
  for _, TaskID in ipairs(TaskIDList) do
    local TaskUIConfig = self:GetPOITaskUIData(TaskID)
    if TaskUIConfig and TaskUIConfig.EnterWorldActivateTask and (TaskUIConfig.WorldID == CurWorldID and 1 == TaskUIConfig.EnterWorldActivateTask or TaskUIConfig.EnterWorldActivateTask == CurWorldID) then
      self:AddPOITaskToStack(TaskID)
      break
    end
  end
end

return s_BW_POIT_POITask

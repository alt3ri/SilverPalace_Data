local s_Common_TaskPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TrackSystemConfig = _SP.TrackSystem.Config

function s_Common_TaskPanel:OnConstruct(WaitingList)
  self.TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if not self.TaskModule then
    _SP.Logger.LogWarn("s_Common_TaskPanel:OnConstruct:GameTaskSystem is nil")
    return
  end
  self.TaskInfoSystem = self.TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if not self.TaskInfoSystem then
    _SP.Logger.LogWarn("s_Common_TaskPanel:OnConstruct:TaskInfoSystem is nil")
    return
  end
  self.InstanceConflictModule = self:GetOtherSubModule("InstanceConflict")
  self.CurTaskType = 0
  self.TaskGroup = {}
  self.levelActionIDList = {}
  self.PlayerChoose = false
  self.AudioIdTab = {14204}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  self.JumpTaskInfo = nil
end

function s_Common_TaskPanel:OnInitialize(waitingList)
  self:InitializeIconLoader()
  self.TaskNavModule = self:GetOtherSubModule("TaskNavModule")
  self.TaskNavSystem = self.TaskNavModule:GetSubModuleSystem("TaskNavSystem")
  if self.TaskNavModule then
    self.OnTrackTaskIDChangeHandle = self.TaskNavModule:RegisterOnTrackTaskChange(self, self.OnTrackTaskChange)
  end
  self:InitTaskGroup()
end

function s_Common_TaskPanel:OnUnInitialize()
  self.CurTaskType = 0
  self.TaskGroup = {}
  if self.OnTrackTaskIDChangeHandle then
    self.TaskNavModule:UnRegisterOnTrackTaskChange(self.OnTrackTaskIDChangeHandle)
    self.OnTrackTaskIDChangeHandle = nil
  end
end

function s_Common_TaskPanel:GetShowTaskType()
  return self.CurTaskType
end

function s_Common_TaskPanel:GetCurShowTaskGroup()
  if 0 == self.CurTaskType then
    return self.TaskGroup
  else
    local TempGroup = {}
    TempGroup[self.CurTaskType] = self.TaskGroup[self.CurTaskType]
    return TempGroup
  end
  return {}
end

function s_Common_TaskPanel:InitTaskGroup()
  self.TaskGroup = {}
  local TaskIDList = self.TaskInfoSystem:GetUnFinishedTaskIDList(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain) or {}
  local DisplayTaskIDList = {}
  for _, TaskID in pairs(TaskIDList) do
    if self:IsShowTask(TaskID) then
      DisplayTaskIDList[#DisplayTaskIDList + 1] = TaskID
    end
  end
  for _, TaskID in pairs(DisplayTaskIDList) do
    local TaskUIConfig = self:GetTargetTaskUIConfig(TaskID)
    if TaskUIConfig and TaskUIConfig.task_type then
      local TaskType = TaskUIConfig.task_type
      if not self.TaskGroup[TaskType] then
        self.TaskGroup[TaskType] = {}
      end
      local SetID = TaskUIConfig.task_setid or 0
      if not self.TaskGroup[TaskType][SetID] then
        self.TaskGroup[TaskType][SetID] = {}
      end
      table.insert(self.TaskGroup[TaskType][SetID], TaskID)
    end
  end
  local TaskGroup_POI = self:GetTaskGroup_POI()
  if TaskGroup_POI and _SP.SPUtil.CountTableNum(TaskGroup_POI) > 0 then
    self.TaskGroup[_SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask] = TaskGroup_POI
  end
  for TaskType, TaskSetMap in pairs(self.TaskGroup) do
    for SetID, TaskIDList in pairs(TaskSetMap) do
      table.sort(TaskIDList, function(a, b)
        return a < b
      end)
    end
  end
end

function s_Common_TaskPanel:GetTaskObject(TaskType, TaskID)
  if TaskType and TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    return self:GetTaskObject_POI(TaskID)
  else
    return self.TaskInfoSystem:GetTargetTaskLuaObject(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, TaskID)
  end
end

function s_Common_TaskPanel:GetTaskListFromSetID(SetID, TaskType)
  local TaskList = {}
  if self.TaskGroup[TaskType] and self.TaskGroup[TaskType][SetID] then
    TaskList = self.TaskGroup[TaskType][SetID] or {}
  end
  return TaskList
end

function s_Common_TaskPanel:SetMainTaskType(NewType)
  self.CurTaskType = NewType
  local Main_Lua = self.ViewModel:GetWidgetLuaObject("UMG_TaskMain")
  Main_Lua:RefreshTaskList()
end

function s_Common_TaskPanel:IsShowTask(TaskID)
  if not self.TaskModule or not self.TaskNavModule then
    return false
  end
  local TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  if not TaskUIConfig or TaskUIConfig.hide_inpanel then
    return false
  end
  if self.TaskNavModule:IsHuntTask(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, TaskID) then
    return false
  end
  if not self.TaskNavModule:IsTaskInThisMap(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, TaskID) then
    return false
  end
  return true
end

function s_Common_TaskPanel:GetTargetActionUIConfig(ActionID, TaskType)
  local ActionUIConfig
  if TaskType and TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    ActionUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskActionUITable_POI, ActionID)
  else
    if self.TaskNavSystem then
      return self.TaskNavSystem:GetActionDesireUIConfig(ActionID)
    end
    ActionUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskActionsUITable, ActionID)
  end
  return ActionUIConfig
end

function s_Common_TaskPanel:GetTargetTaskSetConfig(TaskSetID)
  local TaskSetConfigType = _SP.DataManager.DBConfig.TableType.C_TaskSetUITable
  local TaskSetConfig = _SP.DataManager:GetTableRowByID(TaskSetConfigType, TaskSetID)
  return TaskSetConfig
end

function s_Common_TaskPanel:GetTargetTaskTypeConfig(TaskType)
  local TaskTypeUIType = _SP.DataManager.DBConfig.TableType.C_TaskTypeUITable
  local TaskTypeConfig = _SP.DataManager:GetTableRowByID(TaskTypeUIType, TaskType)
  return TaskTypeConfig
end

function s_Common_TaskPanel:GetTargetTaskUIConfig(TaskID, TaskType)
  local TaskUIConfig
  if TaskType and TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable_POI, TaskID)
  else
    TaskUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskTaskUITable, TaskID)
  end
  return TaskUIConfig
end

function s_Common_TaskPanel:GetStepTargetInfoListByTaskID(TaskID, TaskType)
  if not self.TaskNavModule then
    return {}
  end
  if TaskType and TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    return self.TaskNavModule:GetStepTargetInfoListByTaskID(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TaskID) or {}
  end
  return self.TaskNavModule:GetStepTargetInfoListByTaskID(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, TaskID) or {}
end

function s_Common_TaskPanel:GetActionListByTaskID(taskId, TaskType)
  if TaskType and TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    return self.TaskNavModule.SubSystems.TaskNavSystem_POI:GetDisplayActionIDListByTaskID(taskId)
  else
    return self.TaskNavModule.SubSystems.TaskNavSystem:GetDisplayActionIDListByTaskID(taskId)
  end
  return {}
end

function s_Common_TaskPanel:GetNavDis(ActionID, TaskType)
  local NavigationSubModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavigationSubModule then
    _SP.Logger.LogWarn("s_Common_TaskPanel:GetNavDis:NavigationSubModule is nil")
    return
  end
  local NavSys = NavigationSubModule:GetSubModuleSystem("Navigation")
  if not NavSys then
    return
  end
  local Distance
  local NavType = TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask and _SP.DataManager.DataEnumTypeConfig.NavType.POITask or _SP.DataManager.DataEnumTypeConfig.NavType.Task
  local NavInfo = NavSys:GetNavPointInfo(NavType, ActionID)
  if NavInfo then
    local DistanceCM = NavSys:CalcPointDistanceToPlayer(NavInfo.UIWorldLocation)
    Distance = math.ceil(DistanceCM / 100)
  else
    local ActionUIConfig = self:GetTargetActionUIConfig(ActionID, TaskType)
    if not ActionUIConfig or not ActionUIConfig.nav_point then
      return nil
    end
    local ParamArr = _SP.SPUtil.split(ActionUIConfig.nav_point, ",")
    if nil ~= ParamArr and 3 == #ParamArr then
      local x, y, z = tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3])
      if x and y and z then
        local TargetPosition = _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(x, y, z))
        local DistanceCM = NavSys:CalcPointDistanceToPlayer(TargetPosition)
        Distance = math.ceil(DistanceCM / 100)
      end
    end
  end
  return Distance
end

function s_Common_TaskPanel:GetCurTrackTaskID(TaskType)
  if TaskType and TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    if self.TaskNavModule then
      return self.TaskNavModule:GetCurTrackTaskID_POI()
    end
  elseif self.TaskNavModule then
    return self.TaskNavModule:GetCurTrackTaskID()
  end
  return nil
end

function s_Common_TaskPanel:GetTaskGroup_POI()
  local POITaskModule = self:GetOtherSubModule("POITaskModule")
  if not POITaskModule then
    return nil
  end
  local DisplayTaskIDList = {}
  local CurActivePOITaskID = POITaskModule:GetCurActivePOITaskID()
  if CurActivePOITaskID and CurActivePOITaskID > 0 and self:IsTaskShouldDisplay_POI(CurActivePOITaskID) then
    DisplayTaskIDList[#DisplayTaskIDList + 1] = CurActivePOITaskID
  end
  local TaskGroup = {}
  for _, TaskID in pairs(DisplayTaskIDList) do
    local TaskUIConfig = self:GetTargetTaskUIConfig(TaskID, _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask)
    if TaskUIConfig then
      local SetID = TaskUIConfig.task_setid or 0
      if not TaskGroup[SetID] then
        TaskGroup[SetID] = {}
      end
      table.insert(TaskGroup[SetID], TaskID)
    end
  end
  return TaskGroup
end

function s_Common_TaskPanel:GetTaskObject_POI(TaskID)
  if self.TaskInfoSystem then
    local TaskMap = self.TaskInfoSystem.AllTask[_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest]
    if TaskMap then
      return TaskMap[TaskID]
    end
  end
  return nil
end

function s_Common_TaskPanel:IsTaskShouldDisplay_POI(TaskID)
  if not self.TaskNavModule then
    return false
  end
  return self.TaskNavModule:IsStepTargetExistByTaskID(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TaskID)
end

function s_Common_TaskPanel:SetCurTrackTask(TaskType, TaskID)
  if self.TaskNavModule then
    local bPOITask_UI = TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask
    local sourceType = bPOITask_UI and _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest or _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
    if TaskID then
      self:TrackDataReport_Task(TrackSystemConfig.SubCategoryType.Mission_Click_Track, sourceType, TaskID)
      self:TrackDataReport_Task(TrackSystemConfig.SubCategoryType.Mission_Click_Track_Success, sourceType, TaskID)
    else
      self:TrackDataReport_Task(TrackSystemConfig.SubCategoryType.Mission_Click_Stop_Track, sourceType, bPOITask_UI and self.TaskNavModule:GetCurTrackTaskID_POI() or self.TaskNavModule:GetCurTrackTaskID())
    end
    if bPOITask_UI then
      self.TaskNavModule:SetCurTrackTask_POI(TaskID)
    else
      self.TaskNavModule:SetCurTrackTask(TaskID)
    end
  end
end

function s_Common_TaskPanel:GetFirstActionID(TaskType, TaskID)
  local TargetInfoList = self:GetStepTargetInfoListByTaskID(TaskID, TaskType)
  if not TargetInfoList or not TargetInfoList[1] then
    return nil
  end
  return TargetInfoList[1].DisplayActionID
end

function s_Common_TaskPanel:IsActionFinished(ActionID, TaskType)
  if TaskType and TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    return self.TaskNavModule:IsActionFinished_POI(ActionID)
  else
    return self.TaskNavModule:IsActionFinished(ActionID)
  end
end

function s_Common_TaskPanel:SetJumpTaskInfo(JumpTaskInfo)
  if not JumpTaskInfo then
    return
  end
  self.JumpTaskInfo = {}
  self.JumpTaskInfo.TaskType = JumpTaskInfo.TaskType
  self.JumpTaskInfo.TaskIDList = JumpTaskInfo.TaskIDList or {}
  self.JumpTaskInfo.ToastTransID = JumpTaskInfo.ToastTransID or 1030000304
end

function s_Common_TaskPanel:GetJumpTaskInfo()
  return self.JumpTaskInfo
end

function s_Common_TaskPanel:TrackDataReport_Task(SubCategoryType, TaskType, TaskID)
  local TaskActionID = _SP.TrackSystem:UpdateActionID("Task_Navigation")
  local track_event = {}
  track_event.action_id = TaskActionID
  track_event.mission_id = tostring(TaskID)
  if TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.MainTask then
    track_event.mission_type = 1
  else
    track_event.mission_type = 2
  end
  _SP.TrackSystem:ActiveFunctionalTrack(TrackSystemConfig.Event_ID.Click, TrackSystemConfig.CategoryType.Mission, SubCategoryType, track_event)
end

function s_Common_TaskPanel:IsTimeLimit(TaskID)
  if not self.TaskNavModule then
    return false
  end
  local TaskTODInfo = self.TaskNavModule:GetTaskTODInfo(TaskID)
  if not TaskTODInfo then
    return false
  end
  return string.len(TaskTODInfo.StartTime) > 0 and string.len(TaskTODInfo.EndTime) > 0, TaskTODInfo.StartTime, TaskTODInfo.EndTime
end

function s_Common_TaskPanel:GetUnlockFeatureIDList(TaskType, TaskID)
  local OutList = {}
  if TaskType == _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask then
    return OutList
  end
  local TaskUIConfig = self:GetTargetTaskUIConfig(TaskID, TaskType)
  if not TaskUIConfig then
    return OutList
  end
  for k, v in pairs(TaskUIConfig.UnlockFeatureIDList or {}) do
    OutList[#OutList + 1] = tonumber(v)
  end
  return OutList
end

function s_Common_TaskPanel:GetFeatureNameIDByFeatureID(FeatureID)
  local FeatureInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable, FeatureID)
  if not FeatureInfo then
    return
  end
  return FeatureInfo.FeatureName
end

function s_Common_TaskPanel:InitializeIconLoader()
  self.IconLoader = _SP.UIManager:CreateIconLoader("TaskPanel")
end

function s_Common_TaskPanel:UnInitializeIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function s_Common_TaskPanel:LoadIcon(IconPath, LuaObject, Callback, ...)
  self.IconLoader:LoadIcon(IconPath, LuaObject, Callback, ...)
end

function s_Common_TaskPanel:LoadIconList(IconPathList, LuaObject, Callback, ...)
  self.IconLoader:LoadIconList(IconPathList, LuaObject, Callback, ...)
end

function s_Common_TaskPanel:GetSubregionName(SubRegionID)
  if not SubRegionID or not self.WorldRegion then
    return ""
  end
  local RegionID = self.WorldRegion:GetRegionID(SubRegionID)
  local WorldID = self.WorldRegion:GetZoneID(SubRegionID)
  local SubRegionCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, SubRegionID)
  local RegionCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RegionData, RegionID)
  local ZoneCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ZoneData, WorldID)
  if SubRegionCfg and RegionCfg and ZoneCfg then
    local PositionStr = table.concat({
      "<Address ",
      ZoneCfg.NameID,
      "|",
      RegionCfg.NameID,
      "|",
      SubRegionCfg.NameID,
      "></Address>"
    })
    PositionStr = _SP.RichTextUtil.TryRichTextConversation(PositionStr)
    return PositionStr
  end
  return ""
end

function s_Common_TaskPanel:IsTaskNpcOccupied(TaskType, TaskID)
  local TaskObject = self:GetTaskObject(TaskType, TaskID)
  if not TaskObject or not self.InstanceConflictModule then
    return false
  end
  if TaskObject.TaskID == nil then
    return false
  end
  local CharacterInstanceID = self.TaskModule:MakeInstanceIDByTask(TaskObject.TaskID, TaskObject.TaskType, TaskObject.CurrentStepIndex)
  return self.InstanceConflictModule:CheckOccupiedByInstanceID(CharacterInstanceID)
end

function s_Common_TaskPanel:OnTrackTaskChange(TaskID, PrevTaskID)
  if TaskID and self:IsTaskTrackToLoad(TaskID) then
    self.ParentSubModule:TryExitToHUD()
  else
    local Main_Lua = self.ViewModel:GetWidgetLuaObject("UMG_TaskMain")
    if Main_Lua then
      Main_Lua:TryUpdateNoTrackTaskView(TaskID, PrevTaskID)
    end
  end
end

function s_Common_TaskPanel:IsTaskTrackToLoad(TaskID)
  if not TaskID then
    return false
  end
  if not self.TaskInfoSystem then
    return false
  end
  local TaskUIConfig = self.TaskInfoSystem:GetTargetTaskUIConfig(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, TaskID)
  return TaskUIConfig and 1 == TaskUIConfig.TrackToLoad
end

function s_Common_TaskPanel:CanSwitchTrackTask()
  if self.TaskNavModule then
    return self.TaskNavModule:CanSwitchTrackTask()
  end
  return false
end

return s_Common_TaskPanel

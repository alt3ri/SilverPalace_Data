local s_CSM_TN_TaskNavSystem_Hunt = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TaskInfoSystemRegisterInfoMap = {
  MultiCastDelegate_OnTaskDestroy = "OnTaskDestroy",
  MultiCastDelegate_OnStepStart = "OnStepStart",
  MultiCastDelegate_OnStepFinished = "OnStepFinished",
  MultiCastDelegate_OnStepFailed = "OnStepFailed",
  MultiCastDelegate_OnActionFinished = "OnActionFinished"
}

function s_CSM_TN_TaskNavSystem_Hunt:OnConstruct(waitingList)
  self.TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if self.TaskModule then
    self.TaskInfoSystem = self.TaskModule:GetSubModuleSystem("TaskInfoSystem")
  end
  self.CurTrackTaskInfo = nil
  self.CurTrackActionMap = {}
  self.CurNavActionMap = {}
  self.CurTaskActionMap = {}
  self.NavType = _SP.DataManager.DataEnumTypeConfig.NavType.HuntTask
  self.MapTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType.HuntTask
  self.NavPointInfoMap = {}
  self.RegisterHandleMap_TaskInfoSystem = {}
  self.HuntTaskMap = {}
  self.ActionIDToTaskInfoMap = {}
  self.DefaultHuntMapIconID = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_HuntConstConfigTable, "DefaultHuntMapIconID") or 14
  self.DefaultHuntTrackDistance = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_HuntConstConfigTable, "DefaultHuntTrackDistance") or 30
  self.RangeCheckActionList = {}
  self.RangeCheckIndex = 0
  self.bRangeCheckListDirty = true
  self:InitHuntTaskMap()
end

function s_CSM_TN_TaskNavSystem_Hunt:OnInitialize(waitingList)
  self.NavigationModule = self:GetOtherSubModule("NavigationSubModule")
  if self.NavigationModule then
    self.NavigationSystem = self.NavigationModule:GetSubModuleSystem("Navigation")
  end
  local NavigationTrackModule = self:GetOtherSubModule("NavigationTrackModule")
  if NavigationTrackModule then
    self.NavigationUISystem = NavigationTrackModule:GetSubModuleSystem("NavigationUISystem")
  end
  local MapSubModule = self:GetOtherSubModule("MapSubModule")
  if MapSubModule then
    self.MapSystem = MapSubModule:GetSubModuleSystem("Map")
  end
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  if self.TaskInfoSystem then
    for RegisterName, FunctionName in pairs(TaskInfoSystemRegisterInfoMap) do
      if self.TaskInfoSystem[RegisterName] and type(self[FunctionName]) == "function" then
        self.RegisterHandleMap_TaskInfoSystem[RegisterName] = self.TaskInfoSystem[RegisterName]:Register(self, self[FunctionName])
      elseif not self.TaskInfoSystem[RegisterName] then
        _SP.Logger.LogWarn("TaskInfoSystem has no Register %s ", RegisterName)
      elseif type(self[FunctionName]) ~= "function" then
        _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_Hunt has no Function %s ", FunctionName)
      end
    end
  end
end

function s_CSM_TN_TaskNavSystem_Hunt:OnUnInitialize()
  if self.TaskInfoSystem then
    for RegisterName, Handle in pairs(self.RegisterHandleMap_TaskInfoSystem) do
      self.TaskInfoSystem[RegisterName]:UnRegister(Handle)
    end
    self.RegisterHandleMap_TaskInfoSystem = {}
  end
end

function s_CSM_TN_TaskNavSystem_Hunt:OnActive()
  self:InitHuntTaskShowOnMap()
end

function s_CSM_TN_TaskNavSystem_Hunt:OnCoreTick(DeltaTime)
  self:UpdatePlayerInRangeCheck()
end

local RANGE_CHECK_NUM_PER_TICK = 1

function s_CSM_TN_TaskNavSystem_Hunt:UpdatePlayerInRangeCheck()
  self:RefreshRangeCheckList()
  local ActionCount = #self.RangeCheckActionList
  if 0 == ActionCount then
    return
  end
  local CheckedNum = 0
  while ActionCount > CheckedNum and CheckedNum < RANGE_CHECK_NUM_PER_TICK do
    self.RangeCheckIndex = self.RangeCheckIndex % ActionCount + 1
    local ActionID = self.RangeCheckActionList[self.RangeCheckIndex]
    if nil ~= ActionID and self.CurTrackActionMap[ActionID] then
      self:RefreshNavPointByRange(ActionID)
    end
    CheckedNum = CheckedNum + 1
  end
end

function s_CSM_TN_TaskNavSystem_Hunt:RefreshRangeCheckList()
  if self.bRangeCheckListDirty ~= true then
    return
  end
  self.bRangeCheckListDirty = false
  self.RangeCheckIndex = 0
  local ActionList = self.RangeCheckActionList
  local ActionCount = 0
  for ActionID, _ in pairs(self.CurTrackActionMap) do
    ActionCount = ActionCount + 1
    ActionList[ActionCount] = ActionID
  end
  for i = ActionCount + 1, #ActionList do
    ActionList[i] = nil
  end
end

function s_CSM_TN_TaskNavSystem_Hunt:RefreshNavPointByRange(ActionID)
  if self:IsPlayerInRangeByActionID(ActionID) then
    if not self.CurNavActionMap[ActionID] then
      local TaskInfo = self.ActionIDToTaskInfoMap[ActionID]
      if TaskInfo then
        self:AddNavPointByActionID(TaskInfo.TaskType, ActionID)
      end
    end
  elseif self.CurNavActionMap[ActionID] then
    self:RemoveNavPointByActionID(ActionID)
  end
end

function s_CSM_TN_TaskNavSystem_Hunt:MarkRangeCheckListDirty()
  self.bRangeCheckListDirty = true
end

function s_CSM_TN_TaskNavSystem_Hunt:InitHuntTaskMap()
  self.HuntTaskMap = {}
  local HuntTaskMap = {}
  local P_HuntNodeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HuntNodeTable)
  if P_HuntNodeTable then
    for _, Config in pairs(P_HuntNodeTable) do
      if Config.TaskType and Config.TaskID then
        if not HuntTaskMap[Config.TaskType] then
          HuntTaskMap[Config.TaskType] = {}
        end
        HuntTaskMap[Config.TaskType][Config.TaskID] = true
      end
    end
  end
  self.HuntTaskMap = HuntTaskMap
end

function s_CSM_TN_TaskNavSystem_Hunt:OnTaskDestroy(TaskType, TaskID, DestroyReason)
  if not self:IsHuntTask(TaskType, TaskID) then
    return
  end
  self:RemoveTaskTrack(TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_Hunt:OnStepStart(TaskType, StepID, TaskID)
  if not self:IsHuntTask(TaskType, TaskID) then
    return
  end
  self:UpdateTaskTrack(TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_Hunt:OnStepFinished(TaskType, StepID, TaskID)
  if not self:IsHuntTask(TaskType, TaskID) then
    return
  end
  self:RemoveTaskTrack(TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_Hunt:OnStepFailed(TaskType, StepID, TaskID)
  if not self:IsHuntTask(TaskType, TaskID) then
    return
  end
  self:RemoveTaskTrack(TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_Hunt:OnActionFinished(TaskType, ActionID, StepID, TaskID)
  if not self:IsHuntTask(TaskType, TaskID) then
    return
  end
  self:RemoveTrackAction(ActionID)
end

function s_CSM_TN_TaskNavSystem_Hunt:GetNavPointInfo(TaskType, ActionID)
  if not self.TaskInfoSystem or not self.WorldRegionModule then
    return nil
  end
  local ActionConfig = self.TaskInfoSystem:GetTargetActionConfig(TaskType, ActionID)
  local ActionUIConfig = self.TaskInfoSystem:GetTargetActionUIConfig(TaskType, ActionID)
  if not (ActionUIConfig and ActionUIConfig) or not ActionUIConfig.nav_point then
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Hunt:GetNavPointInfo Failed - TaskType: %s, ActionID: %s", tostring(TaskType), tostring(ActionID))
    return nil
  end
  local ParamArr = _SP.SPUtil.split(ActionUIConfig.nav_point, ",")
  if nil == ParamArr or 3 ~= #ParamArr then
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_Hunt:GetNavPointInfo Invalid nav_point - TaskType: %s, ActionID: %s", tostring(TaskType), tostring(ActionID))
    return nil
  end
  local x, y, z = tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3])
  if not (x and y) or not z then
    _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_Hunt:GetNavPointInfo Invalid nav_point - TaskType: %s, ActionID: %s", tostring(TaskType), tostring(ActionID))
    return
  end
  local NavPointInfo = {
    WorldID = ActionConfig.WorldID or self.WorldRegionModule:GetCurrentWorldID(),
    LocationX = x,
    LocationY = y,
    LocationZ = z,
    MapIconID = ActionUIConfig.IconID or self.DefaultHuntMapIconID,
    ObjectSystemType = ActionUIConfig.ObjectSystemType,
    NavNPCID = ActionUIConfig.NavNPCID,
    NavNPCDistance = ActionUIConfig.NavNPCDistance
  }
  NavPointInfo.IconPath = self:GetMapIconPath(NavPointInfo.MapIconID)
  local TrackDistance = ActionUIConfig.TrackDistance or self.DefaultHuntTrackDistance
  NavPointInfo.TrackDistanceSqr = 0
  if TrackDistance then
    TrackDistance = TrackDistance * 100
    NavPointInfo.TrackDistanceSqr = TrackDistance * TrackDistance
  end
  return NavPointInfo
end

function s_CSM_TN_TaskNavSystem_Hunt:AddNavPointByActionID(TaskType, ActionID)
  local NavPointInfo = self.NavPointInfoMap[ActionID]
  if not NavPointInfo then
    NavPointInfo = self:GetNavPointInfo(TaskType, ActionID)
    self.NavPointInfoMap[ActionID] = NavPointInfo
  end
  if not NavPointInfo or not self.NavigationSystem then
    return
  end
  if not self:IsPlayerInRangeByActionID(ActionID) then
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Hunt:AddNavPointByActionID Failed - TaskType: %s, ActionID: %s, Player not in range", tostring(TaskType), tostring(ActionID))
    return
  end
  local NavParam = self.NavigationSystem:GetNavParam()
  NavParam.WorldID = NavPointInfo.WorldID
  NavParam.LocationX = NavPointInfo.LocationX
  NavParam.LocationY = NavPointInfo.LocationY
  NavParam.LocationZ = NavPointInfo.LocationZ
  NavParam.IconPath = NavPointInfo.IconPath
  NavParam.ObjectSystemType = NavPointInfo.ObjectSystemType
  NavParam.NavNPCID = NavPointInfo.NavNPCID
  NavParam.NavNPCDistance = NavPointInfo.NavNPCDistance
  NavParam.bAutoExitNav = false
  self.NavigationSystem:SetNavigationPoint(self.NavType, ActionID, NavParam)
  self.CurNavActionMap[ActionID] = true
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Hunt:AddNavPointByActionID - TaskType: %s, ActionID: %s", tostring(TaskType), tostring(ActionID))
end

function s_CSM_TN_TaskNavSystem_Hunt:RemoveNavPointByActionID(ActionID)
  if not ActionID or not self.NavigationSystem then
    return
  end
  self.NavigationSystem:RemoveNavigationPoint(self.NavType, ActionID)
  self.CurNavActionMap[ActionID] = nil
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Hunt:RemoveNavPointByActionID - ActionID: %s", tostring(ActionID))
end

function s_CSM_TN_TaskNavSystem_Hunt:AddActionToMap(TaskType, ActionID)
  local NavPointInfo = self.NavPointInfoMap[ActionID]
  if not NavPointInfo then
    NavPointInfo = self:GetNavPointInfo(TaskType, ActionID)
    self.NavPointInfoMap[ActionID] = NavPointInfo
  end
  if not NavPointInfo then
    return
  end
  if not self.MapSystem then
    return
  end
  local Param = self.MapSystem:GetTagParam()
  Param.LocationX = NavPointInfo.LocationX
  Param.LocationY = NavPointInfo.LocationY
  Param.LocationZ = NavPointInfo.LocationZ
  Param.IconID = NavPointInfo.MapIconID
  Param.ExtraTipsType = _SP.DataManager.DataEnumTypeConfig.TagTipsType.Hunt
  self.MapSystem:SetTagData(NavPointInfo.WorldID, self.MapTagType, ActionID, Param)
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Hunt:AddActionToMap - TaskType: %s, ActionID: %s", tostring(TaskType), tostring(ActionID))
end

function s_CSM_TN_TaskNavSystem_Hunt:RemoveActionFromMap(ActionID)
  if not ActionID or not self.MapSystem then
    return
  end
  local WorldID = self.WorldRegionModule:GetCurrentWorldID()
  self.MapSystem:RemoveTagData(WorldID, self.MapTagType, ActionID, true)
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_Hunt:RemoveActionFromMap - ActionID: %s", tostring(ActionID))
end

function s_CSM_TN_TaskNavSystem_Hunt:GetMapIconPath(MapIconID)
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, MapIconID)
  if Config then
    return Config.TopIconPath
  end
  return nil
end

function s_CSM_TN_TaskNavSystem_Hunt:RemoveTaskTrack(TaskType, TaskID)
  if not TaskType or not TaskID then
    return
  end
  if self.CurTaskActionMap[TaskType] and self.CurTaskActionMap[TaskType][TaskID] then
    for ActionID, _ in pairs(self.CurTaskActionMap[TaskType][TaskID]) do
      self:RemoveActionFromMap(ActionID)
      self:RemoveNavPointByActionID(ActionID)
      self.CurTrackActionMap[ActionID] = nil
      self.NavPointInfoMap[ActionID] = nil
      self.ActionIDToTaskInfoMap[ActionID] = nil
    end
    self:MarkRangeCheckListDirty()
    self.CurTaskActionMap[TaskType][TaskID] = nil
  end
end

function s_CSM_TN_TaskNavSystem_Hunt:RemoveTrackAction(ActionID)
  if self.CurTrackActionMap[ActionID] then
    self:RemoveActionFromMap(ActionID)
    self:RemoveNavPointByActionID(ActionID)
    self.CurTrackActionMap[ActionID] = nil
    self.NavPointInfoMap[ActionID] = nil
    if self.ActionIDToTaskInfoMap[ActionID] then
      local TaskType = self.ActionIDToTaskInfoMap[ActionID].TaskType
      local TaskID = self.ActionIDToTaskInfoMap[ActionID].TaskID
      if self.CurTaskActionMap[TaskType] and self.CurTaskActionMap[TaskType][TaskID] then
        self.CurTaskActionMap[TaskType][TaskID][ActionID] = nil
      end
      self.ActionIDToTaskInfoMap[ActionID] = nil
    end
    self:MarkRangeCheckListDirty()
  end
end

function s_CSM_TN_TaskNavSystem_Hunt:UpdateTaskTrack(TaskType, TaskID)
  self:RemoveTaskTrack(TaskType, TaskID)
  self:MarkRangeCheckListDirty()
  if TaskType and TaskID then
    local CurStepID = self:GetTaskCurStepID(TaskType, TaskID)
    local StepConfig = self:GetStepConfig(TaskType, CurStepID)
    if StepConfig and StepConfig.actions then
      for _, ActionID in pairs(StepConfig.actions) do
        if not self:IsActionFinished(TaskType, ActionID) then
          local NavPointInfo = self:GetNavPointInfo(TaskType, ActionID)
          if NavPointInfo then
            self.NavPointInfoMap[ActionID] = NavPointInfo
            self.CurTrackActionMap[ActionID] = true
            self.ActionIDToTaskInfoMap[ActionID] = {TaskType = TaskType, TaskID = TaskID}
            if not self.CurTaskActionMap[TaskType] then
              self.CurTaskActionMap[TaskType] = {}
            end
            if not self.CurTaskActionMap[TaskType][TaskID] then
              self.CurTaskActionMap[TaskType][TaskID] = {}
            end
            self.CurTaskActionMap[TaskType][TaskID][ActionID] = true
            self:AddActionToMap(TaskType, ActionID)
          end
        end
      end
    end
  end
end

function s_CSM_TN_TaskNavSystem_Hunt:SetCurTrackTask(TaskType, TaskID)
  local bSetEmptyTrack = false
  if not TaskType or not TaskID then
    bSetEmptyTrack = true
    if not self.CurTrackTaskInfo then
      return
    end
  end
  if self:IsTaskTracking(TaskType, TaskID) then
    return
  end
  if bSetEmptyTrack then
    self.CurTrackTaskInfo = nil
  else
    self.CurTrackTaskInfo = {TaskType = TaskType, TaskID = TaskID}
  end
end

function s_CSM_TN_TaskNavSystem_Hunt:GetTaskCurStepID(TaskType, TaskID)
  if not self.TaskModule or not TaskID then
    return nil
  end
  return self.TaskModule:GetTaskCurStepID(TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_Hunt:GetStepConfig(TaskType, StepID)
  if not (self.TaskInfoSystem and StepID) or not TaskType then
    return nil
  end
  return self.TaskInfoSystem:GetTargetStepConfig(TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_Hunt:IsActionFinished(TaskType, ActionID)
  if not self.TaskModule then
    return false
  end
  return self.TaskModule:IsTaskActionFinished(TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_Hunt:GetActionState(TaskType, ActionID)
  if not self.TaskInfoSystem or not ActionID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionState(TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_Hunt:IsTaskTracking(TaskType, TaskID)
  if not self.CurTrackTaskInfo then
    return false
  end
  return self.CurTrackTaskInfo.TaskType == TaskType and self.CurTrackTaskInfo.TaskID == TaskID
end

function s_CSM_TN_TaskNavSystem_Hunt:IsPlayerInRangeByActionID(ActionID)
  if not ActionID or not self.NavigationModule then
    return false
  end
  local NavPointInfo = self.NavPointInfoMap[ActionID]
  if not NavPointInfo then
    return false
  end
  local DistanceSqr = self.NavigationModule:GetTargetDistanceSquareToPlayer(NavPointInfo.LocationX, NavPointInfo.LocationY, NavPointInfo.LocationZ)
  return DistanceSqr <= NavPointInfo.TrackDistanceSqr
end

function s_CSM_TN_TaskNavSystem_Hunt:IsHuntTask(TaskType, TaskID)
  if not self.HuntTaskMap[TaskType] then
    return false
  end
  return self.HuntTaskMap[TaskType][TaskID] ~= nil
end

function s_CSM_TN_TaskNavSystem_Hunt:GetCurTrackingTask()
  if self.CurTrackTaskInfo then
    return self.CurTrackTaskInfo.TaskType, self.CurTrackTaskInfo.TaskID
  end
  return nil, nil
end

function s_CSM_TN_TaskNavSystem_Hunt:SetCurTrackTaskByActionID(ActionID)
  if not ActionID then
    self:SetCurTrackTask()
  else
    local TaskInfo = self.ActionIDToTaskInfoMap[ActionID]
    if TaskInfo then
      self:SetCurTrackTask(TaskInfo.TaskType, TaskInfo.TaskID)
    end
  end
end

function s_CSM_TN_TaskNavSystem_Hunt:GetTaskByActionID(ActionID)
  if not ActionID then
    return nil, nil
  end
  local TaskInfo = self.ActionIDToTaskInfoMap[ActionID]
  if TaskInfo then
    return TaskInfo.TaskType, TaskInfo.TaskID
  end
  return nil, nil
end

function s_CSM_TN_TaskNavSystem_Hunt:GetCurTrackTagID()
  for ActionID, _ in pairs(self.CurTrackActionMap) do
    return ActionID
  end
  return nil
end

function s_CSM_TN_TaskNavSystem_Hunt:GetCurTrackTagLocation()
  local ActionID = self:GetCurTrackTagID()
  if not ActionID then
    return 0, 0, 0
  end
  local NavPointInfo = self.NavPointInfoMap[ActionID]
  if not NavPointInfo then
    return 0, 0, 0
  end
  return NavPointInfo.LocationX, NavPointInfo.LocationY, NavPointInfo.LocationZ
end

function s_CSM_TN_TaskNavSystem_Hunt:GetTagLocation_Hunt(ActionID)
  if not ActionID then
    return 0, 0, 0
  end
  local NavPointInfo = self.NavPointInfoMap[ActionID]
  if not NavPointInfo then
    return 0, 0, 0
  end
  return NavPointInfo.LocationX, NavPointInfo.LocationY, NavPointInfo.LocationZ
end

function s_CSM_TN_TaskNavSystem_Hunt:IsTaskFinished(TaskType, TaskID)
  if not self.TaskModule or not TaskID then
    return false
  end
  return self.TaskModule:IsTaskFinished(TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_Hunt:IsActionInThisMap(TaskType, ActionID)
  if not (self.TaskInfoSystem and ActionID) or not TaskType then
    return false
  end
  local ActionConfig = self.TaskInfoSystem:GetTargetActionConfig(TaskType, ActionID)
  if not ActionConfig or not ActionConfig.MapID then
    return false
  end
  local WorldID = ActionConfig.MapID
  if 0 == WorldID then
    return true
  end
  if not self.WorldRegionModule then
    return false
  end
  local CurWorldID = self.WorldRegionModule:GetCurrentWorldID()
  if CurWorldID == WorldID then
    return true
  end
  return self.WorldRegionModule:IsWorldBelongSame(CurWorldID, WorldID)
end

function s_CSM_TN_TaskNavSystem_Hunt:GetTagIDListByTaskID(TaskType, TaskID)
  if not TaskType or not TaskID then
    return {}
  end
  if not self:IsTaskInThisMap(TaskType, TaskID) then
    return {}
  end
  local TagIDList = {}
  local CurStepID = self:GetTaskCurStepID(TaskType, TaskID)
  local StepConfig = self:GetStepConfig(TaskType, CurStepID)
  if StepConfig and StepConfig.actions then
    for _, ActionID in pairs(StepConfig.actions) do
      local NavPointInfo = self:GetNavPointInfo(TaskType, ActionID)
      if NavPointInfo then
        TagIDList[#TagIDList + 1] = ActionID
      end
    end
  end
  return TagIDList
end

function s_CSM_TN_TaskNavSystem_Hunt:IsTaskInThisMap(TaskType, TaskID)
  local CurrentStepID = self:GetTaskCurStepID(TaskType, TaskID)
  local StepConfig = self:GetStepConfig(TaskType, CurrentStepID)
  if not StepConfig or not StepConfig.actions then
    return false
  end
  for _, ActionID in pairs(StepConfig.actions) do
    if self:IsActionInThisMap(TaskType, ActionID) then
      return true
    end
  end
  return false
end

function s_CSM_TN_TaskNavSystem_Hunt:GetCurMapUnFinishedTaskIDMap()
  if not self.TaskInfoSystem then
    return {}
  end
  local TaskIDMap = {}
  for TaskType, _ in pairs(_SP.DataManager.DataEnumTypeConfig.EGameTaskType) do
    local HuntTaskList = {}
    local TaskIDList = self.TaskInfoSystem:GetUnFinishedTaskIDList(TaskType)
    for _, TaskID in ipairs(TaskIDList) do
      if self:IsHuntTask(TaskType, TaskID) and self:IsTaskInThisMap(TaskType, TaskID) then
        HuntTaskList[#HuntTaskList + 1] = TaskID
      end
    end
    TaskIDMap[TaskType] = HuntTaskList
  end
  return TaskIDMap
end

function s_CSM_TN_TaskNavSystem_Hunt:InitHuntTaskShowOnMap()
  local TaskIDMap = self:GetCurMapUnFinishedTaskIDMap()
  for TaskType, TaskIDList in pairs(TaskIDMap) do
    for _, TaskID in ipairs(TaskIDList) do
      self:UpdateTaskTrack(TaskType, TaskID)
    end
  end
end

return s_CSM_TN_TaskNavSystem_Hunt

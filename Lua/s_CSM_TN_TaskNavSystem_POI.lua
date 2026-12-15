local s_CSM_TN_TaskNavSystem_POI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_TN_TaskNavSystem_POI:OnConstruct(waitingList)
  self.TaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest
  self.CurTrackTaskID = nil
  self.CurTrackActionMap = {}
  self.TaskState = self.SubModuleConfig.TaskState
  self.StepState = self.SubModuleConfig.StepState
  self.ActionState = self.SubModuleConfig.ActionState
  self.OnTrackTaskChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTaskReceived = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnTaskStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActionStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TaskModule = self:GetOtherSubModule("GameTaskSystem")
  if self.TaskModule then
    self.TaskInfoSystem = self.TaskModule:GetSubModuleSystem("TaskInfoSystem")
  end
  self.RegisterHandleMap_TaskInfoSystem = {}
end

local TaskInfoSystemRegisterInfoMap = {
  MultiCastDelegate_OnTaskSuccess = "OnTaskSuccess_Base",
  MultiCastDelegate_OnTaskFailed = "OnTaskFailed_Base",
  MultiCastDelegate_OnStepStart = "OnStepStart_Base",
  MultiCastDelegate_OnStepFinished = "OnStepFinished_Base",
  MultiCastDelegate_OnStepFailed = "OnStepFailed_Base",
  MultiCastDelegate_OnActionFinished = "OnActionFinished_Base"
}

function s_CSM_TN_TaskNavSystem_POI:OnInitialize(waitingList)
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
        _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_POI has no Function %s ", FunctionName)
      end
    end
  end
  self.POITaskModule = self:GetOtherSubModule("POITaskModule")
  if self.POITaskModule then
    self.OnPOITaskStateChangeHandle = self.POITaskModule:RegisterPOITaskActiveDelegate(self, self.OnPOITaskStateChange)
  end
end

function s_CSM_TN_TaskNavSystem_POI:OnUnInitialize()
  if self.OnPOITaskStateChangeHandle then
    self.POITaskModule:UnRegisterPOITaskActiveDelegate(self.OnPOITaskStateChangeHandle)
    self.OnPOITaskStateChangeHandle = nil
  end
  if self.TaskInfoSystem then
    for RegisterName, Handle in pairs(self.RegisterHandleMap_TaskInfoSystem) do
      self.TaskInfoSystem[RegisterName]:UnRegister(Handle)
    end
    self.RegisterHandleMap_TaskInfoSystem = {}
  end
end

function s_CSM_TN_TaskNavSystem_POI:SetCurTrackTask(TaskID)
  if TaskID and self:IsTaskFinished(TaskID) then
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem_POI:SetCurTrackTask - task is already completed, cannot track", TaskID)
    return
  end
  if self.CurTrackTaskID ~= TaskID then
    if self.CurTrackTaskID then
      self:PlayAudioOnTaskEndNav(self.CurTrackTaskID, self.SubModuleConfig.AudioEndReason.SwitchTrackTask)
    end
    self.CurTrackTaskID = TaskID
    self:UpdateNavPoint()
    self.OnTrackTaskChange:Broadcast(TaskID)
    if TaskID then
      self:PlayAudioOnTaskStartNav(TaskID)
    end
    _SP.Logger.Log("s_CSM_TN_TaskNavSystem_POI:SetCurTrackTask TaskID %s", tostring(TaskID))
  elseif self.CurTrackTaskID == TaskID and self.CurTrackTaskID then
    self:PlayPointsAnimation()
  end
end

function s_CSM_TN_TaskNavSystem_POI:TrySetCurTrackTask(TaskID)
  self:SetCurTrackTask(TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:OnTaskSuccess(TaskID)
  self.OnTaskStateChange:Broadcast(TaskID, self.TaskState.Success)
end

function s_CSM_TN_TaskNavSystem_POI:OnTaskFailed(TaskID)
  if self:ShouldDisplayTaskFailed(TaskID) then
    self.OnTaskStateChange:Broadcast(TaskID, self.TaskState.Failed)
    local TaskUIConfig = self:GetTaskUIConfig(TaskID)
    if TaskUIConfig and 1 == TaskUIConfig.ShowFailedUI then
      local MiddlePopupModule = self:GetOtherSubModule("MiddleUpPopModule")
      if MiddlePopupModule then
        local ShowData = {TaskID, 2}
        MiddlePopupModule:ShowMiddlePopUp(MiddlePopupModule.SubModuleConfig.UMGType.POI, ShowData)
      end
    end
  end
end

function s_CSM_TN_TaskNavSystem_POI:OnTaskDestroy(TaskID, DestroyReason)
  if self.CurTrackTaskID == TaskID then
    self:SetCurTrackTask(nil)
  end
end

function s_CSM_TN_TaskNavSystem_POI:OnStepStart(StepID, ParentTaskID)
  if ParentTaskID ~= self.CurTrackTaskID then
    return
  end
  self:UpdateNavPoint()
  self:PlayAudioOnStepStartNav(StepID)
  if self:IsStepShouldDisplay(StepID) then
    self.OnStepStateChange:Broadcast(ParentTaskID, StepID, self.StepState.Start)
  end
end

function s_CSM_TN_TaskNavSystem_POI:OnStepFinished(StepID, ParentTaskID)
  if ParentTaskID ~= self.CurTrackTaskID then
    return
  end
  self:RemoveCurNavPoint()
  self:PlayAudioOnStepEndNav(StepID, self.SubModuleConfig.AudioEndReason.StepFinished)
end

function s_CSM_TN_TaskNavSystem_POI:OnStepFailed(StepID, ParentTaskID)
  if ParentTaskID ~= self.CurTrackTaskID then
    return
  end
  self:RemoveCurNavPoint()
  self:PlayAudioOnStepEndNav(StepID, self.SubModuleConfig.AudioEndReason.StepFailed)
end

function s_CSM_TN_TaskNavSystem_POI:OnActionFinished(ActionID, StepID, TaskID)
  if TaskID ~= self.CurTrackTaskID then
    return
  end
  self:RemoveNavPointByActionID(ActionID)
  self.OnActionStateChange:Broadcast(TaskID, ActionID, self.ActionState.Finished)
end

function s_CSM_TN_TaskNavSystem_POI:OnPOITaskStateChange(TaskID, bActive, bSilent)
  _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_POI:OnPOITaskStateChange TaskID %s bActive %s bSilent %s CurTrackTaskID %s", tostring(TaskID), tostring(bActive), tostring(bSilent), tostring(self.CurTrackTaskID))
  if bActive then
    if TaskID and type(TaskID) == "number" then
      self:SetCurTrackTask(TaskID)
    end
  else
    if TaskID ~= self.CurTrackTaskID then
      return
    end
    self:SetCurTrackTask()
    if bSilent then
      return
    end
    if TaskID and self:IsTaskFinished(TaskID) then
      return
    end
    local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
    if not RoleManager then
      _SP.Logger:LogError("s_CSM_TN_TaskNavSystem_POI:OnPOITaskStateChange: RoleManager is nil!")
      return
    end
    local bIsRiding, bWithWings, bGrounded = RoleManager:GetRidingStateDetail()
    if bIsRiding and bWithWings and not bGrounded then
      return
    end
    local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
    if BottomPopupModule then
      local Info = {
        TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.POIExit,
        Data = {TextID = 1820100016}
      }
      BottomPopupModule:PushNewTip(Info)
    end
  end
end

function s_CSM_TN_TaskNavSystem_POI:ShouldDisplayTaskFailed(TaskID)
  if not TaskID then
    return false
  end
  local CurrentStepID = self:GetTaskCurStepID(TaskID)
  local StepUIConfig = self:GetStepUIConfig(CurrentStepID)
  if not StepUIConfig then
    return false
  end
  local TaskObject = self:GetTaskLuaObject(TaskID)
  if not TaskObject then
    return false
  end
  if StepUIConfig.ResetTaskPuzzleID and not TaskObject:IsNeedFailCountdown() then
    return false
  end
  return true
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskTODInfo(TaskID)
  return nil
end

function s_CSM_TN_TaskNavSystem_POI:OnTaskSuccess_Base(TaskType, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnTaskSuccess(TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:OnTaskFailed_Base(TaskType, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnTaskFailed(TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:OnStepStart_Base(TaskType, StepID, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnStepStart(StepID, TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:OnStepFinished_Base(TaskType, StepID, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnStepFinished(StepID, TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:OnStepFailed_Base(TaskType, StepID, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnStepFailed(StepID, TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:OnActionStart_Base(TaskType, ActionID, StepID, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
end

function s_CSM_TN_TaskNavSystem_POI:OnActionFinished_Base(TaskType, ActionID, StepID, TaskID)
  if TaskType ~= self.TaskType or not self:IsTaskShow(TaskID) then
    return
  end
  self:OnActionFinished(ActionID, StepID, TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:GetCurTrackTaskID()
  return self.CurTrackTaskID
end

function s_CSM_TN_TaskNavSystem_POI:IsTrackingTask()
  return self.CurTrackTaskID ~= nil
end

function s_CSM_TN_TaskNavSystem_POI:SetCurTrackTaskByActionID(ActionID)
  if not ActionID then
    return
  end
  local TaskID = self:GetTaskIDByActionID(ActionID)
  if TaskID then
    self:TrySetCurTrackTask(TaskID)
  end
end

function s_CSM_TN_TaskNavSystem_POI:UpdateNavPoint()
  self:RemoveCurNavPoint()
  local NewActionIDList = self:GetNavActionIDListByTaskID(self.CurTrackTaskID)
  for _, ActionID in ipairs(NewActionIDList) do
    self:AddNavPointByActionID(ActionID)
  end
  if next(NewActionIDList) ~= nil then
    self:PlayPointsAnimation()
  end
end

function s_CSM_TN_TaskNavSystem_POI:PlayPointsAnimation()
  if self.NavigationUISystem then
    local NavType = self:GetNavType()
    self.NavigationUISystem:PlayPointsAnim(NavType)
  end
end

function s_CSM_TN_TaskNavSystem_POI:GetNavType()
  return _SP.DataManager.DataEnumTypeConfig.NavType.POITask
end

function s_CSM_TN_TaskNavSystem_POI:RemoveCurNavPoint()
  for ActionID, _ in pairs(self.CurTrackActionMap) do
    self:RemoveNavPointByActionID(ActionID)
  end
  self.CurTrackActionMap = {}
end

function s_CSM_TN_TaskNavSystem_POI:AddNavPointByActionID(ActionID)
  if not ActionID or not self.NavigationSystem then
    return
  end
  local ActionConfig = self:GetActionConfig(ActionID)
  local ActionUIConfig = self:GetActionDesireUIConfig(ActionID)
  if not ActionConfig or not ActionUIConfig then
    return
  end
  local TaskType = _SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask
  local TaskUIConfig = self:GetTaskUIConfigByActionID(ActionID)
  if TaskUIConfig and TaskUIConfig.task_type then
    TaskType = TaskUIConfig.task_type
  end
  local NavIconPath = self.ParentSubModule.SubModuleConfig.DefaultNavigationIconPath
  local TaskTypeConfig = self:GetTaskTypeConfig(TaskType)
  if TaskTypeConfig then
    NavIconPath = TaskTypeConfig.task_type_icon or NavIconPath
    if ActionUIConfig.bShowAsOptional and TaskTypeConfig.optional_task_type_icon then
      NavIconPath = TaskTypeConfig.optional_task_type_icon
    end
  end
  if not ActionUIConfig.nav_point or not ActionConfig.MapID then
    return
  end
  local ParamArr = _SP.SPUtil.split(ActionUIConfig.nav_point, ",")
  if nil ~= ParamArr and 3 == #ParamArr then
    local x, y, z = tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3])
    if not (x and y) or not z then
      _SP.Logger.LogWarn("s_CSM_TN_TaskNavSystem_POI:AddNavPointByActionID  Invalid nav_point in C_TaskActionsUITable,ActionID is %s", tostring(ActionID))
      return
    end
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_POI:AddNavPointByActionID - TaskType: %s, ActionID: %s", tostring(TaskType), tostring(ActionID))
    local WorldID = ActionConfig.MapID
    local _, IconPath = self:GetMapIconIDByActionID(ActionID)
    if IconPath then
      NavIconPath = IconPath
    end
    local ObjectSystemType
    if ActionUIConfig.NavNPCID then
      ObjectSystemType = ActionUIConfig.ObjectSystemType or _SP.DataManager.DataEnumTypeConfig.NavObjectType.FunctionalNPC
    end
    if 0 == WorldID and self.WorldRegionModule then
      WorldID = self.WorldRegionModule:GetCurrentWorldID()
    end
    self.CurTrackActionMap[ActionID] = 1
    local NavRange
    if ActionUIConfig.NavRange then
      NavRange = ActionUIConfig.NavRange * 2
    end
    local NavParam = self.NavigationSystem:GetNavParam()
    NavParam.WorldID = WorldID
    NavParam.LocationX = x
    NavParam.LocationY = y
    NavParam.LocationZ = z
    NavParam.BeamType = ActionUIConfig.BeamType
    NavParam.IconPath = NavIconPath
    NavParam.ObjectSystemType = ObjectSystemType
    NavParam.IsNPCMove = ActionUIConfig.IsNPCMove
    NavParam.NavNPCID = ActionUIConfig.NavNPCID
    NavParam.bRetainNPCIcon = ActionUIConfig.IsRetainHead
    NavParam.NavNPCDistance = ActionUIConfig.NavNPCDistance
    NavParam.NavRange = NavRange
    NavParam.NavRangeShowDistance = ActionUIConfig.NavRangeShowDistance
    NavParam.bAutoExitNav = false
    local NavType = self:GetNavType()
    self.NavigationSystem:SetNavigationPoint(NavType, ActionID, NavParam)
    self.ParentSubModule.Delegate_TaskNav_StateChange:Broadcast(true, ActionID)
  end
end

function s_CSM_TN_TaskNavSystem_POI:RemoveNavPointByActionID(ActionID)
  if not ActionID then
    return
  end
  local ActionConfig = self:GetActionConfig(ActionID)
  if ActionConfig and ActionConfig.MapID then
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_POI:RemoveNavPointByActionID - TaskType: %s, ActionID: %s", tostring(self.TaskType), tostring(ActionID))
    self.CurTrackActionMap[ActionID] = nil
    local NavType = self:GetNavType()
    self.NavigationSystem:RemoveNavigationPoint(NavType, ActionID)
    self.ParentSubModule.Delegate_TaskNav_StateChange:Broadcast(false, ActionID)
  end
end

function s_CSM_TN_TaskNavSystem_POI:GetCurTrackActionIDList()
  if not self.NavigationSystem then
    return {}
  end
  return self.NavigationSystem:GetNavPointInfoIDListByNavType(self:GetNavType())
end

function s_CSM_TN_TaskNavSystem_POI:GetMapIconIDByActionID(ActionID)
  local TaskUIConfig = self:GetTaskUIConfigByActionID(ActionID)
  if not TaskUIConfig then
    return nil, nil
  end
  local ActionConfig = self:GetActionConfig(ActionID)
  if not ActionConfig then
    return nil, nil
  end
  local ActionUIConfig = self:GetActionDesireUIConfig(ActionID)
  if ActionUIConfig and ActionUIConfig.IconID then
    local NavIconCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NavIcon, ActionUIConfig.IconID)
    if NavIconCfg and NavIconCfg.IconPath then
      return nil, NavIconCfg.IconPath
    end
  end
  if TaskUIConfig and TaskUIConfig.TaskMapIconID then
    local IconPath = self:GetMapIconPath(TaskUIConfig.TaskMapIconID)
    return TaskUIConfig.TaskMapIconID, IconPath
  end
  local TaskTypeConfig = self:GetTaskTypeConfig(TaskUIConfig.task_type)
  local MapIconID = 16
  if TaskTypeConfig then
    if ActionUIConfig.bShowAsOptional then
      MapIconID = TaskTypeConfig.OptionalMapIconID or MapIconID
    else
      MapIconID = TaskTypeConfig.MapIconID or MapIconID
    end
  end
  local IconPath
  if TaskUIConfig.TaskMapIconID then
    IconPath = self:GetMapIconPath(TaskUIConfig.TaskMapIconID)
  end
  return MapIconID, IconPath
end

function s_CSM_TN_TaskNavSystem_POI:GetMapIconPath(MapIconID)
  local Cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MapIconTable, MapIconID)
  if not Cfg then
    return nil
  end
  return Cfg.TopIconPath
end

function s_CSM_TN_TaskNavSystem_POI:IsTaskShow(TaskID)
  if self.ParentSubModule:IsHuntTask(self.TaskType, TaskID) then
    return false
  end
  local TaskUIConfig = self:GetTaskUIConfig(TaskID)
  if TaskUIConfig then
    if TaskUIConfig.hide_inpanel or not self:IsTaskInThisMap(TaskID) then
      return false
    else
      return true
    end
  end
  return false
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskCurStepID(TaskID)
  if not self.TaskModule or not TaskID then
    return nil
  end
  return self.TaskModule:GetTaskCurStepID(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:IsTaskFinished(TaskID)
  if not self.TaskModule or not TaskID then
    return false
  end
  return self.TaskModule:IsTaskFinished(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskState(TaskID)
  if not self.TaskModule or not TaskID then
    return nil
  end
  return self.TaskModule:GetTaskState(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:IsTaskObjectStateReady(TaskID)
  if not self.TaskModule or not TaskID then
    return false
  end
  if self:IsTaskTrackToLoad(TaskID) then
    return true
  end
  local TaskState = self:GetTaskState(TaskID)
  if not TaskState then
    return false
  end
  return TaskState >= self.TaskModule.SubModuleConfig.TaskState.Ready
end

function s_CSM_TN_TaskNavSystem_POI:IsTaskShouldDisplay(TaskID)
  local StepID = self:GetTaskCurStepID(TaskID)
  if not StepID then
    return false
  end
  return self:IsStepShouldDisplay(StepID)
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskLuaObject(TaskID)
  if not self.TaskInfoSystem or not TaskID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetTaskLuaObject(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:IsTaskInThisMap(TaskID)
  local CurrentStepID = self:GetTaskCurStepID(TaskID)
  local StepConfig = self:GetStepConfig(CurrentStepID)
  if not StepConfig or not StepConfig.actions then
    return false
  end
  for _, ActionID in pairs(StepConfig.actions) do
    if self:IsActionInThisMap(ActionID) then
      return true
    end
  end
  return false
end

function s_CSM_TN_TaskNavSystem_POI:IsStepFinished(TaskID, StepID)
  if not (self.TaskModule and StepID) or not TaskID then
    return nil
  end
  return self.TaskModule:IsStepFinished(self.TaskType, TaskID, StepID)
end

function s_CSM_TN_TaskNavSystem_POI:IsStepShouldDisplay(StepID)
  local StepConfig = self:GetStepConfig(StepID)
  if not StepConfig or not StepConfig.actions then
    return false
  end
  for _, ActionID in pairs(StepConfig.actions) do
    if self:IsActionShouldDisplay(ActionID) then
      return true
    end
  end
  return false
end

function s_CSM_TN_TaskNavSystem_POI:IsTaskTrackToLoad(TaskID)
  if not TaskID then
    return false
  end
  local TaskUIConfig = self:GetTaskUIConfig(TaskID)
  return TaskUIConfig and 1 == TaskUIConfig.TrackToLoad
end

function s_CSM_TN_TaskNavSystem_POI:GetNavActionIDListByTaskID(TaskID)
  local ActionList = {}
  local CurStepID = self:GetTaskCurStepID(TaskID)
  local StepConfig = self:GetStepConfig(CurStepID)
  if StepConfig and StepConfig.actions then
    for _, ActionID in pairs(StepConfig.actions) do
      if not self:IsActionFinished(ActionID) then
        ActionList[#ActionList + 1] = ActionID
      end
    end
  end
  return ActionList
end

function s_CSM_TN_TaskNavSystem_POI:GetDisplayActionIDListByTaskID(TaskID)
  local ActionList = {}
  local CurStepID = self:GetTaskCurStepID(TaskID)
  local StepConfig = self:GetStepConfig(CurStepID)
  if StepConfig and StepConfig.actions then
    for key, ActionID in pairs(StepConfig.actions) do
      if self:IsActionShouldDisplay(ActionID) then
        ActionList[#ActionList + 1] = ActionID
      end
    end
  end
  return ActionList
end

function s_CSM_TN_TaskNavSystem_POI:GetActionState(ActionID)
  if not self.TaskInfoSystem or not ActionID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionState(self.TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_POI:IsActionFinished(ActionID)
  if not self.TaskModule or not ActionID then
    return false
  end
  return self.TaskModule:IsTaskActionFinished(self.TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_POI:IsActionShouldDisplay(ActionID)
  local ActionUIConfig = self:GetActionDesireUIConfig(ActionID)
  if not ActionUIConfig or not self:IsActionInThisMap(ActionID) then
    return false
  end
  return ActionUIConfig.action_description ~= nil
end

function s_CSM_TN_TaskNavSystem_POI:GetActionDesireUIConfig(ActionID)
  if not ActionID then
    return
  end
  return self:GetActionUIConfig(ActionID)
end

function s_CSM_TN_TaskNavSystem_POI:GetActionLuaObject(ActionID)
  if not self.TaskInfoSystem then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionLuaObject(self.TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_POI:IsActionInThisMap(ActionID)
  local ActionConfig = self:GetActionConfig(ActionID)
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

function s_CSM_TN_TaskNavSystem_POI:GetTaskIDByActionID(ActionID)
  local ActionConfig = self:GetActionConfig(ActionID)
  if not ActionConfig then
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_POI:GetTaskIDByActionID could not find ActionObject ActionID is %s", tostring(ActionID))
    return nil
  end
  return self:GetTaskIDByStepID(ActionConfig.origin_step)
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskIDByStepID(StepID)
  local StepConfig = self:GetStepConfig(StepID)
  if not StepConfig then
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_POI:GetTaskIDByStepID could not find StepConfig StepID is %s", tostring(StepID))
    return nil
  end
  return StepConfig.origin_task_id
end

function s_CSM_TN_TaskNavSystem_POI:GetStepIDByActionID(ActionID)
  local ActionConfig = self:GetActionConfig(ActionID)
  if not ActionConfig then
    _SP.Logger.LogFormat("s_CSM_TN_TaskNavSystem_POI:GetStepIDByActionID could not find ActionConfig ActionID is %s", tostring(ActionID))
    return nil
  end
  return ActionConfig.origin_step
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskConfig(TaskID)
  if not self.TaskInfoSystem or not TaskID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetTaskConfig(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:GetStepConfig(StepID)
  if not self.TaskInfoSystem or not StepID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetStepConfig(self.TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_POI:GetActionConfig(ActionID)
  if not self.TaskInfoSystem or not ActionID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionConfig(self.TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskUIConfig(TaskID)
  if not self.TaskInfoSystem or not TaskID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetTaskUIConfig(self.TaskType, TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:GetStepUIConfig(StepID)
  if not self.TaskInfoSystem or not StepID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetStepUIConfig(self.TaskType, StepID)
end

function s_CSM_TN_TaskNavSystem_POI:GetActionUIConfig(ActionID)
  if not self.TaskInfoSystem or not ActionID then
    return nil
  end
  return self.TaskInfoSystem:GetTargetActionUIConfig(self.TaskType, ActionID)
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskTypeConfig(TaskType)
  local TaskTypeUIType = _SP.DataManager.DBConfig.TableType.C_TaskTypeUITable
  local TaskTypeConfig = _SP.DataManager:GetTableRowByID(TaskTypeUIType, TaskType)
  return TaskTypeConfig
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskUIConfigByActionID(ActionID)
  return self:GetTaskUIConfig(self:GetTaskIDByActionID(ActionID))
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskInfoByTagID(TagID)
  local ActionID = TagID
  local TaskID = self:GetTaskIDByActionID(ActionID)
  return self:GetTaskInfoByTaskID(TaskID)
end

function s_CSM_TN_TaskNavSystem_POI:GetTaskInfoByTaskID(TaskID)
  local TaskInfo = {}
  TaskInfo.TaskName = -1
  TaskInfo.TaskDesc = -1
  TaskInfo.TaskType = 1
  TaskInfo.TaskReward = nil
  if not TaskID then
    return TaskInfo
  end
  local TaskUIConfig = self:GetTaskUIConfig(TaskID)
  if TaskUIConfig then
    TaskInfo.TaskName = TaskUIConfig.task_name
    TaskInfo.TaskDesc = TaskUIConfig.task_desc
    TaskInfo.TaskType = TaskUIConfig.task_type
    TaskInfo.TaskReward = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(TaskUIConfig.ui_reward_id)
  end
  return TaskInfo
end

function s_CSM_TN_TaskNavSystem_POI:PlayAudioOnTaskStartNav(CurTrackTaskID)
  local CurStepID = self:GetTaskCurStepID(CurTrackTaskID)
  if CurStepID then
    self:PlayAudioOnStepStartNav(CurStepID)
  end
end

function s_CSM_TN_TaskNavSystem_POI:PlayAudioOnStepStartNav(InNavStepID)
  local StepUIConfig = self:GetStepUIConfig(InNavStepID)
  if StepUIConfig and StepUIConfig.AudioEvent and #StepUIConfig.AudioEvent > 0 then
    local AudioIDs = {}
    for _, Audio in ipairs(StepUIConfig.AudioEvent) do
      table.insert(AudioIDs, Audio)
    end
    _SP.MusicManager:Acquire("Task:POI", {State = AudioIDs})
  end
end

function s_CSM_TN_TaskNavSystem_POI:PlayAudioOnStepEndNav(InNavStepID, AudioEndReason)
  local bStopAudio = true
  if AudioEndReason == self.SubModuleConfig.AudioEndReason.StepFinished then
    local TaskID = self:GetTaskIDByStepID(InNavStepID)
    if self.TaskModule then
      local TaskStepIndex = self.TaskModule:GetTaskStepIndex(self.TaskType, TaskID, InNavStepID)
      local NextStepIndex = TaskStepIndex + 1
      local TaskConfig = self:GetTaskConfig(TaskID)
      if TaskConfig and TaskConfig.steps and TaskConfig.steps[NextStepIndex] then
        local StepUIConfig = self:GetStepUIConfig(TaskConfig.steps[NextStepIndex])
        if StepUIConfig and StepUIConfig.AudioEvent and #StepUIConfig.AudioEvent > 0 then
          bStopAudio = false
        end
      end
    end
  elseif AudioEndReason == self.SubModuleConfig.AudioEndReason.StepFailed then
    bStopAudio = true
  elseif AudioEndReason == self.SubModuleConfig.AudioEndReason.SwitchTrackTask then
    bStopAudio = true
  end
  if bStopAudio then
    _SP.MusicManager:Release("Task:POI")
  end
end

function s_CSM_TN_TaskNavSystem_POI:PlayAudioOnTaskEndNav(CurTrackTaskID, AudioEndReason)
  local CurStepID = self:GetTaskCurStepID(CurTrackTaskID)
  if CurStepID and not self:IsStepFinished(CurTrackTaskID, CurStepID) then
    self:PlayAudioOnStepEndNav(CurStepID, AudioEndReason)
  end
end

return s_CSM_TN_TaskNavSystem_POI

local SM_Common_TaskNav = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_TaskNav.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TaskNav/SMC_Common_TaskNav"):New()
SM_Common_TaskNav.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_TaskNav/SL_Common_TaskNav"):New()

function SM_Common_TaskNav:OnConstruct()
  self.Delegate_TaskNav_StateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_TrackTaskChange_All = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnClick_TaskResetPuzzle = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_Common_TaskNav:OnInitialize(MainModuleConfig)
  local NavigationSubModule = self:GetOtherSubModule("NavigationSubModule")
  if NavigationSubModule then
    self.NavigationSystem = NavigationSubModule:GetSubModuleSystem("Navigation")
  end
  self.TaskNavSystem = self:GetSubModuleSystem("TaskNavSystem")
  self.TaskNavSystem_POI = self:GetSubModuleSystem("TaskNavSystem_POI")
  self.TaskNavSystem_StepTarget = self:GetSubModuleSystem("TaskNavSystem_StepTarget")
  self.ProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.TaskNavList,
    WidgetName = "UMG_TaskDisplay_area"
  })
  self.AudioIdTab = {30014, 30013}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.OnTrackTaskChangeHandle = self:RegisterOnTrackTaskChange(self, self.OnTrackTaskChange)
  self.OnTrackTaskChangeHandle_POI = self:RegisterOnTrackTaskChange_POI(self, self.OnTrackTaskChange_POI)
end

function SM_Common_TaskNav:OnUnInitialize()
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
  if self.Delegate_TaskNav_StateChange then
    self.Delegate_TaskNav_StateChange:RemoveAll()
    self.Delegate_TaskNav_StateChange = nil
  end
  self:UnRegisterOnTrackTaskChange(self.OnTrackTaskChangeHandle)
  self:UnRegisterOnTrackTaskChange_POI(self.OnTrackTaskChangeHandle_POI)
end

function SM_Common_TaskNav:NeedAutoTickSystem()
  return true
end

function SM_Common_TaskNav:OnSubModuleActive(WaitingList)
end

function SM_Common_TaskNav:SetCurTrackTask(TaskID)
  if self.TaskNavSystem then
    self.TaskNavSystem:TrySetCurTrackTask(TaskID)
  end
end

function SM_Common_TaskNav:SetCurTrackTaskByActionID(ActionID)
  if self.TaskNavSystem then
    self.TaskNavSystem:SetCurTrackTaskByActionID(ActionID)
  end
end

function SM_Common_TaskNav:GetTaskIDByActionID(ActionID)
  if self.TaskNavSystem then
    return self.TaskNavSystem:GetTaskIDByActionID(ActionID)
  end
end

function SM_Common_TaskNav:GetCurTrackActionIDList()
  if self.TaskNavSystem then
    return self.TaskNavSystem:GetCurTrackActionIDList()
  end
end

function SM_Common_TaskNav:GetTaskTODInfo(TaskID)
  if self.TaskNavSystem then
    return self.TaskNavSystem:GetTaskTODInfo(TaskID)
  end
end

function SM_Common_TaskNav:IsTaskShouldDisplay(TaskID)
  if self.TaskNavSystem then
    return self.TaskNavSystem:IsTaskShouldDisplay(TaskID)
  end
  return false
end

function SM_Common_TaskNav:GetCurTrackTaskID()
  if self.TaskNavSystem then
    return self.TaskNavSystem:GetCurTrackTaskID()
  end
  return nil
end

function SM_Common_TaskNav:IsTrackingTask()
  if self.TaskNavSystem then
    return self.TaskNavSystem:IsTrackingTask()
  end
  return false
end

function SM_Common_TaskNav:GetTaskInfoByTagID(ActionID)
  if self.TaskNavSystem then
    return self.TaskNavSystem:GetTaskInfoByTagID(ActionID)
  end
end

function SM_Common_TaskNav:IsActionFinished(ActionID)
  return self.TaskNavSystem:IsActionFinished(ActionID)
end

function SM_Common_TaskNav:GetDisplayActionIDListByTaskID(TaskID)
  if self.TaskNavSystem then
    return self.TaskNavSystem:GetDisplayActionIDListByTaskID(TaskID)
  else
    return {}
  end
end

function SM_Common_TaskNav:IsTaskShow(TaskID)
  if self.TaskNavSystem then
    return self.TaskNavSystem:IsTaskShow(TaskID)
  end
  return false
end

function SM_Common_TaskNav:CanSwitchTrackTask()
  if self.TaskNavSystem then
    return self.TaskNavSystem:CanSwitchTrackTask()
  end
  return true
end

function SM_Common_TaskNav:SetCurTrackTask_POI(TaskID)
  if self.TaskNavSystem_POI then
    self.TaskNavSystem_POI:TrySetCurTrackTask(TaskID)
  end
end

function SM_Common_TaskNav:SetCurTrackTaskByActionID_POI(ActionID)
  if self.TaskNavSystem_POI then
    self.TaskNavSystem_POI:SetCurTrackTaskByActionID(ActionID)
  end
end

function SM_Common_TaskNav:GetCurTrackTaskID_POI()
  if self.TaskNavSystem_POI then
    return self.TaskNavSystem_POI:GetCurTrackTaskID()
  end
  return nil
end

function SM_Common_TaskNav:GetTaskInfoByTagID_POI(ActionID)
  if self.TaskNavSystem_POI then
    return self.TaskNavSystem_POI:GetTaskInfoByTagID(ActionID)
  end
end

function SM_Common_TaskNav:IsTaskShouldDisplay_POI(TaskID)
  if self.TaskNavSystem_POI then
    return self.TaskNavSystem_POI:IsTaskShouldDisplay(TaskID)
  end
  return false
end

function SM_Common_TaskNav:IsActionFinished_POI(ActionID)
  return self.TaskNavSystem_POI:IsActionFinished(ActionID)
end

function SM_Common_TaskNav:GetNavActionIDListByTaskID(TaskID)
  if self.TaskNavSystem then
    return self.TaskNavSystem:GetNavActionIDListByTaskID(TaskID)
  else
    return {}
  end
end

function SM_Common_TaskNav:GetDisplayActionIDListByTaskID_POI(TaskID)
  if self.TaskNavSystem_POI then
    return self.TaskNavSystem_POI:GetDisplayActionIDListByTaskID(TaskID)
  else
    return {}
  end
end

function SM_Common_TaskNav:SetCurTrackTask_Hunt(TaskType, TaskID)
  local System = self:GetSubModuleSystem("TaskNavSystem_Hunt")
  if System then
    System:SetCurTrackTask(TaskType, TaskID)
  end
end

function SM_Common_TaskNav:IsTaskTracking_Hunt(TaskType, TaskID)
  local System = self:GetSubModuleSystem("TaskNavSystem_Hunt")
  if System then
    return System:IsTaskTracking(TaskType, TaskID)
  end
  return false
end

function SM_Common_TaskNav:GetCurTrackingTask_Hunt()
  local System = self:GetSubModuleSystem("TaskNavSystem_Hunt")
  if System then
    return System:GetCurTrackingTask()
  end
  return nil, nil
end

function SM_Common_TaskNav:SetCurTrackTaskByActionID_Hunt(ActionID)
  local System = self:GetSubModuleSystem("TaskNavSystem_Hunt")
  if System then
    System:SetCurTrackTaskByActionID(ActionID)
  end
end

function SM_Common_TaskNav:GetCurTrackTagID_Hunt()
  local System = self:GetSubModuleSystem("TaskNavSystem_Hunt")
  if System then
    return System:GetCurTrackTagID()
  end
  return nil
end

function SM_Common_TaskNav:GetCurTrackTagLocation_Hunt()
  local System = self:GetSubModuleSystem("TaskNavSystem_Hunt")
  if System then
    return System:GetCurTrackTagLocation()
  end
  return 0, 0, 0
end

function SM_Common_TaskNav:GetTagLocation_Hunt(ActionID)
  local System = self:GetSubModuleSystem("TaskNavSystem_Hunt")
  if System then
    return System:GetTagLocation_Hunt(ActionID)
  end
  return 0, 0, 0
end

function SM_Common_TaskNav:IsHuntTask(TaskType, TaskID)
  local System = self:GetSubModuleSystem("TaskNavSystem_Hunt")
  if System then
    return System:IsHuntTask(TaskType, TaskID)
  end
  return false
end

function SM_Common_TaskNav:GetTaskByActionID_Hunt(ActionID)
  local System = self:GetSubModuleSystem("TaskNavSystem_Hunt")
  if System then
    return System:GetTaskByActionID(ActionID)
  end
  return nil, nil
end

function SM_Common_TaskNav:GetTagIDListByTaskID_Hunt(TaskType, TaskID)
  local System = self:GetSubModuleSystem("TaskNavSystem_Hunt")
  if System then
    return System:GetTagIDListByTaskID(TaskType, TaskID)
  end
  return {}
end

function SM_Common_TaskNav:RegisterOnTrackTaskChange(LuaObject, Callback, ...)
  return self.TaskNavSystem.OnTrackTaskChange:Register(LuaObject, Callback, ...)
end

function SM_Common_TaskNav:UnRegisterOnTrackTaskChange(Handle)
  self.TaskNavSystem.OnTrackTaskChange:UnRegister(Handle)
end

function SM_Common_TaskNav:RegisterOnTrackTaskChange_POI(LuaObject, Callback, ...)
  return self.TaskNavSystem_POI.OnTrackTaskChange:Register(LuaObject, Callback, ...)
end

function SM_Common_TaskNav:UnRegisterOnTrackTaskChange_POI(Handle)
  self.TaskNavSystem_POI.OnTrackTaskChange:UnRegister(Handle)
end

function SM_Common_TaskNav:RegisterOnTrackTaskChange_All(LuaObject, Callback, ...)
  return self.Delegate_TrackTaskChange_All:Register(LuaObject, Callback, ...)
end

function SM_Common_TaskNav:UnRegisterOnTrackTaskChange_All(Handle)
  self.Delegate_TrackTaskChange_All:UnRegister(Handle)
end

function SM_Common_TaskNav:Register_Delegate_TaskNav_StateChange(luaObject, callback)
  return self.Delegate_TaskNav_StateChange:Register(luaObject, callback)
end

function SM_Common_TaskNav:UnRegister_Delegate_TaskNav_StateChange(BindID)
  if self.Delegate_TaskNav_StateChange then
    self.Delegate_TaskNav_StateChange:UnRegister(BindID)
  end
end

function SM_Common_TaskNav:RegisterDelegateOnClickTaskResetPuzzle(luaObject, callback)
  return self.Delegate_OnClick_TaskResetPuzzle:Register(luaObject, callback)
end

function SM_Common_TaskNav:UnRegisterDelegateOnClickTaskResetPuzzle(handle)
  self.Delegate_OnClick_TaskResetPuzzle:UnRegister(handle)
end

local TempUEVector = UE.FVector(0, 0, 0)

function SM_Common_TaskNav:GetNavDistanceByActionID(bIsPOI, ActionID, TargetPosition)
  if not self.NavigationSystem then
    _SP.Logger.LogWarn("s_Common_TaskPanel:GetNavDis:NavigationSubModule is nil")
    return 0
  end
  local TaskNavSystem = bIsPOI and self.TaskNavSystem_POI or self.TaskNavSystem
  local Distance = 0
  local NavType = bIsPOI and _SP.DataManager.DataEnumTypeConfig.NavType.POITask or _SP.DataManager.DataEnumTypeConfig.NavType.Task
  local NavInfo = self.NavigationSystem:GetNavPointInfo(NavType, ActionID)
  if NavInfo then
    local DistanceCM = self.NavigationSystem:CalcPointDistanceToPlayer(NavInfo.UIWorldLocation)
    Distance = math.ceil(DistanceCM / 100)
  else
    if TargetPosition then
      TempUEVector = _SP.TypeConversion.toUEVector(TargetPosition)
    else
      local ActionUIConfig = TaskNavSystem:GetActionDesireUIConfig(ActionID)
      if not ActionUIConfig or not ActionUIConfig.nav_point then
        return 0
      end
      local ParamArr = _SP.SPUtil.split(ActionUIConfig.nav_point, ",")
      if nil ~= ParamArr and 3 == #ParamArr then
        local x, y, z = tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3])
        if x and y and z then
          TempUEVector.X = x
          TempUEVector.Y = y
          TempUEVector.Z = z
        end
      end
    end
    local DistanceCM = self.NavigationSystem:CalcPointDistanceToPlayer(TempUEVector)
    Distance = math.ceil(DistanceCM / 100)
  end
  return Distance
end

function SM_Common_TaskNav:OnTrackTaskChange(TaskID)
  self.Delegate_TrackTaskChange_All:Broadcast(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain, TaskID)
end

function SM_Common_TaskNav:OnTrackTaskChange_POI(TaskID)
  self.Delegate_TrackTaskChange_All:Broadcast(_SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TaskID)
end

function SM_Common_TaskNav:OnClickTaskResetPuzzle(taskType, taskID)
  self.Delegate_OnClick_TaskResetPuzzle:Broadcast(taskType, taskID)
end

function SM_Common_TaskNav:Debug_TaskPopupAnimation(TaskID, TaskState)
  local TaskNavUISystem = self:GetSubModuleSystem("TaskNavUI")
  if TaskNavUISystem then
    TaskNavUISystem:Debug_TaskPopupAnimation(TaskID, TaskState)
  end
end

function SM_Common_TaskNav:GetStepTargetSystem()
  return self.TaskNavSystem_StepTarget
end

function SM_Common_TaskNav:RegisterOnStepTargetObjectCreate(LuaObject, Callback, ...)
  if not self.TaskNavSystem_StepTarget then
    return nil
  end
  return self.TaskNavSystem_StepTarget:RegisterOnStepTargetObjectCreate(LuaObject, Callback, ...)
end

function SM_Common_TaskNav:UnRegisterOnStepTargetObjectCreate(Handle)
  if not self.TaskNavSystem_StepTarget or not Handle then
    return
  end
  self.TaskNavSystem_StepTarget:UnRegisterOnStepTargetObjectCreate(Handle)
end

function SM_Common_TaskNav:RegisterOnStepTargetObjectDestroy(LuaObject, Callback, ...)
  if not self.TaskNavSystem_StepTarget then
    return nil
  end
  return self.TaskNavSystem_StepTarget:RegisterOnStepTargetObjectDestroy(LuaObject, Callback, ...)
end

function SM_Common_TaskNav:UnRegisterOnStepTargetObjectDestroy(Handle)
  if not self.TaskNavSystem_StepTarget or not Handle then
    return
  end
  self.TaskNavSystem_StepTarget:UnRegisterOnStepTargetObjectDestroy(Handle)
end

function SM_Common_TaskNav:RegisterOnStepTargetProgressChanged(LuaObject, Callback, ...)
  if not self.TaskNavSystem_StepTarget then
    return nil
  end
  return self.TaskNavSystem_StepTarget:RegisterOnStepTargetProgressChanged(LuaObject, Callback, ...)
end

function SM_Common_TaskNav:UnRegisterOnStepTargetProgressChanged(Handle)
  if not self.TaskNavSystem_StepTarget or not Handle then
    return
  end
  self.TaskNavSystem_StepTarget:UnRegisterOnStepTargetProgressChanged(Handle)
end

function SM_Common_TaskNav:RegisterOnStepTargetFinished(LuaObject, Callback, ...)
  if not self.TaskNavSystem_StepTarget then
    return nil
  end
  return self.TaskNavSystem_StepTarget:RegisterOnStepTargetFinished(LuaObject, Callback, ...)
end

function SM_Common_TaskNav:UnRegisterOnStepTargetFinished(Handle)
  if not self.TaskNavSystem_StepTarget or not Handle then
    return
  end
  self.TaskNavSystem_StepTarget:UnRegisterOnStepTargetFinished(Handle)
end

function SM_Common_TaskNav:RegisterOnStepTargetInfoChanged(LuaObject, Callback, ...)
  if not self.TaskNavSystem_StepTarget then
    return nil
  end
  return self.TaskNavSystem_StepTarget:RegisterOnStepTargetInfoChanged(LuaObject, Callback, ...)
end

function SM_Common_TaskNav:UnRegisterOnStepTargetInfoChanged(Handle)
  if not self.TaskNavSystem_StepTarget or not Handle then
    return
  end
  self.TaskNavSystem_StepTarget:UnRegisterOnStepTargetInfoChanged(Handle)
end

function SM_Common_TaskNav:RegisterOnStepTargetReBuild(LuaObject, Callback, ...)
  if not self.TaskNavSystem_StepTarget then
    return nil
  end
  return self.TaskNavSystem_StepTarget:RegisterOnStepTargetReBuild(LuaObject, Callback, ...)
end

function SM_Common_TaskNav:UnRegisterOnStepTargetReBuild(Handle)
  if not self.TaskNavSystem_StepTarget or not Handle then
    return
  end
  self.TaskNavSystem_StepTarget:UnRegisterOnStepTargetReBuild(Handle)
end

function SM_Common_TaskNav:GetStepTargetInfoListByTaskID(TaskType, TaskID)
  if not self.TaskNavSystem_StepTarget then
    return {}
  end
  return self.TaskNavSystem_StepTarget:GetStepTargetInfoListByTaskID(TaskType, TaskID)
end

function SM_Common_TaskNav:GetTaskTargetInfoList(TaskType, TaskID)
  if not self.TaskNavSystem_StepTarget then
    return {}, nil
  end
  return self.TaskNavSystem_StepTarget:GetTaskTargetInfoList(TaskType, TaskID)
end

function SM_Common_TaskNav:IsStepTargetExistByTaskID(TaskType, TaskID)
  if not self.TaskNavSystem_StepTarget then
    return false
  end
  return self.TaskNavSystem_StepTarget:IsStepTargetExistByTaskID(TaskType, TaskID)
end

function SM_Common_TaskNav:IsStepTargetExist(TaskType, StepID)
  if not self.TaskNavSystem_StepTarget then
    return false
  end
  return self.TaskNavSystem_StepTarget:IsStepTargetExist(TaskType, StepID)
end

function SM_Common_TaskNav:GetStepTargetInfoList(TaskType, StepID)
  if not self.TaskNavSystem_StepTarget then
    return {}
  end
  return self.TaskNavSystem_StepTarget:GetStepTargetInfoList(TaskType, StepID)
end

function SM_Common_TaskNav:GetStepTargetProgress(TaskType, StepID, TargetIndex)
  if not self.TaskNavSystem_StepTarget then
    return 0, 0
  end
  return self.TaskNavSystem_StepTarget:GetStepTargetProgress(TaskType, StepID, TargetIndex)
end

function SM_Common_TaskNav:GetStepTargetInfoByIndex(TaskType, StepID, TargetIndex)
  if not self.TaskNavSystem_StepTarget then
    return nil
  end
  return self.TaskNavSystem_StepTarget:GetStepTargetInfoByIndex(TaskType, StepID, TargetIndex)
end

function SM_Common_TaskNav:IsStepTargetFinished(TaskType, StepID, TargetIndex)
  if not self.TaskNavSystem_StepTarget then
    return false
  end
  return self.TaskNavSystem_StepTarget:IsStepTargetFinished(TaskType, StepID, TargetIndex)
end

function SM_Common_TaskNav:RequestCreateTaskTarget(TaskType, TaskID, WaitingList)
  if not self.TaskNavSystem_StepTarget then
    return nil
  end
  return self.TaskNavSystem_StepTarget:RequestCreateTaskTarget(TaskType, TaskID, WaitingList)
end

function SM_Common_TaskNav:PlayTaskPopupByLevelAction(TaskType, TaskID, TaskPopupID)
  local TaskNavUISystem = self:GetSubModuleSystem("TaskNavUI")
  if TaskNavUISystem then
    TaskNavUISystem:PlayTaskPopupByLevelAction(TaskType, TaskID, TaskPopupID)
  end
end

function SM_Common_TaskNav:IsTaskInThisMap(TaskType, TaskID)
  if not self.TaskNavSystem_StepTarget then
    return false
  end
  return self.TaskNavSystem_StepTarget:IsTaskInThisMap(TaskType, TaskID)
end

return SM_Common_TaskNav

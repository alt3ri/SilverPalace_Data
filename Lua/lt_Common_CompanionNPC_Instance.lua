local lt_Common_CompanionNPC_Instance = _SP.MakeClass("Module/CommonSubModule/SubModule_FunctionalNPC/ModuleSystem/Instances/lt_Common_FunctionalNPC_InstanceBase")
lt_Common_CompanionNPC_Instance.CompanionAssetPath = "/Game/LogicRes/DevelopGame/FunctionalNPC/"
lt_Common_CompanionNPC_Instance.EFadeReason = {
  None = 0,
  InRide = 1,
  TaskNotMatch = 2,
  Fighting = 4,
  FadeReasons = 5
}

function lt_Common_CompanionNPC_Instance:Construct()
  self.CompanionNPCComponent = nil
  self.bCompanionSetup = false
  self.bDestroyed = false
  self.CompanionAssetLoadHandle = nil
  self.ActivateScenarioID = -1
  self.PendingTaskData = nil
  self.bRequestStartCompanion = false
  self.bDesiredCompanion = false
  self.SuspendReasons = lt_Common_CompanionNPC_Instance.EFadeReason.None
  self.bActuallyCompanioning = false
  self.bTaskMatched = true
  self.IntersectionScheduleHandleID = nil
end

function lt_Common_CompanionNPC_Instance:Destroy()
  self.bDestroyed = true
  self.bRequestStartCompanion = false
  self:ClearCompanionAssetLoadHandle()
  self:UnregisterTaskHandle()
  self:UnRegisterTrafficFlowObstacleActor()
  self.CompanionNPCComponent = nil
  self.bCompanionSetup = false
  self:Deactivate()
  self:Destroy_Base()
end

function lt_Common_CompanionNPC_Instance:Activate()
  if self.Active == true then
    return
  end
  self.Active = true
end

function lt_Common_CompanionNPC_Instance:Deactivate()
  if self.Active == false then
    return
  end
  self.ActivateScenarioID = -1
  self:StopCompanion()
  self.Active = false
end

function lt_Common_CompanionNPC_Instance:OnInteractingObjectCreateOver()
  _SP.Logger.Log(string.format("lt_Common_CompanionNPC_Instance:OnInteractingObjectCreateOver, NPCID=%d, ObjectID=%d", self.InstanceData.ID, self.TemplateData.InteractingEntityID))
  if self.bHide then
    self.InteractingObjectHandle:SetHideInGame(true, false)
  end
  self.ParentSystem:OnInteractingObjectSpawnFinished(self.InstanceData.ID, self.InteractingObjectHandle.InteractingObjectInstanceID)
  self:SetupCompanionComponent()
  self:RegisterTrafficFlowObstacleActor()
  if self.LoadFinishCallback ~= nil then
    self.LoadFinishCallback.func(self.LoadFinishCallback.object, self.InstanceData.ID, self.InteractingObjectHandle.InteractingObjectInstanceID)
  end
end

function lt_Common_CompanionNPC_Instance:RegisterTrafficFlowObstacleActor()
  local IntersectionSchedule = _SP.ModuleManager:GetSubModule("IntersectionSchedule")
  if nil == IntersectionSchedule then
    return
  end
  local Actor = self:GetInteractingActor()
  if nil == Actor then
    return
  end
  if self.IntersectionScheduleHandleID and self.IntersectionScheduleHandleID > 0 then
    self:UnRegisterTrafficFlowObstacleActor()
  end
  self.IntersectionScheduleHandleID = IntersectionSchedule:RegisterObstacleActor(Actor)
  _SP.Logger.LogWithGFrameNumber("CompanionNPC:RegisterTrafficFlowObstacleActor InstanceID:%d,HandleID:%d", self.InstanceData and self.InstanceData.ID or -1, self.IntersectionScheduleHandleID or -1)
end

function lt_Common_CompanionNPC_Instance:UnRegisterTrafficFlowObstacleActor()
  local IntersectionSchedule = _SP.ModuleManager:GetSubModule("IntersectionSchedule")
  if nil == IntersectionSchedule then
    return
  end
  if self.IntersectionScheduleHandleID and self.IntersectionScheduleHandleID > 0 then
    _SP.Logger.LogWithGFrameNumber("CompanionNPC:UnRegisterTrafficFlowObstacleActor InstanceID:%d,HandleID:%d", self.InstanceData and self.InstanceData.ID or -1, self.IntersectionScheduleHandleID or -1)
    IntersectionSchedule:DeleteObstacle(self.IntersectionScheduleHandleID)
  end
  self.IntersectionScheduleHandleID = nil
end

function lt_Common_CompanionNPC_Instance:SetupCompanionComponent()
  if self.bCompanionSetup then
    _SP.Logger.LogWarn(string.format("lt_Common_CompanionNPC_Instance:SetupCompanionComponent, already setup, NPCID=%d", self.InstanceData.ID))
    return
  end
  if self.InteractingObjectHandle == nil or nil == self.InteractingObjectHandle.StateFlowItem then
    _SP.Logger.LogError(string.format("lt_Common_CompanionNPC_Instance:SetupCompanionComponent, InteractingObjectHandle invalid, NPCID=%d", self.InstanceData.ID))
    return
  end
  local Actor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
  if nil == Actor then
    _SP.Logger.LogError(string.format("lt_Common_CompanionNPC_Instance:SetupCompanionComponent, Actor is nil, NPCID=%d", self.InstanceData.ID))
    return
  end
  local CompanionComp = Actor:GetComponentByClass(UE.UCompanionNPCComponent)
  if nil == CompanionComp then
    _SP.Logger.LogError(string.format("lt_Common_CompanionNPC_Instance:SetupCompanionComponent, UCompanionNPCComponent not found on actor, NPCID=%d", self.InstanceData.ID))
    return
  end
  self.CompanionNPCComponent = CompanionComp
  self.CompanionNPCComponent.PlotActorInstanceID = Actor.PlotActorInstanceID or -1
  self.CompanionNPCComponent.InteractingObjectInstanceID = self.InteractingObjectHandle.InteractingObjectInstanceID or -1
  local CompanionAsset = self.TemplateData.CompanionAsset
  if self.CompanionNPCComponent.CompanionMethod == UE.ESPCompanionMethod.Follow and (nil == CompanionAsset or "" == CompanionAsset) then
    self:SetupCompanionInternal()
    _SP.Logger.LogFormat("lt_Common_CompanionNPC_Instance:SetupCompanionComponent, Follow mode without asset, NPCID=%d", self.InstanceData.ID)
    return
  end
  local AssetPath = string.format("%s%s.%s", lt_Common_CompanionNPC_Instance.CompanionAssetPath, CompanionAsset, CompanionAsset)
  if nil == AssetPath or "" == AssetPath then
    _SP.Logger.LogWarn("lt_Common_CompanionNPC_Instance:SetupCompanionComponent, CompanionAsset path is empty, NPCID=%d", self.InstanceData.ID)
    return
  end
  local LoadHandle = _SP.LoadManager:AsyncLoadAsset(AssetPath, self, self.OnCompanionAssetLoaded, {}, "CompanionNPC")
  if nil == LoadHandle or LoadHandle <= 0 then
    _SP.Logger.LogError("lt_Common_CompanionNPC_Instance:SetupCompanionComponent, AsyncLoadAsset failed, NPCID=%d, AssetPath=%s", self.InstanceData.ID, AssetPath)
    self.CompanionNPCComponent = nil
    return
  end
  self.CompanionAssetLoadHandle = LoadHandle
end

function lt_Common_CompanionNPC_Instance:OnCompanionAssetLoaded(Handle, LoadedAsset, ErrorCode)
  if self.bDestroyed then
    _SP.Logger.LogFormat("lt_Common_CompanionNPC_Instance:OnCompanionAssetLoaded, NPC already destroyed, NPCID=%d", self.InstanceData and self.InstanceData.ID or -1)
    return
  end
  if nil ~= ErrorCode and 0 ~= ErrorCode then
    _SP.Logger.LogError(string.format("lt_Common_CompanionNPC_Instance:OnCompanionAssetLoaded, load failed, NPCID=%d, ErrorCode=%d", self.InstanceData.ID, ErrorCode))
    self:ClearCompanionAssetLoadHandle()
    return
  end
  if nil == LoadedAsset then
    _SP.Logger.LogError(string.format("lt_Common_CompanionNPC_Instance:OnCompanionAssetLoaded, LoadedAsset is nil, NPCID=%d", self.InstanceData.ID))
    self:ClearCompanionAssetLoadHandle()
    return
  end
  if nil == self.CompanionNPCComponent then
    _SP.Logger.LogError(string.format("lt_Common_CompanionNPC_Instance:OnCompanionAssetLoaded, CompanionNPCComponent is nil, NPCID=%d", self.InstanceData.ID))
    self:ClearCompanionAssetLoadHandle()
    return
  end
  self.CompanionNPCComponent.CompanionDataAsset = LoadedAsset
  self:ClearCompanionAssetLoadHandle()
  _SP.Logger.LogFormat("lt_Common_CompanionNPC_Instance:OnCompanionAssetLoaded, success, NPCID=%d", self.InstanceData.ID)
  self:SetupCompanionInternal()
end

function lt_Common_CompanionNPC_Instance:ClearCompanionAssetLoadHandle()
  if self.CompanionAssetLoadHandle ~= nil then
    _SP.LoadManager:ReleaseLoadHandle(self.CompanionAssetLoadHandle)
    self.CompanionAssetLoadHandle = nil
  end
end

function lt_Common_CompanionNPC_Instance:StartGuide()
  if not self.bCompanionSetup or self.CompanionNPCComponent == nil then
    _SP.Logger.LogWarn(string.format("lt_Common_CompanionNPC_Instance:StartGuide, component not setup, NPCID=%d", self.InstanceData.ID))
    return
  end
  self.CompanionNPCComponent:StartLead()
  _SP.Logger.Log(string.format("lt_Common_CompanionNPC_Instance:StartGuide, NPCID=%d", self.InstanceData.ID))
  self:UpdateSplineNode()
end

function lt_Common_CompanionNPC_Instance:StopGuide()
  if self.CompanionNPCComponent == nil then
    _SP.Logger.LogError(string.format("lt_Common_CompanionNPC_Instance:StopGuide, self.CompanionNPCComponent is nil"))
    return
  end
  if -1 ~= self.ActivateScenarioID then
    local PointIndex = self:GetCurSplinePointIndex() - 1
    _SP.Logger.LogError("lt_Common_CompanionNPC_Instance:StopGuide, failed to stop guide, Scenario is playing, point index: %d", PointIndex)
    return
  end
  self:UnregisterTaskHandle()
  self.CompanionNPCComponent:StopLead()
end

function lt_Common_CompanionNPC_Instance:GetCurSplinePointIndex()
  if self.CompanionNPCComponent then
    return self.CompanionNPCComponent:GetCurSplinePointIndex()
  else
    return -1
  end
end

function lt_Common_CompanionNPC_Instance:UpdateSplineNode()
  if self:InBehavior(UE.ENPCBehaviorState.PlayScenario_CMPA) then
    local ScenarioID, bWaitUntilScenarioEnd = self.CompanionNPCComponent:GetCurrentScenarioData()
    if ScenarioID > 0 then
      self:PlayScenarioInternal(ScenarioID, bWaitUntilScenarioEnd)
    end
  end
  if self:InBehavior(UE.ENPCBehaviorState.Walk_CMPA) then
    _SP.Logger.Log("lt_Common_CompanionNPC_Instance:UpdateSplineNode, IsInWalking")
    self.PendingTaskData = nil
    local TaskIDStr = self.CompanionNPCComponent:GetCurrentPointTaskID()
    if string.len(TaskIDStr) > 0 then
      local TaskDataArray = _SP.SPUtil.split(TaskIDStr, "#")
      local TaskType = tonumber(TaskDataArray[1]) or -1
      local StepID = tonumber(TaskDataArray[2]) or -1
      local TaskID = tonumber(TaskDataArray[3]) or -1
      if -1 == TaskType or -1 == TaskID or -1 == StepID then
        _SP.Logger.LogError("lt_Common_CompanionNPC_Instance:UpdateSplineNode, Invalid task data, string:%s", TaskIDStr)
      else
        self.PendingTaskData = {
          TaskType,
          StepID,
          TaskID
        }
      end
    end
    self:CheckTaskCompleted()
  end
end

function lt_Common_CompanionNPC_Instance:PlayScenarioInternal(ScenarioID, bWaitUntilScenarioEnd)
  _SP.Logger.LogFormat("lt_Common_CompanionNPC_Instance:PlayScenarioInternal, ScenarioID:%d, bWaitUntilScenarioEnd: %s", ScenarioID, tostring(bWaitUntilScenarioEnd))
  if ScenarioID > 0 then
    local ScenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
    if not ScenarioModule then
      _SP.Logger.LogError("lt_Common_CompanionNPC_Instance:PlayScenarioInternal, Empty ScenarioModule")
      return
    end
    self.ActivateScenarioID = ScenarioID
    local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
    local PlayerParams = ScenarioSys.GetPlayerParams()
    PlayerParams.ScenarioInstanceIDs = {ScenarioID}
    PlayerParams.PlayReason = "PlayCompanionScenario"
    if bWaitUntilScenarioEnd then
      PlayerParams.LuaObj = self
      PlayerParams.LuaCallBack = self.OnScenarioPlayCompleted
    end
    ScenarioSys:ControllerPlay(PlayerParams)
    if not bWaitUntilScenarioEnd then
      self:OnScenarioPlayCompleted()
    end
  end
end

function lt_Common_CompanionNPC_Instance:OnScenarioPlayCompleted()
  if self.ActivateScenarioID > 0 and self.CompanionNPCComponent then
    self.CompanionNPCComponent:NotifyActionCompleted()
  end
  self.ActivateScenarioID = -1
end

function lt_Common_CompanionNPC_Instance:CheckTaskCompleted()
  if self.PendingTaskData == nil then
    _SP.Logger.LogWarn(string.format("lt_Common_CompanionNPC_Instance:CheckTaskCompleted, self.PendingTaskData is nil"))
    self.CompanionNPCComponent:NotifyTaskCompleted()
    return
  end
  local TaskSubModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if not TaskSubModule then
    _SP.Logger.LogWarn("lt_Common_CompanionNPC_Instance:CheckTaskCompleted Error!!! TaskSubModule is nil!")
    return
  end
  local TaskType = self.PendingTaskData[1]
  local StepID = self.PendingTaskData[2]
  local TaskID = self.PendingTaskData[3]
  local bHasTaskCompleted = TaskSubModule:IsStepFinished(TaskType, TaskID, StepID)
  if bHasTaskCompleted then
    self.CompanionNPCComponent:NotifyTaskCompleted()
    self.PendingTaskData = nil
  else
    if nil ~= self.OnTaskStepFinishHandle then
      self:UnregisterTaskHandle()
      _SP.Logger.LogError("lt_Common_CompanionNPC_Instance:CheckTaskCompleted, OnTaskFinishHandle is not nil")
    end
    local TaskInfoSystem = TaskSubModule:GetSubModuleSystem("TaskInfoSystem")
    self.OnTaskStepFinishHandle = TaskInfoSystem.MultiCastDelegate_OnStepFinished:Register(self, self.OnTaskCompleted)
  end
end

function lt_Common_CompanionNPC_Instance:OnTaskCompleted(InTaskType, InStepID, InTaskID)
  if self.PendingTaskData == nil then
    _SP.Logger.LogWarn(string.format("lt_Common_CompanionNPC_Instance:OnTaskCompleted, self.PendingTaskData is nil, InTaskType=%s, InStepID=%s, InTaskID=%s", tostring(InTaskType), tostring(InStepID), tostring(InTaskID)))
    return
  end
  local TaskType = self.PendingTaskData[1]
  local StepID = self.PendingTaskData[2]
  local TaskID = self.PendingTaskData[3]
  if TaskType == InTaskType and TaskID == InTaskID and StepID == InStepID then
    if self.CompanionNPCComponent then
      self.CompanionNPCComponent:NotifyTaskCompleted()
    end
    self:UnregisterTaskHandle()
    self.PendingTaskData = nil
  end
end

function lt_Common_CompanionNPC_Instance:InBehavior(InBehaviorState)
  if self.CompanionNPCComponent then
    return self.CompanionNPCComponent:InBehavior(InBehaviorState)
  else
    return false
  end
end

function lt_Common_CompanionNPC_Instance:UnregisterTaskHandle()
  if not self.OnTaskStepFinishHandle then
    return
  end
  local TaskModule = _SP.ModuleManager:GetSubModule("GameTaskSystem")
  if not TaskModule then
    _SP.Logger.LogWarn("lt_Common_CompanionNPC_Instance:UnregisterTaskHandle, TaskModule is nil")
    return
  end
  local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
  TaskInfoSystem.MultiCastDelegate_OnStepFinished:UnRegister(self.OnTaskStepFinishHandle)
  self.OnTaskStepFinishHandle = nil
end

function lt_Common_CompanionNPC_Instance:StartFollow(Follower)
  if self.CompanionNPCComponent then
    _SP.Logger.Log("lt_Common_CompanionNPC_Instance:StartFollow")
    self.CompanionNPCComponent:StartFollow(Follower)
  end
end

function lt_Common_CompanionNPC_Instance:StopFollow()
  if self.CompanionNPCComponent then
    _SP.Logger.Log("lt_Common_CompanionNPC_Instance:StopFollow")
    self.CompanionNPCComponent:StopFollow()
  end
end

function lt_Common_CompanionNPC_Instance:StartCompanion()
  if self.bCompanionSetup == false then
    self.bRequestStartCompanion = true
    return
  end
  if self.bDesiredCompanion then
    return
  end
  self.bDesiredCompanion = true
  self:EvaluateCompanionState()
end

function lt_Common_CompanionNPC_Instance:StopCompanion()
  if not self.bDesiredCompanion then
    return
  end
  self.bDesiredCompanion = false
  self:EvaluateCompanionState()
end

function lt_Common_CompanionNPC_Instance:StartCompanionInternal()
  if self.CompanionNPCComponent == nil then
    _SP.Logger.LogError(string.format("lt_Common_CompanionNPC_Instance:StartCompanionInternal, self.CompanionNPCComponent is nil"))
    return
  end
  if self.CompanionNPCComponent.CompanionMethod == UE.ESPCompanionMethod.Follow then
    _SP.Logger.Log("lt_Common_CompanionNPC_Instance:StartCompanionInternal, start follow")
    local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
    if RoleManager then
      local CurrentCharacter = RoleManager:Ca_GetCurrentCharacter()
      if CurrentCharacter then
        self.CompanionNPCComponent:StartFollow(CurrentCharacter)
      else
        _SP.Logger.LogWarn("lt_Common_CompanionNPC_Instance:StartCompanionInternal, invalid current player")
      end
    else
      _SP.Logger.LogWarn("lt_Common_CompanionNPC_Instance:StartCompanionInternal, RoleManager is nil")
    end
  elseif self.CompanionNPCComponent.CompanionMethod == UE.ESPCompanionMethod.Lead then
    self.CompanionNPCComponent:StartLead()
    self:UpdateSplineNode()
  end
end

function lt_Common_CompanionNPC_Instance:StopCompanionInternal()
  if self.CompanionNPCComponent == nil then
    _SP.Logger.LogError(string.format("lt_Common_CompanionNPC_Instance:StopCompanionInternal, self.CompanionNPCComponent is nil"))
    return
  end
  if self.CompanionNPCComponent.CompanionMethod == UE.ESPCompanionMethod.Follow then
    _SP.Logger.Log("lt_Common_CompanionNPC_Instance:StopCompanionInternal, stop follow")
    self.CompanionNPCComponent:StopFollow()
  elseif self.CompanionNPCComponent.CompanionMethod == UE.ESPCompanionMethod.Lead then
    _SP.Logger.Log("lt_Common_CompanionNPC_Instance:StopCompanionInternal, stop lead")
    if -1 == self.ActivateScenarioID then
      self:UnregisterTaskHandle()
      self.CompanionNPCComponent:StopLead()
    else
      local PointIndex = self:GetCurSplinePointIndex() - 1
      _SP.Logger.LogError("lt_Common_CompanionNPC_Instance:StopCompanionInternal, failed to stop lead, Scenario is playing, point index: %d", PointIndex)
    end
  end
end

function lt_Common_CompanionNPC_Instance:SetSuspendReason(InReason, bAdd)
  local prev = self.SuspendReasons
  local newMask
  if bAdd then
    newMask = prev | InReason
  else
    newMask = prev & ~InReason
  end
  if newMask == prev then
    return
  end
  self.SuspendReasons = newMask
  local FadeReasons = lt_Common_CompanionNPC_Instance.EFadeReason.FadeReasons
  if 0 ~= prev & FadeReasons and 0 == newMask & FadeReasons then
    self:ApplyTaskMatchVisibility()
  end
  self:EvaluateFadeState(prev)
  self:EvaluateCompanionState()
end

function lt_Common_CompanionNPC_Instance:EvaluateFadeState(prevMask)
  local FadeReasons = lt_Common_CompanionNPC_Instance.EFadeReason.FadeReasons
  local bWasFaded = 0 ~= prevMask & FadeReasons
  local bIsFaded = 0 ~= self.SuspendReasons & FadeReasons
  if bWasFaded == bIsFaded then
    return
  end
  if self.InteractingObjectHandle == nil then
    _SP.Logger.LogError(string.format("lt_Common_CompanionNPC_Instance:EvaluateFadeState, self.InteractingObjectHandle is nil"))
    return
  end
  if bIsFaded then
    self.InteractingObjectHandle:SetFadeOut()
  else
    self.InteractingObjectHandle:SetFadeIn()
  end
end

function lt_Common_CompanionNPC_Instance:EvaluateCompanionState()
  local bShouldFollow = self.bDesiredCompanion and self.SuspendReasons == lt_Common_CompanionNPC_Instance.EFadeReason.None
  if bShouldFollow == self.bActuallyCompanioning then
    return
  end
  self.bActuallyCompanioning = bShouldFollow
  if bShouldFollow then
    self:StartCompanionInternal()
  else
    self:StopCompanionInternal()
  end
end

function lt_Common_CompanionNPC_Instance:OnRoleChanged()
  if self:IsFollowing() then
    self:StopCompanionInternal()
    self:StartCompanionInternal()
  end
end

function lt_Common_CompanionNPC_Instance:OnRidingStateChanged(bRiding)
  if self.CompanionNPCComponent == nil then
    _SP.Logger.LogWarn("lt_Common_CompanionNPC_Instance:OnRidingStateChanged, component not setup, NPCID=%d", self.InstanceData and self.InstanceData.ID or -1)
    return
  end
  if self.CompanionNPCComponent.CompanionMethod ~= UE.ESPCompanionMethod.Follow then
    return
  end
  self:SetSuspendReason(lt_Common_CompanionNPC_Instance.EFadeReason.InRide, bRiding)
end

function lt_Common_CompanionNPC_Instance:OnTaskChange(InCurrentTask)
  local bMatch = self.InstanceData.TaskID == InCurrentTask
  self.bTaskMatched = bMatch
  self:ApplyTaskMatchVisibility()
  self:SetSuspendReason(lt_Common_CompanionNPC_Instance.EFadeReason.TaskNotMatch, not bMatch)
end

function lt_Common_CompanionNPC_Instance:ApplyTaskMatchVisibility()
  if self.InteractingObjectHandle == nil or not self.InteractingObjectHandle:IsInteractingObjectCreated() then
    return
  end
  local bHide = self.bTaskMatched == false or self.bHide == true or 0 ~= self.SuspendReasons & lt_Common_CompanionNPC_Instance.EFadeReason.FadeReasons
  self.InteractingObjectHandle:SetHideInGame(bHide, true)
end

function lt_Common_CompanionNPC_Instance:IsFollowing()
  return self.CompanionNPCComponent ~= nil and self.CompanionNPCComponent.CompanionMethod == UE.ESPCompanionMethod.Follow and self.CompanionNPCComponent.bCompanionActivated
end

function lt_Common_CompanionNPC_Instance:GetInteractingActor()
  local StateFlowItem = self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem
  return StateFlowItem and StateFlowItem.InteractingObjectActor or nil
end

function lt_Common_CompanionNPC_Instance:SetupCompanionInternal()
  if self.bCompanionSetup == false then
    self.bCompanionSetup = true
    self:OnRidingStateChanged(self.ParentSystem.bInRidingForPlayer)
    local TaskNavModule = _SP.ModuleManager:GetSubModule("TaskNavModule")
    if TaskNavModule then
      local CurTrackTaskID = TaskNavModule:GetCurTrackTaskID()
      self:OnTaskChange(CurTrackTaskID)
    end
    if self.bRequestStartCompanion then
      self.bRequestStartCompanion = false
      self:StartCompanion()
    end
  end
end

function lt_Common_CompanionNPC_Instance:SetEnableDebug(bEnable)
end

return lt_Common_CompanionNPC_Instance

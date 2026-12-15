local lt_Common_FollowAssistant_Base = {}
lt_Common_FollowAssistant_Base.__index = lt_Common_FollowAssistant_Base
local FOLLOW_FLOW_STATE = {
  None = 0,
  OpeningInteractionPanel = 1,
  PreparingHandHold = 2,
  HandHolding = 3
}

function lt_Common_FollowAssistant_Base:New()
  local instance = {}
  setmetatable(instance, self)
  instance:Construct()
  return instance
end

function lt_Common_FollowAssistant_Base:Construct()
end

function lt_Common_FollowAssistant_Base:Initialize(InParentSystem, InstanceID, SpawnData, SpawnSource)
  self.ParentSystem = InParentSystem
  self.SubModuleConfig = InParentSystem.ParentSubModule.SubModuleConfig
  self.InstanceID = InstanceID
  self.SpawnData = SpawnData
  self.SpawnSource = SpawnSource
  self._DeferredStage = self.DeferredStage.None
  self.InteractingSystem = nil
  self.InteractingObjectLoadHandle = nil
  self.InteractingObjectHandle = nil
  self.bLoadFinish = false
  self.bCreate = false
  self.bCreateFinish = false
  self.bAssistantCreatedBroadcasted = false
  self.PendingSkinPlotID = nil
  self.bResumeFollowAfterSkinRefresh = nil
  self.bSuppressCreatedOnSkinRefresh = nil
  local AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
  local SpawnSourceConfig = AffinityModule and AffinityModule.SubModuleConfig and AffinityModule.SubModuleConfig.RomanticDateSpawnSource
  self.bNeedOpenAffinityAnimationListUI = true
  if nil ~= SpawnSourceConfig and (SpawnSource == SpawnSourceConfig.AssistantSequenceOnly or SpawnSource == SpawnSourceConfig.AffinityAssistant) then
    self.bNeedOpenAffinityAnimationListUI = false
  end
  self.CompanionNPCComponent = nil
  self.bCompanionSetup = false
  self.IgnoreDitherPlotHandle = nil
  self.bIsFollowing = false
  self.bIsLookingAt = false
  self.bPlayerInLookAtRange = false
  self.bHandHolding = false
  self.bPlaySequence = false
  self.PendingHandHoldExtraPSMName = nil
  self.HandHoldExtraPSMTickHandle = nil
  self.bWaitingHandHoldExtraPSM = false
  self.bHandHoldExtraPSMWaitLogPrinted = false
  self.bHandHoldAsyncReady = false
  self.FlowState = FOLLOW_FLOW_STATE.None
  self.FlowToken = 0
  self.StartLookAtLength = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AssiatantConfig, "StartLookAtLength")) or 400
  self.StartLookAtAngle = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AssiatantConfig, "StartLookAtAngle")) or 100
  self.EndLookAtAngle = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AssiatantConfig, "EndLookAtAngle")) or 100
  self.NPCLookAtSocketName = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AssiatantConfig, "NPCLookAtSocketName") or ""
  self.FollowTrunDistanceMale = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AssiatantConfig, "FollowTrunDistanceMale") or 150
  self.FollowTrunDistanceFemale = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_AssiatantConfig, "FollowTrunDistanceFemale") or 150
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.FollowTrunDistance = self.FollowTrunDistanceFemale
  if self:GetIsMaleMC() then
    self.FollowTrunDistance = self.FollowTrunDistanceMale
  end
  self:LoadInteractingObject()
  return true
end

function lt_Common_FollowAssistant_Base:Uninitialize()
  self.PendingSkinPlotID = nil
  self.bResumeFollowAfterSkinRefresh = nil
  self.bSuppressCreatedOnSkinRefresh = nil
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self:UnregisterBubble()
  self:UnregisterFromInstanceConflict()
  self:StopHandHold()
  self:OnUnloaded()
  self:RemoveIgnoreDither()
  self:StopFollow()
  local ExtraPSMName = self:GetExtraPSMName()
  if ExtraPSMName then
    local RoleManagerSys = self:GetRoleManagerSystem()
    if RoleManagerSys then
      RoleManagerSys:RequestExtraPSMUnLoad(ExtraPSMName)
    end
  end
  if nil ~= self.InteractingObjectHandle then
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.InteractingObjectHandle.Delegate_OnInteractingStateChange:UnBind()
    self.InteractingObjectHandle:DestroyInteractingObject()
    self.InteractingObjectHandle = nil
  end
  if nil ~= self.InteractingObjectLoadHandle then
    self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
    self.InteractingObjectLoadHandle:Cancel()
    self.InteractingObjectLoadHandle:OnUnInitialize()
    self.InteractingObjectLoadHandle = nil
  end
  self.CompanionNPCComponent = nil
  self.bCompanionSetup = false
  self.SpawnSource = nil
  self.bNeedOpenAffinityAnimationListUI = true
  self.FlowState = FOLLOW_FLOW_STATE.None
  self.FlowToken = self.FlowToken + 1
  self.ParentSystem = nil
end

function lt_Common_FollowAssistant_Base:OnLoaded()
  self:RegisterTrafficFlowObstacleActor()
end

function lt_Common_FollowAssistant_Base:OnUnloaded()
  self:UnRegisterTrafficFlowObstacleActor()
end

function lt_Common_FollowAssistant_Base:OnCreateReady()
  self:OnLoaded()
  self:BroadcastAssistantCreated()
end

function lt_Common_FollowAssistant_Base:RegisterTrafficFlowObstacleActor()
  local IntersectionSchedule = _SP.ModuleManager:GetSubModule("IntersectionSchedule")
  if nil == IntersectionSchedule then
    return
  end
  local StateFlowItem = self.InteractingObjectHandle.StateFlowItem
  if not StateFlowItem or not StateFlowItem.InteractingObjectActor then
    return
  end
  if self.IntersectionScheduleHandleID and self.IntersectionScheduleHandleID > 0 then
    self:UnRegisterTrafficFlowObstacleActor()
  end
  self.IntersectionScheduleHandleID = IntersectionSchedule:RegisterObstacleActor(StateFlowItem.InteractingObjectActor)
  _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:RegisterTrafficFlowObstacleActor InstanceID:%d,HandleID:%d ", self.InstanceID or -1, self.IntersectionScheduleHandleID or -1)
end

function lt_Common_FollowAssistant_Base:UnRegisterTrafficFlowObstacleActor()
  local IntersectionSchedule = _SP.ModuleManager:GetSubModule("IntersectionSchedule")
  if nil == IntersectionSchedule then
    return
  end
  if self.IntersectionScheduleHandleID and self.IntersectionScheduleHandleID > 0 then
    _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:UnRegisterTrafficFlowObstacleActor InstanceID:%d,HandleID:%d", self.InstanceID or -1, self.IntersectionScheduleHandleID or -1)
    IntersectionSchedule:DeleteObstacle(self.IntersectionScheduleHandleID)
  end
  self.IntersectionScheduleHandleID = nil
end

function lt_Common_FollowAssistant_Base:GetCurrentInstanceLocationRot()
  if self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem then
    local Actor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
    if Actor then
      local Loc = Actor:K2_GetActorLocation()
      local Rot = Actor:K2_GetActorRotation()
      return Loc, Rot
    end
  end
  return nil, nil
end

function lt_Common_FollowAssistant_Base:LoadInteractingObject()
  local InteractingObjectSystem = self:GetInteractingObjectSystem()
  if nil == InteractingObjectSystem then
    return
  end
  local ExtraPSMName = self:GetExtraPSMName()
  if ExtraPSMName then
    local RoleManagerSys = self:GetRoleManagerSystem()
    if RoleManagerSys then
      RoleManagerSys:RequestExtraPSMLoad(ExtraPSMName)
    end
  end
  local EntityID = self.SpawnData.InteractingEntityID
  local LoadingHandle = InteractingObjectSystem:LoadInteractingObject(EntityID, "FollowAssistant")
  if self.SpawnData.PlotActorID and self.SpawnData.PlotActorID > 0 then
    LoadingHandle.PlotActorID = self.SpawnData.PlotActorID
  end
  LoadingHandle:SetPlotFaceToPlayer()
  LoadingHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver)
  self.InteractingObjectLoadHandle = LoadingHandle
end

function lt_Common_FollowAssistant_Base:OnInteractingObjectLoadOver(ID)
  self.bLoadFinish = true
end

function lt_Common_FollowAssistant_Base:CreateInteractingObject()
  self.bCreate = true
  self._DeferredStage = self.DeferredStage.WaitCreate
end

function lt_Common_FollowAssistant_Base:OnInteractingObjectCreateOver(ID)
  self.bCreateFinish = true
  self._DeferredStage = self.DeferredStage.WaitCreateOver
  if self.InteractingObjectHandle then
    local StateFlowItem = self.InteractingObjectHandle.StateFlowItem
    local InteractingActor = StateFlowItem and StateFlowItem.InteractingObjectActor
    _SP.Logger.LogWithGFrameNumber("[FollowAssistant] OnCreateOver InstanceID:%d ExpectedPlotID:%s ActualPlotID:%s", self.InstanceID, tostring(self.SpawnData.PlotActorID), tostring(InteractingActor and InteractingActor.PlotActorID))
    self.InteractingObjectHandle:SetPlotActorForceLOD(1)
  end
end

function lt_Common_FollowAssistant_Base:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  self:NotifyBubbleStateChange(LastState, CurrentState)
  if LastState == self.SubModuleConfig.IdleState and CurrentState == self.SubModuleConfig.ControlledState then
    if not self.bNeedOpenAffinityAnimationListUI then
      self.bNeedOpenAffinityAnimationListUI = true
    else
      local AffinityModule = _SP.ModuleManager.CurrentModule.SubModules.Affinity
      if AffinityModule and true ~= self.bPlaySequence and true ~= self.bScenarioPlaying then
        local FollowAssistantID = self.SpawnData.InteractingEntityID
        local NpcInstanceID = self.InteractingObjectHandle and self.InteractingObjectHandle.InteractingObjectInstanceID or -1
        AffinityModule:OpenAffinityAnimationListUI(FollowAssistantID, NpcInstanceID)
        self:StartInteractionPanelFace()
      end
    end
  end
  if LastState == self.SubModuleConfig.ControlledState and CurrentState == self.SubModuleConfig.IdleState then
    self:StopInteractionPanelFace()
  end
  if self:IsHandHoldEnabled() and LastState == self.SubModuleConfig.IdleState and CurrentState == self.SubModuleConfig.InteractState then
    self:TurnToPlayer()
  end
end

function lt_Common_FollowAssistant_Base:EnterControl()
  if self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem then
    self.InteractingObjectHandle.StateFlowItem:SendConditionLogicEvent("Enter")
  end
end

function lt_Common_FollowAssistant_Base:LeaveControl()
  self.bPlayerInLookAtRange = false
  if self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem then
    self.InteractingObjectHandle.StateFlowItem:SendConditionLogicEvent("Leave")
  end
end

function lt_Common_FollowAssistant_Base:BroadcastAssistantCreated()
  if self.bAssistantCreatedBroadcasted then
    return
  end
  self.bAssistantCreatedBroadcasted = true
  if self.bResumeFollowAfterSkinRefresh then
    self:StartFollow()
    if self.bIsFollowing then
      self.bResumeFollowAfterSkinRefresh = nil
    end
  end
  if self.bSuppressCreatedOnSkinRefresh then
    self.bSuppressCreatedOnSkinRefresh = nil
    return
  end
  if self.ParentSystem and self.ParentSystem.Delegate_OnAssistantCreated then
    self.ParentSystem.Delegate_OnAssistantCreated:Broadcast(self.InstanceID, self)
  end
end

function lt_Common_FollowAssistant_Base:IsHandHoldEnabled()
  local Config = self.SubModuleConfig and self.SubModuleConfig.HandHoldConfig
  return nil ~= Config and Config.bEnable == true
end

function lt_Common_FollowAssistant_Base:GetExtraPSMName()
  if self:IsHandHoldEnabled() then
    local Config = self.SubModuleConfig and self.SubModuleConfig.HandHoldConfig
    return Config and Config.ExtraPSMName
  end
  return self.ExtraPSMName
end

function lt_Common_FollowAssistant_Base:GetExtraLoadActions()
  if self:IsHandHoldEnabled() then
    local Config = self.SubModuleConfig and self.SubModuleConfig.HandHoldConfig
    return Config and Config.ExtraLoadActions
  end
  return self.ExtraLoadActions
end

function lt_Common_FollowAssistant_Base:SetupCompanionComponent()
  if self.InteractingObjectHandle == nil or nil == self.InteractingObjectHandle.StateFlowItem then
    return
  end
  local Actor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
  if nil == Actor then
    _SP.Logger.LogError(string.format("FollowAssistantBase:SetupCompanionComponent, Actor is nil, ID=%d", self.InstanceID))
    return
  end
  local CompanionComp = Actor:GetComponentByClass(UE.UCompanionNPCComponent)
  if nil == CompanionComp then
    _SP.Logger.LogError(string.format("FollowAssistantBase:SetupCompanionComponent, UCompanionNPCComponent not found, ID=%d", self.InstanceID))
    return
  end
  self.CompanionNPCComponent = CompanionComp
  self.CompanionNPCComponent.PlotActorInstanceID = Actor.PlotActorInstanceID or -1
  self.CompanionNPCComponent.InteractingObjectInstanceID = self.InteractingObjectHandle.InteractingObjectInstanceID or -1
  self.bCompanionSetup = true
end

function lt_Common_FollowAssistant_Base:StartFollow()
  if not self.bCompanionSetup or self.CompanionNPCComponent == nil then
    _SP.Logger.LogWarn(string.format("FollowAssistantBase:StartFollow, component not ready, ID=%d", self.InstanceID))
    return
  end
  local RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == RoleManager then
    _SP.Logger.LogWarn("FollowAssistantBase:StartFollow, RoleManager is nil")
    return
  end
  local CurrentCharacter = RoleManager:Ca_GetCurrentCharacter()
  if nil == CurrentCharacter then
    _SP.Logger.LogWarn("FollowAssistantBase:StartFollow, CurrentCharacter is nil")
    return
  end
  _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:StartFollow ID:%d ", self.InstanceID or -1)
  if self.bIsLookingAt then
    if self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem then
      local Actor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
      if Actor then
        Actor:ResetLookAt(false)
        _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_Base StartFollow ResetLookAt")
      end
    end
    self.bIsLookingAt = false
    self.bPlayerInLookAtRange = false
  end
  self.bIsFollowing = true
  self:ToggleLookAt()
  self.CompanionNPCComponent:StartFollow(CurrentCharacter)
end

function lt_Common_FollowAssistant_Base:StopFollow()
  if not self.bIsFollowing then
    return
  end
  if self.CompanionNPCComponent then
    self.CompanionNPCComponent:StopFollow()
  end
  self.bIsFollowing = false
  self.bPlayerInLookAtRange = false
  self:ToggleLookAt()
end

function lt_Common_FollowAssistant_Base:ToggleLookAt()
  if not self.InteractingObjectHandle then
    return
  end
  local StateFlowItem = self.InteractingObjectHandle.StateFlowItem
  if not StateFlowItem or not StateFlowItem.InteractingObjectActor then
    return
  end
  if self.bHandHolding or self.bPlaySequence or self.bIsFollowing then
    if self.bIsLookingAt then
      _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_Base HandHold or PlaySequence ResetLookAt")
      StateFlowItem.InteractingObjectActor:ResetLookAt(false)
      self.bIsLookingAt = false
      self.bPlayerInLookAtRange = false
    end
    return
  end
  local InteractActor = StateFlowItem.InteractingObjectActor
  local Dis = InteractActor:GetActorDistanceToPlayer()
  local Angle = math.abs(InteractActor:GetAngleFromActorFrontToPlayer())
  local bInRange = Dis < self.StartLookAtLength and Angle <= self.StartLookAtAngle / 2
  local bOutRange = Dis >= self.StartLookAtLength or Angle > self.EndLookAtAngle / 2
  if bInRange and not self.bPlayerInLookAtRange then
    _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_Base bInRange SetLookAt")
    self.bPlayerInLookAtRange = true
    InteractActor:SetLookAtTargetActor(self.NPCLookAtSocketName)
    self.bIsLookingAt = true
  end
  if bOutRange and self.bPlayerInLookAtRange then
    _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_Base bOutRange ResetLookAt")
    self.bPlayerInLookAtRange = false
    InteractActor:ResetLookAt(false)
    self.bIsLookingAt = false
  end
end

function lt_Common_FollowAssistant_Base:TurnToPlayer()
  if not self:IsHandHoldEnabled() then
    return
  end
  if self.FlowState == FOLLOW_FLOW_STATE.PreparingHandHold or self.FlowState == FOLLOW_FLOW_STATE.HandHolding then
    _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:TurnToPlayer ignored duplicate request ID:%d FlowState:%d", self.InstanceID or -1, self.FlowState)
    return
  end
  self:StopTransitionFeatures()
  self.FlowState = FOLLOW_FLOW_STATE.None
  if not self.InteractingObjectHandle or not self.InteractingObjectHandle.StateFlowItem then
    return
  end
  local InteractActor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
  if not InteractActor then
    return
  end
  if not self:CanHandHold() then
    return
  end
  self.FlowToken = self.FlowToken + 1
  self.FlowState = FOLLOW_FLOW_STATE.PreparingHandHold
  local FlowToken = self.FlowToken
  _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:TurnToPlayer prepare hand hold, ID:%d EntityID:%d FlowToken:%d ExtraPSMName:%s", self.InstanceID or -1, self.SpawnData and self.SpawnData.InteractingEntityID or -1, FlowToken, tostring(self:GetExtraPSMName()))
  self:ClearHandHoldExtraPSMWait(false)
  self:EnsureHandHoldExtraPSMLoadReady()
  local TransitionSystem = self:GetTransitionSystem()
  if not TransitionSystem then
    _SP.Logger.LogWarn("FollowAssistantBase:TurnToPlayer TransitionSystem nil ID:%d", self.InstanceID or -1)
    self:StartHandHold()
    return
  end
  TransitionSystem:StartAdjustPlayerDistance(self, InteractActor, self.FollowTrunDistance, FlowToken, self.OnHandHoldDistanceAdjusted)
end

function lt_Common_FollowAssistant_Base:GetTransitionSystem()
  if not self.ParentSystem then
    return nil
  end
  if self.ParentSystem.GetTransitionSystem then
    return self.ParentSystem:GetTransitionSystem()
  end
  return nil
end

function lt_Common_FollowAssistant_Base:IsFlowCallbackValid(FlowToken, ExpectedState)
  return self.FlowToken == FlowToken and self.FlowState == ExpectedState
end

function lt_Common_FollowAssistant_Base:StopTransitionFeatures()
  self.FlowToken = self.FlowToken + 1
  local TransitionSystem = self:GetTransitionSystem()
  if TransitionSystem then
    TransitionSystem:StopAll(self)
  end
end

function lt_Common_FollowAssistant_Base:StartInteractionPanelFace()
  local StateFlowItem = self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem
  local InteractActor = StateFlowItem and StateFlowItem.InteractingObjectActor
  if not InteractActor or not InteractActor:IsValid() then
    _SP.Logger.LogWarn("FollowAssistantBase:StartInteractionPanelFace actor invalid ID:%d", self.InstanceID or -1)
    return
  end
  local TransitionSystem = self:GetTransitionSystem()
  if not TransitionSystem then
    _SP.Logger.LogWarn("FollowAssistantBase:StartInteractionPanelFace TransitionSystem nil ID:%d", self.InstanceID or -1)
    return
  end
  self:StopTransitionFeatures()
  self.FlowState = FOLLOW_FLOW_STATE.OpeningInteractionPanel
  local FlowToken = self.FlowToken
  _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:StartInteractionPanelFace ID:%d FlowToken:%d", self.InstanceID or -1, FlowToken)
  TransitionSystem:StartFaceToFace(self, InteractActor, FlowToken, self.OnInteractionPanelFaceFeatureFinished, {bPlayerFaceToActor = true})
end

function lt_Common_FollowAssistant_Base:StopInteractionPanelFace()
  if self.FlowState ~= FOLLOW_FLOW_STATE.OpeningInteractionPanel then
    return
  end
  _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:StopInteractionPanelFace ID:%d FlowToken:%d", self.InstanceID or -1, self.FlowToken)
  self:StopTransitionFeatures()
  self.FlowState = FOLLOW_FLOW_STATE.None
end

function lt_Common_FollowAssistant_Base:OnInteractionPanelFaceFeatureFinished(FlowToken, Reason)
  if not self:IsFlowCallbackValid(FlowToken, FOLLOW_FLOW_STATE.OpeningInteractionPanel) then
    _SP.Logger.LogFormat("FollowAssistantBase:Ignore stale panel face callback ID:%d CallbackToken:%s CurrentToken:%s Reason:%s", self.InstanceID or -1, tostring(FlowToken), tostring(self.FlowToken), tostring(Reason))
    return
  end
  _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:Panel face feature finished ID:%d FlowToken:%d Reason:%s", self.InstanceID or -1, FlowToken, tostring(Reason))
end

function lt_Common_FollowAssistant_Base:OnHandHoldDistanceAdjusted(FlowToken, Reason)
  if not self:IsFlowCallbackValid(FlowToken, FOLLOW_FLOW_STATE.PreparingHandHold) then
    _SP.Logger.LogFormat("FollowAssistantBase:Ignore stale hand hold distance callback ID:%d CallbackToken:%s CurrentToken:%s Reason:%s", self.InstanceID or -1, tostring(FlowToken), tostring(self.FlowToken), tostring(Reason))
    return
  end
  local StateFlowItem = self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem
  local InteractActor = StateFlowItem and StateFlowItem.InteractingObjectActor
  local TransitionSystem = self:GetTransitionSystem()
  if not InteractActor or not TransitionSystem then
    _SP.Logger.LogWarn("FollowAssistantBase:OnHandHoldDistanceAdjusted dependency invalid ID:%d FlowToken:%d", self.InstanceID or -1, FlowToken)
    self:StartHandHold()
    return
  end
  _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:Hand hold distance finished ID:%d FlowToken:%d Reason:%s, start actor face", self.InstanceID or -1, FlowToken, tostring(Reason))
  TransitionSystem:StartFaceToFace(self, InteractActor, FlowToken, self.OnHandHoldActorFaceFinished, {bPlayerFaceToActor = false})
end

function lt_Common_FollowAssistant_Base:OnHandHoldActorFaceFinished(FlowToken, Reason)
  if not self:IsFlowCallbackValid(FlowToken, FOLLOW_FLOW_STATE.PreparingHandHold) then
    _SP.Logger.LogFormat("FollowAssistantBase:Ignore stale hand hold actor face callback ID:%d CallbackToken:%s CurrentToken:%s Reason:%s", self.InstanceID or -1, tostring(FlowToken), tostring(self.FlowToken), tostring(Reason))
    return
  end
  _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:Hand hold actor face finished ID:%d FlowToken:%d Reason:%s, start hand hold", self.InstanceID or -1, FlowToken, tostring(Reason))
  self:StartHandHold()
end

function lt_Common_FollowAssistant_Base:CanHandHold()
  if not self:IsHandHoldEnabled() then
    return false
  end
  if not self.InteractingObjectHandle or not self.InteractingObjectHandle.StateFlowItem then
    return false
  end
  local InteractActor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
  if not InteractActor then
    return false
  end
  local RoleManagerSubModule = self.ParentSystem:GetOtherSubModule("RoleManager")
  if not RoleManagerSubModule then
    return false
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if not PlotMgr then
    return false
  end
  local ObserveInfo = PlotMgr:GetObserveInfo(InteractActor.PlotActorInstanceID)
  if not ObserveInfo then
    return false
  end
  local AssistantLoc = ObserveInfo.WorldTransform.Translation
  local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  local HeightDiff = math.abs(AssistantLoc.Z - PlayerPosZ)
  if HeightDiff > self.SubModuleConfig.HandHoldMaxHeightDiff then
    return false
  end
  local HalfHeight = self.SubModuleConfig.HandHoldCapsuleHalfHeight
  local Radius = self.SubModuleConfig.HandHoldCapsuleRadius
  local TraceZ = HalfHeight + Radius
  local Direction2D = _SP.BaseType.FVector2D:new(PlayerPosX - AssistantLoc.X, PlayerPosY - AssistantLoc.Y)
  Direction2D:normalize()
  Direction2D.x = Direction2D.x * Radius
  Direction2D.y = Direction2D.y * Radius
  local StartPos = UE.FVector(PlayerPosX - Direction2D.x, PlayerPosY - Direction2D.y, PlayerPosZ + TraceZ)
  local EndPos = UE.FVector(AssistantLoc.X + Direction2D.x, AssistantLoc.Y + Direction2D.y, AssistantLoc.Z + TraceZ)
  local ParentSubModule = self.ParentSystem and self.ParentSystem.ParentSubModule
  local bDrawDebug = ParentSubModule and ParentSubModule.bDrawCheckDebug == true
  local bHit = UE.USPGameTraceSystem.LuaCapsuleTraceSingleByChannelIgnorePlayer(_SP.GetWorld(), StartPos, EndPos, self.SubModuleConfig.HandHoldCapsuleRadius, HalfHeight, UE.ECollisionChannel.ECC_GameTraceChannel7, bDrawDebug)
  return not bHit
end

function lt_Common_FollowAssistant_Base:StartHandHold()
  if not self:IsHandHoldEnabled() or self.bHandHolding then
    return
  end
  self.bHandHoldAsyncReady = true
  self:TryStartHandHoldWhenReady()
end

function lt_Common_FollowAssistant_Base:TryStartHandHoldWhenReady()
  if not self.bHandHoldAsyncReady then
    return
  end
  if self.bWaitingHandHoldExtraPSM then
    return
  end
  local InteractActor = self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem and self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
  if not InteractActor then
    return
  end
  local RoleManagerSys = self:GetRoleManagerSystem()
  local ExtraPSMName = self:GetExtraPSMName()
  if RoleManagerSys and ExtraPSMName then
    local bIsMaleMC = self:GetIsMaleMC()
    local bNeedEnterAnimation = true
    local RequestInfo = UE.FRuntimeFollowRequestInfo()
    RequestInfo.Mode = UE.EFollowProviderMode.HandHold
    RequestInfo.bNeedEnterAnimation = bNeedEnterAnimation
    RequestInfo.bIsMaleMC = bIsMaleMC
    _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:TryStartHandHoldWhenReady TryRequestHandHold, ID:%d EntityID:%d ExtraPSMName:%s PlotActorInstanceID:%d bIsMaleMC:%s", self.InstanceID or -1, self.SpawnData and self.SpawnData.InteractingEntityID or -1, tostring(ExtraPSMName), InteractActor.PlotActorInstanceID or -1, tostring(bIsMaleMC))
    RoleManagerSys:TryRequestFollowMove(InteractActor.PlotActorInstanceID, RequestInfo)
    self.bHandHolding = true
    self.FlowState = FOLLOW_FLOW_STATE.HandHolding
    self:ClearHandHoldExtraPSMWait(true)
    self.bHandHoldAsyncReady = false
  end
end

function lt_Common_FollowAssistant_Base:GetIsMaleMC()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if nil == PlayerInfo then
    return false
  end
  return PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE
end

function lt_Common_FollowAssistant_Base:EnsureHandHoldExtraPSMLoadReady()
  local ExtraPSMName = self:GetExtraPSMName()
  if not ExtraPSMName then
    return true
  end
  local RoleManagerSys = self:GetRoleManagerSystem()
  if not RoleManagerSys then
    _SP.Logger.LogWarn("FollowAssistantBase:EnsureHandHoldExtraPSMLoadReady RoleManager is nil, ID:%d ExtraPSMName:%s", self.InstanceID or -1, tostring(ExtraPSMName))
    return true
  end
  if RoleManagerSys:WasExtraPSMLoadCompleted(ExtraPSMName) then
    _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:EnsureHandHoldExtraPSMLoadReady loaded, ID:%d EntityID:%d ExtraPSMName:%s", self.InstanceID or -1, self.SpawnData and self.SpawnData.InteractingEntityID or -1, tostring(ExtraPSMName))
    return true
  end
  RoleManagerSys:RequestExtraPSMLoad(ExtraPSMName)
  self.PendingHandHoldExtraPSMName = ExtraPSMName
  self.bWaitingHandHoldExtraPSM = true
  self.bHandHoldExtraPSMWaitLogPrinted = false
  _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:EnsureHandHoldExtraPSMLoadReady request load, ID:%d EntityID:%d ExtraPSMName:%s", self.InstanceID or -1, self.SpawnData and self.SpawnData.InteractingEntityID or -1, tostring(ExtraPSMName))
  if not self.HandHoldExtraPSMTickHandle then
    self.HandHoldExtraPSMTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.UpdateHandHoldExtraPSMLoad)
  end
  return false
end

function lt_Common_FollowAssistant_Base:UpdateHandHoldExtraPSMLoad(DeltaTime)
  if not self.bWaitingHandHoldExtraPSM then
    return
  end
  local ExtraPSMName = self.PendingHandHoldExtraPSMName
  if not ExtraPSMName then
    self:ClearHandHoldExtraPSMWait(true)
    self:TryStartHandHoldWhenReady()
    return
  end
  local RoleManagerSys = self:GetRoleManagerSystem()
  if not RoleManagerSys then
    _SP.Logger.LogWarn("FollowAssistantBase:UpdateHandHoldExtraPSMLoad RoleManager is nil, ID:%d ExtraPSMName:%s", self.InstanceID or -1, tostring(ExtraPSMName))
    self:ClearHandHoldExtraPSMWait(true)
    self:TryStartHandHoldWhenReady()
    return
  end
  if not RoleManagerSys:WasExtraPSMLoadCompleted(ExtraPSMName) then
    if not self.bHandHoldExtraPSMWaitLogPrinted then
      _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:UpdateHandHoldExtraPSMLoad waiting, ID:%d EntityID:%d ExtraPSMName:%s", self.InstanceID or -1, self.SpawnData and self.SpawnData.InteractingEntityID or -1, tostring(ExtraPSMName))
      self.bHandHoldExtraPSMWaitLogPrinted = true
    end
    return
  end
  _SP.Logger.LogWithGFrameNumber("FollowAssistantBase:UpdateHandHoldExtraPSMLoad completed, ID:%d EntityID:%d ExtraPSMName:%s", self.InstanceID or -1, self.SpawnData and self.SpawnData.InteractingEntityID or -1, tostring(ExtraPSMName))
  self:ClearHandHoldExtraPSMWait(true)
  self:TryStartHandHoldWhenReady()
end

function lt_Common_FollowAssistant_Base:ClearHandHoldExtraPSMWait(bKeepAsyncReady)
  if self.HandHoldExtraPSMTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.HandHoldExtraPSMTickHandle)
    self.HandHoldExtraPSMTickHandle = nil
  end
  self.PendingHandHoldExtraPSMName = nil
  self.bWaitingHandHoldExtraPSM = false
  self.bHandHoldExtraPSMWaitLogPrinted = false
  if not bKeepAsyncReady then
    self.bHandHoldAsyncReady = false
  end
end

function lt_Common_FollowAssistant_Base:StopHandHold()
  self:StopTransitionFeatures()
  self:ClearHandHoldExtraPSMWait(false)
  self.FlowState = FOLLOW_FLOW_STATE.None
  if self.bHandHolding then
    local RoleManagerSys = self:GetRoleManagerSystem()
    if RoleManagerSys then
      RoleManagerSys:TryExitHandHold()
    end
    self.bHandHolding = false
    if self.InteractingObjectHandle then
      self.InteractingObjectHandle:SendLogicEvent("ExitHandHold")
    end
  end
end

function lt_Common_FollowAssistant_Base:AddIgnoreDither()
  if self.InteractingObjectHandle == nil or nil == self.InteractingObjectHandle.StateFlowItem then
    return
  end
  local Actor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
  if nil == Actor or not Actor:IsA(UE.AInteractingPlotActor.StaticClass()) then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if nil == PlotMgr then
    return
  end
  local PlotHandle = Actor.PlotActorInstanceID
  if PlotMgr:EnableScenarioDitherMode(PlotHandle, true) then
    self.IgnoreDitherPlotHandle = PlotHandle
  end
end

function lt_Common_FollowAssistant_Base:RemoveIgnoreDither()
  if self.IgnoreDitherPlotHandle == nil then
    return
  end
  local PlotMgr = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
  if PlotMgr then
    PlotMgr:RemoveIgnoreDitherActorByHandle(self.IgnoreDitherPlotHandle)
  end
  self.IgnoreDitherPlotHandle = nil
end

lt_Common_FollowAssistant_Base.DeferredStage = {
  None = 0,
  WaitCreate = 1,
  WaitCreateOver = 2
}

function lt_Common_FollowAssistant_Base:OnCoreTick(DeltaTime)
  if self.PendingSkinPlotID and self.ParentSystem:RefreshAssistantSkin(self) then
    return
  end
  if self.bResumeFollowAfterSkinRefresh and self.bAssistantCreatedBroadcasted then
    self:StartFollow()
    if self.bIsFollowing then
      self.bResumeFollowAfterSkinRefresh = nil
    end
  end
  if self._DeferredStage and self._DeferredStage ~= self.DeferredStage.None then
    self:ProcessDeferredStage()
    return
  end
  if self.bLoadFinish == true and self.bCreate == false then
    if self.InteractingObjectLoadHandle then
      self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
    end
    self:CreateInteractingObject()
  end
  if true == self.bCreateFinish and self.InteractingObjectHandle then
    if self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:IsBinded() then
      self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    end
    self:SyncInteractingActorTransform()
    if self:CheckAutoDestroy() then
      return
    end
    self:ToggleLookAt()
  end
end

function lt_Common_FollowAssistant_Base:ProcessDeferredStage()
  local Stage = self._DeferredStage
  self._DeferredStage = self.DeferredStage.None
  if Stage == self.DeferredStage.WaitCreate then
    if not self.InteractingObjectLoadHandle then
      return
    end
    self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
    local SpawnTrans = _SP.TypeConversion.NewTransform(self.SpawnData.Position, self.SpawnData.Rotation)
    self.InteractingObjectHandle = self.InteractingObjectLoadHandle:CreateLoadedInteractingObject(SpawnTrans, nil, nil, self.SpawnData.PlotActorID)
    if not self.InteractingObjectHandle then
      _SP.Logger.LogWarn("FollowAssistantBase:ProcessDeferredStage, CreateLoadedInteractingObject failed, ID=%d", self.InstanceID)
      return
    end
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver)
    self.InteractingObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingObjectStateChange)
  elseif Stage == self.DeferredStage.WaitCreateOver then
    self:SetupCompanionComponent()
    self:AddIgnoreDither()
    self:RegisterToInstanceConflict()
    if (self.SpawnSource == "AffinityAssistant" or self.SpawnSource == "AssistantSequenceOnly") and self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem then
      self.InteractingObjectHandle.StateFlowItem:SendConditionLogicEvent("Enter")
    end
    self:OnCreateReady()
  end
end

function lt_Common_FollowAssistant_Base:SyncInteractingActorTransform()
  local StateFlowItem = self.InteractingObjectHandle.StateFlowItem
  if not StateFlowItem or not StateFlowItem.InteractingObjectActor then
    return
  end
  StateFlowItem.InteractingObjectActor:SyncTransformFromPlotActor()
end

function lt_Common_FollowAssistant_Base:CheckAutoDestroy()
  if self.bIsFollowing then
    return false
  end
  if not self.InteractingObjectHandle or not self.InteractingObjectHandle.StateFlowItem then
    return false
  end
  local StateFlowItem = self.InteractingObjectHandle.StateFlowItem
  if StateFlowItem.CurrentState == self.SubModuleConfig.InteractState then
    return false
  end
  if not StateFlowItem.InteractingObjectActor then
    return false
  end
  local Dis = StateFlowItem.InteractingObjectActor:GetActorDistanceToPlayer()
  if Dis > self.SubModuleConfig.AutoDestroyDistance then
    local RomanticDateModule = _SP.ModuleManager.CurrentModule.SubModules.RomanticDate
    if RomanticDateModule and RomanticDateModule:CheckOperationValid() and RomanticDateModule:ExitRomanticDate(1) then
      self.ParentSystem:Destroy()
    end
    return true
  end
  return false
end

function lt_Common_FollowAssistant_Base:GetInteractingObjectSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSystem:GetOtherSubModule("InteractingObjectSubModule")
  if InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function lt_Common_FollowAssistant_Base:GetRoleManagerSystem()
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
end

function lt_Common_FollowAssistant_Base:IsFollowOrHandHold()
  return self.bIsFollowing or self.bHandHolding or false
end

function lt_Common_FollowAssistant_Base:RegisterToInstanceConflict()
  local ConflictModule = self.ParentSystem:GetOtherSubModule("InstanceConflict")
  if ConflictModule then
    ConflictModule:SetOccupiedInfoByInteractingID("FollowAssistant", self.SpawnData.InteractingEntityID)
  end
end

function lt_Common_FollowAssistant_Base:UnregisterFromInstanceConflict()
  local ConflictModule = self.ParentSystem:GetOtherSubModule("InstanceConflict")
  if ConflictModule then
    ConflictModule:ClearOccupiedInfoByInteractingID(self.SpawnData.InteractingEntityID)
  end
end

function lt_Common_FollowAssistant_Base:GetBubbleSystem()
  return self.ParentSystem.ParentSubModule:GetSubModuleSystem("FollowAssistantDialogueBubbleSystem")
end

function lt_Common_FollowAssistant_Base:RegisterBubble()
  local BubbleSystem = self:GetBubbleSystem()
  if not BubbleSystem then
    return
  end
  if not self.InteractingObjectHandle then
    return
  end
  local InstanceID = self.InteractingObjectHandle.InteractingObjectInstanceID
  local Loc = self.SpawnData.Position
  BubbleSystem:OnAssistantCreated(self.SpawnData.InteractingEntityID, InstanceID, Loc)
end

function lt_Common_FollowAssistant_Base:UnregisterBubble()
  local BubbleSystem = self:GetBubbleSystem()
  if not BubbleSystem then
    return
  end
  if not self.InteractingObjectHandle then
    return
  end
  local InstanceID = self.InteractingObjectHandle.InteractingObjectInstanceID
  BubbleSystem:OnAssistantRemoved(InstanceID)
end

function lt_Common_FollowAssistant_Base:NotifyBubbleStateChange(LastState, CurrentState)
  local BubbleSystem = self:GetBubbleSystem()
  if not BubbleSystem then
    return
  end
  if not self.InteractingObjectHandle then
    return
  end
  local InstanceID = self.InteractingObjectHandle.InteractingObjectInstanceID
  BubbleSystem:OnAssistantStateChange(InstanceID, LastState, CurrentState)
end

return lt_Common_FollowAssistant_Base

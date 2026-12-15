local s_CSM_FA_TransitionSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local lt_BW_InteractingObject_FaceToFace = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/ModuleSystem/lt_BW_InteractingObject_FaceToFace")
local FEATURE_FACE_TO_FACE = "FaceToFace"
local FEATURE_ADJUST_DISTANCE = "AdjustPlayerDistance"
local DEFAULT_NPC_ANGLE_EPSILON = 0.1

function s_CSM_FA_TransitionSystem:OnConstruct()
  self.FaceToFaceState = nil
  self.AdjustDistanceState = nil
  self.FastTickHandle = nil
end

function s_CSM_FA_TransitionSystem:OnInitialize()
end

function s_CSM_FA_TransitionSystem:OnUnInitialize()
  self:StopAll(nil)
end

function s_CSM_FA_TransitionSystem:GetTransitionConfig()
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  return Config and Config.TransitionConfig or {}
end

function s_CSM_FA_TransitionSystem:GetPlotManagerSystem()
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
end

function s_CSM_FA_TransitionSystem:GetFeatureState(FeatureName)
  if FeatureName == FEATURE_FACE_TO_FACE then
    return self.FaceToFaceState
  elseif FeatureName == FEATURE_ADJUST_DISTANCE then
    return self.AdjustDistanceState
  end
  return nil
end

function s_CSM_FA_TransitionSystem:StartTick()
  if self.FastTickHandle then
    return
  end
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastTick)
end

function s_CSM_FA_TransitionSystem:StopTickIfIdle()
  if self.FaceToFaceState or self.AdjustDistanceState then
    return
  end
  if self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
end

function s_CSM_FA_TransitionSystem:LogFeature(Format, ...)
  _SP.Logger.LogWithGFrameNumber("[FollowAssistantTransition] " .. Format, ...)
end

function s_CSM_FA_TransitionSystem:LogFeatureWarn(Format, ...)
  _SP.Logger.LogWarn("[FollowAssistantTransition] " .. Format, ...)
end

function s_CSM_FA_TransitionSystem:CreateCompletionDelegate(Owner, Callback)
  if type(Owner) ~= "table" or type(Callback) ~= "function" then
    return nil
  end
  local CompletionDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  CompletionDelegate:Register(Owner, Callback)
  return CompletionDelegate
end

function s_CSM_FA_TransitionSystem:NotifyFinished(State, Reason)
  local CompletionDelegate = State.CompletionDelegate
  local OperationToken = State.OperationToken
  State.CompletionDelegate = nil
  if CompletionDelegate then
    CompletionDelegate:Broadcast(OperationToken, Reason)
    CompletionDelegate:RemoveAll()
  end
end

function s_CSM_FA_TransitionSystem:NotifyImmediateFinished(CompletionDelegate, OperationToken, Reason)
  if not CompletionDelegate then
    return
  end
  self:NotifyFinished({CompletionDelegate = CompletionDelegate, OperationToken = OperationToken}, Reason)
end

function s_CSM_FA_TransitionSystem:ClearCompletionDelegate(State)
  if State and State.CompletionDelegate then
    State.CompletionDelegate:RemoveAll()
    State.CompletionDelegate = nil
  end
end

function s_CSM_FA_TransitionSystem:WarnIfOtherOwner(FeatureName, Owner)
  local State = self:GetFeatureState(FeatureName)
  if State and State.Owner ~= Owner then
    self:LogFeatureWarn("feature owner conflict Feature=%s OldOwner=%s NewOwner=%s", FeatureName, tostring(State.Owner and State.Owner.InstanceID), tostring(Owner and Owner.InstanceID))
  end
end

function s_CSM_FA_TransitionSystem:StopFaceToFaceState(bNotify, Reason)
  local State = self.FaceToFaceState
  if not State then
    return
  end
  self.FaceToFaceState = nil
  if State.FaceToFace then
    State.FaceToFace:Finish()
    State.FaceToFace = nil
  end
  self:LogFeature("face to face stop Owner=%s Token=%s Reason=%s", tostring(State.Owner and State.Owner.InstanceID), tostring(State.OperationToken), tostring(Reason))
  if bNotify then
    self:NotifyFinished(State, Reason)
  else
    self:ClearCompletionDelegate(State)
  end
end

function s_CSM_FA_TransitionSystem:StopAdjustDistanceState(bNotify, Reason)
  local State = self.AdjustDistanceState
  if not State then
    return
  end
  self.AdjustDistanceState = nil
  if State.RoleManagerSubModule then
    State.RoleManagerSubModule:StopSimulateMove()
  end
  self:LogFeature("adjust distance stop Owner=%s Token=%s Reason=%s", tostring(State.Owner and State.Owner.InstanceID), tostring(State.OperationToken), tostring(Reason))
  if bNotify then
    self:NotifyFinished(State, Reason)
  else
    self:ClearCompletionDelegate(State)
  end
end

function s_CSM_FA_TransitionSystem:StopFeature(FeatureName, Owner, bNotify, Reason)
  local State = self:GetFeatureState(FeatureName)
  if not State then
    return
  end
  if Owner and State.Owner ~= Owner then
    return
  end
  if FeatureName == FEATURE_FACE_TO_FACE then
    self:StopFaceToFaceState(bNotify, Reason)
  elseif FeatureName == FEATURE_ADJUST_DISTANCE then
    self:StopAdjustDistanceState(bNotify, Reason)
  end
  self:StopTickIfIdle()
end

function s_CSM_FA_TransitionSystem:StopAll(Owner)
  self:StopFeature(FEATURE_FACE_TO_FACE, Owner, false, "Stopped")
  self:StopFeature(FEATURE_ADJUST_DISTANCE, Owner, false, "Stopped")
end

function s_CSM_FA_TransitionSystem:StartFaceToFace(Owner, TargetActor, OperationToken, Callback, Options)
  self:WarnIfOtherOwner(FEATURE_FACE_TO_FACE, Owner)
  self:StopFeature(FEATURE_FACE_TO_FACE, nil, false, "Replaced")
  local CompletionDelegate = self:CreateCompletionDelegate(Owner, Callback)
  if not (Owner and TargetActor) or not TargetActor:IsValid() then
    self:LogFeatureWarn("face to face invalid target Owner=%s", tostring(Owner and Owner.InstanceID))
    self:NotifyImmediateFinished(CompletionDelegate, OperationToken, "InvalidTarget")
    return
  end
  local InteractingObjectSubModule = Owner.ParentSystem and Owner.ParentSystem:GetOtherSubModule("InteractingObjectSubModule")
  local InstanceID = Owner.InteractingObjectHandle and Owner.InteractingObjectHandle.InteractingObjectInstanceID
  if not InteractingObjectSubModule or not InstanceID then
    self:LogFeatureWarn("face to face missing interacting object Owner=%s HasSubModule=%s InstanceID=%s", tostring(Owner.InstanceID), tostring(nil ~= InteractingObjectSubModule), tostring(InstanceID))
    self:NotifyImmediateFinished(CompletionDelegate, OperationToken, "MissingInteractingObject")
    return
  end
  local Config = self:GetTransitionConfig()
  local bPlayerFaceToActor = not Options or Options.bPlayerFaceToActor ~= false
  local Params = {
    LogTag = "FollowAssistantFaceToFace",
    InteractingObjectSubModule = InteractingObjectSubModule,
    InstanceID = InstanceID,
    Actor = TargetActor,
    PlotMgr = self:GetPlotManagerSystem(),
    NPCRotateLimit = tonumber(Config.NPCRotateLimit) or DEFAULT_NPC_ANGLE_EPSILON,
    NPCRotateTime = tonumber(Config.ActorFaceToPlayerDuration) or 0.5,
    NPCRotateBlendIn = tonumber(Config.NPCRotateBlendIn) or 0.25,
    NPCRotateBlendOut = tonumber(Config.NPCRotateBlendOut) or 0.25,
    NPCRotateBodyState = "Natural",
    bEnableNPCRotate = true,
    bEnablePlayerRotate = bPlayerFaceToActor,
    PlayerRotateSource = "FollowAssistant",
    PlayerRotateDuration = tonumber(Config.PlayerFaceToActorDuration) or 1.5,
    bOwnPlayerRotate = true,
    bAllowLinearFallback = true
  }
  local FaceToFace = lt_BW_InteractingObject_FaceToFace.New(Params)
  if not FaceToFace then
    self:LogFeatureWarn("face to face create failed Owner=%s Token=%s", tostring(Owner.InstanceID), tostring(OperationToken))
    self:NotifyImmediateFinished(CompletionDelegate, OperationToken, "CreateFailed")
    return
  end
  if not FaceToFace:ShouldRun() then
    self:LogFeature("face to face skipped Owner=%s Token=%s", tostring(Owner.InstanceID), tostring(OperationToken))
    self:NotifyImmediateFinished(CompletionDelegate, OperationToken, "Completed")
    return
  end
  FaceToFace:Start()
  self.FaceToFaceState = {
    Owner = Owner,
    OperationToken = OperationToken,
    CompletionDelegate = CompletionDelegate,
    FaceToFace = FaceToFace
  }
  self:LogFeature("face to face started Owner=%s Token=%s NeedNPC=%s NeedPlayer=%s", tostring(Owner.InstanceID), tostring(OperationToken), tostring(FaceToFace.bNeedNPCRotate), tostring(FaceToFace.bNeedPlayerRotate))
  self:StartTick()
end

function s_CSM_FA_TransitionSystem:StartAdjustPlayerDistance(Owner, TargetActor, TargetDistance, OperationToken, Callback)
  self:WarnIfOtherOwner(FEATURE_ADJUST_DISTANCE, Owner)
  self:StopFeature(FEATURE_ADJUST_DISTANCE, nil, false, "Replaced")
  local CompletionDelegate = self:CreateCompletionDelegate(Owner, Callback)
  if not (Owner and TargetActor) or not TargetActor:IsValid() then
    self:LogFeatureWarn("adjust distance invalid target Owner=%s", tostring(Owner and Owner.InstanceID))
    self:NotifyImmediateFinished(CompletionDelegate, OperationToken, "InvalidTarget")
    return
  end
  local RoleManagerSubModule = Owner.ParentSystem and Owner.ParentSystem:GetOtherSubModule("RoleManager")
  if not RoleManagerSubModule then
    self:LogFeatureWarn("adjust distance RoleManagerSubModule nil Owner=%s", tostring(Owner.InstanceID))
    self:NotifyImmediateFinished(CompletionDelegate, OperationToken, "MissingRoleManager")
    return
  end
  local Distance = TargetActor:GetActorDistanceToPlayer()
  local PlayerPosX, PlayerPosY = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  local AssistantLoc = TargetActor:K2_GetActorLocation()
  local DirX = AssistantLoc.X - PlayerPosX
  local DirY = AssistantLoc.Y - PlayerPosY
  local Len = math.sqrt(DirX * DirX + DirY * DirY)
  if Len <= 0 then
    self:NotifyImmediateFinished(CompletionDelegate, OperationToken, "Completed")
    return
  end
  if TargetDistance >= Distance then
    self:NotifyImmediateFinished(CompletionDelegate, OperationToken, "Completed")
    return
  end
  local bMovingCloser = TargetDistance < Distance
  local Sign = bMovingCloser and 1 or -1
  RoleManagerSubModule:SetSimulateMove({
    x = Sign * DirX / Len,
    y = Sign * DirY / Len
  }, 1.0)
  local Config = self:GetTransitionConfig()
  self.AdjustDistanceState = {
    Owner = Owner,
    OperationToken = OperationToken,
    CompletionDelegate = CompletionDelegate,
    InteractActor = TargetActor,
    RoleManagerSubModule = RoleManagerSubModule,
    TargetDistance = TargetDistance,
    bMovingCloser = bMovingCloser,
    ElapsedTime = 0,
    Timeout = tonumber(Config.AdjustDistanceTimeout) or 0.5
  }
  self:LogFeature("adjust distance started Owner=%s Token=%s Distance=%.2f TargetDistance=%.2f MovingCloser=%s", tostring(Owner.InstanceID), tostring(OperationToken), Distance, TargetDistance, tostring(bMovingCloser))
  self:StartTick()
end

function s_CSM_FA_TransitionSystem:FinishFaceToFace(Reason)
  self:StopFaceToFaceState(true, Reason)
  self:StopTickIfIdle()
end

function s_CSM_FA_TransitionSystem:FinishAdjustDistance(Reason)
  self:StopAdjustDistanceState(true, Reason)
  self:StopTickIfIdle()
end

function s_CSM_FA_TransitionSystem:UpdateFaceToFace(DeltaTime)
  local State = self.FaceToFaceState
  if not State then
    return
  end
  if not State.FaceToFace then
    self:FinishFaceToFace("MissingFeature")
    return
  end
  State.FaceToFace:Update(DeltaTime)
  if State.FaceToFace:IsFinished() then
    self:FinishFaceToFace("Completed")
  end
end

function s_CSM_FA_TransitionSystem:UpdateAdjustDistance(DeltaTime)
  local State = self.AdjustDistanceState
  if not State then
    return
  end
  local InteractActor = State.InteractActor
  if not InteractActor or not InteractActor:IsValid() then
    self:FinishAdjustDistance("InvalidTarget")
    return
  end
  State.ElapsedTime = State.ElapsedTime + DeltaTime
  local Distance = InteractActor:GetActorDistanceToPlayer()
  local bReached = false
  if State.bMovingCloser then
    bReached = Distance <= State.TargetDistance
  else
    bReached = Distance >= State.TargetDistance
  end
  if not bReached and State.ElapsedTime >= State.Timeout then
    bReached = true
  end
  if bReached then
    self:FinishAdjustDistance("Completed")
    return
  end
  local PlayerPosX, PlayerPosY = State.RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  local AssistantLoc = InteractActor:K2_GetActorLocation()
  local DirX = AssistantLoc.X - PlayerPosX
  local DirY = AssistantLoc.Y - PlayerPosY
  local Len = math.sqrt(DirX * DirX + DirY * DirY)
  if Len > 0 then
    local Sign = State.bMovingCloser and 1 or -1
    State.RoleManagerSubModule:SetSimulateMove({
      x = Sign * DirX / Len,
      y = Sign * DirY / Len
    }, DeltaTime)
  end
end

function s_CSM_FA_TransitionSystem:OnFastTick(DeltaTime)
  self:UpdateFaceToFace(DeltaTime)
  self:UpdateAdjustDistance(DeltaTime)
  self:StopTickIfIdle()
end

return s_CSM_FA_TransitionSystem

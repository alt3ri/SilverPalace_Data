local FollowAssistantBase = require("Module/CommonSubModule/SubModule_FollowAssistant/Instances/lt_Common_FollowAssistant_Base")
local lt_Common_FollowAssistant_SeqPlayer = {}
lt_Common_FollowAssistant_SeqPlayer.__index = lt_Common_FollowAssistant_SeqPlayer
setmetatable(lt_Common_FollowAssistant_SeqPlayer, {__index = FollowAssistantBase})

local function GetInteractIDByFollowAssistantID(FollowAssistantID)
  FollowAssistantID = FollowAssistantID or 0
  if FollowAssistantID <= 0 then
    return 0
  end
  local BaseInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if not BaseInfoTable then
    return 0
  end
  for _, Row in pairs(BaseInfoTable) do
    if Row.FollowAssistantID == FollowAssistantID then
      return Row.InteractID or 0
    end
  end
  return 0
end

function lt_Common_FollowAssistant_SeqPlayer:ApplyInteractingObjectClapperParams(Params)
  local StateFlowItem = self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem
  local InteractActor = StateFlowItem and StateFlowItem.InteractingObjectActor
  if InteractActor then
    Params.OverrideClapperPos = _SP.TypeConversion.toLuaVector(InteractActor:K2_GetActorLocation())
    Params.OverrideClapperRot = _SP.TypeConversion.toLuaRotator(InteractActor:K2_GetActorRotation())
    _SP.Logger.LogWithGFrameNumber("[FollowAssistant_SeqPlayer] ApplyInteractingObjectClapperParams InteractActor Location:%s Rot:%s", tostring(Params.OverrideClapperPos), tostring(Params.OverrideClapperRot))
    return
  end
  local RoleManagerSubModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerSubModule then
    local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
    Params.OverrideClapperPos = _SP.BaseType.FVector:new(PlayerPosX, PlayerPosY, PlayerPosZ)
    local CharTransform = RoleManagerSubModule:GetCharacterTransform()
    Params.OverrideClapperRot = _SP.TypeConversion.toLuaRotator(CharTransform.Rotation)
    _SP.Logger.LogWithGFrameNumber("[FollowAssistant_SeqPlayer] ApplyInteractingObjectClapperParams CurrentCharacter Location:%s", tostring(Params.OverrideClapperPos))
  end
end

function lt_Common_FollowAssistant_SeqPlayer:New()
  local instance = FollowAssistantBase.New(self)
  return instance
end

function lt_Common_FollowAssistant_SeqPlayer:Initialize(InParentSystem, InstanceID, SpawnData, SpawnSource)
  if FollowAssistantBase.Initialize(self, InParentSystem, InstanceID, SpawnData, SpawnSource) == false then
    return false
  end
  local AffinityModule = self.ParentSystem:GetOtherSubModule("Affinity")
  if AffinityModule then
    local InteractID = GetInteractIDByFollowAssistantID(self.SpawnData.InteractingEntityID)
    if InteractID > 0 then
      local AnimationList = AffinityModule:GetAnimationListByInteractID(InteractID)
      for _, AnimationInfo in pairs(AnimationList or {}) do
        if AnimationInfo.ScenarioID > 0 then
          self.SequenceID = AnimationInfo.ScenarioID
          _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_SeqPlayer:Initialize GetAnimationListByInteractID %s %s", tostring(self.SequenceID), tostring(InteractID))
        end
      end
    end
  end
  if not self.SequenceID or 0 == self.SequenceID then
    _SP.Logger.LogWarn("[FollowAssistant_SeqPlayer] SequenceID is nil or 0, will not play sequence")
    self.SequenceID = nil
  end
  _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_SeqPlayer:Initialize Finish %s", tostring(self.SequenceID))
  self.bScenarioPlaying = false
  self.DelegateHandle_AssetPrepare = nil
  self.SequenceStopHandle = nil
  self.SequenceSystemRef = nil
  self.WaitingSequenceID = nil
  self.PresentationProxyToken = nil
  self.PresentationProxyPlotHandle = nil
  return true
end

function lt_Common_FollowAssistant_SeqPlayer:OnCreateReady()
  self:OnLoaded()
  if self.SequenceID then
    self:PrepareScenarioAssets()
  else
    self:BroadcastAssistantCreated()
  end
end

function lt_Common_FollowAssistant_SeqPlayer:OnUnloaded()
  self:StopScenario()
  self:UnloadScenario()
  self:UnRegisterTrafficFlowObstacleActor()
end

function lt_Common_FollowAssistant_SeqPlayer:PrepareScenarioAssets()
  if self.bScenarioPlaying then
    return
  end
  local ScenarioSys = self:GetScenarioSystem()
  if not ScenarioSys then
    self:BroadcastAssistantCreated()
    return
  end
  local PlayerParams = ScenarioSys:GetPlayerParams()
  PlayerParams.ScenarioInstanceID = self.SequenceID
  self:ApplyInteractingObjectClapperParams(PlayerParams)
  local PlotActorHandle = self:GetPlotActorID()
  if PlotActorHandle > 0 then
    PlayerParams.PlotActorHandles = {PlotActorHandle}
    PlayerParams.PlotActorSlots = {0}
    PlayerParams.bPrepareCPPAssets = true
  end
  _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_SeqPlayer:PrepareScenarioAssets %s  PlotActorHandleID %s", tostring(self.SequenceID), tostring(PlotActorHandle))
  self.DelegateHandle_AssetPrepare = ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetPrepared)
  ScenarioSys:PrepareAssets(PlayerParams)
end

function lt_Common_FollowAssistant_SeqPlayer:OnScenarioAssetPrepared()
  _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_SeqPlayer:OnScenarioAssetPrepared %s", tostring(self.SequenceID))
  if self.DelegateHandle_AssetPrepare then
    local ScenarioSys = self:GetScenarioSystem()
    if ScenarioSys then
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
      local TargetPlayerLocation = ScenarioSys:GetPlayerBindingSpeakerInitialWorldLocation(self.SequenceID)
      self.OffsetDistance, self.OffsetYaw = self:CalculateRelativeYawDistance(TargetPlayerLocation)
      _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_SeqPlayer:OnScenarioAssetPrepared PlayerLocation %s %s %s", tostring(TargetPlayerLocation), tostring(self.OffsetDistance), tostring(self.OffsetYaw))
    end
    self.DelegateHandle_AssetPrepare = nil
  end
  self:BroadcastAssistantCreated()
end

function lt_Common_FollowAssistant_SeqPlayer:CalculateRelativeYawDistance(TargetPlayerLocation)
  if self.InteractingObjectHandle == nil or nil == self.InteractingObjectHandle.StateFlowItem then
    return
  end
  local InstanceActor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
  if nil == InstanceActor then
    return
  end
  local IsSuccess, Distance, Yaw = UE.USPGameLuaFunctionLibrary.GetDistanceAndYawToActor(InstanceActor, TargetPlayerLocation)
  if IsSuccess then
    return Distance, Yaw
  end
  return nil, nil
end

function lt_Common_FollowAssistant_SeqPlayer:LoadAndPlaySequence()
  if not self.SequenceID then
    return
  end
  self:PrepareScenarioAssets()
end

function lt_Common_FollowAssistant_SeqPlayer:CheckCanPlaySequence(CheckParams)
  CheckParams = CheckParams or {}
  local Radius = tonumber(CheckParams.Radius)
  local Height = tonumber(CheckParams.Height)
  local Tolerance = tonumber(CheckParams.Tolerance) or 10
  local OffsetDistance = tonumber(CheckParams.OffsetDistance) or 0
  local OffsetYaw = tonumber(CheckParams.OffsetYaw) or 0
  local ParentSubModule = self.ParentSystem and self.ParentSystem.ParentSubModule
  local SubModuleConfig = ParentSubModule and ParentSubModule.SubModuleConfig
  local HorizontalPlaneOffset = tonumber(SubModuleConfig and SubModuleConfig.HorizontalPlaneOffset) or 5
  local DrawDebug = ParentSubModule and ParentSubModule.bDrawCheckDebug == true
  _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_SeqPlayer:CheckCanPlaySequence R:%s H:%s T:%s HPO:%s OffsetDistance:%s OffsetYaw:%s", tostring(Radius), tostring(Height), tostring(Tolerance), tostring(HorizontalPlaneOffset), tostring(OffsetDistance), tostring(OffsetYaw))
  if not (Radius and not (Radius <= 0) and Height) or Height <= 0 then
    return true
  end
  local RoleManagerSubModule = self.ParentSystem and self.ParentSystem:GetOtherSubModule("RoleManager")
  if not RoleManagerSubModule then
    return false
  end
  local StateFlowItem = self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem
  local InteractActor = StateFlowItem and StateFlowItem.InteractingObjectActor
  if not InteractActor then
    return false
  end
  local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  if not PlayerPosZ then
    return false
  end
  local ActorLoc = InteractActor:K2_GetActorLocation()
  if not ActorLoc or HorizontalPlaneOffset < math.abs(ActorLoc.Z - PlayerPosZ) then
    if DrawDebug then
      UE.UKismetSystemLibrary.DrawDebugLine(_SP.GetWorld(), ActorLoc, UE.FVector(PlayerPosX, PlayerPosY, PlayerPosZ), UE.FLinearColor(1, 0, 0, 1), 3.0, 3.0)
    end
    return false
  end
  local ActorsToIgnore = UE.TArray(UE.AActor)
  local RoleManager = self:GetRoleManagerSystem()
  if RoleManager then
    local PlayerCharacter = RoleManager:Ca_GetCurrentCharacter()
    if PlayerCharacter then
      ActorsToIgnore:Add(PlayerCharacter)
    end
  end
  ActorsToIgnore:Add(InteractActor)
  local IsSuccess, TargetPlayerLocation = UE.USPGameLuaFunctionLibrary.GetLocationByRelativeDistanceYaw(InteractActor, OffsetDistance, OffsetYaw)
  local CenterX = ActorLoc.X
  local CenterY = ActorLoc.Y
  if true == IsSuccess then
    CenterX = (TargetPlayerLocation.X + ActorLoc.X) * 0.5
    CenterY = (TargetPlayerLocation.Y + ActorLoc.Y) * 0.5
  end
  local HalfHeight = Height * 0.5
  local TraceCenter = UE.FVector(CenterX, CenterY, ActorLoc.Z + Tolerance + HalfHeight)
  local bHit = UE.USPGameTraceSystem.LuaCylinderTraceSingleTraversabilityTraceWithIgnore(_SP.GetWorld(), TraceCenter, UE.FRotator(0, 0, 0), Radius, HalfHeight, ActorsToIgnore, DrawDebug)
  local bHasGround = true
  if not bHit then
    local YawOffsets = {
      0,
      45,
      90,
      -45,
      -90,
      135,
      -135,
      180
    }
    local CheckRadiusList = {
      Radius,
      Radius * 0.5
    }
    local CheckDownDistance = 10
    local TraceGroundDistance = Tolerance + CheckDownDistance
    local GroundCenter = UE.FVector(CenterX, CenterY, ActorLoc.Z + Tolerance)
    for _, YawOffset in ipairs(YawOffsets) do
      for _, CheckRadius in ipairs(CheckRadiusList) do
        local TestRot = UE.FRotator(0, YawOffset, 0)
        local Dir = TestRot:GetForwardVector()
        local GroundStart = GroundCenter + Dir * CheckRadius
        local bGroundHit, FloorZ = UE.USPGameTraceSystem.LuaFindFloorZ(_SP.GetWorld(), GroundStart, TraceGroundDistance, nil, nil, DrawDebug)
        if not bGroundHit then
          bHasGround = false
          break
        end
      end
      if not bHasGround then
        break
      end
    end
  end
  return not bHit and bHasGround
end

function lt_Common_FollowAssistant_SeqPlayer:LogPlaySequenceOffset()
  _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_SeqPlayer \229\165\189\230\132\159\229\186\166 \229\189\147\229\137\141\232\167\146\232\137\178\229\129\143\231\167\187\230\149\176\230\141\174 OffsetDistance : %s, OffsetYaw : %s", tostring(self.OffsetDistance), tostring(self.OffsetYaw))
end

function lt_Common_FollowAssistant_SeqPlayer:PlaySequence(SeqID)
  if nil ~= SeqID and SeqID ~= self.SequenceID then
    return
  end
  local ScenarioSys = self:GetScenarioSystem()
  if not ScenarioSys then
    return
  end
  local Params = ScenarioSys:GetPlayerParams()
  self:ApplyInteractingObjectClapperParams(Params)
  self.bPlaySequence = true
  self:ToggleLookAt()
  local PlotActorHandle = self:GetPlotActorID()
  if PlotActorHandle > 0 then
    self:AcquirePresentationProxy(PlotActorHandle)
    Params.PlotActorHandles = {PlotActorHandle}
    Params.PlotActorSlots = {0}
    Params.bPrepareCPPAssets = true
  end
  _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_SeqPlayer:PlaySequence %s PlotActorHandleID %s", tostring(self.SequenceID), tostring(PlotActorHandle))
  Params.ScenarioInstanceIDs = {
    self.SequenceID
  }
  Params.PlayReason = "FollowAssistant_SeqPlayer"
  Params.LuaObj = self
  Params.LuaCallBack = self.OnScenarioPlayOver
  self.bScenarioPlaying = true
  ScenarioSys:ControllerPlay(Params)
  self:RegisterSequenceStopListener(self.SequenceID)
  if self.ParentSystem and self.ParentSystem.Delegate_OnScenarioStart then
    self.ParentSystem.Delegate_OnScenarioStart:Broadcast(self.SpawnData.InteractingEntityID, self.SequenceID)
  end
end

function lt_Common_FollowAssistant_SeqPlayer:OnScenarioPlayOver()
  self.bScenarioPlaying = false
  self:CleanupListeners()
  self.bPlaySequence = false
  self:ToggleLookAt()
  self:ReleasePresentationProxy()
  if self.ParentSystem and self.ParentSystem.Delegate_OnScenarioPlayOver then
    self.ParentSystem.Delegate_OnScenarioPlayOver:Broadcast(self.SpawnData.InteractingEntityID, self.SequenceID)
  end
end

function lt_Common_FollowAssistant_SeqPlayer:OnSequenceStoped(SequenceID)
  if SequenceID ~= self.WaitingSequenceID then
    return
  end
  self:CleanupListeners()
  self.bScenarioPlaying = false
  self.bPlaySequence = false
  self:ToggleLookAt()
  self:ReleasePresentationProxy()
end

function lt_Common_FollowAssistant_SeqPlayer:RegisterSequenceStopListener(SequenceID)
  local SequenceModule = self.ParentSystem:GetOtherSubModule("SPSequenceManager")
  if not SequenceModule then
    return
  end
  local SequenceSystem = SequenceModule:GetSubModuleSystem("SPSequenceManager")
  if not SequenceSystem then
    return
  end
  self.WaitingSequenceID = SequenceID
  self.SequenceStopHandle = SequenceSystem:RegisterSPSequenceStopedCallback(self, self.OnSequenceStoped)
  self.SequenceSystemRef = SequenceSystem
end

function lt_Common_FollowAssistant_SeqPlayer:UnregisterSequenceStopListener()
  if self.SequenceStopHandle and self.SequenceSystemRef then
    self.SequenceSystemRef:UnRegisterSPSequenceStopedCallback(self.SequenceStopHandle)
    self.SequenceStopHandle = nil
    self.SequenceSystemRef = nil
  end
  self.WaitingSequenceID = nil
end

function lt_Common_FollowAssistant_SeqPlayer:CleanupListeners()
  self:UnregisterSequenceStopListener()
end

function lt_Common_FollowAssistant_SeqPlayer:StopScenario()
  if self.DelegateHandle_AssetPrepare then
    local ScenarioSys = self:GetScenarioSystem()
    if ScenarioSys then
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DelegateHandle_AssetPrepare)
    end
    self.DelegateHandle_AssetPrepare = nil
  end
  self.bPlaySequence = false
  self.bScenarioPlaying = false
  self:ToggleLookAt()
  self:CleanupListeners()
  self:ReleasePresentationProxy()
end

function lt_Common_FollowAssistant_SeqPlayer:UnloadScenario()
  if self.SequenceID == nil or 0 == self.SequenceID then
    return
  end
  _SP.Logger.LogWithGFrameNumber("lt_Common_FollowAssistant_SeqPlayer:UnloadScenario %s", tostring(self.SequenceID))
  local ScenarioSys = self:GetScenarioSystem()
  if ScenarioSys then
    ScenarioSys:TryUnloadAssets(self.SequenceID)
  end
  self.SequenceID = nil
end

function lt_Common_FollowAssistant_SeqPlayer:GetScenarioSystem()
  if not self.ParentSystem then
    return nil
  end
  local ScenarioSubModule = self.ParentSystem.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
  if not ScenarioSubModule then
    return nil
  end
  return ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
end

function lt_Common_FollowAssistant_SeqPlayer:GetPlotActorManager()
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if not GameSystemManager then
    return nil
  end
  return GameSystemManager:GetGameSystem(UE.USPPlotActorManagerSystem.StaticClass())
end

function lt_Common_FollowAssistant_SeqPlayer:AcquirePresentationProxy(PlotActorHandle)
  if self.PresentationProxyToken and self.PresentationProxyToken > 0 then
    return self.PresentationProxyToken
  end
  PlotActorHandle = tonumber(PlotActorHandle) or 0
  if not (not (PlotActorHandle <= 0) and self.SequenceID) or self.SequenceID <= 0 then
    return nil
  end
  local PlotActorManager = self:GetPlotActorManager()
  if not PlotActorManager or not PlotActorManager.AcquirePresentationProxy then
    _SP.Logger.LogWarn("[FollowAssistant_SeqPlayer] AcquirePresentationProxy manager API unavailable Handle:%d SequenceID:%d", PlotActorHandle, self.SequenceID)
    return nil
  end
  local Reason = UE.ESPPlotActorPresentationProxyReason.ScenarioPerform
  local Token = PlotActorManager:AcquirePresentationProxy(PlotActorHandle, Reason, self.SequenceID)
  if Token and Token > 0 then
    self.PresentationProxyToken = Token
    self.PresentationProxyPlotHandle = PlotActorHandle
    _SP.Logger.LogWithGFrameNumber("[FollowAssistant_SeqPlayer] AcquirePresentationProxy Handle:%d Token:%d ScenarioID:%d", PlotActorHandle, Token, self.SequenceID)
  else
    _SP.Logger.LogWarn("[FollowAssistant_SeqPlayer] AcquirePresentationProxy failed Handle:%d ScenarioID:%d", PlotActorHandle, self.SequenceID)
  end
  return self.PresentationProxyToken
end

function lt_Common_FollowAssistant_SeqPlayer:ReleasePresentationProxy()
  local Token = self.PresentationProxyToken
  local PlotActorHandle = self.PresentationProxyPlotHandle
  self.PresentationProxyToken = nil
  self.PresentationProxyPlotHandle = nil
  if not (Token and not (Token <= 0) and PlotActorHandle) or PlotActorHandle <= 0 then
    return
  end
  local PlotActorManager = self:GetPlotActorManager()
  if PlotActorManager and PlotActorManager.ReleasePresentationProxy then
    PlotActorManager:ReleasePresentationProxy(PlotActorHandle, Token)
    _SP.Logger.LogWithGFrameNumber("[FollowAssistant_SeqPlayer] ReleasePresentationProxy Handle:%d Token:%d ScenarioID:%d", PlotActorHandle, Token, self.SequenceID or 0)
  end
end

function lt_Common_FollowAssistant_SeqPlayer:GetPlotActorID()
  if self.InteractingObjectHandle and self.InteractingObjectHandle.StateFlowItem then
    local Actor = self.InteractingObjectHandle.StateFlowItem.InteractingObjectActor
    if Actor then
      return Actor.PlotActorInstanceID or -1
    end
  end
  return -1
end

return lt_Common_FollowAssistant_SeqPlayer

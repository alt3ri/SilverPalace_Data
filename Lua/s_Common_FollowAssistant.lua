local s_Common_FollowAssistant = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_FollowAssistant:OnConstruct()
  self.CurrentInstance = nil
  self.CurrentInstanceType = nil
  self.PendingSpawnData = nil
  self.CharacterCreatedEventID = nil
  self.ObjectPools = {}
  self.CachedChairTransform = nil
  self.CameraFocusTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.CameraFocusTimer:Bind(self, self.OnCameraFocusTimer)
  self.Delegate_OnAssistantCreated = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnScenarioStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_OnScenarioPlayOver = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CoreTickHandle = nil
  self.TransitionSystem = nil
  self.PlayerDetailDataModule = nil
  self.CharacterSkinChangedBindID = nil
end

function s_Common_FollowAssistant:OnInitialize()
  self.TransitionSystem = self.ParentSubModule:GetSubModuleSystem("FollowAssistantTransition")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.CharacterSkinChangedBindID = self.PlayerDetailDataModule:RegisterCharacterSkinChangedDelegate(self, self.OnCharacterSkinChanged)
  end
end

function s_Common_FollowAssistant:OnUnInitialize()
  if self.PlayerDetailDataModule and self.CharacterSkinChangedBindID then
    self.PlayerDetailDataModule:UnRegisterCharacterSkinChangedDelegate(self.CharacterSkinChangedBindID)
  end
  self.CharacterSkinChangedBindID = nil
  self.PlayerDetailDataModule = nil
  self:Destroy()
  self.TransitionSystem = nil
  self.Delegate_OnAssistantCreated = nil
  self.Delegate_OnScenarioStart = nil
  self.Delegate_OnScenarioPlayOver = nil
  if nil ~= self.CameraFocusTimer then
    self.CameraFocusTimer:UnBind()
    self.CameraFocusTimer = nil
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_Common_FollowAssistant:GetAssistantType(TemplateID)
  local Config = self.ParentSubModule.SubModuleConfig
  local TypeName = Config.TemplateTypeMap[TemplateID]
  if TypeName and Config.AssistantClassMap[TypeName] then
    return TypeName
  end
  return Config.AssistantType.Default
end

function s_Common_FollowAssistant:OnCharacterSkinChanged(UniqueID, OldSkinID, SkinID)
  local Instance = self.CurrentInstance
  local SpawnData = self.PendingSpawnData
  if Instance then
    SpawnData = Instance.SpawnData
  end
  if not SpawnData or not self.PlayerDetailDataModule then
    return
  end
  local AffinityModule = self:GetOtherSubModule("Affinity")
  local AffinityData = AffinityModule and AffinityModule:GetAffinityData(UniqueID)
  if not AffinityData or AffinityModule:GetCharacterFollowAssistantID(AffinityData.CharacterID) ~= SpawnData.TemplateID then
    return
  end
  local PlotID = self.PlayerDetailDataModule:GetCharacterAffinityPlotID(AffinityData.CharacterID, SkinID)
  if not PlotID or PlotID <= 0 then
    _SP.Logger.LogWarn("[SM_Common_FollowAssistant] s_Common_FollowAssistant:OnCharacterSkinChanged - Invalid PlotID UniqueID:%d SkinID:%d", UniqueID, SkinID)
    return
  end
  if Instance then
    Instance.PendingSkinPlotID = nil
    if SpawnData.PlotActorID ~= PlotID then
      Instance.PendingSkinPlotID = PlotID
    end
  else
    SpawnData.PlotID = PlotID
  end
  _SP.Logger.LogFormat("[SM_Common_FollowAssistant] s_Common_FollowAssistant:OnCharacterSkinChanged - UniqueID:%d OldSkinID:%d SkinID:%d PlotID:%d", UniqueID, OldSkinID, SkinID, PlotID)
end

function s_Common_FollowAssistant:RefreshAssistantSkin(Instance)
  if self.CurrentInstance ~= Instance or not Instance.PendingSkinPlotID then
    return false
  end
  if Instance.bHandHolding or Instance.bWaitingHandHoldExtraPSM or Instance.bPlaySequence or Instance.bScenarioPlaying or 0 ~= Instance.FlowState then
    return false
  end
  if Instance.bCreateFinish and not Instance.bAssistantCreatedBroadcasted then
    return false
  end
  local StateFlowItem = Instance.InteractingObjectHandle and Instance.InteractingObjectHandle.StateFlowItem
  if StateFlowItem and StateFlowItem:GetInteractingState() ~= self.ParentSubModule.SubModuleConfig.IdleState then
    return false
  end
  local SpawnData = {}
  for Key, Value in pairs(Instance.SpawnData) do
    SpawnData[Key] = Value
  end
  local Location, Rotation = Instance:GetCurrentInstanceLocationRot()
  if Location then
    SpawnData.Position = Location
    SpawnData.Rotation = Rotation
  end
  SpawnData.PlotActorID = Instance.PendingSkinPlotID
  local InstanceID, SpawnSource = Instance.InstanceID, Instance.SpawnSource
  local bResumeFollow = Instance.bIsFollowing or Instance.bResumeFollowAfterSkinRefresh
  local bSuppressCreated = Instance.bAssistantCreatedBroadcasted or Instance.bSuppressCreatedOnSkinRefresh
  local bNeedOpenAffinityAnimationListUI = Instance.bNeedOpenAffinityAnimationListUI
  _SP.Logger.LogFormat("[SM_Common_FollowAssistant] s_Common_FollowAssistant:RefreshAssistantSkin - TemplateID:%d OldPlotID:%s PlotID:%d", SpawnData.TemplateID, tostring(Instance.SpawnData.PlotActorID), SpawnData.PlotActorID)
  Instance:Uninitialize()
  if Instance:Initialize(self, InstanceID, SpawnData, SpawnSource) == false then
    self.CurrentInstance = nil
    self.CurrentInstanceType = nil
    _SP.Logger.LogError("[SM_Common_FollowAssistant] s_Common_FollowAssistant:RefreshAssistantSkin - Initialize failed TemplateID:%d", SpawnData.TemplateID)
    return true
  end
  Instance.bResumeFollowAfterSkinRefresh = bResumeFollow
  Instance.bSuppressCreatedOnSkinRefresh = bSuppressCreated
  Instance.bNeedOpenAffinityAnimationListUI = bNeedOpenAffinityAnimationListUI
  return true
end

function s_Common_FollowAssistant:CreateInstance(AssistantType)
  local Config = self.ParentSubModule.SubModuleConfig
  local ClassPath = Config.AssistantClassMap[AssistantType] or Config.AssistantClassMap[Config.AssistantType.Default]
  local Pool = self.ObjectPools[AssistantType]
  if Pool and #Pool > 0 then
    return table.remove(Pool)
  end
  local Class = require(ClassPath)
  return Class:New()
end

function s_Common_FollowAssistant:ReturnToPool(Instance, AssistantType)
  if not self.ObjectPools[AssistantType] then
    self.ObjectPools[AssistantType] = {}
  end
  local Pool = self.ObjectPools[AssistantType]
  local Config = self.ParentSubModule.SubModuleConfig
  if #Pool < Config.ObjectPoolSize then
    table.insert(Pool, Instance)
  end
end

function s_Common_FollowAssistant:CheckCanSpawnAssistant(TemplateID, SpawnSource, InSpawnLocation, InSpawnRot)
  local RoleManagerSubModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerSubModule then
    _SP.Logger.LogWarn("s_Common_FollowAssistant:DoSpawnAssistant, RoleManager not found")
    return false
  end
  local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
  local PlayerPosition = UE.FVector(PlayerPosX, PlayerPosY, PlayerPosZ)
  local PlayerRot = RoleManagerSubModule:GetCharacterTransform().Rotation:ToRotator()
  local FoundLocation, SpawnDir, isSuccess = self:FindUnblockedSpawnPoint(PlayerPosition, PlayerRot)
  return isSuccess
end

function s_Common_FollowAssistant:SpawnAssistant(TemplateID, SpawnSource, InSpawnLocation, InSpawnRot, PlotID)
  if self.CurrentInstance ~= nil then
    self:Destroy()
  end
  if nil == InSpawnLocation then
    self.PendingSpawnData = {
      TemplateID = TemplateID,
      SpawnSource = SpawnSource,
      PlotID = PlotID
    }
    self:RegisterCharacterCreatedEvent()
    return
  end
  self:DoSpawnAssistant(TemplateID, SpawnSource, InSpawnLocation, InSpawnRot, PlotID)
end

function s_Common_FollowAssistant:RegisterCharacterCreatedEvent()
  if self.CharacterCreatedEventID ~= nil then
    return
  end
  if _SP.CppEventCenter then
    self.CharacterCreatedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterCreated, self, self.OnCharacterCreatedForSpawn)
  end
end

function s_Common_FollowAssistant:UnregisterCharacterCreatedEvent()
  if self.CharacterCreatedEventID ~= nil and _SP.CppEventCenter then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CharacterCreatedEventID)
    self.CharacterCreatedEventID = nil
  end
end

function s_Common_FollowAssistant:OnCharacterCreatedForSpawn()
  self:UnregisterCharacterCreatedEvent()
  if self.PendingSpawnData == nil then
    return
  end
  local Data = self.PendingSpawnData
  self.PendingSpawnData = nil
  self:DoSpawnAssistant(Data.TemplateID, Data.SpawnSource, nil, nil, Data.PlotID)
end

function s_Common_FollowAssistant:DoSpawnAssistant(TemplateID, SpawnSource, InSpawnLocation, InSpawnRot, InPlotID)
  local RoleManagerSubModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerSubModule then
    _SP.Logger.LogWarn("s_Common_FollowAssistant:DoSpawnAssistant, RoleManager not found")
    return
  end
  local SpawnLocation, SpawnRot
  if nil ~= InSpawnLocation then
    SpawnLocation = InSpawnLocation
    local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
    local DirToPlayer = UE.FVector(PlayerPosX - InSpawnLocation.X, PlayerPosY - InSpawnLocation.Y, 0)
    local YawToPlayer = UE.UKismetMathLibrary.MakeRotFromX(DirToPlayer).Yaw
    SpawnRot = _SP.BaseType.FRotator:new(0, YawToPlayer, 0)
  else
    local PlayerPosX, PlayerPosY, PlayerPosZ = RoleManagerSubModule:GetCurrentCharacterFeetLocation()
    local PlayerPosition = UE.FVector(PlayerPosX, PlayerPosY, PlayerPosZ)
    local PlayerRot = RoleManagerSubModule:GetCharacterTransform().Rotation:ToRotator()
    local FoundLocation, SpawnDir = self:FindUnblockedSpawnPoint(PlayerPosition, PlayerRot)
    SpawnLocation = FoundLocation
    local SpawnYaw = SpawnDir.Yaw + 180
    SpawnRot = _SP.BaseType.FRotator:new(0, SpawnYaw, 0)
  end
  local SpawnData = {}
  SpawnData.TemplateID = TemplateID
  SpawnData.InteractingEntityID = TemplateID
  SpawnData.Position = SpawnLocation
  SpawnData.Rotation = SpawnRot
  SpawnData.PlotActorID = InPlotID
  local AssistantType = self:GetAssistantType(TemplateID)
  local Instance = self:CreateInstance(AssistantType)
  if Instance:Initialize(self, TemplateID, SpawnData, SpawnSource) == false then
    self:ReturnToPool(Instance, AssistantType)
    return
  end
  self.CurrentInstance = Instance
  self.CurrentInstanceType = AssistantType
  self:CameraFocus(SpawnLocation)
end

function s_Common_FollowAssistant:StartTick()
  if self.CoreTickHandle then
    return
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_Common_FollowAssistant:StopTick()
  if not self.CoreTickHandle then
    return
  end
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
end

function s_Common_FollowAssistant:OnCoreTick(DeltaTime)
  if self.CameraFocusTimer ~= nil then
    self.CameraFocusTimer:TickEvent(DeltaTime)
  end
end

function s_Common_FollowAssistant:CameraFocus(Location)
  local BlendInConfig = UE.FSPCameraBlendParamSimple()
  BlendInConfig.BlendTime = 0.1
  BlendInConfig.BlendEasingFuncOption = 5
  local TargetX = Location.x or Location.X
  local TargetY = Location.y or Location.Y
  local TargetZ = Location.z or Location.Z
  local TargetLocation = UE.FVector(TargetX, TargetY, TargetZ + 100)
  if self.CameraSystemActiveId ~= nil then
    _SP.CameraSystem:DeactivateCameraFocus(self.CameraSystemActiveId)
  end
  self.CameraSystemActiveId = _SP.CameraSystem:ActivateCameraFocusTargetLocation(BlendInConfig, TargetLocation, 50)
  self.CameraFocusTimer:Reset()
  self.CameraFocusTimer:Start(false, 1)
  self:StartTick()
end

function s_Common_FollowAssistant:OnCameraFocusTimer()
  if self.CameraSystemActiveId ~= nil then
    _SP.CameraSystem:DeactivateCameraFocus(self.CameraSystemActiveId)
    self.CameraSystemActiveId = nil
  end
  self:StopTick()
end

function s_Common_FollowAssistant:Destroy()
  self:UnregisterCharacterCreatedEvent()
  self.PendingSpawnData = nil
  if nil == self.CurrentInstance then
    return
  end
  self.CurrentInstance:Uninitialize()
  if self.CurrentInstanceType then
    self:ReturnToPool(self.CurrentInstance, self.CurrentInstanceType)
  end
  self.CurrentInstance = nil
  self.CurrentInstanceType = nil
end

function s_Common_FollowAssistant:StartFollow()
  _SP.Logger.LogWithGFrameNumber("s_Common_FollowAssistant:StartFollow")
  if self.CurrentInstance then
    if self.CurrentInstance.bSuppressCreatedOnSkinRefresh and not self.CurrentInstance.bAssistantCreatedBroadcasted then
      self.CurrentInstance.bResumeFollowAfterSkinRefresh = true
      return
    end
    self.CurrentInstance:StartFollow()
  end
end

function s_Common_FollowAssistant:StopFollow()
  _SP.Logger.LogWithGFrameNumber("s_Common_FollowAssistant:StopFollow")
  if self.CurrentInstance then
    self.CurrentInstance.bResumeFollowAfterSkinRefresh = nil
    self.CurrentInstance:StopFollow()
  end
end

s_Common_FollowAssistant.SpawnDistance = 200
s_Common_FollowAssistant.SpawnTraceStartDistance = 0
s_Common_FollowAssistant.SpawnTraceHeightOffset = 20
s_Common_FollowAssistant.GroundTraceDistance = 400
s_Common_FollowAssistant.SpawnCapsuleRadius = 20
s_Common_FollowAssistant.SpawnCapsuleHalfHeight = 70

function s_Common_FollowAssistant:FindUnblockedSpawnPoint(PlayerPosition, PlayerRot)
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
  local World = _SP.GetWorld()
  local Distance = self.SpawnDistance
  local HeightOffset = self.SpawnTraceHeightOffset + self.SpawnCapsuleHalfHeight
  local bDrawDebug = self.ParentSubModule and self.ParentSubModule.bDrawCheckDebug == true
  _SP.Logger.LogWithGFrameNumber("s_Common_FollowAssistant:FindUnblockedSpawnPoint")
  for _, YawOffset in ipairs(YawOffsets) do
    local TestRot = UE.FRotator(0, PlayerRot.Yaw + YawOffset, 0)
    local Dir = TestRot:GetForwardVector()
    local TraceStart = PlayerPosition + Dir * self.SpawnTraceStartDistance + UE.FVector(0, 0, HeightOffset)
    local TraceEnd = PlayerPosition + Dir * Distance + UE.FVector(0, 0, HeightOffset)
    local bHit = UE.USPGameTraceSystem.LuaCapsuleTraceSingleByChannelIgnorePlayer(World, TraceStart, TraceEnd, self.SpawnCapsuleRadius, self.SpawnCapsuleHalfHeight, UE.ECollisionChannel.ECC_GameTraceChannel7, bDrawDebug)
    if not bHit then
      local GroundStart = UE.FVector(TraceEnd.X, TraceEnd.Y, PlayerPosition.Z + self.GroundTraceDistance * 0.5)
      local bGroundHit, FloorZ = UE.USPGameTraceSystem.LuaFindFloorZ(World, GroundStart, self.GroundTraceDistance, nil, nil, false)
      local Z = PlayerPosition.Z
      if bGroundHit then
        Z = FloorZ
        Z = Z + self.ParentSubModule.SubModuleConfig.SP_AVERAGE_FLOOR_DIST
        local Loc = _SP.BaseType.FVector:new(TraceEnd.X, TraceEnd.Y, Z)
        return Loc, TestRot, true
      end
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_Common_FollowAssistant:FindUnblockedSpawnPoint, Not Find Vaild Dir, Do Fallback")
  local FallbackDir = PlayerRot:GetForwardVector()
  local FallbackTraceEnd = PlayerPosition + FallbackDir * self.SpawnDistance
  local GroundStart = UE.FVector(FallbackTraceEnd.X, FallbackTraceEnd.Y, PlayerPosition.Z + self.GroundTraceDistance * 0.5)
  local bGroundHit, FloorZ = UE.USPGameTraceSystem.LuaFindFloorZ(World, GroundStart, self.GroundTraceDistance, nil, nil, false)
  local Z = PlayerPosition.Z
  if bGroundHit then
    Z = FloorZ
  end
  Z = Z + self.ParentSubModule.SubModuleConfig.SP_AVERAGE_FLOOR_DIST
  local FallbackLoc = _SP.BaseType.FVector:new(FallbackTraceEnd.X, FallbackTraceEnd.Y, Z)
  return FallbackLoc, PlayerRot, false
end

function s_Common_FollowAssistant:GetRoleManagerSystem()
  return UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
end

function s_Common_FollowAssistant:SetChairTransform(InTransform)
  local Config = self.ParentSubModule.SubModuleConfig
  local Offset = Config.DuoSitConfig.OffsetTransform
  local OffsetLoc = _SP.BaseType.FVector:new(Offset.Location.X, Offset.Location.Y, Offset.Location.Z)
  local OffsetRot = _SP.BaseType.FRotator:new(Offset.Rotation.Pitch, Offset.Rotation.Yaw, Offset.Rotation.Roll)
  local OffsetTransform = _SP.TypeConversion.NewTransform(OffsetLoc, OffsetRot)
  local BaseTransform = _SP.TypeConversion.NewTransform(InTransform.Location, InTransform.Rotation)
  local WorldTransform = UE.UKismetMathLibrary.ComposeTransforms(OffsetTransform, BaseTransform)
  local Transform = {
    Location = _SP.TypeConversion.toLuaVector(WorldTransform.Translation),
    Rotation = _SP.TypeConversion.toLuaRotator(WorldTransform.Rotation:ToRotator())
  }
  self.CachedChairTransform = Transform
end

function s_Common_FollowAssistant:GetChairTransform()
  return self.CachedChairTransform
end

function s_Common_FollowAssistant:ReplayDuoSitScenario(InTransform)
  local Config = self.ParentSubModule.SubModuleConfig
  if not self.CurrentInstance or self.CurrentInstanceType ~= Config.AssistantType.DuoSit then
    return
  end
  self.CurrentInstance:ReplayDuoSitScenario(InTransform)
end

function s_Common_FollowAssistant:ResumeNextNode()
  if self.CurrentInstance and self.CurrentInstance.ResumeNextNode then
    self.CurrentInstance:ResumeNextNode()
  end
end

function s_Common_FollowAssistant:GM_ExitHandHold()
  if self.CurrentInstance and self.CurrentInstance.StopHandHold then
    self.CurrentInstance:StopHandHold()
  end
end

function s_Common_FollowAssistant:StopHandHold()
  if self.CurrentInstance and self.CurrentInstance.StopHandHold then
    self.CurrentInstance:StopHandHold()
  end
end

function s_Common_FollowAssistant:StartHandHold()
  if self.CurrentInstance and self.CurrentInstance.TurnToPlayer then
    self.CurrentInstance:TurnToPlayer()
  end
end

function s_Common_FollowAssistant:IsFollowOrHandHold()
  if self.CurrentInstance and self.CurrentInstance.IsFollowOrHandHold then
    return self.CurrentInstance:IsFollowOrHandHold()
  end
  return false
end

function s_Common_FollowAssistant:GetTransitionSystem()
  if not self.TransitionSystem and self.ParentSubModule then
    self.TransitionSystem = self.ParentSubModule:GetSubModuleSystem("FollowAssistantTransition")
  end
  return self.TransitionSystem
end

return s_Common_FollowAssistant

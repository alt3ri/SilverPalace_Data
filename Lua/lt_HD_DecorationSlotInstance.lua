local lt_HD_HardDecoration_Instance = require("Module/MainModule_HomeDecoration/SM_HD_HomeDecoration/HomeDecoration/Instance/lt_HD_HardDecoration_Instance")
local lt_HD_DecorationSlotInstance = {}
lt_HD_DecorationSlotInstance.__index = lt_HD_DecorationSlotInstance

function lt_HD_DecorationSlotInstance:New(SlotConfigSnapshot, Config, Dependencies)
  return setmetatable({
    SlotConfigSnapshot = SlotConfigSnapshot,
    RuntimeTransform = SlotConfigSnapshot.Transform,
    CurrentDecorationItemID = 0,
    CurrentSpawnSpec = nil,
    SlotState = Config.SlotState.Idle,
    CurrentHandle = nil,
    PendingSpawnOperation = nil,
    PendingSpawnHandle = nil,
    OperationGeneration = 0,
    bDestroyed = false,
    Config = Config,
    Dependencies = Dependencies,
    RuntimeEditHiddenObjectHandle = nil,
    RuntimeEditHiddenActorWasVisible = nil,
    bOutlineEnabled = false
  }, lt_HD_DecorationSlotInstance)
end

function lt_HD_DecorationSlotInstance:GetSlotID()
  return self.SlotConfigSnapshot.SlotID
end

function lt_HD_DecorationSlotInstance:GetMountTypes()
  return self.SlotConfigSnapshot.MountTypes
end

function lt_HD_DecorationSlotInstance:IsAIButlerSlot()
  local AIButlerMountType = self.Config:ResolveAIButlerMountType()
  if nil == AIButlerMountType then
    return false
  end
  for _, MountType in ipairs(self:GetMountTypes() or {}) do
    if tonumber(MountType) == AIButlerMountType then
      return true
    end
  end
  return false
end

function lt_HD_DecorationSlotInstance:GetTransform()
  return self.RuntimeTransform
end

function lt_HD_DecorationSlotInstance:IsRuntimeEditHiddenMountType()
  local SpawnSpec = self.CurrentSpawnSpec
  if nil == SpawnSpec or nil == SpawnSpec.MountType or nil == self.Config.IsRuntimeEditHiddenMountType then
    return false
  end
  return self.Config:IsRuntimeEditHiddenMountType(tonumber(SpawnSpec.MountType))
end

function lt_HD_DecorationSlotInstance:GetCurrentActor()
  local Handle = self.CurrentHandle
  local ObjectHandle = Handle and Handle.ObjectHandle or nil
  local Actor = ObjectHandle and ObjectHandle:GetInteractingObjectActor() or nil
  if nil == Actor or not Actor:IsValid() then
    return nil
  end
  return Actor
end

function lt_HD_DecorationSlotInstance:GetCurrentDecorationActor()
  local Handle = self.CurrentHandle
  if nil == Handle or not Handle:IsValid() then
    return nil
  end
  if Handle:GetSpawnRoute() == self.Config.SpawnRoute.Hard then
    local ActorManager = self.Dependencies and self.Dependencies.ActorManager or nil
    local MountType = tonumber(Handle.MountType)
    if nil == ActorManager or nil == MountType or MountType <= 0 then
      return nil
    end
    local HardActor = ActorManager:GetHardDecorationActor(MountType)
    if nil == HardActor or not HardActor:IsValid() then
      return nil
    end
    return HardActor
  end
  local ObjectHandle = Handle.ObjectHandle
  local SoftActor = ObjectHandle and ObjectHandle:GetInteractingObjectActor() or nil
  if nil == SoftActor or not SoftActor:IsValid() then
    return nil
  end
  return SoftActor
end

function lt_HD_DecorationSlotInstance:SetOutline(bEnable)
  if type(bEnable) ~= "boolean" or self.bDestroyed then
    return false
  end
  if self:IsHardDecorationRoute() then
    return false
  end
  self.bOutlineEnabled = bEnable
  self:ApplyOutlineToCurrentActor()
  return true
end

function lt_HD_DecorationSlotInstance:ApplyOutlineToCurrentActor()
  if self.bDestroyed or self.bOutlineEnabled == nil then
    return false
  end
  if self:IsHardDecorationRoute() then
    return false
  end
  local Actor = self:GetCurrentDecorationActor()
  if nil == Actor then
    _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>ApplyOutlineToCurrentActor  decoration actor unavailable, SlotID=%s, bEnable=%s", tostring(self:GetSlotID()), tostring(self.bOutlineEnabled)))
    return false
  end
  return self:ApplyOutlineToActor(Actor, self.bOutlineEnabled) == true
end

function lt_HD_DecorationSlotInstance:ApplyOutlineToActor(Actor, bEnable)
  if nil == Actor or not Actor:IsValid() then
    return false
  end
  local MeshComponents = Actor:K2_GetComponentsByClass(UE.UMeshComponent.StaticClass())
  if nil == MeshComponents then
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>ApplyOutlineToActor  mesh components unavailable, SlotID=%s, bEnable=%s", tostring(self:GetSlotID()), tostring(bEnable)))
    return false
  end
  local StencilValue = self.Config.SlotActorOutlineStencilValue or 32
  local AppliedComponentCount = 0
  for Index = 1, MeshComponents:Length() do
    local MeshComponent = MeshComponents:Get(Index)
    if nil ~= MeshComponent and nil ~= MeshComponent.SetRenderCustomDepth then
      MeshComponent:SetRenderCustomDepth(bEnable)
      if bEnable then
        MeshComponent:SetCustomDepthStencilValue(StencilValue)
      end
      AppliedComponentCount = AppliedComponentCount + 1
    end
  end
  return AppliedComponentCount > 0
end

function lt_HD_DecorationSlotInstance:ApplySceneWidgetVisibility(bVisible)
  if type(bVisible) ~= "boolean" then
    return false
  end
  local Handle = self.CurrentHandle
  if nil == Handle or type(Handle.SetSceneWidgetVisibility) ~= "function" then
    return false
  end
  return Handle:SetSceneWidgetVisibility(bVisible) == true
end

function lt_HD_DecorationSlotInstance:SetVisibility(bVisible)
  if type(bVisible) ~= "boolean" then
    return false
  end
  local Actor = self:GetCurrentActor()
  if nil == Actor or nil == Actor.SetActorHiddenInGame then
    return false
  end
  Actor:SetActorHiddenInGame(not bVisible)
  self:ApplySceneWidgetVisibility(bVisible)
  return true
end

function lt_HD_DecorationSlotInstance:EnterRuntimeEditState()
  if self.CurrentSpawnSpec == nil or self.CurrentSpawnSpec.SpawnRoute ~= self.Config.SpawnRoute.Soft or not self:IsRuntimeEditHiddenMountType() then
    return false
  end
  local Handle = self.CurrentHandle
  local ObjectHandle = Handle and Handle.ObjectHandle or nil
  if nil == ObjectHandle or nil == ObjectHandle.SetHideInGame then
    return false
  end
  if self.RuntimeEditHiddenObjectHandle == ObjectHandle then
    return true
  end
  local Actor = ObjectHandle:GetInteractingObjectActor()
  if nil == Actor or not Actor:IsValid() then
    return false
  end
  local bWasVisible = true
  if nil ~= Actor.PlotActorDesireVisibility then
    bWasVisible = Actor.PlotActorDesireVisibility ~= false
  elseif type(Actor.IsHidden) == "function" then
    bWasVisible = Actor:IsHidden() ~= true
  elseif nil ~= Actor.bHidden then
    bWasVisible = true ~= Actor.bHidden
  end
  ObjectHandle:SetHideInGame(true, false)
  self:ApplySceneWidgetVisibility(false)
  self.RuntimeEditHiddenObjectHandle = ObjectHandle
  self.RuntimeEditHiddenActorWasVisible = bWasVisible
  return true
end

function lt_HD_DecorationSlotInstance:ExitRuntimeEditState()
  local ObjectHandle = self.RuntimeEditHiddenObjectHandle
  local bWasVisible = self.RuntimeEditHiddenActorWasVisible ~= false
  self.RuntimeEditHiddenObjectHandle = nil
  self.RuntimeEditHiddenActorWasVisible = nil
  if nil == ObjectHandle or nil == ObjectHandle.SetHideInGame then
    return false
  end
  local Actor = ObjectHandle:GetInteractingObjectActor()
  if nil == Actor or not Actor:IsValid() then
    return false
  end
  ObjectHandle:SetHideInGame(not bWasVisible, false)
  self:ApplySceneWidgetVisibility(bWasVisible)
  return true
end

function lt_HD_DecorationSlotInstance:ApplyParentRuleTransform(ParentActor, Semantic)
  local Handle = self.CurrentHandle
  local Actor = Handle and Handle.ObjectHandle and Handle.ObjectHandle:GetInteractingObjectActor() or nil
  if nil == Actor or not Actor:IsValid() then
    return false
  end
  local PreviousTransform = Actor:GetTransform()
  local SlotRelativeTransform = self.RuntimeTransform * PreviousTransform:Inverse()
  if Handle:ApplyParentRuleTransform(ParentActor, Semantic) ~= true then
    return false
  end
  self.RuntimeTransform = SlotRelativeTransform * Actor:GetTransform()
  return true
end

function lt_HD_DecorationSlotInstance:ApplyWorldTransform(WorldTransform)
  if nil == WorldTransform or nil == self.CurrentHandle or not self.CurrentHandle:IsValid() then
    return false
  end
  return self.CurrentHandle:ApplyWorldTransform(WorldTransform) == true
end

function lt_HD_DecorationSlotInstance:GetCurrentDecorationItemID()
  return self.CurrentDecorationItemID
end

function lt_HD_DecorationSlotInstance:CommitCurrent(DecorationItemID)
  if self.CurrentDecorationItemID == DecorationItemID then
    return false
  end
  self.CurrentDecorationItemID = DecorationItemID
  return true
end

function lt_HD_DecorationSlotInstance:ClearCurrent()
  local bChanged = 0 ~= self.CurrentDecorationItemID
  self.CurrentDecorationItemID = 0
  self.CurrentSpawnSpec = nil
  return bChanged
end

function lt_HD_DecorationSlotInstance:IsInitialDecorationPending()
  local PendingOperation = self.PendingSpawnOperation
  return nil ~= PendingOperation and nil ~= PendingOperation.Context and PendingOperation.Context.OperationType == self.Config.OperationType.InitialLoad
end

function lt_HD_DecorationSlotInstance:SetSlotState(NewState)
  if self.SlotState == NewState then
    return
  end
  local OldState = self.SlotState
  self.SlotState = NewState
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>SetSlotState, SlotID=%s, OldState=%s, NewState=%s", tostring(self:GetSlotID()), tostring(OldState), tostring(NewState)))
end

function lt_HD_DecorationSlotInstance:GetCurrentSpawnRoute()
  return self.CurrentHandle and self.CurrentHandle:GetSpawnRoute() or self.Config.SpawnRoute.Invalid
end

function lt_HD_DecorationSlotInstance:IsHardDecorationRoute()
  local PendingSpec = self.PendingSpawnOperation and self.PendingSpawnOperation.SpawnSpec or nil
  if nil ~= PendingSpec and PendingSpec.SpawnRoute == self.Config.SpawnRoute.Hard then
    return true
  end
  return self:GetCurrentSpawnRoute() == self.Config.SpawnRoute.Hard
end

function lt_HD_DecorationSlotInstance:GetCurrentHardDecorationID()
  if self.bDestroyed then
    return 0
  end
  local Handle = self.CurrentHandle
  if nil == Handle or Handle:GetSpawnRoute() ~= self.Config.SpawnRoute.Hard then
    return 0
  end
  if not Handle:IsValid() then
    return 0
  end
  return Handle.SourceConfigID
end

function lt_HD_DecorationSlotInstance:InitializeDecoration(DecorationItemID)
  if type(DecorationItemID) ~= "number" or DecorationItemID <= 0 then
    return self:CompleteEmptyInitialDecoration(DecorationItemID)
  end
  local bAvailable = self:ValidateDecorationSpawnAvailability()
  if not bAvailable then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>InitializeDecoration, unavailable, SlotID=%s, DecorationItemID=%s", tostring(self:GetSlotID()), tostring(DecorationItemID)))
    return self:FailInitialDecoration(DecorationItemID, nil)
  end
  local SpawnSpec = self:ResolveDecorationSpawnData(DecorationItemID)
  if nil == SpawnSpec then
    return self:FailInitialDecoration(DecorationItemID, nil)
  end
  return self:StartDecorationSpawn(SpawnSpec, self.Config.OperationType.InitialLoad)
end

function lt_HD_DecorationSlotInstance:RemoveDecorationItem()
  if self.bDestroyed then
    return false
  end
  local PendingSpec = self.PendingSpawnOperation and self.PendingSpawnOperation.SpawnSpec
  if self.CurrentSpawnSpec ~= nil and self.CurrentSpawnSpec.SpawnRoute == self.Config.SpawnRoute.Hard or nil ~= PendingSpec and PendingSpec.SpawnRoute == self.Config.SpawnRoute.Hard then
    return false
  end
  self:CancelPendingSpawnOperation(false)
  self:ClearCurrentDecoration()
  self.RuntimeEditHiddenObjectHandle = nil
  self.RuntimeEditHiddenActorWasVisible = nil
  self:SetSlotState(self.Config.SlotState.Idle)
  return true
end

function lt_HD_DecorationSlotInstance:ReplaceDecorationItem(DecorationItemID)
  if type(DecorationItemID) ~= "number" or DecorationItemID <= 0 then
    return self:RejectDecorationReplacement(false)
  end
  local bAvailable = self:ValidateDecorationSpawnAvailability()
  if not bAvailable then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>ReplaceDecorationItem, unavailable, SlotID=%s, DecorationItemID=%s", tostring(self:GetSlotID()), tostring(DecorationItemID)))
    return self:RejectDecorationReplacement()
  end
  local SpawnSpec = self:ResolveDecorationSpawnData(DecorationItemID)
  if nil == SpawnSpec then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>ReplaceDecorationItem, failed to resolve spawn data, SlotID=%s, DecorationItemID=%s", tostring(self:GetSlotID()), tostring(DecorationItemID)))
    return self:RejectDecorationReplacement(false)
  end
  local CurrentItemID = self:GetCurrentDecorationItemID()
  local CurrentSpec = self.CurrentSpawnSpec
  local bChairSlot = false
  for _, MountType in ipairs(self:GetMountTypes()) do
    if self.Config:IsSitMountType(MountType) then
      bChairSlot = true
      break
    end
  end
  local bReusable = not bChairSlot and not self.bDestroyed and nil ~= self.CurrentHandle and self.CurrentHandle:IsValid() and nil ~= CurrentSpec and CurrentSpec.SourceConfigID == SpawnSpec.SourceConfigID and CurrentSpec.SpawnRoute == SpawnSpec.SpawnRoute
  if bReusable then
    _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>ReplaceDecorationItem  reuse object and switch material only, SlotID=%s, FromItemID=%s, ToItemID=%s, SourceConfigID=%s, ReselectSameItem=%s", tostring(self:GetSlotID()), tostring(CurrentItemID), tostring(DecorationItemID), tostring(SpawnSpec.SourceConfigID), tostring(CurrentItemID == DecorationItemID)))
    local bAccepted = self:SetMaterialScheme(DecorationItemID)
    if bAccepted then
      self.CurrentSpawnSpec = SpawnSpec
      self:CommitCurrent(DecorationItemID)
      local Dependencies = self.Dependencies
      if nil ~= Dependencies and nil ~= Dependencies.CommittedDecorationCallback then
        local bUpdated = Dependencies.CommittedDecorationCallback(Dependencies.ResultOwner, self)
        if false == bUpdated then
          _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>ReplaceDecorationItem, committed replacement but attachment update failed, SlotID=%s, DecorationItemID=%s", tostring(self:GetSlotID()), tostring(DecorationItemID)))
        end
      end
    end
    return bAccepted
  end
  return self:StartDecorationSpawn(SpawnSpec, self.Config.OperationType.ReplaceSoft)
end

function lt_HD_DecorationSlotInstance:SetMaterialScheme(DecorationItemID)
  local ObjectHandle = self.CurrentHandle
  if self.bDestroyed or nil == ObjectHandle or not ObjectHandle:IsValid() then
    return false
  end
  local SpawnRoute = self:GetCurrentSpawnRoute()
  if SpawnRoute ~= self.Config.SpawnRoute.Hard and SpawnRoute ~= self.Config.SpawnRoute.Soft then
    return false
  end
  local TargetItemID = DecorationItemID
  if type(TargetItemID) ~= "number" or TargetItemID <= 0 then
    TargetItemID = self:GetCurrentDecorationItemID()
  end
  if type(TargetItemID) ~= "number" or TargetItemID <= 0 then
    return false
  end
  local ConfigSnapshot
  if SpawnRoute == self.Config.SpawnRoute.Soft then
    ConfigSnapshot = self.Dependencies.ConfigData:BuildSoftDecorationSnapshot(TargetItemID)
  else
    ConfigSnapshot = self.Dependencies.ConfigData:BuildHardDecorationSnapshot(TargetItemID)
    if nil == ConfigSnapshot then
      _SP.Logger.LogError(string.format("[HomeDecoration] hard material scheme unavailable, SlotID=%s, GroupID=%s", tostring(self:GetSlotID()), tostring(TargetItemID)))
    end
  end
  if nil == ConfigSnapshot then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>SetMaterialScheme, config snapshot unavailable, SlotID=%s, DecorationItemID=%s", tostring(self:GetSlotID()), tostring(TargetItemID)))
    return false
  end
  local bAccepted = ObjectHandle:SetMaterialScheme(ConfigSnapshot, self.Dependencies) == true
  if not bAccepted then
    _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>SetMaterialScheme, object rejected material request, SlotID=%s, DecorationItemID=%s", tostring(self:GetSlotID()), tostring(TargetItemID)))
  end
  return true
end

function lt_HD_DecorationSlotInstance:ValidateDecorationSpawnAvailability()
  if self.bDestroyed then
    return false
  end
  local Dependencies = self.Dependencies
  if nil == Dependencies or nil == Dependencies.ConfigData then
    return false
  end
  return true
end

function lt_HD_DecorationSlotInstance:ResolveDecorationSpawnData(DecorationItemID)
  return self.Dependencies.ConfigData:ResolveDecorationItemSpawnData(DecorationItemID)
end

function lt_HD_DecorationSlotInstance:CompleteEmptyInitialDecoration(DecorationItemID)
  if self.bDestroyed then
    return false
  end
  self:CancelPendingSpawnOperation(true)
  self:ClearCurrentDecoration()
  self:SetSlotState(self.Config.SlotState.Idle)
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>CompleteEmptyInitialDecoration  no initial decoration, keep slot empty, SlotID=%s, DecorationItemID=%s", tostring(self:GetSlotID()), tostring(DecorationItemID)))
  self:NotifyInitialSpawnResult(0, nil, true)
  return true
end

function lt_HD_DecorationSlotInstance:FailInitialDecoration(DecorationItemID, SourceConfigID, bSuccess)
  if self.bDestroyed then
    return false
  end
  self:CancelPendingSpawnOperation(false)
  self:ClearCurrentDecoration()
  local Context = self:BeginOperation(self.Config.OperationType.InitialLoad)
  self:FailOperation(Context.OperationType)
  self:NotifyInitialSpawnResult(type(DecorationItemID) == "number" and DecorationItemID or 0, SourceConfigID, bSuccess)
  return false
end

function lt_HD_DecorationSlotInstance:RejectDecorationReplacement(bSuccess)
  self:CancelPendingSpawnOperation(false)
  return false
end

function lt_HD_DecorationSlotInstance:StartDecorationSpawn(SpawnSpec, OperationType)
  if SpawnSpec.SpawnRoute == self.Config.SpawnRoute.Soft then
    SpawnSpec.IsAIButlerSlot = self:IsAIButlerSlot()
  end
  local PendingOperation = self.PendingSpawnOperation
  if nil ~= PendingOperation and PendingOperation.DecorationItemID == SpawnSpec.DecorationItemID then
    return true
  end
  if nil == PendingOperation and self:GetCurrentDecorationItemID() == SpawnSpec.DecorationItemID then
    return true
  end
  self:CancelPendingSpawnOperation(false)
  local PreviousHandle = self.CurrentHandle
  local PreviousSpawnSpec = self.CurrentSpawnSpec
  local PreviousDecorationItemID = self:GetCurrentDecorationItemID()
  local OperationContext = self:BeginOperation(OperationType)
  local ConfigSnapshot, bConfigSnapshotAvailable = nil, false
  if SpawnSpec.SpawnRoute == self.Config.SpawnRoute.Soft then
    ConfigSnapshot = self.Dependencies.ConfigData:BuildSoftDecorationSnapshot(SpawnSpec.DecorationItemID)
    bConfigSnapshotAvailable = nil ~= ConfigSnapshot
  elseif SpawnSpec.SpawnRoute == self.Config.SpawnRoute.Hard then
    ConfigSnapshot = self.Dependencies.ConfigData:BuildHardDecorationSnapshot(SpawnSpec.DecorationItemID)
    bConfigSnapshotAvailable = nil ~= ConfigSnapshot
  end
  PendingOperation = {
    Context = OperationContext,
    DecorationItemID = SpawnSpec.DecorationItemID,
    SpawnSpec = SpawnSpec,
    ConfigSnapshot = ConfigSnapshot,
    bConfigSnapshotAvailable = bConfigSnapshotAvailable,
    CandidateHandle = nil,
    PreviousHandle = PreviousHandle,
    PreviousSpawnSpec = PreviousSpawnSpec,
    PreviousDecorationItemID = PreviousDecorationItemID,
    bStartInProgress = true,
    bResultSuccess = false
  }
  self.PendingSpawnOperation = PendingOperation
  if SpawnSpec.SpawnRoute == self.Config.SpawnRoute.Hard then
    local ActorManager = self.Dependencies and self.Dependencies.ActorManager or nil
    local DecorationHandle = nil ~= ActorManager and nil ~= ConfigSnapshot and lt_HD_HardDecoration_Instance:New(ActorManager, SpawnSpec.MountType, SpawnSpec.SourceConfigID, ConfigSnapshot) or nil
    local bSuccess = nil ~= DecorationHandle and DecorationHandle:IsValid()
    self:OnDecorationSpawnCompleted(OperationContext, SpawnSpec.DecorationItemID, DecorationHandle, bSuccess)
    PendingOperation.bStartInProgress = false
    return bSuccess
  end
  local SpawnHandle = self:RequestDecorationSpawn(PendingOperation, SpawnSpec)
  if self.PendingSpawnOperation ~= PendingOperation then
    PendingOperation.bStartInProgress = false
    if nil ~= SpawnHandle then
      SpawnHandle:Complete()
    end
    return PendingOperation.bResultSuccess
  end
  if nil == SpawnHandle then
    self:OnDecorationSpawnCompleted(OperationContext, SpawnSpec.DecorationItemID, nil, false)
    PendingOperation.bStartInProgress = false
    return false
  end
  PendingOperation.bStartInProgress = false
  self:SetPendingSpawnHandle(SpawnHandle)
  return true
end

function lt_HD_DecorationSlotInstance:RequestDecorationSpawn(PendingOperation, SpawnSpec)
  local SpawnRequest = {
    Context = PendingOperation.Context,
    DecorationItemID = PendingOperation.DecorationItemID,
    SpawnSpec = SpawnSpec,
    ConfigSnapshot = PendingOperation.ConfigSnapshot,
    Transform = self:GetTransform(),
    Anchor = self.SlotConfigSnapshot.Anchor
  }
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>RequestDecorationSpawn, SlotID=%s, DecorationItemID=%s, SpawnRoute=%s, SourceConfigID=%s", tostring(self:GetSlotID()), tostring(PendingOperation.DecorationItemID), tostring(SpawnSpec.SpawnRoute), tostring(SpawnSpec.SourceConfigID)))
  return self.Dependencies.DecorationSpawner:SpawnAsync(SpawnRequest, self, self.OnDecorationSpawnCompleted)
end

function lt_HD_DecorationSlotInstance:OnDecorationSpawnCompleted(Context, DecorationItemID, DecorationHandle, bSuccess)
  local PendingOperation = self.PendingSpawnOperation
  if nil == PendingOperation or PendingOperation.Context ~= Context or nil == Context or Context.SlotID ~= self:GetSlotID() or Context.OperationGeneration ~= self.OperationGeneration then
    if nil ~= DecorationHandle then
      DecorationHandle:Destroy()
    end
    _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>OnDecorationSpawnCompleted, ignore expired result, SlotID=%s, DecorationItemID=%s", tostring(self:GetSlotID()), tostring(DecorationItemID)))
    return
  end
  bSuccess = true == bSuccess and nil ~= DecorationHandle and DecorationHandle:IsValid()
  local bNeedsMaterial = bSuccess and (Context.OperationType == self.Config.OperationType.InitialLoad or Context.OperationType == self.Config.OperationType.ReplaceSoft)
  if not bNeedsMaterial then
    self:FinalizeDecorationSpawn(Context, DecorationItemID, DecorationHandle, bSuccess)
    return
  end
  PendingOperation.CandidateHandle = DecorationHandle
  local ConfigSnapshot = PendingOperation.ConfigSnapshot
  if nil == ConfigSnapshot then
    if Context.OperationType == self.Config.OperationType.ReplaceSoft then
      local SourceConfigID = PendingOperation.SpawnSpec and PendingOperation.SpawnSpec.SourceConfigID
      _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>OnDecorationSpawnCompleted, data error: material scheme missing on runtime replace, keep default material, SlotID=%s, DecorationItemID=%s, SourceConfigID=%s", tostring(self:GetSlotID()), tostring(DecorationItemID), tostring(SourceConfigID)))
      self:FinalizeDecorationSpawn(Context, DecorationItemID, DecorationHandle, true)
      return
    end
    self:FinalizeDecorationSpawn(Context, DecorationItemID, DecorationHandle, false)
    return
  end
  local bAccepted = true == DecorationHandle:SetMaterialScheme(ConfigSnapshot, self.Dependencies)
  if not bAccepted then
    if Context.OperationType == self.Config.OperationType.ReplaceSoft then
      local SourceConfigID = PendingOperation.SpawnSpec and PendingOperation.SpawnSpec.SourceConfigID
      _SP.Logger.LogError(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>OnDecorationSpawnCompleted  runtime replace material not applied, keep object and retry later, SlotID=%s, DecorationItemID=%s, SourceConfigID=%s, Reason=SetMaterialScheme rejected", tostring(self:GetSlotID()), tostring(DecorationItemID), tostring(SourceConfigID)))
      self:FinalizeDecorationSpawn(Context, DecorationItemID, DecorationHandle, true)
      return
    end
    self:FinalizeDecorationSpawn(Context, DecorationItemID, DecorationHandle, false)
    return
  end
  self:FinalizeDecorationSpawn(Context, DecorationItemID, DecorationHandle, true)
end

function lt_HD_DecorationSlotInstance:FinalizeDecorationSpawn(Context, DecorationItemID, DecorationHandle, bSuccess)
  local PendingOperation = self.PendingSpawnOperation
  self.PendingSpawnOperation = nil
  PendingOperation.CandidateHandle = nil
  bSuccess = true == bSuccess and nil ~= DecorationHandle and DecorationHandle:IsValid()
  if PendingOperation.SpawnSpec.SpawnRoute == self.Config.SpawnRoute.Soft then
    bSuccess = bSuccess and false
  end
  if bSuccess then
    self:CommitSpawnedDecoration(DecorationItemID, DecorationHandle, PendingOperation.SpawnSpec, Context.OperationType ~= self.Config.OperationType.InitialLoad)
    if nil ~= PendingOperation.PreviousHandle and PendingOperation.PreviousHandle ~= DecorationHandle then
      PendingOperation.PreviousHandle:Destroy()
    end
    PendingOperation.PreviousHandle = nil
  else
    if nil ~= DecorationHandle then
      DecorationHandle:Destroy()
    end
    self:FailOperation(Context.OperationType)
  end
  PendingOperation.bResultSuccess = bSuccess
  local CompletionMessage = string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>FinalizeDecorationSpawn, completed, SlotID=%s, DecorationItemID=%s, SpawnRoute=%s, bSuccess=%s", tostring(self:GetSlotID()), tostring(DecorationItemID), tostring(PendingOperation.SpawnSpec.SpawnRoute), tostring(bSuccess))
  if bSuccess then
    _SP.Logger.Log(CompletionMessage)
  else
    _SP.Logger.LogWarn(CompletionMessage)
  end
  if Context.OperationType == self.Config.OperationType.InitialLoad then
    self:NotifyInitialSpawnResult(DecorationItemID or PendingOperation.DecorationItemID, PendingOperation.SpawnSpec.SourceConfigID, bSuccess)
  end
  if bSuccess and PendingOperation.SpawnSpec.SpawnRoute == self.Config.SpawnRoute.Soft then
    DecorationHandle:ActivateInteractionActions(self)
  end
end

function lt_HD_DecorationSlotInstance:NotifyInitialSpawnResult(DecorationItemID, SourceConfigID, bSuccess)
  local Dependencies = self.Dependencies
  if nil ~= Dependencies and nil ~= Dependencies.InitialSpawnResultCallback then
    Dependencies.InitialSpawnResultCallback(Dependencies.ResultOwner, self, DecorationItemID, SourceConfigID, bSuccess)
  end
end

function lt_HD_DecorationSlotInstance:CancelPendingSpawnOperation(bSuccess)
  local PendingOperation = self.PendingSpawnOperation
  self.PendingSpawnOperation = nil
  self:CancelPendingSpawnHandle()
  if nil == PendingOperation then
    return false
  end
  PendingOperation.bResultSuccess = bSuccess
  if not self.bDestroyed then
    self:SetSlotState(nil ~= self.CurrentHandle and self.Config.SlotState.Ready or self.Config.SlotState.Idle)
  end
  if nil ~= PendingOperation.CandidateHandle then
    PendingOperation.CandidateHandle:Destroy()
    PendingOperation.CandidateHandle = nil
  end
  PendingOperation.PreviousHandle = nil
  _SP.Logger.Log(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>CancelPendingSpawnOperation, SlotID=%s, DecorationItemID=%s, SpawnRoute=%s", tostring(self:GetSlotID()), tostring(PendingOperation.DecorationItemID), tostring(PendingOperation.SpawnSpec.SpawnRoute)))
  return true
end

function lt_HD_DecorationSlotInstance:ClearCurrentDecoration()
  if self.CurrentHandle ~= nil then
    self.CurrentHandle:Destroy()
    self.CurrentHandle = nil
  end
  self:ClearCurrent()
end

function lt_HD_DecorationSlotInstance:SetPendingSpawnHandle(SpawnHandle)
  if self.PendingSpawnHandle ~= nil and self.PendingSpawnHandle ~= SpawnHandle then
    self.PendingSpawnHandle:Cancel()
  end
  self.PendingSpawnHandle = SpawnHandle
end

function lt_HD_DecorationSlotInstance:BeginOperation(OperationType)
  self.OperationGeneration = (self.OperationGeneration or 0) + 1
  if OperationType == self.Config.OperationType.InitialLoad then
    self:SetSlotState(self.Config.SlotState.Loading)
  else
    self:SetSlotState(self.Config.SlotState.Replacing)
  end
  return {
    SlotID = self:GetSlotID(),
    OperationType = OperationType,
    OperationGeneration = self.OperationGeneration
  }
end

function lt_HD_DecorationSlotInstance:CommitSpawnedDecoration(DecorationItemID, DecorationHandle, SpawnSpec, bRefreshAttachments)
  self.CurrentHandle = DecorationHandle
  self.CurrentSpawnSpec = SpawnSpec
  self:CommitCurrent(DecorationItemID)
  self:CompletePendingSpawnHandle()
  self:SetSlotState(self.Config.SlotState.Ready)
  if self:IsHardDecorationRoute() then
    self.bOutlineEnabled = false
  end
  self:ApplyOutlineToCurrentActor()
  local Dependencies = self.Dependencies
  if nil ~= Dependencies and nil ~= Dependencies.IsRuntimeEditState and Dependencies.IsRuntimeEditState(Dependencies.ResultOwner) then
    self:EnterRuntimeEditState()
  end
  if bRefreshAttachments and nil ~= Dependencies and nil ~= Dependencies.CommittedDecorationCallback then
    local bUpdated = Dependencies.CommittedDecorationCallback(Dependencies.ResultOwner, self)
    if false == bUpdated then
      _SP.Logger.LogWarn(string.format("[HomeDecoration] lt_HD_DecorationSlotInstance=>CommitSpawnedDecoration, committed replacement but attachment update failed, SlotID=%s, DecorationItemID=%s", tostring(self:GetSlotID()), tostring(DecorationItemID)))
    end
  end
end

function lt_HD_DecorationSlotInstance:FailOperation(OperationType)
  if OperationType == self.Config.OperationType.InitialLoad then
    self:SetSlotState(self.Config.SlotState.Failed)
  else
    self:SetSlotState(self.CurrentHandle ~= nil and self.Config.SlotState.Ready or self.Config.SlotState.Idle)
  end
  self:CompletePendingSpawnHandle()
end

function lt_HD_DecorationSlotInstance:Destroy()
  if self.bDestroyed then
    return
  end
  self.bDestroyed = true
  self:SetSlotState(self.Config.SlotState.Destroying)
  self:CancelPendingSpawnOperation(false)
  if self.CurrentHandle ~= nil then
    self.CurrentHandle:Destroy()
    self.CurrentHandle = nil
  end
  self.Dependencies = nil
end

function lt_HD_DecorationSlotInstance:CompletePendingSpawnHandle()
  if self.PendingSpawnHandle ~= nil then
    self.PendingSpawnHandle:Complete()
    self.PendingSpawnHandle = nil
  end
end

function lt_HD_DecorationSlotInstance:CancelPendingSpawnHandle()
  if self.PendingSpawnHandle ~= nil then
    self.PendingSpawnHandle:Cancel()
    self.PendingSpawnHandle = nil
  end
end

return lt_HD_DecorationSlotInstance

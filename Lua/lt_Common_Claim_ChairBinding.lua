local lt_Common_Claim_ChairBinding = {}
lt_Common_Claim_ChairBinding.__index = lt_Common_Claim_ChairBinding

function lt_Common_Claim_ChairBinding.New(System, EntryID, ObjectHandle)
  local InstanceID = ObjectHandle.InteractingObjectInstanceID
  local Existing = System.HomeDecorationChairs[InstanceID]
  if nil ~= Existing then
    if Existing.SourceObjectHandle == ObjectHandle and Existing.EntryID == EntryID then
      return Existing
    end
    return nil
  end
  local Actor = ObjectHandle:GetInteractingObjectActor()
  local Chairs = lt_Common_Claim_ChairBinding.ReadChairConfigurations(Actor, EntryID)
  if nil == Chairs then
    return nil
  end
  local Group = setmetatable({
    System = System,
    EntryID = EntryID,
    SourceObjectHandle = ObjectHandle,
    InstanceID = InstanceID,
    Actor = Actor,
    Chairs = Chairs,
    TemplateRequests = {},
    bActive = ObjectHandle.StateFlowItem.BIsActive ~= false,
    Status = "Pending",
    PendingChairCount = #Chairs
  }, lt_Common_Claim_ChairBinding)
  System.HomeDecorationChairs[InstanceID] = Group
  Group:StartBinding()
  if Group.Status == "Failed" then
    return nil
  end
  return Group
end

function lt_Common_Claim_ChairBinding:SetActive(bActive)
  self.bActive = true == bActive
  if self.Status ~= "Ready" then
    return
  end
  if not self:IsSourceValid() then
    return
  end
  for _, Chair in ipairs(self.Chairs) do
    if self.Status ~= "Ready" then
      return
    end
    if self:IsChairObjectValid(Chair) then
      if self.bActive then
        Chair.ObjectHandle:SetInteractingObjectActive()
      else
        Chair.ObjectHandle:SetInteractingObjectDeActive()
      end
    end
  end
end

function lt_Common_Claim_ChairBinding:SetCompletionCallback(Owner, Callback)
  self.CallbackOwner = Owner
  self.Callback = Callback
  if self.Status ~= "Pending" then
    self:NotifyBindingCompleted()
  end
end

function lt_Common_Claim_ChairBinding:Destroy(bRestoreSourceActive)
  if self.Status == "Cancelled" or self.Status == "Failed" then
    return
  end
  local bRestoreSource = false ~= bRestoreSourceActive and self.bSourceDeactivated == true and self:IsSourceValid()
  self.Status = "Cancelled"
  self.Callback = nil
  self.CallbackOwner = nil
  for _, Request in ipairs(self.TemplateRequests) do
    self:UnbindTemplateLoadingDelegates(Request)
  end
  for _, Chair in ipairs(self.Chairs) do
    self:ReleaseChairResources(Chair)
  end
  if bRestoreSource and self.bActive then
    self.SourceObjectHandle:SetInteractingObjectActive()
  end
  if self.System.HomeDecorationChairs[self.InstanceID] == self then
    self.System.HomeDecorationChairs[self.InstanceID] = nil
  end
  for _, Request in ipairs(self.TemplateRequests) do
    self:ReleaseTemplateLoadingHandle(Request)
  end
end

function lt_Common_Claim_ChairBinding.ReadChairConfigurations(Actor, EntryID)
  local ChairComponent = Actor:GetComponentByClass(UE.USPHomeDecorationChairComponent.StaticClass())
  if nil == ChairComponent then
    return nil
  end
  local Keys = ChairComponent:GetChairKeys()
  if 0 == Keys:Length() then
    return nil
  end
  local Chairs = {}
  local SourceChairCount = 0
  for Index = 1, Keys:Length() do
    local Key = Keys:Get(Index)
    if not ChairComponent:IsChairConfigurationValid(Key) then
      return nil
    end
    local Data = UE.FSPHomeDecorationChairData()
    if not ChairComponent:TryGetChairData(Key, Data) then
      return nil
    end
    if not Data.bCreateNewObject then
      SourceChairCount = SourceChairCount + 1
      if SourceChairCount > 1 then
        _SP.Logger.LogError(string.format("[Claim] lt_Common_Claim_ChairBinding=>ReadChairConfigurations  Multiple chairs reuse the source object, ChairKey=%s", tostring(Key)))
        return nil
      end
    end
    local Chair = {
      ChairKey = Key,
      bCreateNewObject = Data.bCreateNewObject == true,
      EntryID = Data.bCreateNewObject and Data.EntryID or EntryID,
      Slots = {},
      TriggerBoxExtent = _SP.TypeConversion.toLuaVector(Data.TriggerBoxExtent),
      TriggerBoxPosition = _SP.TypeConversion.toLuaVector(Data.TriggerBoxLocalPosition),
      TriggerBoxRotation = _SP.TypeConversion.toLuaRotator(Data.TriggerBoxLocalRotation)
    }
    if Chair.bCreateNewObject then
      Chair.RelativeTransform = UE.FTransform(Data.RelativeTransform.Rotation, Data.RelativeTransform.Translation, Data.RelativeTransform.Scale3D)
    end
    for SlotIndex = 1, Data.Slots:Length() do
      local Slot = Data.Slots:Get(SlotIndex)
      table.insert(Chair.Slots, {
        LocalPosition = UE.FVector(Slot.LocalPosition.x, Slot.LocalPosition.y, Slot.LocalPosition.z),
        LocalRotation = UE.FRotator(Slot.LocalRotation.pitch, Slot.LocalRotation.yaw, Slot.LocalRotation.roll)
      })
    end
    table.insert(Chairs, Chair)
  end
  return Chairs
end

function lt_Common_Claim_ChairBinding:IsSourceValid()
  local Loader = self.System:GetInteractingObjectSystem()
  return nil ~= Loader and Loader:GetTargetObjectHandle(self.InstanceID) == self.SourceObjectHandle and self.SourceObjectHandle.InteractingObjectInstanceID == self.InstanceID and self.SourceObjectHandle.bMarkedAsDestroy ~= true and nil ~= self.Actor and self.Actor:IsValid() and self.SourceObjectHandle:GetInteractingObjectActor() == self.Actor
end

function lt_Common_Claim_ChairBinding:IsChairObjectValid(Chair)
  local Loader = self.System:GetInteractingObjectSystem()
  local Handle = Chair.ObjectHandle
  return nil ~= Handle and nil ~= Loader and Loader:GetTargetObjectHandle(Chair.InstanceID) == Handle and Handle.InteractingObjectInstanceID == Chair.InstanceID
end

function lt_Common_Claim_ChairBinding:StartBinding()
  if not self:IsSourceValid() then
    self:FailBinding("SourceInvalid")
    return
  end
  local RequestsByEntryID = {}
  for _, Chair in ipairs(self.Chairs) do
    if Chair.bCreateNewObject then
      local Request = RequestsByEntryID[Chair.EntryID]
      if nil == Request then
        Request = {
          EntryID = Chair.EntryID,
          Chairs = {},
          bPending = true
        }
        RequestsByEntryID[Chair.EntryID] = Request
        table.insert(self.TemplateRequests, Request)
      end
      table.insert(Request.Chairs, Chair)
    else
      self.bHasSourceChair = true
    end
  end
  for _, Chair in ipairs(self.Chairs) do
    if not Chair.bCreateNewObject then
      self:BindSourceChairInteraction(Chair)
      if self.Status ~= "Pending" then
        return
      end
    end
  end
  for _, Request in ipairs(self.TemplateRequests) do
    self:LoadChairTemplate(Request)
    if self.Status ~= "Pending" then
      return
    end
  end
end

function lt_Common_Claim_ChairBinding:BindSourceChairInteraction(Chair)
  Chair.ObjectHandle = self.SourceObjectHandle
  Chair.InstanceID = self.InstanceID
  if not self:RegisterChairInteraction(Chair) then
    self:FailBinding("BindExistingFailed")
    return
  end
  self:MarkChairReady(Chair)
end

function lt_Common_Claim_ChairBinding:LoadChairTemplate(Request)
  local SourceLoadingHandle = self.SourceObjectHandle.LoadingHandle
  if nil ~= SourceLoadingHandle and SourceLoadingHandle.InteractingObjectTemplateID == Request.EntryID and SourceLoadingHandle:GetIsLoadingFinish() then
    Request.LoadingHandle = SourceLoadingHandle
    self:OnChairTemplateLoaded(Request.EntryID, Request)
    return
  end
  local Loader = self.System:GetInteractingObjectSystem()
  Request.LoadingHandle = Loader and Loader:LoadInteractingObject(Request.EntryID, self.System.ParentSubModule.SubModuleConfig.ClaimModuleName) or nil
  if Request.LoadingHandle == nil then
    self:FailBinding("LoadEntryFailed")
    return
  end
  Request.bOwnsLoadingHandle = true
  Request.bOwnsLoadingDelegates = true
  Request.LoadingHandle.OnLoadingOver:Bind(self, self.OnChairTemplateLoaded, Request)
  Request.LoadingHandle.OnLoadingFailed:Bind(self, self.OnChairTemplateLoadFailed, Request)
  if Request.LoadingHandle:GetIsLoadingFinish() then
    self:OnChairTemplateLoaded(Request.EntryID, Request)
  end
end

function lt_Common_Claim_ChairBinding:OnChairTemplateLoadFailed(EntryID, Request)
  if self.Status == "Pending" and Request.bPending and Request.EntryID == EntryID then
    self:FailBinding("LoadEntryFailed")
  end
end

function lt_Common_Claim_ChairBinding:OnChairTemplateLoaded(EntryID, Request)
  if not (self.Status == "Pending" and Request.bPending) or Request.EntryID ~= EntryID then
    return
  end
  if not self:IsSourceValid() then
    self:FailBinding("SourceInvalid")
    return
  end
  Request.bPending = false
  self:UnbindTemplateLoadingDelegates(Request)
  for _, Chair in ipairs(Request.Chairs) do
    local WorldTransform = UE.UKismetMathLibrary.ComposeTransforms(Chair.RelativeTransform, self.SourceObjectHandle:GetInteractingObjectActorTransform())
    local ObjectHandle = Request.LoadingHandle:CreateLoadedInteractingObject(WorldTransform, 0, false)
    if nil == ObjectHandle then
      self:FailBinding("CreateObjectFailed")
      return
    end
    Chair.ObjectHandle = ObjectHandle
    Chair.InstanceID = ObjectHandle.InteractingObjectInstanceID
    ObjectHandle.Delegate_OnInteractingObjectReady:Bind(self, self.OnChairObjectReady, Chair)
  end
end

function lt_Common_Claim_ChairBinding:OnChairObjectReady(InstanceID, Chair)
  if self.Status ~= "Pending" or Chair.InstanceID ~= InstanceID or Chair.ObjectHandle == nil or Chair.ObjectHandle.InteractingObjectInstanceID ~= InstanceID then
    return
  end
  if not self:IsSourceValid() then
    self:FailBinding("SourceInvalid")
    return
  end
  if not self:IsChairObjectValid(Chair) then
    self:FailBinding("CreatedObjectReused")
    return
  end
  Chair.ObjectHandle.Delegate_OnInteractingObjectReady:UnBind()
  local Actor = Chair.ObjectHandle:GetInteractingObjectActor()
  if nil == Actor or not Actor:IsValid() then
    self:FailBinding("CreatedActorInvalid")
    return
  end
  if not self:InitializeChairActor(Chair, Actor) then
    self:FailBinding("AttachToFurnitureFailed")
    return
  end
  if not self:RegisterChairInteraction(Chair) then
    self:FailBinding("BindCreatedFailed")
    return
  end
  self:MarkChairReady(Chair)
end

function lt_Common_Claim_ChairBinding:InitializeChairActor(Chair, Actor)
  Actor:SetActorHiddenInGame(true)
  local Meshes = Actor:K2_GetComponentsByClass(UE.UMeshComponent.StaticClass())
  for Index = 1, Meshes:Length() do
    local Mesh = Meshes:Get(Index)
    Mesh:SetSimulatePhysics(false)
    Mesh:SetCollisionEnabled(UE.ECollisionEnabled.NoCollision)
  end
  if not Actor:K2_AttachToActor(self.Actor, "", UE.EAttachmentRule.SnapToTarget, UE.EAttachmentRule.SnapToTarget, UE.EAttachmentRule.SnapToTarget, false) then
    return false
  end
  Actor:K2_SetActorRelativeTransform(Chair.RelativeTransform, false, UE.FHitResult(), true)
  return true
end

function lt_Common_Claim_ChairBinding:RegisterChairInteraction(Chair)
  local Group = self
  local System = self.System
  local ObjectHandle = Chair.ObjectHandle
  local Delegate = ObjectHandle and ObjectHandle.Delegate_OnInteractingStateChange
  if not (Group:IsSourceValid() and Group:IsChairObjectValid(Chair)) or nil == Delegate or Delegate:IsBinded() or nil == ObjectHandle.StateFlowItem or nil ~= System.HomeDecorationChairInstances[Chair.InstanceID] then
    return false
  end
  local Instance = _SP.MakeClass(System.ParentSubModule.SubModuleConfig.ClaimInstanceLuaTablePath).New()
  Instance.ID = Chair.EntryID
  Instance.ParentSystem = System
  Instance.InstanceData = {
    SlotCount = #Chair.Slots,
    TriggerBoxExtent = Chair.TriggerBoxExtent,
    TriggerBoxPosition = Chair.TriggerBoxPosition,
    TriggerBoxRotation = Chair.TriggerBoxRotation
  }
  Instance.InteractingObjectHandle = ObjectHandle
  
  function Instance.GetSlotWorldTransforms()
    return Group:GetChairSlotWorldTransforms(Chair)
  end
  
  function Instance.ApplyTriggerBoxParams(Self)
    Group:ApplyChairTriggerBox(Chair, Self)
  end
  
  Instance.Behavior = _SP.MakeClass(System.ParentSubModule.SubModuleConfig.BehaviorLuaTablePath[_SP.DataManager.DataEnumTypeConfig.EClaimType.Chair]).New()
  Instance.Behavior:OnConstruct(Instance)
  Delegate:Bind(Instance, Instance.OnInteractingObjectStateChange)
  Chair.Instance = Instance
  Chair.Group = Group
  System.HomeDecorationChairInstances[Chair.InstanceID] = Chair
  Instance:ApplyTriggerBoxParams()
  return true
end

function lt_Common_Claim_ChairBinding:GetChairSlotWorldTransforms(Chair)
  local Slots = {}
  if not self:IsSourceValid() or not self:IsChairObjectValid(Chair) then
    return Slots
  end
  local ActorTransform = Chair.ObjectHandle:GetInteractingObjectActorTransform()
  for _, Slot in ipairs(Chair.Slots) do
    local WorldPosition = ActorTransform:TransformPositionNoScale(Slot.LocalPosition)
    local WorldRotation = (ActorTransform.Rotation * Slot.LocalRotation:ToQuat()):ToRotator()
    table.insert(Slots, {
      Position = _SP.TypeConversion.toLuaVector(WorldPosition),
      Rotation = _SP.TypeConversion.toLuaRotator(WorldRotation)
    })
  end
  return Slots
end

function lt_Common_Claim_ChairBinding:ApplyChairTriggerBox(Chair, Instance)
  local Extent = Chair.TriggerBoxExtent
  if nil == Extent or 0 == Extent.x and 0 == Extent.y and 0 == Extent.z then
    return
  end
  Instance:UpdateBoxConditionParams({
    HalfLength = Extent.x,
    HalfWidth = Extent.y,
    HalfHeight = Extent.z,
    BoxOffset = _SP.TypeConversion.NewTransform(Chair.TriggerBoxPosition, Chair.TriggerBoxRotation)
  })
end

function lt_Common_Claim_ChairBinding:MarkChairReady(Chair)
  if self.Status ~= "Pending" or Chair.bReady then
    return
  end
  Chair.bReady = true
  self.PendingChairCount = self.PendingChairCount - 1
  if 0 ~= self.PendingChairCount then
    return
  end
  self.Status = "Ready"
  if not self.bHasSourceChair then
    self.bSourceDeactivated = true
    self.SourceObjectHandle:SetInteractingObjectDeActive()
  end
  self:SetActive(self.bActive)
  for _, Chair in ipairs(self.Chairs) do
    self:LogChairInteractionState(Chair)
  end
  self:NotifyBindingCompleted()
end

function lt_Common_Claim_ChairBinding:LogChairInteractionState(Chair)
  local StateFlowItem = Chair.ObjectHandle.StateFlowItem
  local Loader = self.System:GetInteractingObjectSystem()
  local StateFlowSystem = Loader:GetSubModuleOtherSystem("StateFlowSystem")
  local ModuleName = StateFlowItem.ModuleName
  _SP.Logger.Log(string.format("[Claim] lt_Common_Claim_ChairBinding=>LogChairInteractionState  Ready, SourceID=%s, ChairKey=%s, InstanceID=%s, EntryID=%s, Active=%s, State=%s, Module=%s, Blacklisted=%s, ModuleDeActive=%s", tostring(self.InstanceID), tostring(Chair.ChairKey), tostring(Chair.InstanceID), tostring(Chair.EntryID), tostring(StateFlowItem.BIsActive), tostring(StateFlowItem.InteractingState), tostring(ModuleName), tostring(StateFlowSystem and StateFlowSystem.BlackListSet[ModuleName] == true), tostring(StateFlowSystem and true == StateFlowSystem.DeActiveModule[ModuleName])))
  local ConditionCount = 0
  for ConfigIndex, Group in pairs(StateFlowItem.CurrentConditionList) do
    for ConditionType, Condition in pairs(Group) do
      ConditionCount = ConditionCount + 1
      local bDisabled = type(Condition.IsDisabled) == "function" and Condition:IsDisabled() or false
      local bInBox = true == Condition.bUseBoxCheck and Condition:CheckPlayerInBoxArea() or false
      _SP.Logger.Log(string.format("[Claim] lt_Common_Claim_ChairBinding=>LogChairInteractionState  Condition, InstanceID=%s, ConfigIndex=%s, Type=%s, ConditionState=%s, NameID=%s, Disabled=%s, Distance=%s, MaxDistance=%s, UseBox=%s, InBox=%s, Extent=(%s,%s,%s), Offset=(%s,%s,%s), CustomTypes=%s", tostring(Chair.InstanceID), tostring(ConfigIndex), tostring(ConditionType), tostring(Condition.ConditionState), tostring(Condition.ActionShowNameID), tostring(bDisabled), tostring(StateFlowItem:GetDistanceToPlayer()), tostring(Condition.MaxCheckDistanceUpperBound or Condition.MaxCheckDistance), tostring(Condition.bUseBoxCheck), tostring(bInBox), tostring(Condition.HalfLength), tostring(Condition.HalfWidth), tostring(Condition.HalfHeight), tostring(Condition.OffsetX), tostring(Condition.OffsetY), tostring(Condition.OffsetZ), table.concat(Condition.InteractingConditionTypes or {}, ",")))
    end
  end
  if 0 == ConditionCount then
    _SP.Logger.LogWarn(string.format("[Claim] lt_Common_Claim_ChairBinding=>LogChairInteractionState  No current conditions, InstanceID=%s, State=%s", tostring(Chair.InstanceID), tostring(StateFlowItem.InteractingState)))
  end
end

function lt_Common_Claim_ChairBinding:NotifyBindingCompleted()
  local Callback = self.Callback
  local Owner = self.CallbackOwner
  self.Callback = nil
  self.CallbackOwner = nil
  if nil ~= Callback then
    Callback(Owner, self, self.Status == "Ready")
  end
end

function lt_Common_Claim_ChairBinding:FailBinding(Reason)
  if self.Status ~= "Pending" then
    return
  end
  _SP.Logger.LogError(string.format("[Claim] lt_Common_Claim_ChairBinding=>FailBinding  Reason=%s, EntryID=%s, InstanceID=%s", tostring(Reason), tostring(self.EntryID), tostring(self.InstanceID)))
  local Callback = self.Callback
  local Owner = self.CallbackOwner
  self:Destroy()
  self.Status = "Failed"
  self.Callback = Callback
  self.CallbackOwner = Owner
  self:NotifyBindingCompleted()
end

function lt_Common_Claim_ChairBinding:ReleaseChairResources(Chair)
  local ObjectHandle = Chair.ObjectHandle
  local bValid = self:IsChairObjectValid(Chair)
  if Chair.Instance ~= nil then
    local Delegate = ObjectHandle and ObjectHandle.Delegate_OnInteractingStateChange
    if bValid and nil ~= Delegate and nil ~= Delegate.callbackinfo and Delegate.callbackinfo.luaobject == Chair.Instance then
      Delegate:UnBind()
    end
    if not bValid then
      Chair.Instance.InteractingObjectHandle = nil
    end
    Chair.Instance.Behavior:OnDestroy()
    Chair.Instance.InteractingObjectHandle = nil
    Chair.Instance.ParentSystem = nil
    Chair.Instance = nil
  end
  if self.System.HomeDecorationChairInstances[Chair.InstanceID] == Chair then
    self.System.HomeDecorationChairInstances[Chair.InstanceID] = nil
  end
  if bValid and Chair.bCreateNewObject then
    local Delegate = ObjectHandle.Delegate_OnInteractingObjectReady
    if nil ~= Delegate.callbackinfo and Delegate.callbackinfo.luaobject == self then
      Delegate:UnBind()
    end
    ObjectHandle:DestroyInteractingObject()
  end
  Chair.ObjectHandle = nil
end

function lt_Common_Claim_ChairBinding:UnbindTemplateLoadingDelegates(Request)
  if Request.LoadingHandle ~= nil and Request.bOwnsLoadingDelegates then
    Request.LoadingHandle.OnLoadingOver:UnBind()
    Request.LoadingHandle.OnLoadingFailed:UnBind()
    Request.bOwnsLoadingDelegates = false
  end
end

function lt_Common_Claim_ChairBinding:ReleaseTemplateLoadingHandle(Request)
  local Loader = self.System:GetInteractingObjectSystem()
  if Request.bOwnsLoadingHandle and Request.LoadingHandle ~= nil then
    if nil ~= Loader then
      for Index = #(Loader.PendingLoadQueue or {}), 1, -1 do
        if Loader.PendingLoadQueue[Index] == Request.LoadingHandle then
          table.remove(Loader.PendingLoadQueue, Index)
        end
      end
      if Loader.LoadingHandleList and Loader.LoadingHandleList[Request.EntryID] == Request.LoadingHandle then
        Loader.LoadingHandleList[Request.EntryID] = nil
      end
    end
    Request.LoadingHandle:OnUnInitialize()
  end
  Request.LoadingHandle = nil
end

return lt_Common_Claim_ChairBinding

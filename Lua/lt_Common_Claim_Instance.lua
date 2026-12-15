local lt_Common_Claim_Instance = {}

function lt_Common_Claim_Instance:OnConstruct_Base(InParentSystem, InID, InInstanceData)
  self.bIsLoaded = false
  self.bIsLoadedOver = false
  self.bIsCreated = false
  self.bIsCreatedOver = false
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.ParentSystem = InParentSystem
  self.ID = InID
  self.InstanceData = InInstanceData
  self.InteractingObjectLoadHandle = nil
  self.InteractingObjectHandle = nil
  self.Active = false
  self.bIsInActiveDis = nil
  self.ClaimType = InInstanceData.ClaimType or _SP.DataManager.DataEnumTypeConfig.EClaimType.Chair
  self:ProcessInteractingObject()
  local BehaviorLuaTemplateTable = self.ParentSystem.ParentSubModule.SubModuleConfig.BehaviorLuaTablePath
  if BehaviorLuaTemplateTable then
    local ClaimType = self.ClaimType
    if nil == BehaviorLuaTemplateTable[ClaimType] then
      ClaimType = _SP.DataManager.DataEnumTypeConfig.EClaimType.Chair
    end
    local BehaviorPath = BehaviorLuaTemplateTable[ClaimType]
    self.Behavior = _SP.MakeClass(BehaviorPath).New()
    self.Behavior:OnConstruct(self)
  else
    _SP.Logger.LogError("lt_Common_Claim_Instance:OnConstruct_Base, Invalid BehaviorLuaTemplateTable")
  end
  self.InteractingObjectSubModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("InteractingObjectSubModule")
  if not self.InteractingObjectSubModule then
    _SP.Logger.LogError("lt_Common_Claim_Instance:OnConstruct_Base, not self.InteractingObjectSubModule")
    return
  end
end

function lt_Common_Claim_Instance:OnCoreTick()
  if self.bIsLoaded == true and self.bIsLoadedOver == false then
    self.bIsLoadedOver = true
    self.InteractingObjectLoadHandle.OnLoadingOver:UnBind()
    local trans = _SP.TypeConversion.NewTransform(self.InstanceData.Position, self.InstanceData.Rotation)
    self.InteractingObjectHandle = self.InteractingObjectLoadHandle:CreateLoadedInteractingObject(trans, 0)
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver_Base)
    self.InteractingObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingObjectStateChange)
    self:OnInteractingObjectLoadOver()
  end
  if true == self.bIsCreated and false == self.bIsCreatedOver then
    self.bIsCreatedOver = true
    self.InteractingObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self:OnInteractingObjectCreateOver()
    if self.CoreTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
  end
end

function lt_Common_Claim_Instance:OnCharacterTransformUpdate(InTransform)
  if self.InteractingObjectHandle == nil or nil == self.InteractingObjectHandle.StateFlowItem then
    return
  end
  local ActiveDis = self.ParentSystem.ParentSubModule.SubModuleConfig.ActiveDis
  local Loc = self.InteractingObjectSubModule:GetInteractingObjectActorLocation(self.InteractingObjectHandle.InteractingObjectInstanceID)
  local CharacterLoc = InTransform.location
  local DeltaX = CharacterLoc.x - Loc.x
  local DeltaY = CharacterLoc.y - Loc.y
  local DeltaZ = CharacterLoc.z - Loc.z
  local bIsInActiveDis = DeltaX * DeltaX + DeltaY * DeltaY + DeltaZ * DeltaZ < ActiveDis * ActiveDis
  if self.bIsInActiveDis ~= bIsInActiveDis then
    self.bIsInActiveDis = bIsInActiveDis
    if bIsInActiveDis then
      self.InteractingObjectHandle:SetInteractingObjectActive()
    else
      self.InteractingObjectHandle:SetInteractingObjectDeActive()
    end
  end
end

function lt_Common_Claim_Instance:ProcessInteractingObject()
  local InteractingObjectSystem = self.ParentSystem:GetInteractingObjectSystem()
  if nil == InteractingObjectSystem then
    _SP.Logger.LogError("lt_Common_Claim_Instance:ProcessInteractingObject, InteractingObjectSystem is nil")
    return
  end
  local InteractingEntityID = self.InstanceData.InteractingEntityID
  if nil == InteractingEntityID or 0 == InteractingEntityID then
    _SP.Logger.LogError(string.format("lt_Common_Claim_Instance:ProcessInteractingObject, InteractingEntityID is invalid, ClaimID=%d", self.ID))
    return
  end
  local LoadingHandle = InteractingObjectSystem:LoadInteractingObject(InteractingEntityID, self.ParentSystem.ParentSubModule.SubModuleConfig.ClaimModuleName)
  LoadingHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver_Base)
  self.InteractingObjectLoadHandle = LoadingHandle
end

function lt_Common_Claim_Instance:OnInteractingObjectLoadOver_Base(ID)
  self.bIsLoaded = true
end

function lt_Common_Claim_Instance:OnInteractingObjectLoadOver()
end

function lt_Common_Claim_Instance:OnInteractingObjectCreateOver_Base(ID)
  self.bIsCreated = true
end

function lt_Common_Claim_Instance:OnInteractingObjectCreateOver()
  self:ApplyTriggerBoxParams()
  if self.ClaimType == _SP.DataManager.DataEnumTypeConfig.EClaimType.Hideout and self.InteractingObjectHandle then
    local Position = self.InstanceData.TriggerBoxPosition
    local Rotation = self.InstanceData.TriggerBoxRotation
    local Extent = self.InstanceData.TriggerBoxExtent
    if Position and Rotation and Extent then
      local Payload = {
        RelativePos = table.concat({
          Position.x,
          Position.y,
          Position.z
        }, ","),
        RelativeRot = table.concat({
          Rotation.pitch,
          Rotation.yaw,
          Rotation.roll
        }, ","),
        Extent = table.concat({
          Extent.x,
          Extent.y,
          Extent.z
        }, ",")
      }
      self.InteractingObjectHandle:SetVariantParam(Payload)
    end
  end
end

function lt_Common_Claim_Instance:ApplyTriggerBoxParams()
  local Extent = self.InstanceData.TriggerBoxExtent
  if nil == Extent or 0 == Extent.x and 0 == Extent.y and 0 == Extent.z then
    return
  end
  local Position = self.InstanceData.TriggerBoxPosition
  local Rotation = self.InstanceData.TriggerBoxRotation
  local BoxOffset = _SP.TypeConversion.NewTransform(Position or _SP.BaseType.FVector:new(0, 0, 0), Rotation or _SP.BaseType.FRotator:new(0, 0, 0))
  local ParamTable = {
    HalfLength = Extent.x,
    HalfWidth = Extent.y,
    HalfHeight = Extent.z,
    BoxOffset = BoxOffset
  }
  self:UpdateBoxConditionParams(ParamTable)
end

function lt_Common_Claim_Instance:OnInteractingObjectStateChange(ID, LastState, CurrentState)
  self:ApplyTriggerBoxParams()
  if self.Behavior ~= nil then
    self.Behavior:OnInteractingObjectStateChange(LastState, CurrentState)
  else
    _SP.Logger.LogWarn(string.format("lt_Common_Claim_Instance:OnInteractingObjectStateChange, Behavior is nil, ClaimID=%d", self.ID or -1))
  end
end

function lt_Common_Claim_Instance:Activate()
  self.Active = true
  if self.InteractingObjectHandle ~= nil and nil ~= self.InteractingObjectHandle.StateFlowItem and self.InteractingObjectHandle.StateFlowItem.BIsActive == false then
    self.InteractingObjectHandle:SetInteractingObjectActive()
  end
  if nil == self.OnCharacterTransformUpdateHandle then
    local WorldRegionModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    if nil ~= WorldRegionModule then
      self.OnCharacterTransformUpdateHandle = WorldRegionModule:RegisterCharacterTransformUpdate(self, self.OnCharacterTransformUpdate)
    end
  end
end

function lt_Common_Claim_Instance:IsActive()
  return self.Active
end

function lt_Common_Claim_Instance:Deactivate()
  self.Active = false
  self.bIsInActiveDis = false
  if self.InteractingObjectHandle ~= nil and nil ~= self.InteractingObjectHandle.StateFlowItem and self.InteractingObjectHandle.StateFlowItem.BIsActive == true then
    self.InteractingObjectHandle:SetInteractingObjectDeActive()
  end
  local WorldRegionModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule and nil ~= self.OnCharacterTransformUpdateHandle then
    WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnCharacterTransformUpdateHandle)
    self.OnCharacterTransformUpdateHandle = nil
  end
end

function lt_Common_Claim_Instance:UpdateBoxConditionParams(ParamTable)
  if self.InteractingObjectHandle ~= nil then
    self.InteractingObjectHandle:UpdateBoxConditionParams(ParamTable)
  else
    _SP.Logger.LogWarn(string.format("lt_Common_Claim_Instance:UpdateBoxConditionParams, ClaimID=%d, InteractingObjectHandle is nil", self.ID or -1))
  end
end

function lt_Common_Claim_Instance:GetSlotWorldTransforms()
  local data = self.InstanceData
  local slotCount = data.SlotCount or 0
  if slotCount <= 0 then
    return {}
  end
  local SlotPositionKeys = {
    "SlotPosition1",
    "SlotPosition2",
    "SlotPosition3"
  }
  local SlotRotationKeys = {
    "SlotRotation1",
    "SlotRotation2",
    "SlotRotation3"
  }
  local results = {}
  local count = math.min(slotCount, 3)
  for i = 1, count do
    local localPos = data[SlotPositionKeys[i]]
    local localRot = data[SlotRotationKeys[i]]
    if nil ~= localPos then
      local worldPos, worldRot = self:SlotLocalToWorld(localPos, localRot)
      table.insert(results, {Position = worldPos, Rotation = worldRot})
    end
  end
  return results
end

function lt_Common_Claim_Instance:SlotLocalToWorld(localPos, localRot)
  local claimTransform = _SP.TypeConversion.NewTransform(self.InstanceData.Position, self.InstanceData.Rotation)
  local worldPosUE = claimTransform:TransformPositionNoScale(UE.FVector(localPos.x, localPos.y, localPos.z))
  local worldPos = _SP.TypeConversion.toLuaVector(worldPosUE)
  local claimRot = self.InstanceData.Rotation
  local worldRot = _SP.BaseType.FRotator:new(claimRot.pitch + (localRot and localRot.pitch or 0), claimRot.yaw + (localRot and localRot.yaw or 0), claimRot.roll + (localRot and localRot.roll or 0))
  return worldPos, worldRot
end

function lt_Common_Claim_Instance:Destroy_Base()
  if self.Behavior ~= nil then
    self.Behavior:OnDestroy()
    self.Behavior = nil
  end
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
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
  local WorldRegionModule = self.ParentSystem.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if nil ~= WorldRegionModule and nil ~= self.OnCharacterTransformUpdateHandle then
    WorldRegionModule:UnregisterCharacterTransformUpdate(self.OnCharacterTransformUpdateHandle)
    self.OnCharacterTransformUpdateHandle = nil
  end
  self.InteractingObjectSubModule = nil
  self.ID = nil
  self.InstanceData = nil
  self.ParentSystem = nil
  self.Active = false
end

function lt_Common_Claim_Instance:DebugDraw(LifeTime)
  local data = self.InstanceData
  if nil == data then
    return
  end
  local Green = _SP.BaseType.FVector4:new(0, 1, 0, 1)
  local Blue = _SP.BaseType.FVector4:new(0, 0.5, 1, 1)
  local Yellow = _SP.BaseType.FVector4:new(1, 1, 0, 1)
  local White = _SP.BaseType.FVector4:new(1, 1, 1, 1)
  local ArrowLength = 80
  local slots = self:GetSlotWorldTransforms()
  for i, slot in ipairs(slots) do
    local rot = slot.Rotation
    local fwdUE = UE.UKismetMathLibrary.GetForwardVector(UE.FRotator(rot.pitch, rot.yaw, rot.roll))
    local endPos = _SP.BaseType.FVector:new(slot.Position.x + fwdUE.X * ArrowLength, slot.Position.y + fwdUE.Y * ArrowLength, slot.Position.z + fwdUE.Z * ArrowLength)
    _SP.DebugDrawUtil.DrawArrow(slot.Position, endPos, 20, Blue, LifeTime, 2)
  end
  local Extent = data.TriggerBoxExtent
  if nil ~= Extent and (0 ~= Extent.x or 0 ~= Extent.y or 0 ~= Extent.z) then
    local BoxPos = data.TriggerBoxPosition or _SP.BaseType.FVector:new(0, 0, 0)
    local BoxRot = data.TriggerBoxRotation or _SP.BaseType.FRotator:new(0, 0, 0)
    local claimTransform = _SP.TypeConversion.NewTransform(data.Position, data.Rotation)
    local boxOffsetTransform = _SP.TypeConversion.NewTransform(UE.FVector(BoxPos.x, BoxPos.y, BoxPos.z), UE.FRotator(BoxRot.pitch, BoxRot.yaw, BoxRot.roll))
    local boxWorldTransform = UE.UKismetMathLibrary.ComposeTransforms(boxOffsetTransform, claimTransform)
    local boxCenter = _SP.TypeConversion.toLuaVector(boxWorldTransform.Translation)
    local boxRotator = _SP.TypeConversion.toLuaRotator(boxWorldTransform.Rotation:ToRotator())
  end
end

function lt_Common_Claim_Instance:GetEnableDebug()
  return false
end

return lt_Common_Claim_Instance

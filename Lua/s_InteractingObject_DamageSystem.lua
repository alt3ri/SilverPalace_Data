local s_InteractingObject_DamageSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LogPrefixStr = "[InteractingObject][DamageSystem]"

function s_InteractingObject_DamageSystem:OnConstruct()
  self.InteractiveDamageBindID = nil
end

function s_InteractingObject_DamageSystem:OnActive()
  if self.InteractiveDamageBindID ~= nil then
    return
  end
  local DamageSubModule = self:GetOtherSubModule("InteractiveDamageSubModule")
  if nil == DamageSubModule then
    _SP.Logger.LogWarn("s_InteractingObject_DamageSystem: InteractiveDamageSubModule is nil")
    return
  end
  local DamageSystem = DamageSubModule:GetSubModuleSystem("InteractiveDamageManager")
  if nil == DamageSystem or nil == DamageSystem.OnInteractiveDamagedDelegate then
    _SP.Logger.LogWarn("s_InteractingObject_DamageSystem: InteractiveDamageManager is not ready")
    return
  end
  self.InteractiveDamageBindID = DamageSubModule:RegisterOnInteractiveDamaged(self, self.OnInteractiveDamaged)
  if self.InteractiveDamageBindID == nil or self.InteractiveDamageBindID < 0 then
    _SP.Logger.LogWarn(string.format("s_InteractingObject_DamageSystem: register failed, BindID=%s", tostring(self.InteractiveDamageBindID)))
  else
  end
end

function s_InteractingObject_DamageSystem:UnregisterInteractiveDamage()
  if self.InteractiveDamageBindID == nil then
    return
  end
  local DamageSubModule = self:GetOtherSubModule("InteractiveDamageSubModule")
  if nil ~= DamageSubModule then
    DamageSubModule:UnRegisterOnInteractiveDamaged(self.InteractiveDamageBindID)
  end
  self.InteractiveDamageBindID = nil
end

function s_InteractingObject_DamageSystem:OnClear()
  self:UnregisterInteractiveDamage()
end

function s_InteractingObject_DamageSystem:OnUnInitialize()
  self:UnregisterInteractiveDamage()
end

function s_InteractingObject_DamageSystem:ProcessInteractiveDamage(DamageInfo)
  if self.ParentSubModule == nil or self.ParentSubModule.bIsActive ~= true or nil == DamageInfo or nil == DamageInfo.RangeCenter then
    local RejectReason = "Unknown"
    if self.ParentSubModule == nil then
      RejectReason = "SubModuleNil"
    elseif self.ParentSubModule.bIsActive ~= true then
      RejectReason = "Inactive"
    elseif nil == DamageInfo then
      RejectReason = "InfoNil"
    else
      RejectReason = "CenterNil"
    end
    _SP.Logger.LogWarn(string.format("s_InteractingObject_DamageSystem: Process rejected, %s", RejectReason))
    return false
  end
  local PuzzleModule = self:GetOtherSubModule("PuzzleModule")
  if nil == PuzzleModule then
    _SP.Logger.LogWarn("s_InteractingObject_DamageSystem: PuzzleModule is nil")
    return false
  end
  local PuzzleManager = PuzzleModule:GetSubModuleSystem("PuzzleManager")
  if nil == PuzzleManager then
    _SP.Logger.LogWarn("s_InteractingObject_DamageSystem: PuzzleManager is nil")
    return false
  end
  local RangeType = DamageInfo.RangeType
  if RangeType ~= UE.ESPIDamageRangeType.Sphere and RangeType ~= UE.ESPIDamageRangeType.Cylinder and RangeType ~= UE.ESPIDamageRangeType.Box then
    _SP.Logger.LogWarn(string.format("s_InteractingObject_DamageSystem: invalid RangeType=%s", tostring(RangeType)))
  end
  local RangeRotation = DamageInfo.RangeRotation or _SP.BaseType.FRotator:new(0, 0, 0)
  local RangeTransform = _SP.TypeConversion.NewTransform(DamageInfo.RangeCenter, RangeRotation)
  local HitCount = 0
  local Visited = {}
  local InstanceList = {}
  local InstanceMap = PuzzleManager.ChildPuzzleInstancesByInstanceUID
  if nil ~= InstanceMap then
    for _, PuzzleInstance in pairs(InstanceMap) do
      if nil ~= PuzzleInstance and not Visited[PuzzleInstance] then
        Visited[PuzzleInstance] = true
        table.insert(InstanceList, PuzzleInstance)
      end
    end
  end
  if nil ~= PuzzleManager.CurrentPuzzleInstanceList then
    for _, PuzzleInstance in pairs(PuzzleManager.CurrentPuzzleInstanceList) do
      if not Visited[PuzzleInstance] then
        Visited[PuzzleInstance] = true
        table.insert(InstanceList, PuzzleInstance)
      end
    end
  end
  for _, PuzzleInstance in ipairs(InstanceList) do
    HitCount = HitCount + self:NotifyPuzzleInstance(PuzzleInstance, DamageInfo, RangeTransform)
  end
  return HitCount > 0
end

function s_InteractingObject_DamageSystem:OnInteractiveDamaged(DamageInfo)
  return self:ProcessInteractiveDamage(DamageInfo)
end

function s_InteractingObject_DamageSystem:NotifyPuzzleInstance(PuzzleInstance, DamageInfo, RangeTransform)
  if not (nil ~= PuzzleInstance and PuzzleInstance.bRealDestroy ~= true and true ~= PuzzleInstance.bConstructionAborted and PuzzleInstance:IsActive()) or nil == PuzzleInstance:GetPuzzleObjects() then
    return 0
  end
  local HitCount = 0
  for _, PuzzleObject in pairs(PuzzleInstance:GetPuzzleObjects()) do
    if nil ~= PuzzleObject and (nil == PuzzleObject.IsActive or PuzzleObject:IsActive()) then
      local Handle = PuzzleObject:GetHandle()
      local Actor = nil ~= Handle and Handle:GetInteractingObjectActor() or nil
      if nil ~= Actor and Actor:IsValid() and self:IsActorInDamageRange(Actor, DamageInfo, RangeTransform) and Handle:OnInteractiveDamage(DamageInfo.DamageSrcType, DamageInfo.DamageValueType, DamageInfo.DamageValue) then
        HitCount = HitCount + 1
      end
    end
  end
  return HitCount
end

function s_InteractingObject_DamageSystem:IsActorInDamageRange(Actor, DamageInfo, RangeTransform)
  local ActorLocation = Actor:K2_GetActorLocation()
  if nil == ActorLocation then
    return false
  end
  local LocalLocation = RangeTransform:InverseTransformPositionNoScale(ActorLocation)
  local RangeType = DamageInfo.RangeType
  if RangeType == UE.ESPIDamageRangeType.Sphere then
    local Radius = math.max(tonumber(DamageInfo.RangeRadius) or 0, 0)
    return LocalLocation:SizeSquared() <= Radius * Radius
  elseif RangeType == UE.ESPIDamageRangeType.Cylinder then
    local Radius = math.max(tonumber(DamageInfo.RangeRadius) or 0, 0)
    local HalfHeight = math.max(tonumber(DamageInfo.RangeHalfHeight) or 0, 0)
    return LocalLocation.X * LocalLocation.X + LocalLocation.Y * LocalLocation.Y <= Radius * Radius and HalfHeight >= math.abs(LocalLocation.Z)
  elseif RangeType == UE.ESPIDamageRangeType.Box then
    if nil == DamageInfo.RangeHalfExtent then
      return false
    end
    local HalfExtent = _SP.TypeConversion.toUEVector(DamageInfo.RangeHalfExtent)
    return math.abs(LocalLocation.X) <= math.max(HalfExtent.X, 0) and math.abs(LocalLocation.Y) <= math.max(HalfExtent.Y, 0) and math.abs(LocalLocation.Z) <= math.max(HalfExtent.Z, 0)
  end
  return false
end

return s_InteractingObject_DamageSystem

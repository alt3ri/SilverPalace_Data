local lt_Common_Puzzle_Action_TriggerDamage = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Action/lt_Common_Puzzle_Action_Base")
local LogTag = "[PuzzleAction_TriggerDamage]"

local function GetLogIdentity(PuzzleInstance, PuzzleObject)
  local InstanceUID = nil ~= PuzzleInstance and PuzzleInstance.InstanceUID or nil
  local PuzzleObjectID = nil ~= PuzzleObject and PuzzleObject:GetObjectID() or nil
  return string.format("InstanceUID=%s PuzzleObjectID=%s", tostring(InstanceUID), tostring(PuzzleObjectID))
end

local function GetSrcTypeName(SrcType)
  if SrcType == UE.ESPIDamageSrcType.InteractActor_Damage then
    return "Damage"
  end
  if SrcType == UE.ESPIDamageSrcType.InteractActor_Alert then
    return "Alert"
  end
  if SrcType == UE.ESPIDamageSrcType.InteractActor_Noise then
    return "Noise"
  end
  return "None(" .. tostring(SrcType) .. ")"
end

function lt_Common_Puzzle_Action_TriggerDamage:OnConstruct(PuzzleInstance, PuzzleObject, ActionData, ...)
  self.DamageSrcType = ActionData.DamageSrcType
  self.DamageRangeType = ActionData.DamageRangeType
  self.SphereRadius = ActionData.SphereRadius
  self.CylinderRadius = ActionData.CylinderRadius or self.SphereRadius
  self.CylinderHalfHeight = ActionData.CylinderHalfHeight or self.SphereRadius
  self.BoxHalfExtent = ActionData.BoxHalfExtent and _SP.TypeConversion.toLuaVector(ActionData.BoxHalfExtent) or _SP.BaseType.FVector:new(self.SphereRadius, self.SphereRadius, self.SphereRadius)
  self.DamageValueType = ActionData.DamageValueType
  self.DamageValue = ActionData.DamageValue
end

function lt_Common_Puzzle_Action_TriggerDamage:Execute()
  local PuzzleObject = self.PuzzleObject
  if nil == PuzzleObject then
    _SP.Logger.LogWarn(string.format("%s:Execute abort, reason=PuzzleObjectNil", LogTag))
    return false
  end
  local ObjectTransform = PuzzleObject:GetTransform()
  if nil == ObjectTransform then
    _SP.Logger.LogWarn(string.format("%s:Execute abort, reason=TransformNil, %s", LogTag, GetLogIdentity(self.PuzzleInstance, PuzzleObject)))
    return false
  end
  if nil == self.PuzzleInstance or nil == self.PuzzleInstance.ParentSubModule then
    _SP.Logger.LogWarn(string.format("%s:Execute abort, reason=InstanceOrSubModuleNil, HasInstance=%s HasSubModule=%s", LogTag, tostring(nil ~= self.PuzzleInstance), tostring(nil ~= self.PuzzleInstance and nil ~= self.PuzzleInstance.ParentSubModule)))
    return false
  end
  local DamageSubModule = _SP.ModuleManager:GetSubModule("InteractiveDamageSubModule")
  if nil == DamageSubModule then
    _SP.Logger.LogWarn(string.format("%s:Execute abort, reason=InteractiveDamageSubModuleNil, %s", LogTag, GetLogIdentity(self.PuzzleInstance, PuzzleObject)))
    return false
  end
  local DamageInfo = {
    RangeType = self.DamageRangeType,
    RangeCenter = _SP.TypeConversion.toLuaVector(ObjectTransform.Translation),
    RangeRotation = _SP.TypeConversion.toLuaRotator(ObjectTransform.Rotation:ToRotator()),
    DamageValueType = self.DamageValueType,
    DamageValue = self.DamageValue,
    DamageSrcType = self.DamageSrcType
  }
  if self.DamageRangeType == UE.ESPIDamageRangeType.Sphere then
    DamageInfo.RangeRadius = self.SphereRadius
  elseif self.DamageRangeType == UE.ESPIDamageRangeType.Cylinder then
    DamageInfo.RangeRadius = self.CylinderRadius
    DamageInfo.RangeHalfHeight = self.CylinderHalfHeight
  elseif self.DamageRangeType == UE.ESPIDamageRangeType.Box then
    DamageInfo.RangeHalfExtent = self.BoxHalfExtent
  else
    _SP.Logger.LogWarn(string.format("%s:Execute abort, reason=InvalidRangeType, %s, RangeType=%s Sphere=%s Cylinder=%s HalfHeight=%s BoxExtent=%s", LogTag, GetLogIdentity(self.PuzzleInstance, PuzzleObject), tostring(self.DamageRangeType), tostring(self.SphereRadius), tostring(self.CylinderRadius), tostring(self.CylinderHalfHeight), tostring(self.BoxHalfExtent)))
    return false
  end
  local ValueTypeName = self.DamageValueType == UE.ESPIDamageValueType.Percent and "Percent" or "Value"
  _SP.Logger.Log(string.format("%s:Generate, %s, SrcType=%s ValueType=%s Value=%s", LogTag, GetLogIdentity(self.PuzzleInstance, PuzzleObject), GetSrcTypeName(self.DamageSrcType), ValueTypeName, tostring(self.DamageValue)))
  DamageSubModule:GenerateInteractiveDamage(DamageInfo)
  return true
end

return lt_Common_Puzzle_Action_TriggerDamage

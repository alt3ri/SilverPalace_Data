local BaseTypeUtil = {}
local SMALL_NUMBER = 1.0E-4
local Abs = math.abs
local Sqrt = math.sqrt
local Ceil = math.ceil
local UEVector = UE.FVector
local UEVector2D = UE.FVector2D
local UERotator = UE.FRotator

function BaseTypeUtil:NewFVector(X, Y, Z)
  return _SP.BaseType.FVector:new(X, Y, Z)
end

function BaseTypeUtil.ResetLuaVector(Vec)
  if not Vec then
    return
  end
  Vec.x, Vec.y, Vec.z = 0, 0, 0
end

function BaseTypeUtil.UEVectorIsNearlyZero(Vec)
  return Vec and Abs(Vec.X) <= SMALL_NUMBER and Abs(Vec.Y) <= SMALL_NUMBER and Abs(Vec.Z) <= SMALL_NUMBER
end

function BaseTypeUtil.UEVector2DIsNearlyZero(Vec)
  return Vec and Abs(Vec.X) <= SMALL_NUMBER and Abs(Vec.Y) <= SMALL_NUMBER
end

function BaseTypeUtil.UEVectorIsNearlyEqual(Vec1, Vec2)
  if not Vec1 or not Vec2 then
    return false
  end
  return Abs(Vec1.X - Vec2.X) <= SMALL_NUMBER and Abs(Vec1.Y - Vec2.Y) <= SMALL_NUMBER and Abs(Vec1.Z - Vec2.Z) <= SMALL_NUMBER
end

function BaseTypeUtil.UEVectorIsNearlyEqualWithTolerance(Vec1, Vec2, Tolerance)
  if not Vec1 or not Vec2 then
    return false
  end
  return Tolerance >= Abs(Vec1.X - Vec2.X) and Tolerance >= Abs(Vec1.Y - Vec2.Y) and Tolerance >= Abs(Vec1.Z - Vec2.Z)
end

function BaseTypeUtil.UEVector2DIsNearlyEqual(Vec1, Vec2)
  if not Vec1 or not Vec2 then
    return false
  end
  return Abs(Vec1.X - Vec2.X) <= SMALL_NUMBER and Abs(Vec1.Y - Vec2.Y) <= SMALL_NUMBER
end

function BaseTypeUtil.UEVectorSize(Vec)
  if not Vec then
    return 0
  end
  return Sqrt(Vec.X * Vec.X + Vec.Y * Vec.Y + Vec.Z * Vec.Z)
end

function BaseTypeUtil.UEVectorSizeSquared(Vec)
  if not Vec then
    return 0
  end
  return Vec.X * Vec.X + Vec.Y * Vec.Y + Vec.Z * Vec.Z
end

function BaseTypeUtil.UEVectorSizeCeil(Vec)
  if not Vec then
    return 0
  end
  return Ceil(Sqrt(Vec.X * Vec.X + Vec.Y * Vec.Y + Vec.Z * Vec.Z))
end

function BaseTypeUtil.UEVectorSizeLessEqualThan(Vec, Distance)
  if not Vec then
    return false
  end
  return Vec.X * Vec.X + Vec.Y * Vec.Y + Vec.Z * Vec.Z <= Distance * Distance
end

function BaseTypeUtil.FloatClamp(Value, MinValue, MaxValue)
  if Value < MinValue then
    return MinValue
  elseif MaxValue < Value then
    return MaxValue
  else
    return Value
  end
end

function BaseTypeUtil.UEVector2DNormal(Vec)
  local X, Y = Vec.X, Vec.Y
  local LengthSquared = X * X + Y * Y
  if 0 ~= LengthSquared then
    local Length = Sqrt(LengthSquared)
    return UE.FVector2D(X / Length, Y / Length)
  else
    return Vec
  end
end

function BaseTypeUtil.UEVectorCopy(Vec)
  if not Vec then
    return nil
  end
  return UEVector(Vec.X, Vec.Y, Vec.Z)
end

function BaseTypeUtil.UEVector2DCopy(Vec)
  if not Vec then
    return nil
  end
  return UEVector2D(Vec.X, Vec.Y)
end

function BaseTypeUtil.Sign(FloatValue)
  if FloatValue > 0 then
    return 1
  elseif FloatValue < 0 then
    return -1
  else
    return 0
  end
end

function BaseTypeUtil.UEVector2DAdd(OutVec, Vec1, Vec2)
  OutVec.X = Vec1.X + Vec2.X
  OutVec.Y = Vec1.Y + Vec2.Y
  return OutVec
end

function BaseTypeUtil.UEVectorAdd(OutVec, Vec1, Vec2)
  OutVec.X = Vec1.X + Vec2.X
  OutVec.Y = Vec1.Y + Vec2.Y
  OutVec.Z = Vec1.Z + Vec2.Z
  return OutVec
end

function BaseTypeUtil.UEVector2DSub(OutVec, Vec1, Vec2)
  OutVec.X = Vec1.X - Vec2.X
  OutVec.Y = Vec1.Y - Vec2.Y
  return OutVec
end

function BaseTypeUtil.UEVectorSub(OutVec, Vec1, Vec2)
  OutVec.X = Vec1.X - Vec2.X
  OutVec.Y = Vec1.Y - Vec2.Y
  OutVec.Z = Vec1.Z - Vec2.Z
  return OutVec
end

function BaseTypeUtil.UEVector2DAddValue(OutVec, Vec, Value)
  OutVec.X = Vec.X + Value
  OutVec.Y = Vec.Y + Value
  return OutVec
end

function BaseTypeUtil.UEVector2DSubValue(OutVec, Vec, Value)
  OutVec.X = Vec.X - Value
  OutVec.Y = Vec.Y - Value
  return OutVec
end

function BaseTypeUtil.UEVector2DMul(OutVec, Vec1, Vec2)
  OutVec.X = Vec1.X * Vec2.X
  OutVec.Y = Vec1.Y * Vec2.Y
  return OutVec
end

function BaseTypeUtil.UEVector2DDiv(OutVec, Vec1, Vec2)
  if 0 ~= Vec2.X and 0 ~= Vec2.Y then
    OutVec.X = Vec1.X / Vec2.X
    OutVec.Y = Vec1.Y / Vec2.Y
  else
    OutVec.X = Vec1.X
    OutVec.Y = Vec1.Y
  end
  return OutVec
end

function BaseTypeUtil.UEVector2DMulValue(OutVec, Vec, Scale)
  OutVec.X = Vec.X * Scale
  OutVec.Y = Vec.Y * Scale
  return OutVec
end

function BaseTypeUtil.UEVectorMulValue(OutVec, Vec, Scale)
  OutVec.X = Vec.X * Scale
  OutVec.Y = Vec.Y * Scale
  OutVec.Z = Vec.Z * Scale
  return OutVec
end

function BaseTypeUtil.UEVector2DDivValue(OutVec, Vec, Scale)
  if 0 ~= Scale then
    OutVec.X = Vec.X / Scale
    OutVec.Y = Vec.Y / Scale
  else
    OutVec.X = Vec.X
    OutVec.Y = Vec.Y
  end
  return OutVec
end

function BaseTypeUtil.UEVectorCopyInPlace(OutVec, Vec)
  OutVec.X = Vec.X
  OutVec.Y = Vec.Y
  OutVec.Z = Vec.Z
end

function BaseTypeUtil.UERotatorCopyInPlace(OutRot, Rot)
  OutRot.Pitch = Rot.Pitch
  OutRot.Yaw = Rot.Yaw
  OutRot.Roll = Rot.Roll
end

function BaseTypeUtil.UEVectorInterpTo(Current, Target, OutCurrent, OutDelta, DeltaTime, InterpSpeed)
  if not Current or not Target then
    return nil
  end
  if InterpSpeed <= 0 then
    BaseTypeUtil.UERotatorCopyInPlace(OutCurrent, Target)
    return
  end
  BaseTypeUtil.UEVectorSub(OutDelta, Target, Current)
  if BaseTypeUtil.UEVectorSizeSquared(OutDelta) < SMALL_NUMBER then
    BaseTypeUtil.UERotatorCopyInPlace(OutCurrent, Target)
    return
  end
  BaseTypeUtil.UEVectorMulValue(OutDelta, OutDelta, BaseTypeUtil.FloatClamp(InterpSpeed * DeltaTime, 0, 1))
  BaseTypeUtil.UEVectorAdd(OutCurrent, Current, OutDelta)
end

function BaseTypeUtil.UEVector2DLerp(Current, Target, Alpha, Out)
  if not (Current and Target) or not Alpha then
    return UE.FVector2D(0, 0)
  end
  Out = Out or UE.FVector2D(0, 0)
  BaseTypeUtil.UEVector2DSub(Out, Target, Current)
  BaseTypeUtil.UEVector2DMulValue(Out, Out, Alpha)
  BaseTypeUtil.UEVector2DAdd(Out, Current, Out)
  return Out
end

return BaseTypeUtil

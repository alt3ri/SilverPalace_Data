local lt_BW_InteractingCondition_PlayerInSphereSector = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local DebugAzimuthSegments = 12
local DebugElevationSegments = 6
local DebugLineDuration = 2.0
local DebugLineThickness = 1.5
local HorizontalLengthEpsilon = 0.001
local RadiansPerDegree = math.pi / 180

local function GetRotatorBasis(Pitch, Yaw, Roll)
  local SinPitch, CosPitch = math.sin(Pitch * RadiansPerDegree), math.cos(Pitch * RadiansPerDegree)
  local SinYaw, CosYaw = math.sin(Yaw * RadiansPerDegree), math.cos(Yaw * RadiansPerDegree)
  local SinRoll, CosRoll = math.sin(Roll * RadiansPerDegree), math.cos(Roll * RadiansPerDegree)
  local Forward = {
    X = CosPitch * CosYaw,
    Y = CosPitch * SinYaw,
    Z = SinPitch
  }
  local Right = {
    X = SinRoll * SinPitch * CosYaw - CosRoll * SinYaw,
    Y = SinRoll * SinPitch * SinYaw + CosRoll * CosYaw,
    Z = -SinRoll * CosPitch
  }
  local Up = {
    X = -CosRoll * SinPitch * CosYaw - SinRoll * SinYaw,
    Y = -CosRoll * SinPitch * SinYaw + SinRoll * CosYaw,
    Z = CosRoll * CosPitch
  }
  return Forward, Right, Up
end

local function CombineBasis(ActorForward, ActorRight, ActorUp, LocalAxis)
  return {
    X = ActorForward.X * LocalAxis.X + ActorRight.X * LocalAxis.Y + ActorUp.X * LocalAxis.Z,
    Y = ActorForward.Y * LocalAxis.X + ActorRight.Y * LocalAxis.Y + ActorUp.Y * LocalAxis.Z,
    Z = ActorForward.Z * LocalAxis.X + ActorRight.Z * LocalAxis.Y + ActorUp.Z * LocalAxis.Z
  }
end

local function NormalizeAngle(Angle)
  if Angle > 180 then
    Angle = Angle - 360 * math.ceil((Angle - 180) / 360)
  elseif Angle < -180 then
    Angle = Angle + 360 * math.ceil((-Angle - 180) / 360)
  end
  return Angle
end

local function IsAngleInRange(Angle, Min, Max)
  if Min <= Max then
    return Min <= Angle and Angle <= Max
  end
  return Min <= Angle or Angle <= Max
end

local function GetAngleSpan(Min, Max)
  local Span = Max - Min
  if Span < 0 then
    Span = Span + 360
  end
  return Span
end

function lt_BW_InteractingCondition_PlayerInSphereSector:OnInitialize(ConditionConfig)
  self.Radius = ConditionConfig.Radius or 0
  self.CenterOffsetX = ConditionConfig.CenterOffsetX or 0
  self.CenterOffsetY = ConditionConfig.CenterOffsetY or 0
  self.CenterOffsetZ = ConditionConfig.CenterOffsetZ or 0
  self.RotationOffsetPitch = ConditionConfig.RotationOffsetPitch or 0
  self.RotationOffsetYaw = ConditionConfig.RotationOffsetYaw or 0
  self.RotationOffsetRoll = ConditionConfig.RotationOffsetRoll or 0
  self.HorizontalAngleMin = NormalizeAngle(ConditionConfig.HorizontalAngleMin or -90)
  self.HorizontalAngleMax = NormalizeAngle(ConditionConfig.HorizontalAngleMax or 90)
  self.VerticalAngleMin = math.max(-90, math.min(90, ConditionConfig.VerticalAngleMin or -45))
  self.VerticalAngleMax = math.max(-90, math.min(90, ConditionConfig.VerticalAngleMax or 45))
  self.CenterOffsetLength = math.sqrt(self.CenterOffsetX * self.CenterOffsetX + self.CenterOffsetY * self.CenterOffsetY + self.CenterOffsetZ * self.CenterOffsetZ)
  self.MaxCheckDistance = self.CenterOffsetLength + math.max(self.Radius, 0)
  if self.Radius <= 0 then
    _SP.Logger.LogWarn("lt_BW_InteractingCondition_PlayerInSphereSector:OnInitialize Radius is not configured, condition will never finish, ConditionType : " .. tostring(self.ConditionType) .. " ConfigIndex : " .. tostring(self.ConfigIndex))
  elseif self.VerticalAngleMin > self.VerticalAngleMax then
    _SP.Logger.LogWarn("lt_BW_InteractingCondition_PlayerInSphereSector:OnInitialize VerticalAngleMin > VerticalAngleMax, condition will never finish, ConditionType : " .. tostring(self.ConditionType) .. " ConfigIndex : " .. tostring(self.ConfigIndex))
  end
  self.bFinished = false
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(true)
end

function lt_BW_InteractingCondition_PlayerInSphereSector:OnUnInitialize()
  self.OwnerStateFlowItem:SetNeedTickDistanceToPlayer(false)
end

function lt_BW_InteractingCondition_PlayerInSphereSector:NeedTick()
  return self.Radius > 0 and self.VerticalAngleMin <= self.VerticalAngleMax
end

function lt_BW_InteractingCondition_PlayerInSphereSector:IsSpatialTickCondition()
  return true
end

function lt_BW_InteractingCondition_PlayerInSphereSector:GetSpatialTickDistance()
  return self.MaxCheckDistance
end

function lt_BW_InteractingCondition_PlayerInSphereSector:OnConditionActive()
  self.bFinished = false
end

function lt_BW_InteractingCondition_PlayerInSphereSector:OnConditionDeActive()
  self.bFinished = false
end

function lt_BW_InteractingCondition_PlayerInSphereSector:OnCoreTick()
  if self.bFinished == true then
    return
  end
  if self:GetOwnerDistanceToPlayer() < 0 then
    return
  end
  local bPlayerInSector = self:IsPlayerInSphereSector()
  if true == bPlayerInSector then
    self.bFinished = true
    _SP.Logger.LogWithGFrameNumber("[IO]:Player in sphere sector finish InteractingObjectTypeID %s ConfigIndex %s", tostring(self.OwnerStateFlowItem.InteractingObjectTypeID), tostring(self.ConfigIndex))
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_PlayerInSphereSector:IsPlayerInSphereSector()
  if self.InteractingActor == nil then
    return false
  end
  self:RefreshSectorFrame()
  local ActorToPlayerVector = self.InteractingActor:GetActorToPlayerVector()
  local PlayerX = self.ActorLocationX - ActorToPlayerVector.X
  local PlayerY = self.ActorLocationY - ActorToPlayerVector.Y
  local PlayerZ = self.ActorLocationZ - ActorToPlayerVector.Z
  return self:IsDirectionInSector(PlayerX - self.SectorOriginX, PlayerY - self.SectorOriginY, PlayerZ - self.SectorOriginZ)
end

function lt_BW_InteractingCondition_PlayerInSphereSector:IsDirectionInSector(DirectionX, DirectionY, DirectionZ)
  if self.Radius <= 0 or self.VerticalAngleMin > self.VerticalAngleMax then
    return false
  end
  if DirectionX * DirectionX + DirectionY * DirectionY + DirectionZ * DirectionZ > self.Radius * self.Radius then
    return false
  end
  local AlongForward = DirectionX * self.SectorForward.X + DirectionY * self.SectorForward.Y + DirectionZ * self.SectorForward.Z
  local AlongRight = DirectionX * self.SectorRight.X + DirectionY * self.SectorRight.Y + DirectionZ * self.SectorRight.Z
  local AlongUp = DirectionX * self.SectorUp.X + DirectionY * self.SectorUp.Y + DirectionZ * self.SectorUp.Z
  local HorizontalLength = math.sqrt(AlongForward * AlongForward + AlongRight * AlongRight)
  local HorizontalAngle = 0
  if HorizontalLength > HorizontalLengthEpsilon then
    HorizontalAngle = math.deg(math.atan(AlongRight, AlongForward))
  end
  local VerticalAngle = math.deg(math.atan(AlongUp, HorizontalLength))
  return IsAngleInRange(HorizontalAngle, self.HorizontalAngleMin, self.HorizontalAngleMax) and VerticalAngle >= self.VerticalAngleMin and VerticalAngle <= self.VerticalAngleMax
end

function lt_BW_InteractingCondition_PlayerInSphereSector:RefreshSectorFrame()
  local ActorLocation = self.InteractingActor:K2_GetActorLocation()
  local ActorRotation = self.InteractingActor:K2_GetActorRotation()
  local ActorForward, ActorRight, ActorUp = GetRotatorBasis(ActorRotation.Pitch, ActorRotation.Yaw, ActorRotation.Roll)
  local OffsetForward, OffsetRight, OffsetUp = GetRotatorBasis(self.RotationOffsetPitch, self.RotationOffsetYaw, self.RotationOffsetRoll)
  local Forward = CombineBasis(ActorForward, ActorRight, ActorUp, OffsetForward)
  local Right = CombineBasis(ActorForward, ActorRight, ActorUp, OffsetRight)
  local Up = CombineBasis(ActorForward, ActorRight, ActorUp, OffsetUp)
  self.SectorForward = Forward
  self.SectorRight = Right
  self.SectorUp = Up
  self.ActorLocationX = ActorLocation.X
  self.ActorLocationY = ActorLocation.Y
  self.ActorLocationZ = ActorLocation.Z
  self.SectorOriginX = ActorLocation.X + Forward.X * self.CenterOffsetX + Right.X * self.CenterOffsetY + Up.X * self.CenterOffsetZ
  self.SectorOriginY = ActorLocation.Y + Forward.Y * self.CenterOffsetX + Right.Y * self.CenterOffsetY + Up.Y * self.CenterOffsetZ
  self.SectorOriginZ = ActorLocation.Z + Forward.Z * self.CenterOffsetX + Right.Z * self.CenterOffsetY + Up.Z * self.CenterOffsetZ
end

return lt_BW_InteractingCondition_PlayerInSphereSector

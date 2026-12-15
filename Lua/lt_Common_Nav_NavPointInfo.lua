local lt_Common_Nav_NavPointInfo = {}
local VectorCopy = _SP.BaseTypeUtil.UEVectorCopyInPlace
local VectorNearlyEqual = _SP.BaseTypeUtil.UEVectorIsNearlyEqual
local VInterpTo = _SP.BaseTypeUtil.UEVectorInterpTo

function lt_Common_Nav_NavPointInfo:OnConstruct(NavType, PointID, NavUniqueID)
  self.NavType = NavType
  self.PointID = PointID
  self.NavUniqueID = NavUniqueID
  self.NavWidgetHandleID = -1
  self.bRetainNPCIcon = false
  self.NavRangeShowDistance = 0
  self.bAutoExitNav = true
  self.bInViewHide = false
  self.bShowArrow = true
  self.bInterp = false
  self.bTrackOnBorder = true
  self.bInNavRange = false
  self.UIAngle = 0
  self.Distance = 0
  self.bInEllipse = false
  self.bRelateNPC = false
  self.bNavNPCIconHidden = false
  self.UIPosition = UE.FVector2D(0, 0)
  self.UIWorldLocation = UE.FVector(0, 0, 0)
  self.TempInterpDelta = UE.FVector(0, 0, 0)
end

function lt_Common_Nav_NavPointInfo:GetUniqueID()
  return self.NavUniqueID
end

function lt_Common_Nav_NavPointInfo:GetRefreshUIWorldLocation(DeltaTime, OutLocation)
  if not self.UIWorldLocation then
    OutLocation.X, OutLocation.Y, OutLocation.Z = 0, 0, 0
    return
  end
  if self.bInterp and self.InterpUILocation then
    VInterpTo(self.InterpUILocation, self.UIWorldLocation, self.InterpUILocation, self.TempInterpDelta, DeltaTime, 5)
    if VectorNearlyEqual(self.InterpUILocation, self.UIWorldLocation) then
      self.bInterp = false
    end
    VectorCopy(OutLocation, self.InterpUILocation)
    return
  end
  VectorCopy(OutLocation, self.UIWorldLocation)
end

return lt_Common_Nav_NavPointInfo

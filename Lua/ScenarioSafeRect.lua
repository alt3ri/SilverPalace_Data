local ScenarioSafeRect = _SP.LuaClass()

function ScenarioSafeRect:OnConstruct(ShowAspect, SafeAspect)
  self.ShowAspect = ShowAspect
  self.SafeAspect = SafeAspect
end

function ScenarioSafeRect:CalcAspectSafeRect(ViewportSize)
  local EmptyMin = UE.FVector2D(0, 0)
  local EmptyMax = UE.FVector2D(0, 0)
  if nil == ViewportSize then
    return EmptyMin, EmptyMax, false, false
  end
  local ViewportWidth = ViewportSize.X
  local ViewportHeight = ViewportSize.Y
  if ViewportWidth <= 0 or ViewportHeight <= 0 then
    return EmptyMin, EmptyMax, false, false
  end
  local SafeWidth = ViewportWidth
  local HeightLimitedWidth = ViewportHeight * self.SafeAspect
  if SafeWidth > HeightLimitedWidth then
    SafeWidth = HeightLimitedWidth
  end
  local SafeHeight = SafeWidth / self.SafeAspect
  if ViewportWidth < SafeWidth then
    SafeWidth = ViewportWidth
    SafeHeight = SafeWidth / self.SafeAspect
  end
  if ViewportHeight < SafeHeight then
    SafeHeight = ViewportHeight
    SafeWidth = SafeHeight * self.SafeAspect
  end
  local MinX = (ViewportWidth - SafeWidth) * 0.5
  local MinY = (ViewportHeight - SafeHeight) * 0.5
  local bBlackBorder = ViewportWidth > ViewportHeight * self.ShowAspect
  return UE.FVector2D(MinX, MinY), UE.FVector2D(MinX + SafeWidth, MinY + SafeHeight), true, bBlackBorder
end

function ScenarioSafeRect:CalcEffectiveSafeRect(ViewportSize, SafeZoneMargin)
  local AspectMin, AspectMax, bAspectValid, bBlackBorder = self:CalcAspectSafeRect(ViewportSize)
  if not bAspectValid then
    return AspectMin, AspectMax, false, bBlackBorder
  end
  local MarginLeft = 0
  local MarginTop = 0
  local MarginRight = 0
  local MarginBottom = 0
  if nil ~= SafeZoneMargin then
    MarginLeft = SafeZoneMargin.Left or 0
    MarginTop = SafeZoneMargin.Top or 0
    MarginRight = SafeZoneMargin.Right or 0
    MarginBottom = SafeZoneMargin.Bottom or 0
  end
  if MarginLeft < 0 then
    MarginLeft = 0
  end
  if MarginTop < 0 then
    MarginTop = 0
  end
  if MarginRight < 0 then
    MarginRight = 0
  end
  if MarginBottom < 0 then
    MarginBottom = 0
  end
  local InsetLeft = MarginLeft
  if InsetLeft < AspectMin.X then
    InsetLeft = AspectMin.X
  end
  local InsetTop = MarginTop
  if InsetTop < AspectMin.Y then
    InsetTop = AspectMin.Y
  end
  local InsetRight = MarginRight
  local AspectInsetRight = ViewportSize.X - AspectMax.X
  if InsetRight < AspectInsetRight then
    InsetRight = AspectInsetRight
  end
  local InsetBottom = MarginBottom
  local AspectInsetBottom = ViewportSize.Y - AspectMax.Y
  if InsetBottom < AspectInsetBottom then
    InsetBottom = AspectInsetBottom
  end
  local MinX = InsetLeft
  local MinY = InsetTop
  local MaxX = ViewportSize.X - InsetRight
  local MaxY = ViewportSize.Y - InsetBottom
  if MaxX - MinX <= 0 or MaxY - MinY <= 0 then
    return UE.FVector2D(0, 0), UE.FVector2D(0, 0), false, bBlackBorder
  end
  return UE.FVector2D(MinX, MinY), UE.FVector2D(MaxX, MaxY), true, bBlackBorder
end

local function IsA2DFiniteNumber(Value)
  return type(Value) == "number" and Value == Value and Value > -math.huge and Value < math.huge
end

local function IsA2DRectValid(Min, Max)
  return nil ~= Min and nil ~= Max and IsA2DFiniteNumber(Min.X) and IsA2DFiniteNumber(Min.Y) and IsA2DFiniteNumber(Max.X) and IsA2DFiniteNumber(Max.Y) and Max.X > Min.X and Max.Y > Min.Y
end

local function HasA2DRectOverlap(MinA, MaxA, MinB, MaxB)
  return math.min(MaxA.X, MaxB.X) > math.max(MinA.X, MinB.X) and math.min(MaxA.Y, MaxB.Y) > math.max(MinA.Y, MinB.Y)
end

function ScenarioSafeRect:CalcA2DContentRect(ViewportSize, bMobile)
  if not (nil ~= ViewportSize and IsA2DFiniteNumber(ViewportSize.X) and IsA2DFiniteNumber(ViewportSize.Y) and not (ViewportSize.X <= 0) and not (ViewportSize.Y <= 0) and IsA2DFiniteNumber(self.ShowAspect) and not (self.ShowAspect <= 0) and IsA2DFiniteNumber(self.SafeAspect)) or self.SafeAspect <= 0 then
    return UE.FVector2D(0, 0), UE.FVector2D(0, 0), false, false
  end
  local Width = ViewportSize.X
  local Height = ViewportSize.Y
  local ContentHeight = Height
  local ContentWidth
  if bMobile then
    ContentWidth = math.min(Width, Height * self.SafeAspect)
  else
    ContentHeight = math.min(Height, Width / self.ShowAspect)
    ContentWidth = ContentHeight * self.SafeAspect
  end
  local MinX = (Width - ContentWidth) * 0.5
  local MinY = (Height - ContentHeight) * 0.5
  return UE.FVector2D(MinX, MinY), UE.FVector2D(MinX + ContentWidth, MinY + ContentHeight), true, not bMobile and Height > ContentHeight
end

function ScenarioSafeRect:IntersectRect(MinA, MaxA, MinB, MaxB)
  if not IsA2DRectValid(MinA, MaxA) or not IsA2DRectValid(MinB, MaxB) then
    return UE.FVector2D(0, 0), UE.FVector2D(0, 0), false
  end
  local MinX = math.max(MinA.X, MinB.X)
  local MinY = math.max(MinA.Y, MinB.Y)
  local MaxX = math.min(MaxA.X, MaxB.X)
  local MaxY = math.min(MaxA.Y, MaxB.Y)
  if MinX >= MaxX or MinY >= MaxY then
    return UE.FVector2D(0, 0), UE.FVector2D(0, 0), false
  end
  return UE.FVector2D(MinX, MinY), UE.FVector2D(MaxX, MaxY), true
end

function ScenarioSafeRect:CalcA2DSubtitleTransform(SubjectMin, SubjectMax, ContentMin, ContentMax, AllowedBottom, bHasLowerArea)
  if not IsA2DRectValid(SubjectMin, SubjectMax) or not IsA2DRectValid(ContentMin, ContentMax) then
    return 0, 0, 1, false
  end
  if not bHasLowerArea or not HasA2DRectOverlap(SubjectMin, SubjectMax, ContentMin, ContentMax) then
    return 0, 0, 1, true
  end
  if not IsA2DFiniteNumber(AllowedBottom) then
    return 0, 0, 1, false
  end
  if AllowedBottom <= ContentMax.Y then
    return 0, 0, 1, true
  end
  local OffsetY = ContentMax.Y - SubjectMin.Y
  if AllowedBottom >= SubjectMax.Y + OffsetY then
    return 0, OffsetY, 1, true
  end
  local Scale = (AllowedBottom - ContentMax.Y) / (SubjectMax.Y - SubjectMin.Y)
  return 0, AllowedBottom - SubjectMax.Y, Scale, true
end

function ScenarioSafeRect:CalcA2DContentOffset(SubjectMin, SubjectMax, SafeMin, SafeMax, SubtitleRects)
  if not IsA2DRectValid(SubjectMin, SubjectMax) or not IsA2DRectValid(SafeMin, SafeMax) then
    return 0, 0, false
  end
  if SubjectMax.X - SubjectMin.X > SafeMax.X - SafeMin.X or SubjectMax.Y - SubjectMin.Y > SafeMax.Y - SafeMin.Y then
    return 0, 0, false
  end
  local OffsetX = 0
  local OffsetY = 0
  if SubjectMin.X < SafeMin.X then
    OffsetX = SafeMin.X - SubjectMin.X
  elseif SubjectMax.X > SafeMax.X then
    OffsetX = SafeMax.X - SubjectMax.X
  end
  if SubjectMin.Y < SafeMin.Y then
    OffsetY = SafeMin.Y - SubjectMin.Y
  elseif SubjectMax.Y > SafeMax.Y then
    OffsetY = SafeMax.Y - SubjectMax.Y
  end
  local ShiftedMin = UE.FVector2D(SubjectMin.X + OffsetX, SubjectMin.Y + OffsetY)
  local ShiftedMax = UE.FVector2D(SubjectMax.X + OffsetX, SubjectMax.Y + OffsetY)
  local Rects = SubtitleRects or {}
  for _ = 1, #Rects + 1 do
    local bMoved = false
    for _, Rect in ipairs(Rects) do
      if IsA2DRectValid(Rect.Min, Rect.Max) and HasA2DRectOverlap(ShiftedMin, ShiftedMax, Rect.Min, Rect.Max) then
        local MoveY = Rect.Min.Y - ShiftedMax.Y
        OffsetY = OffsetY + MoveY
        ShiftedMin.Y = ShiftedMin.Y + MoveY
        ShiftedMax.Y = ShiftedMax.Y + MoveY
        if ShiftedMin.Y < SafeMin.Y then
          return 0, 0, false
        end
        bMoved = true
      end
    end
    if not bMoved then
      return OffsetX, OffsetY, true
    end
  end
  return 0, 0, false
end

return ScenarioSafeRect

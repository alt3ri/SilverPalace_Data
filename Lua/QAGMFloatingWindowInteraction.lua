local Primitives = require("Module/CommonSubModule/SubModule_QAGM/QAGMFloatingWindowPrimitives")
local Interaction = {}
local LONG_PRESS_SECONDS = 0

local function Event(value)
  return Primitives.Event(value)
end

local function IsTerminal(event)
  return Primitives.IsTerminal(event)
end

function Interaction:Capture(target)
  self.CaptureTarget = target
  if type(self.CaptureCallback) == "function" then
    pcall(self.CaptureCallback, target)
  end
end

function Interaction:Release()
  local target = self.CaptureTarget
  self.CaptureTarget = nil
  if type(self.ReleaseCallback) == "function" then
    pcall(self.ReleaseCallback, target)
  end
end

function Interaction:PointerMatches(event)
  return self.PointerId == nil or event.PointerId == nil or tostring(self.PointerId) == tostring(event.PointerId)
end

function Interaction:BeginDrag(event, target)
  event = Event(event)
  if self.Mode ~= "Compact" and self.Mode ~= "Minimal" or self.State ~= "Idle" then
    return false
  end
  if self:GetViewport().Width <= 0 or self:GetViewport().Height <= 0 then
    return false
  end
  self.State = "Dragging"
  self.PointerId = event.PointerId
  self.DragStartPointer = {
    X = event.X,
    Y = event.Y
  }
  self.DragStartPosition = Primitives.CopyPoint(self.Position)
  self.PendingElapsed = 0
  self.DragStartedAt = type(self.Clock) == "function" and self.Clock() or nil
  self:Capture(target)
  return true
end

function Interaction:UpdateDrag(event)
  event = Event(event)
  if self.State ~= "PendingDrag" and self.State ~= "Dragging" or not self:PointerMatches(event) then
    return false
  end
  if IsTerminal(event) then
    self:EndInteraction()
    return true
  end
  local elapsed = self.DragStartedAt and self.Clock() - self.DragStartedAt or event.Elapsed or self.PendingElapsed or 0
  self.PendingElapsed = math.max(self.PendingElapsed or 0, elapsed)
  if self.State == "PendingDrag" and self.PendingElapsed < LONG_PRESS_SECONDS then
    local start = self.DragStartPointer
    local distance = (event.X - start.X) ^ 2 + (event.Y - start.Y) ^ 2
    if self.DragTolerance and distance > self.DragTolerance ^ 2 then
      self:EndInteraction(false)
    end
    return true
  end
  self.State = "Dragging"
  local dpi = self.LocalCoordinates and 1 or self:GetViewport().DPI
  local startPointer = self.DragStartPointer or {
    X = event.X,
    Y = event.Y
  }
  local startPosition = self.DragStartPosition or self.Position
  local deltaX = event.DeltaX or event.X - startPointer.X
  local deltaY = event.DeltaY or event.Y - startPointer.Y
  self:SetPosition({
    X = startPosition.X + deltaX / dpi,
    Y = startPosition.Y + deltaY / dpi
  }, false)
  return true
end

function Interaction:BeginResize(direction, event, target)
  event = Event(event)
  direction = Primitives.IsDirection(direction)
  if self.Mode ~= "Compact" or self.State ~= "Idle" or nil == direction then
    return false
  end
  if self:GetViewport().Width <= 0 or self:GetViewport().Height <= 0 then
    return false
  end
  self.State = "Resizing"
  self.PointerId = event.PointerId
  self.ResizeDirection = direction
  self.ResizeStartPointer = {
    X = event.X,
    Y = event.Y
  }
  self.ResizeStartPosition = Primitives.CopyPoint(self.Position)
  self.ResizeStartSize = {
    Width = self.Size.Width,
    Height = self.Size.Height
  }
  self:Capture(target)
  return true
end

function Interaction:UpdateResize(event)
  event = Event(event)
  if self.State ~= "Resizing" or not self:PointerMatches(event) then
    return false
  end
  if IsTerminal(event) then
    self:EndInteraction()
    return true
  end
  local dpi = self.LocalCoordinates and 1 or self:GetViewport().DPI
  local start = self.ResizeStartPointer
  local startPosition = self.ResizeStartPosition
  local startSize = self.ResizeStartSize
  local dx = (event.X - start.X) / dpi
  local dy = (event.Y - start.Y) / dpi
  local left = startPosition.X
  local top = startPosition.Y
  local presentationScale = self:GetPresentationScale()
  local right = left + startSize.Width * presentationScale
  local bottom = top + startSize.Height * presentationScale
  local viewport = self:GetViewport()
  local minimum = self.Mode == "Minimal" and {
    Width = math.max(self.MinimumTarget or 44, 160),
    Height = math.max(self.MinimalHeight or 72, 48)
  } or self:GetMinimumSize()
  local minWidth = minimum.Width * presentationScale
  local minHeight = minimum.Height * presentationScale
  if string.find(self.ResizeDirection, "Right", 1, true) then
    right = math.min(viewport.Width, math.max(left + minWidth, right + dx))
  end
  if string.find(self.ResizeDirection, "Left", 1, true) then
    left = math.max(0, math.min(right - minWidth, left + dx))
  end
  if string.find(self.ResizeDirection, "Bottom", 1, true) then
    bottom = math.min(viewport.Height, math.max(top + minHeight, bottom + dy))
  end
  if string.find(self.ResizeDirection, "Top", 1, true) then
    top = math.max(0, math.min(bottom - minHeight, top + dy))
  end
  self.Size = {
    Width = (right - left) / presentationScale,
    Height = (bottom - top) / presentationScale
  }
  self.Position = {X = left, Y = top}
  self:ClampGeometry()
  return true
end

function Interaction:BeginScale(event, target)
  event = Event(event)
  if self.Mode ~= "Compact" or self.State ~= "Idle" then
    return false
  end
  if self:GetViewport().Width <= 0 or self:GetViewport().Height <= 0 then
    return false
  end
  self.State = "Scaling"
  self.PointerId = event.PointerId
  self.ScaleStartPointer = {
    X = event.X,
    Y = event.Y
  }
  self.ScaleStartValue = self.Scale
  self:Capture(target)
  return true
end

function Interaction:UpdateScale(event)
  event = Event(event)
  if self.State ~= "Scaling" or not self:PointerMatches(event) then
    return false
  end
  if IsTerminal(event) then
    self:EndInteraction()
    return true
  end
  local start = self.ScaleStartPointer or {
    X = event.X,
    Y = event.Y
  }
  local distance = (event.X - start.X + (event.Y - start.Y)) / self.ScalePointerSensitivity
  self:SetScale((self.ScaleStartValue or self.Scale) + distance, false)
  return true
end

function Interaction:EndInteraction(persist)
  if self.State == "Idle" then
    return false
  end
  self.State = "Idle"
  self.PointerId = nil
  self.DragStartPointer = nil
  self.DragStartPosition = nil
  self.DragStartedAt = nil
  self.ResizeDirection = nil
  self.ResizeStartPointer = nil
  self.ResizeStartPosition = nil
  self.ResizeStartSize = nil
  self.ScaleStartPointer = nil
  self.ScaleStartValue = nil
  self.PendingElapsed = 0
  self:Release()
  return self:PersistIfRequested(persist)
end

function Interaction:WheelScale(wheel, hasModifier)
  if self.Mode ~= "Compact" or true ~= hasModifier then
    return false
  end
  wheel = Primitives.Number(wheel, 0)
  if 0 == wheel then
    return false
  end
  self:SetScale(self.Scale + (wheel > 0 and self.ScaleStep or -self.ScaleStep))
  return true
end

function Interaction:PinchScale(delta)
  if self.Mode ~= "Compact" or Primitives.Number(delta, nil) == nil then
    return false
  end
  self:SetScale(self.Scale + Primitives.Number(delta, 0))
  return true
end

function Interaction:SetScrollMetrics(contentHeight, viewportHeight)
  self.ScrollContentHeight = math.max(0, Primitives.Number(contentHeight, 0))
  self.ScrollViewportHeight = math.max(0, Primitives.Number(viewportHeight, 0))
  self:ClampScroll()
end

function Interaction:ClampScroll()
  local maximum = math.max(0, self.ScrollContentHeight - self.ScrollViewportHeight)
  self.ScrollOffset = Primitives.Clamp(self.ScrollOffset, 0, maximum)
end

function Interaction:ScrollBy(delta)
  delta = Primitives.Number(delta, 0)
  if 0 == delta then
    return false
  end
  local before = self.ScrollOffset
  self.ScrollOffset = self.ScrollOffset + delta
  self:ClampScroll()
  return before ~= self.ScrollOffset
end

function Interaction:RoutePointerDown(region, event, target)
  local rawRegion = tostring(region or "")
  region = string.lower(rawRegion)
  if "close" == region or "restore" == region or "checkbox" == region or "parameter" == region or "action" == region then
    return {
      Handled = true,
      Reason = "ChildControl"
    }
  end
  if "list" == region or "scrollbox" == region then
    return {Handled = true, Reason = "ListScroll"}
  end
  if ("mask" == region or "outermask" == region or "background" == region) and self.Mode == "Maximized" then
    return {
      Handled = true,
      Reason = "CloseBackground"
    }
  end
  if string.find(region, "resize", 1, true) then
    local direction = string.match(rawRegion, "[Rr]esizeHandle_(.+)") or string.match(rawRegion, "[Rr]esize_(.+)")
    return {
      Handled = self:BeginResize(direction, event, target),
      Reason = "Resize"
    }
  end
  if "scale" == region or "scalehandle" == region then
    return {
      Handled = self:BeginScale(event, target),
      Reason = "Scale"
    }
  end
  if "title" == region or "drag" == region or "dragsurface" == region then
    return {
      Handled = self:BeginDrag(event, target),
      Reason = "Drag"
    }
  end
  return {Handled = false, Reason = "Background"}
end

return Interaction

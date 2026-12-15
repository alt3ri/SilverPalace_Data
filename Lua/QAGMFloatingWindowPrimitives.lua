local Primitives = {}
local VALID_RESIZE_DIRECTIONS = {
  Left = true,
  Right = true,
  Top = true,
  Bottom = true,
  TopLeft = true,
  TopRight = true,
  BottomLeft = true,
  BottomRight = true
}

function Primitives.Number(value, fallback)
  local number = tonumber(value)
  if nil == number or number ~= number or math.abs(number) == math.huge then
    return fallback
  end
  return number
end

function Primitives.Positive(value)
  local number = Primitives.Number(value, nil)
  return nil ~= number and number > 0 and number or nil
end

function Primitives.Clamp(value, minimum, maximum)
  if maximum < minimum then
    return minimum
  end
  return math.max(minimum, math.min(Primitives.Number(value, minimum), maximum))
end

function Primitives.Size(value)
  if type(value) ~= "table" then
    return nil
  end
  local width = Primitives.Positive(value.Width or value.X or value[1])
  local height = Primitives.Positive(value.Height or value.Y or value[2])
  if nil == width or nil == height then
    return nil
  end
  return {Width = width, Height = height}
end

function Primitives.Point(value)
  if type(value) ~= "table" then
    return {X = 0, Y = 0}
  end
  return {
    X = Primitives.Number(value.X or value.x or value[1], 0),
    Y = Primitives.Number(value.Y or value.y or value[2], 0)
  }
end

function Primitives.CopyPoint(value)
  return {
    X = Primitives.Number(value and value.X, 0),
    Y = Primitives.Number(value and value.Y, 0)
  }
end

function Primitives.IsDirection(direction)
  direction = string.gsub(tostring(direction or ""), "^ResizeHandle_", "")
  return VALID_RESIZE_DIRECTIONS[direction] and direction or nil
end

function Primitives.Event(value)
  value = type(value) == "table" and value or {}
  local position = value.Position or value.ScreenPosition or {}
  local phase = value.Phase or value.phase or ""
  return {
    PointerId = value.PointerId or value.pointerId or value.UserIndex,
    X = Primitives.Number(value.X or value.ScreenX or position.X, 0),
    Y = Primitives.Number(value.Y or value.ScreenY or position.Y, 0),
    Elapsed = Primitives.Number(value.Elapsed or value.elapsed, nil),
    DeltaX = Primitives.Number(value.DeltaX or value.deltaX, nil),
    DeltaY = Primitives.Number(value.DeltaY or value.deltaY, nil),
    Phase = string.lower(tostring(phase)),
    Cancelled = value.Cancelled == true or true == value.cancelled
  }
end

function Primitives.IsTerminal(event)
  return event.Cancelled or event.Phase == "cancel" or event.Phase == "cancelled" or event.Phase == "canceled" or event.Phase == "up" or event.Phase == "release" or event.Phase == "released"
end

return Primitives

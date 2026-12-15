local AABB2D = {}
AABB2D.__index = AABB2D
local format, tostring = string.format, _ENV.tostring

function AABB2D:new(min, max)
  local obj = AABB2D:_NewObject()
  if min then
    obj.Min.x, obj.Min.y = min.x, min.y
  end
  if max then
    obj.Max.x, obj.Max.y = max.x, max.y
  end
  return obj
end

function AABB2D:ResetObject()
  self.Min.x, self.Min.y = 0, 0
  self.Max.x, self.Max.y = 0, 0
end

function AABB2D:_NewObject()
  return setmetatable({
    Min = _SP.BaseType.FVector2D:new(0, 0),
    Max = _SP.BaseType.FVector2D:new(0, 0)
  }, AABB2D)
end

function AABB2D:Contains(point)
  local min, max = self.Min, self.Max
  local px, py = point.x, point.y
  return px >= min.x and px <= max.x and py >= min.y and py <= max.y
end

function AABB2D:Intersects(other)
  local min, max = self.Min, self.Max
  local omin, omax = other.Min, other.Max
  return not (max.x < omin.x) and not (min.x > omax.x) and not (max.y < omin.y) and not (min.y > omax.y)
end

function AABB2D:Expand(delta)
  local min, max = self.Min, self.Max
  min.x = min.x - delta.x
  min.y = min.y - delta.y
  max.x = max.x + delta.x
  max.y = max.y + delta.y
  return self
end

function AABB2D:Area()
  local min, max = self.Min, self.Max
  return (max.x - min.x) * (max.y - min.y)
end

function AABB2D:Center()
  local min, max = self.Min, self.Max
  return _SP.BaseType.FVector2D:new((min.x + max.x) * 0.5, (min.y + max.y) * 0.5)
end

function AABB2D:Size()
  local min, max = self.Min, self.Max
  return _SP.BaseType.FVector2D:new(max.x - min.x, max.y - min.y)
end

function AABB2D:Extent()
  local size = self:Size()
  return _SP.BaseType.FVector2D:new(size.x * 0.5, size.y * 0.5)
end

function AABB2D:__tostring()
  return format("AABB2D(Min: %s, Max: %s)", tostring(self.Min), tostring(self.Max))
end

return AABB2D

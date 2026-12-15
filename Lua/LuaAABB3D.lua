local AABB3D = {}
AABB3D.__index = AABB3D
local format, tostring, tonumber = string.format, tostring, _ENV.tonumber

function AABB3D:new(min, max)
  local obj = AABB3D:_NewObject()
  if min then
    obj.Min.x, obj.Min.y, obj.Min.z = min.x, min.y, min.z
  end
  if max then
    obj.Max.x, obj.Max.y, obj.Max.z = max.x, max.y, max.z
  end
  return obj
end

function AABB3D:ResetObject()
  self.Min.x, self.Min.y, self.Min.z = 0, 0, 0
  self.Max.x, self.Max.y, self.Max.z = 0, 0, 0
end

function AABB3D:_NewObject()
  return setmetatable({
    Min = _SP.BaseType.FVector:new(0, 0, 0),
    Max = _SP.BaseType.FVector:new(0, 0, 0)
  }, AABB3D)
end

local _Zero = setmetatable({
  Min = _SP.BaseType.FVector.Zero(),
  Max = _SP.BaseType.FVector.Zero()
}, AABB3D)

function AABB3D.Zero()
  return _Zero
end

function AABB3D.InitFromString(split_array)
  if 7 == #split_array then
    local x1, y1, z1 = tonumber(split_array[2]), tonumber(split_array[3]), tonumber(split_array[4])
    local x2, y2, z2 = tonumber(split_array[5]), tonumber(split_array[6]), tonumber(split_array[7])
    return AABB3D:new(_SP.BaseType.FVector:new(x1, y1, z1), _SP.BaseType.FVector:new(x2, y2, z2))
  end
  return _Zero
end

function AABB3D:Contains(point)
  local min, max = self.Min, self.Max
  local px, py, pz = point.x, point.y, point.z
  return px >= min.x and px <= max.x and py >= min.y and py <= max.y and pz >= min.z and pz <= max.z
end

function AABB3D:Intersects(other)
  local min, max = self.Min, self.Max
  local omin, omax = other.Min, other.Max
  return not (max.x < omin.x) and not (min.x > omax.x) and not (max.y < omin.y) and not (min.y > omax.y) and not (max.z < omin.z) and not (min.z > omax.z)
end

function AABB3D:Expand(delta)
  local min, max = self.Min, self.Max
  min.x = min.x - delta.x
  min.y = min.y - delta.y
  min.z = min.z - delta.z
  max.x = max.x + delta.x
  max.y = max.y + delta.y
  max.z = max.z + delta.z
  return self
end

function AABB3D:Size()
  local min, max = self.Min, self.Max
  return _SP.BaseType.FVector:new(max.x - min.x, max.y - min.y, max.z - min.z)
end

function AABB3D:Center()
  local min, max = self.Min, self.Max
  return _SP.BaseType.FVector:new((min.x + max.x) * 0.5, (min.y + max.y) * 0.5, (min.z + max.z) * 0.5)
end

function AABB3D:Volume()
  local size = self:Size()
  return size.x * size.y * size.z
end

function AABB3D:ToFBox()
  local box = UE.FBox()
  box.Min = UE.FVector(self.Min.x, self.Min.y, self.Min.z)
  box.Max = UE.FVector(self.Max.x, self.Max.y, self.Max.z)
  return box
end

function AABB3D:__tostring()
  return format("AABB3D(Min: %s, Max: %s)", tostring(self.Min), tostring(self.Max))
end

return AABB3D

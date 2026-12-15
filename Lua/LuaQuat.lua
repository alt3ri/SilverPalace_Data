local LuaQuat = {}
LuaQuat.__index = LuaQuat
local sqrt, sin, cos, rad = math.sqrt, math.sin, math.cos, math.rad
local ObjectPool = {
  _Free = {},
  _ActiveCount = 0,
  _TotalCreateCount = 0,
  _ReuseCount = 0,
  _Init = false,
  _PrecacheSize = 0,
  _MinPoolSize = 0,
  _MaxPoolSize = 0
}
LuaQuat.ObjectPool = ObjectPool

function LuaQuat:new(x, y, z, w)
  local obj
  if _SP and _SP.ObjectCacheManager then
    obj = _SP.ObjectCacheManager:_NewObject(LuaQuat)
  else
    obj = LuaQuat:_NewObject()
  end
  obj.x, obj.y, obj.z, obj.w = x or 0, y or 0, z or 0, w or 0
  return obj
end

function LuaQuat:ResetObject()
  self.x, self.y, self.z, self.w = 0, 0, 0, 0
end

function LuaQuat:_NewObject()
  return setmetatable({
    x = 0,
    y = 0,
    z = 0,
    w = 0
  }, LuaQuat)
end

function LuaQuat:__gc()
  if _SP and _SP.ObjectCacheManager then
    _SP.ObjectCacheManager:_GC(LuaQuat, self)
  end
end

local _Identity = setmetatable({
  x = 0,
  y = 0,
  z = 0,
  w = 1
}, LuaQuat)

function LuaQuat.Identity()
  return _Identity
end

function LuaQuat:inverse()
  local x, y, z, w = self.x, self.y, self.z, self.w
  local norm = x * x + y * y + z * z + w * w
  if norm > 0 then
    local invNorm = 1 / norm
    self.x = -x * invNorm
    self.y = -y * invNorm
    self.z = -z * invNorm
    self.w = w * invNorm
  else
    self.x, self.y, self.z, self.w = 0, 0, 0, 1
  end
  return self
end

function LuaQuat:GetInverse()
  local x, y, z, w = self.x, self.y, self.z, self.w
  local norm = x * x + y * y + z * z + w * w
  if norm > 0 then
    local invNorm = 1 / norm
    return LuaQuat:new(-x * invNorm, -y * invNorm, -z * invNorm, w * invNorm)
  else
    return _Identity
  end
end

function LuaQuat:normalize()
  local x, y, z, w = self.x, self.y, self.z, self.w
  local length = sqrt(x * x + y * y + z * z + w * w)
  if length > 0 then
    self.x, self.y, self.z, self.w = x / length, y / length, z / length, w / length
  end
  return self
end

function LuaQuat:GetNormalized()
  local x, y, z, w = self.x, self.y, self.z, self.w
  local length = sqrt(x * x + y * y + z * z + w * w)
  if length > 0 then
    return LuaQuat:new(x / length, y / length, z / length, w / length)
  else
    return self
  end
end

function LuaQuat:length()
  local x, y, z, w = self.x, self.y, self.z, self.w
  return sqrt(x * x + y * y + z * z + w * w)
end

function LuaQuat:__mul(other)
  local ox, oy, oz, ow
  if type(other) == "number" then
    local x, y, z, w = self.x, self.y, self.z, self.w
    return LuaQuat:new(x * other, y * other, z * other, w * other)
  elseif getmetatable(other) == LuaQuat then
    local ax, ay, az, aw = self.x, self.y, self.z, self.w
    ox, oy, oz, ow = other.x, other.y, other.z, other.w
    return LuaQuat:new(aw * ox + ax * ow + ay * oz - az * oy, aw * oy + ay * ow + az * ox - ax * oz, aw * oz + az * ow + ax * oy - ay * ox, aw * ow - ax * ox - ay * oy - az * oz)
  elseif getmetatable(other) == _SP.BaseType.FVector then
    local qx, qy, qz = self.x, self.y, self.z
    local x, y, z = other.x, other.y, other.z
    local uvx = qy * z - qz * y
    local uvy = qz * x - qx * z
    local uvz = qx * y - qy * x
    local uuvx = qy * uvz - qz * uvy
    local uuvy = qz * uvx - qx * uvz
    local uuvz = qx * uvy - qy * uvx
    local w2 = self.w * 2
    return _SP.BaseType.FVector:new(x + (uvx * w2 + uuvx * 2), y + (uvy * w2 + uuvy * 2), z + (uvz * w2 + uuvz * 2))
  else
    error("FQuat can only be multiplied by a number, FQuat or FVector.")
  end
end

function LuaQuat:__tostring()
  return string.format("FQuat(%f, %f, %f, %f)", self.x, self.y, self.z, self.w)
end

function LuaQuat:ToRotator()
  return _SP.BaseType.FRotator.FromQuat(self)
end

function LuaQuat.FromRotator(rotator)
  local pitch = rad((rotator.pitch or 0) * 0.5)
  local yaw = rad((rotator.yaw or 0) * 0.5)
  local roll = rad((rotator.roll or 0) * 0.5)
  local sp, cp = sin(pitch), cos(pitch)
  local sy, cy = sin(yaw), cos(yaw)
  local sr, cr = sin(roll), cos(roll)
  return LuaQuat:new(-(sr * cp * cy - cr * sp * sy), -(cr * sp * cy + sr * cp * sy), cr * cp * sy - sr * sp * cy, cr * cp * cy + sr * sp * sy)
end

return LuaQuat

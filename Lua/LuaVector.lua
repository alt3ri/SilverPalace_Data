local LuaVector = {}
LuaVector.__index = LuaVector
local sqrt, tonumber, format, abs = math.sqrt, tonumber, string.format, math.abs
local SMALL_NUMBER = 1.0E-4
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
LuaVector.ObjectPool = ObjectPool

function LuaVector:new(x, y, z)
  local obj
  if _SP and _SP.ObjectCacheManager then
    obj = _SP.ObjectCacheManager:_NewObject(LuaVector)
  else
    obj = LuaVector:_NewObject()
  end
  obj.x, obj.y, obj.z = x or 0, y or 0, z or 0
  return obj
end

function LuaVector:ResetObject()
  self.x, self.y, self.z = 0, 0, 0
end

function LuaVector:_NewObject()
  return setmetatable({
    x = 0,
    y = 0,
    z = 0
  }, LuaVector)
end

function LuaVector:__gc()
  if _SP and _SP.ObjectCacheManager then
    _SP.ObjectCacheManager:_GC(LuaVector, self)
  end
end

local _Zero = setmetatable({
  x = 0,
  y = 0,
  z = 0
}, LuaVector)
local _One = setmetatable({
  x = 1,
  y = 1,
  z = 1
}, LuaVector)

function LuaVector.Zero()
  return _Zero
end

function LuaVector.One()
  return _One
end

function LuaVector.InitFromString(split_array)
  if 4 == #split_array then
    local x = tonumber(split_array[2])
    local y = tonumber(split_array[3])
    local z = tonumber(split_array[4])
    return LuaVector:new(x, y, z)
  end
  return _Zero
end

function LuaVector:__div(scalar)
  if 0 == scalar then
    return self
  end
  local x, y, z = self.x, self.y, self.z
  return LuaVector:new(x / scalar, y / scalar, z / scalar)
end

function LuaVector:__mul(other)
  local x, y, z = self.x, self.y, self.z
  if type(other) == "number" then
    return LuaVector:new(x * other, y * other, z * other)
  end
  local mt = getmetatable(other)
  if mt == LuaVector then
    return LuaVector:new(x * other.x, y * other.y, z * other.z)
  elseif mt == _SP.BaseType.FQuat then
    local qx, qy, qz, qw = other.x, other.y, other.z, other.w
    local uvx = qy * z - qz * y
    local uvy = qz * x - qx * z
    local uvz = qx * y - qy * x
    local uuvx = qy * uvz - qz * uvy
    local uuvy = qz * uvx - qx * uvz
    local uuvz = qx * uvy - qy * uvx
    return LuaVector:new(x + 2 * (uvx * qw + uuvx), y + 2 * (uvy * qw + uuvy), z + 2 * (uvz * qw + uuvz))
  else
    error("LuaVector can only be multiplied by a number, LuaVector or FQuat.")
  end
end

function LuaVector:inverse()
  self.x = -self.x
  self.y = -self.y
  self.z = -self.z
  return self
end

function LuaVector:GetInverse()
  local x, y, z = self.x, self.y, self.z
  return LuaVector:new(-x, -y, -z)
end

function LuaVector:normalize()
  local x, y, z = self.x, self.y, self.z
  local length = sqrt(x * x + y * y + z * z)
  if 0 ~= length then
    self.x, self.y, self.z = x / length, y / length, z / length
  end
  return self
end

function LuaVector:GetNormalized()
  local x, y, z = self.x, self.y, self.z
  local length = sqrt(x * x + y * y + z * z)
  if 0 ~= length then
    return LuaVector:new(x / length, y / length, z / length)
  else
    return self
  end
end

function LuaVector:length()
  local x, y, z = self.x, self.y, self.z
  return sqrt(x * x + y * y + z * z)
end

function LuaVector:__add(other)
  local x, y, z = self.x, self.y, self.z
  return LuaVector:new(x + other.x, y + other.y, z + other.z)
end

function LuaVector:__sub(other)
  local x, y, z = self.x, self.y, self.z
  return LuaVector:new(x - other.x, y - other.y, z - other.z)
end

function LuaVector:__eq(other)
  return self.x == other.x and self.y == other.y and self.z == other.z
end

function LuaVector:dot(other)
  local x, y, z = self.x, self.y, self.z
  return x * other.x + y * other.y + z * other.z
end

function LuaVector:cross(other)
  local x, y, z = self.x, self.y, self.z
  return LuaVector:new(y * other.z - z * other.y, z * other.x - x * other.z, x * other.y - y * other.x)
end

function LuaVector:IsNearlyZero()
  return abs(self.x) <= SMALL_NUMBER and abs(self.y) <= SMALL_NUMBER and abs(self.z) <= SMALL_NUMBER
end

function LuaVector:__tostring()
  return format("FVector(%f, %f, %f)", self.x, self.y, self.z)
end

return LuaVector

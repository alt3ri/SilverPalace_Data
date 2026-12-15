local LuaVector4 = {}
LuaVector4.__index = LuaVector4
local sqrt, tonumber, format = math.sqrt, tonumber, string.format

function LuaVector4:new(x, y, z, w)
  local obj = {
    x = x or 0,
    y = y or 0,
    z = z or 0,
    w = w or 0
  }
  setmetatable(obj, self)
  return obj
end

local _Zero = setmetatable({
  x = 0,
  y = 0,
  z = 0,
  w = 0
}, LuaVector4)
local _One = setmetatable({
  x = 1,
  y = 1,
  z = 1,
  w = 1
}, LuaVector4)

function LuaVector4.Zero()
  return _Zero
end

function LuaVector4.One()
  return _One
end

function LuaVector4.InitFromString(split_array)
  if 5 == #split_array then
    local x = tonumber(split_array[2])
    local y = tonumber(split_array[3])
    local z = tonumber(split_array[4])
    local w = tonumber(split_array[5])
    return LuaVector4:new(x, y, z, w)
  end
  return _Zero
end

function LuaVector4:__div(scalar)
  if 0 == scalar then
    return self
  end
  local x, y, z, w = self.x, self.y, self.z, self.w
  return LuaVector4:new(x / scalar, y / scalar, z / scalar, w / scalar)
end

function LuaVector4:__mul(scalar)
  local x, y, z, w = self.x, self.y, self.z, self.w
  return LuaVector4:new(x * scalar, y * scalar, z * scalar, w * scalar)
end

function LuaVector4:inverse()
  self.x = -self.x
  self.y = -self.y
  self.z = -self.z
  self.w = -self.w
  return self
end

function LuaVector4:GetInverse()
  local x, y, z, w = self.x, self.y, self.z, self.w
  return LuaVector4:new(-x, -y, -z, -w)
end

function LuaVector4:normalize()
  local x, y, z, w = self.x, self.y, self.z, self.w
  local length = sqrt(x * x + y * y + z * z + w * w)
  if 0 ~= length then
    self.x, self.y, self.z, self.w = x / length, y / length, z / length, w / length
  end
  return self
end

function LuaVector4:GetNormalized()
  local x, y, z, w = self.x, self.y, self.z, self.w
  local length = sqrt(x * x + y * y + z * z + w * w)
  if 0 ~= length then
    return LuaVector4:new(x / length, y / length, z / length, w / length)
  else
    return self
  end
end

function LuaVector4:length()
  local x, y, z, w = self.x, self.y, self.z, self.w
  return sqrt(x * x + y * y + z * z + w * w)
end

function LuaVector4:__add(other)
  local x, y, z, w = self.x, self.y, self.z, self.w
  return LuaVector4:new(x + other.x, y + other.y, z + other.z, w + other.w)
end

function LuaVector4:__sub(other)
  local x, y, z, w = self.x, self.y, self.z, self.w
  return LuaVector4:new(x - other.x, y - other.y, z - other.z, w - other.w)
end

function LuaVector4:dot(other)
  local x, y, z, w = self.x, self.y, self.z, self.w
  return x * other.x + y * other.y + z * other.z + w * other.w
end

function LuaVector4:cross(other)
  local x, y, z = self.x, self.y, self.z
  return LuaVector4:new(y * other.z - z * other.y, z * other.x - x * other.z, x * other.y - y * other.x, 0)
end

function LuaVector4:__tostring()
  return format("FVector4(%f, %f, %f, %f)", self.x, self.y, self.z, self.w)
end

return LuaVector4

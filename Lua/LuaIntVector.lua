local LuaIntVector = {}
LuaIntVector.__index = LuaIntVector
local floor, sqrt, format = math.floor, math.sqrt, string.format

function LuaIntVector:new(x, y, z)
  local obj = {
    x = floor(x or 0),
    y = floor(y or 0),
    z = floor(z or 0)
  }
  setmetatable(obj, self)
  return obj
end

local _Zero = setmetatable({
  x = 0,
  y = 0,
  z = 0
}, LuaIntVector)
local _One = setmetatable({
  x = 1,
  y = 1,
  z = 1
}, LuaIntVector)

function LuaIntVector.Zero()
  return _Zero
end

function LuaIntVector.One()
  return _One
end

function LuaIntVector:__div(scalar)
  if 0 == scalar then
    return self
  end
  local x, y, z = self.x, self.y, self.z
  return LuaIntVector:new(floor(x / scalar), floor(y / scalar), floor(z / scalar))
end

function LuaIntVector:__mul(scalar)
  local x, y, z = self.x, self.y, self.z
  return LuaIntVector:new(x * scalar, y * scalar, z * scalar)
end

function LuaIntVector:inverse()
  self.x = -self.x
  self.y = -self.y
  self.z = -self.z
  return self
end

function LuaIntVector:GetInverse()
  local x, y, z = self.x, self.y, self.z
  return LuaIntVector:new(-x, -y, -z)
end

function LuaIntVector:length()
  local x, y, z = self.x, self.y, self.z
  return sqrt(x * x + y * y + z * z)
end

function LuaIntVector:__add(other)
  local x, y, z = self.x, self.y, self.z
  return LuaIntVector:new(x + other.x, y + other.y, z + other.z)
end

function LuaIntVector:__sub(other)
  local x, y, z = self.x, self.y, self.z
  return LuaIntVector:new(x - other.x, y - other.y, z - other.z)
end

function LuaIntVector:dot(other)
  local x, y, z = self.x, self.y, self.z
  return x * other.x + y * other.y + z * other.z
end

function LuaIntVector:cross(other)
  local x, y, z = self.x, self.y, self.z
  return LuaIntVector:new(y * other.z - z * other.y, z * other.x - x * other.z, x * other.y - y * other.x)
end

function LuaIntVector:__tostring()
  return format("FIntVector(%d, %d, %d)", self.x, self.y, self.z)
end

return LuaIntVector

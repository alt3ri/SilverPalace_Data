local LuaVector2D = {}
LuaVector2D.__index = LuaVector2D
local sqrt, tonumber, format = math.sqrt, tonumber, string.format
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
LuaVector2D.ObjectPool = ObjectPool

function LuaVector2D:new(x, y)
  local obj
  if _SP and _SP.ObjectCacheManager then
    obj = _SP.ObjectCacheManager:_NewObject(LuaVector2D)
  else
    obj = LuaVector2D:_NewObject()
  end
  obj.x, obj.y = x or 0, y or 0
  return obj
end

function LuaVector2D:ResetObject()
  self.x, self.y = 0, 0
end

function LuaVector2D:_NewObject()
  return setmetatable({x = 0, y = 0}, LuaVector2D)
end

function LuaVector2D:__gc()
  if _SP and _SP.ObjectCacheManager then
    _SP.ObjectCacheManager:_GC(LuaVector2D, self)
  end
end

local _Zero = setmetatable({x = 0, y = 0}, LuaVector2D)
local _One = setmetatable({x = 1, y = 1}, LuaVector2D)

function LuaVector2D.Zero()
  return _Zero
end

function LuaVector2D.One()
  return _One
end

function LuaVector2D.InitFromString(split_array)
  if 3 == #split_array then
    local x = tonumber(split_array[2])
    local y = tonumber(split_array[3])
    return LuaVector2D:new(x, y)
  end
  return _Zero
end

function LuaVector2D:__div(scalar)
  if 0 == scalar then
    return self
  end
  local x, y = self.x, self.y
  return LuaVector2D:new(x / scalar, y / scalar)
end

function LuaVector2D:__mul(scalar)
  local x, y = self.x, self.y
  return LuaVector2D:new(x * scalar, y * scalar)
end

function LuaVector2D:inverse()
  self.x = -self.x
  self.y = -self.y
  return self
end

function LuaVector2D:GetInverse()
  local x, y = self.x, self.y
  return LuaVector2D:new(-x, -y)
end

function LuaVector2D:normalize()
  local x, y = self.x, self.y
  local length = sqrt(x * x + y * y)
  if 0 ~= length then
    self.x = x / length
    self.y = y / length
  end
  return self
end

function LuaVector2D:GetNormalized()
  local x, y = self.x, self.y
  local length = sqrt(x * x + y * y)
  if 0 ~= length then
    return LuaVector2D:new(x / length, y / length)
  else
    return self
  end
end

function LuaVector2D:length()
  local x, y = self.x, self.y
  return sqrt(x * x + y * y)
end

function LuaVector2D:__add(other)
  local x, y = self.x, self.y
  return LuaVector2D:new(x + other.x, y + other.y)
end

function LuaVector2D:__sub(other)
  local x, y = self.x, self.y
  return LuaVector2D:new(x - other.x, y - other.y)
end

function LuaVector2D:dot(other)
  local x, y = self.x, self.y
  return x * other.x + y * other.y
end

function LuaVector2D:__tostring()
  return format("FVector2D(%f, %f)", self.x, self.y)
end

return LuaVector2D

local LuaIntPoint = {}
LuaIntPoint.__index = LuaIntPoint
local floor, sqrt, tonumber, format = math.floor, math.sqrt, tonumber, string.format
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
LuaIntPoint.ObjectPool = ObjectPool

function LuaIntPoint:new(x, y)
  local obj
  if _SP and _SP.ObjectCacheManager then
    obj = _SP.ObjectCacheManager:_NewObject(LuaIntPoint)
  else
    obj = LuaIntPoint:_NewObject()
  end
  obj.x, obj.y = floor(x or 0), floor(y or 0)
  return obj
end

function LuaIntPoint:ResetObject()
  self.x, self.y = 0, 0
end

function LuaIntPoint:_NewObject()
  return setmetatable({x = 0, y = 0}, LuaIntPoint)
end

function LuaIntPoint:__gc()
  if _SP and _SP.ObjectCacheManager then
    _SP.ObjectCacheManager:_GC(LuaIntPoint, self)
  end
end

local _Zero = setmetatable({x = 0, y = 0}, LuaIntPoint)
local _One = setmetatable({x = 1, y = 1}, LuaIntPoint)

function LuaIntPoint.Zero()
  return _Zero
end

function LuaIntPoint.One()
  return _One
end

function LuaIntPoint.InitFromString(split_array)
  if 3 == #split_array then
    local x = tonumber(split_array[2])
    local y = tonumber(split_array[3])
    return LuaIntPoint:new(x, y)
  end
  return _Zero
end

function LuaIntPoint:__div(scalar)
  if 0 == scalar then
    return self
  end
  local x, y = self.x, self.y
  return LuaIntPoint:new(floor(x / scalar), floor(y / scalar))
end

function LuaIntPoint:__mul(scalar)
  local x, y = self.x, self.y
  return LuaIntPoint:new(x * scalar, y * scalar)
end

function LuaIntPoint:inverse()
  self.x = -self.x
  self.y = -self.y
  return self
end

function LuaIntPoint:GetInverse()
  local x, y = self.x, self.y
  return LuaIntPoint:new(-x, -y)
end

function LuaIntPoint:length()
  local x, y = self.x, self.y
  return sqrt(x * x + y * y)
end

function LuaIntPoint:__add(other)
  local x, y = self.x, self.y
  return LuaIntPoint:new(x + other.x, y + other.y)
end

function LuaIntPoint:__sub(other)
  local x, y = self.x, self.y
  return LuaIntPoint:new(x - other.x, y - other.y)
end

function LuaIntPoint:dot(other)
  local x, y = self.x, self.y
  return x * other.x + y * other.y
end

function LuaIntPoint:__tostring()
  return format("FIntPoint(%d, %d)", self.x, self.y)
end

return LuaIntPoint

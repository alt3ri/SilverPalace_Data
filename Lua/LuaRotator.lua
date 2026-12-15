local LuaRotator = {}
LuaRotator.__index = LuaRotator
local sin, cos, atan, asin, deg, rad, max, min = math.sin, math.cos, math.atan, math.asin, math.deg, math.rad, math.max, math.min
local tonumber, format = tonumber, string.format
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
LuaRotator.ObjectPool = ObjectPool

function LuaRotator:new(pitch, yaw, roll)
  local obj
  if _SP and _SP.ObjectCacheManager then
    obj = _SP.ObjectCacheManager:_NewObject(LuaRotator)
  else
    obj = LuaRotator:_NewObject()
  end
  obj.pitch, obj.yaw, obj.roll = pitch or 0, yaw or 0, roll or 0
  return obj
end

function LuaRotator:ResetObject()
  self.pitch, self.yaw, self.roll = 0, 0, 0
end

function LuaRotator:_NewObject()
  return setmetatable({
    pitch = 0,
    yaw = 0,
    roll = 0
  }, LuaRotator)
end

function LuaRotator:__gc()
  if _SP and _SP.ObjectCacheManager then
    _SP.ObjectCacheManager:_GC(LuaRotator, self)
  end
end

local _Zero = setmetatable({
  pitch = 0,
  yaw = 0,
  roll = 0
}, LuaRotator)

function LuaRotator.Zero()
  return _Zero
end

function LuaRotator.InitFromString(split_array)
  if 4 == #split_array then
    local pitch = tonumber(split_array[2])
    local yaw = tonumber(split_array[3])
    local roll = tonumber(split_array[4])
    return LuaRotator:new(pitch, yaw, roll)
  end
  return _Zero
end

function LuaRotator:__div(scalar)
  if 0 == scalar then
    return self
  end
  local pitch, yaw, roll = self.pitch, self.yaw, self.roll
  return LuaRotator:new(pitch / scalar, yaw / scalar, roll / scalar)
end

function LuaRotator:__mul(scalar)
  local pitch, yaw, roll = self.pitch, self.yaw, self.roll
  return LuaRotator:new(pitch * scalar, yaw * scalar, roll * scalar)
end

function LuaRotator:__add(other)
  local pitch, yaw, roll = self.pitch, self.yaw, self.roll
  return LuaRotator:new(pitch + other.pitch, yaw + other.yaw, roll + other.roll)
end

function LuaRotator:__sub(other)
  local pitch, yaw, roll = self.pitch, self.yaw, self.roll
  return LuaRotator:new(pitch - other.pitch, yaw - other.yaw, roll - other.roll)
end

function LuaRotator:__tostring()
  return format("FRotator(%f, %f, %f)", self.pitch, self.yaw, self.roll)
end

function LuaRotator:ToQuat()
  local pitch = rad(self.pitch * 0.5)
  local yaw = rad(self.yaw * 0.5)
  local roll = rad(self.roll * 0.5)
  local sp, cp = sin(pitch), cos(pitch)
  local sy, cy = sin(yaw), cos(yaw)
  local sr, cr = sin(roll), cos(roll)
  return _SP.BaseType.FQuat:new(cr * sp * sy - sr * cp * cy, -cr * sp * cy - sr * cp * sy, cr * cp * sy - sr * sp * cy, cr * cp * cy + sr * sp * sy)
end

local function NormalizeAxis(angle)
  angle = angle % 360
  if angle > 180 then
    angle = angle - 360
  end
  return angle
end

function LuaRotator.FromQuat(quat)
  local x, y, z, w = quat.x, quat.y, quat.z, quat.w
  local ysqr = y * y
  local singularityTest = z * x - w * y
  local yawY = 2 * (w * z + x * y)
  local yawX = 1 - 2 * (ysqr + z * z)
  local yaw = deg(atan(yawY, yawX))
  local pitch, roll
  if singularityTest < -0.4999995 then
    pitch = -90
    roll = NormalizeAxis(-yaw - 2 * deg(atan(x, w)))
  elseif singularityTest > 0.4999995 then
    pitch = 90
    roll = NormalizeAxis(yaw - 2 * deg(atan(x, w)))
  else
    pitch = deg(asin(max(-1, min(1, 2 * singularityTest))))
    roll = deg(atan(-2 * (w * x + y * z), 1 - 2 * (x * x + ysqr)))
  end
  return LuaRotator:new(pitch, yaw, roll)
end

return LuaRotator

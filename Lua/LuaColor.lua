local LuaColor = {}
LuaColor.__index = LuaColor
local floor, format = math.floor, string.format

function LuaColor:new(r, g, b, a)
  local obj = {
    r = r or 0,
    g = g or 0,
    b = b or 0,
    a = a or 255
  }
  setmetatable(obj, self)
  return obj
end

local _Red = setmetatable({
  r = 255,
  g = 0,
  b = 0,
  a = 255
}, LuaColor)
local _Green = setmetatable({
  r = 0,
  g = 255,
  b = 0,
  a = 255
}, LuaColor)
local _Blue = setmetatable({
  r = 0,
  g = 0,
  b = 255,
  a = 255
}, LuaColor)
local _White = setmetatable({
  r = 255,
  g = 255,
  b = 255,
  a = 255
}, LuaColor)
local _Black = setmetatable({
  r = 0,
  g = 0,
  b = 0,
  a = 255
}, LuaColor)
local _Yellow = setmetatable({
  r = 255,
  g = 255,
  b = 0,
  a = 255
}, LuaColor)
local _Cyan = setmetatable({
  r = 0,
  g = 255,
  b = 255,
  a = 255
}, LuaColor)
local _Magenta = setmetatable({
  r = 255,
  g = 0,
  b = 255,
  a = 255
}, LuaColor)

function LuaColor.Red()
  return _Red
end

function LuaColor.Green()
  return _Green
end

function LuaColor.Blue()
  return _Blue
end

function LuaColor.White()
  return _White
end

function LuaColor.Black()
  return _Black
end

function LuaColor.Yellow()
  return _Yellow
end

function LuaColor.Cyan()
  return _Cyan
end

function LuaColor.Magenta()
  return _Magenta
end

function LuaColor:__add(other)
  local r, g, b, a = self.r, self.g, self.b, self.a
  return LuaColor:new(r + other.r, g + other.g, b + other.b, a + other.a)
end

function LuaColor:__sub(other)
  local r, g, b, a = self.r, self.g, self.b, self.a
  return LuaColor:new(r - other.r, g - other.g, b - other.b, a - other.a)
end

function LuaColor:__tostring()
  return format("LuaColor(%d, %d, %d, %d)", self.r, self.g, self.b, self.a)
end

function LuaColor.FromLinearColor(linearColor)
  local lr, lg, lb, la = linearColor.r, linearColor.g, linearColor.b, linearColor.a
  return LuaColor:new(floor(lr * 255), floor(lg * 255), floor(lb * 255), floor(la * 255))
end

return LuaColor

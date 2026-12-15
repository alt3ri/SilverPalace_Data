local LuaLinearColor = {}
LuaLinearColor.__index = LuaLinearColor
local format = string.format

function LuaLinearColor:new(r, g, b, a)
  local obj = {
    r = r or 0,
    g = g or 0,
    b = b or 0,
    a = a or 1
  }
  setmetatable(obj, self)
  return obj
end

local _Red = setmetatable({
  r = 1,
  g = 0,
  b = 0,
  a = 1
}, LuaLinearColor)
local _Green = setmetatable({
  r = 0,
  g = 1,
  b = 0,
  a = 1
}, LuaLinearColor)
local _Blue = setmetatable({
  r = 0,
  g = 0,
  b = 1,
  a = 1
}, LuaLinearColor)
local _White = setmetatable({
  r = 1,
  g = 1,
  b = 1,
  a = 1
}, LuaLinearColor)
local _Black = setmetatable({
  r = 0,
  g = 0,
  b = 0,
  a = 1
}, LuaLinearColor)
local _Yellow = setmetatable({
  r = 1,
  g = 1,
  b = 0,
  a = 1
}, LuaLinearColor)
local _Cyan = setmetatable({
  r = 0,
  g = 1,
  b = 1,
  a = 1
}, LuaLinearColor)
local _Magenta = setmetatable({
  r = 1,
  g = 0,
  b = 1,
  a = 1
}, LuaLinearColor)

function LuaLinearColor.Red()
  return _Red
end

function LuaLinearColor.Green()
  return _Green
end

function LuaLinearColor.Blue()
  return _Blue
end

function LuaLinearColor.White()
  return _White
end

function LuaLinearColor.Black()
  return _Black
end

function LuaLinearColor.Yellow()
  return _Yellow
end

function LuaLinearColor.Cyan()
  return _Cyan
end

function LuaLinearColor.Magenta()
  return _Magenta
end

function LuaLinearColor:__add(other)
  local r, g, b, a = self.r, self.g, self.b, self.a
  return LuaLinearColor:new(r + other.r, g + other.g, b + other.b, a + other.a)
end

function LuaLinearColor:__sub(other)
  local r, g, b, a = self.r, self.g, self.b, self.a
  return LuaLinearColor:new(r - other.r, g - other.g, b - other.b, a - other.a)
end

function LuaLinearColor:__tostring()
  return format("LuaLinearColor(%f, %f, %f, %f)", self.r, self.g, self.b, self.a)
end

function LuaLinearColor.FromColor(color)
  local r, g, b, a = color.r, color.g, color.b, color.a
  return LuaLinearColor:new(r / 255, g / 255, b / 255, a / 255)
end

return LuaLinearColor

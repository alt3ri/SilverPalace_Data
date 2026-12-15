local LuaBox = {}
LuaBox.__index = LuaBox
local format, tostring, tonumber = string.format, tostring, _ENV.tonumber

function LuaBox:new(box)
  local obj = {
    Box = box or UE.FBox()
  }
  setmetatable(obj, self)
  return obj
end

local _Zero = setmetatable({
  Box = UE.FBox()
}, LuaBox)

function LuaBox.Zero()
  return _Zero
end

function LuaBox.InitFromString(split_array)
  if 7 == #split_array then
    local box = UE.FBox()
    box.Min = UE.FVector(tonumber(split_array[2]), tonumber(split_array[3]), tonumber(split_array[4]))
    box.Max = UE.FVector(tonumber(split_array[5]), tonumber(split_array[6]), tonumber(split_array[7]))
    return LuaBox:new(box)
  end
  return _Zero
end

function LuaBox:Contains(point)
  local Box = self.Box
  return point.x > Box.Min.x and point.x < Box.Max.x and point.y > Box.Min.y and point.y < Box.Max.y and point.z > Box.Min.z and point.z < Box.Max.z
end

function LuaBox:__tostring()
  local Box = self.Box
  return format("FBox(Min: %f, %f, %f Max: %f, %f, %f)", Box.Min.X, Box.Min.Y, Box.Min.Z, Box.Max.X, Box.Max.Y, Box.Max.Z)
end

return LuaBox

local clock = os.clock
local LuaQuat = _SP.BaseType.FQuat
local LuaVector = _SP.BaseType.FVector
local LuaVector2D = _SP.BaseType.FVector2D
local LuaVector4 = _SP.BaseType.FVector4
local LuaRotator = _SP.BaseType.FRotator
local LuaIntVector = _SP.BaseType.FIntVector
local LuaIntPoint = _SP.BaseType.FIntPoint
local LuaColor = _SP.BaseType.FColor
local AABB2D = _SP.BaseType.AABB2D
local AABB3D = _SP.BaseType.AABB3D
local v1 = LuaVector:new(1, 2, 3)
local v2 = LuaVector:new(4, 5, 6)
local v2d_1 = LuaVector2D:new(1, 2)
local v2d_2 = LuaVector2D:new(3, 4)
local v4_1 = LuaVector4:new(1, 2, 3, 4)
local v4_2 = LuaVector4:new(4, 3, 2, 1)
local r1 = LuaRotator:new(30, 45, 60)
local i1 = LuaIntVector:new(1, 2, 3)
local i2 = LuaIntVector:new(4, 5, 6)
local ip1 = LuaIntPoint:new(1, 2)
local ip2 = LuaIntPoint:new(3, 4)
local c1 = LuaColor:new(10, 20, 30, 40)
local c2 = LuaColor:new(5, 15, 25, 35)
local aabb2d = AABB2D:new(v2d_1, v2d_2)
local aabb3d = AABB3D:new(v1, v2)
local playerLoc = LuaVector:new(2, 2, 2)
local N = 100000

local function test(label, func)
  local t1 = clock()
  func()
  local t2 = clock()
  _SP.Logger.LogWithGFrameNumber("lt_BastTypeTest" .. label .. " : " .. t2 - t1 .. " sec")
end

test("LuaQuat:new", function()
  for i = 1, N do
    local q = LuaQuat:new(1, 2, 3, 4)
  end
end)
test("LuaQuat:normalize", function()
  local q = LuaQuat:new(1, 2, 3, 4)
  for i = 1, N do
    q:normalize()
  end
end)
test("LuaQuat:GetInverse", function()
  local q = LuaQuat:new(1, 2, 3, 4)
  for i = 1, N do
    local inv = q:GetInverse()
  end
end)
test("LuaQuat*LuaQuat", function()
  local q1 = LuaQuat:new(1, 2, 3, 4)
  local q2 = LuaQuat:new(5, 6, 7, 8)
  for i = 1, N do
    local q = q1 * q2
  end
end)
test("LuaVector:new", function()
  for i = 1, N do
    local v = LuaVector:new(1, 2, 3)
  end
end)
test("LuaVector:normalize", function()
  local v = LuaVector:new(1, 2, 3)
  for i = 1, N do
    v:normalize()
  end
end)
test("LuaVector:cross", function()
  for i = 1, N do
    local v = v1:cross(v2)
  end
end)
test("LuaVector:dot", function()
  for i = 1, N do
    local d = v1:dot(v2)
  end
end)
test("LuaVector2D:new", function()
  for i = 1, N do
    local v = LuaVector2D:new(1, 2)
  end
end)
test("LuaVector2D:normalize", function()
  local v = LuaVector2D:new(1, 2)
  for i = 1, N do
    v:normalize()
  end
end)
test("LuaVector2D:dot", function()
  for i = 1, N do
    local d = v2d_1:dot(v2d_2)
  end
end)
test("LuaVector4:new", function()
  for i = 1, N do
    local v = LuaVector4:new(1, 2, 3, 4)
  end
end)
test("LuaVector4:normalize", function()
  local v = LuaVector4:new(1, 2, 3, 4)
  for i = 1, N do
    v:normalize()
  end
end)
test("LuaVector4:dot", function()
  for i = 1, N do
    local d = v4_1:dot(v4_2)
  end
end)
test("LuaRotator:new", function()
  for i = 1, N do
    local r = LuaRotator:new(1, 2, 3)
  end
end)
test("LuaRotator:__add", function()
  for i = 1, N do
    local r = r1 + r1
  end
end)
test("LuaRotator:ToQuat", function()
  for i = 1, N do
    local q = r1:ToQuat()
  end
end)
test("LuaIntVector:new", function()
  for i = 1, N do
    local v = LuaIntVector:new(1, 2, 3)
  end
end)
test("LuaIntVector:dot", function()
  for i = 1, N do
    local d = i1:dot(i2)
  end
end)
test("LuaIntPoint:new", function()
  for i = 1, N do
    local p = LuaIntPoint:new(1, 2)
  end
end)
test("LuaIntPoint:dot", function()
  for i = 1, N do
    local d = ip1:dot(ip2)
  end
end)
test("LuaColor:new", function()
  for i = 1, N do
    local c = LuaColor:new(1, 2, 3, 4)
  end
end)
test("LuaColor:__add", function()
  for i = 1, N do
    local c = c1 + c2
  end
end)
test("AABB2D:new", function()
  for i = 1, N do
    local a = AABB2D:new(v2d_1, v2d_2)
  end
end)
test("AABB2D:Contains", function()
  for i = 1, N do
    local b = aabb2d:Contains(v2d_1)
  end
end)
test("AABB3D:new", function()
  for i = 1, N do
    local a = AABB3D:new(v1, v2)
  end
end)
test("AABB3D:Contains", function()
  for i = 1, N do
    local b = aabb3d:Contains(v1)
  end
end)

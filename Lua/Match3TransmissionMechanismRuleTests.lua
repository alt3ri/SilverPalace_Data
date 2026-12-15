local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3RouteGraph = require(Match3ModulePath .. "Core/Match3RouteGraph")
local Match3RouteMotionResolver = require(Match3ModulePath .. "Core/Match3RouteMotionResolver")

local function MakeBoard(bLoop)
  local Board = Match3Harness.Board(1, 4, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(3)
    },
    {
      content = Match3Harness.Animal(4)
    }
  })
  Board.level.routes = {
    {
      id = "Belt",
      kind = "Transmission",
      bLoop = bLoop,
      carryPolicy = "ContentsWithFollowingCovers",
      nodes = {
        {r = 1, c = 1},
        {r = 1, c = 2},
        {r = 1, c = 3},
        {r = 1, c = 4}
      }
    }
  }
  return Board
end

local function Match3TransmissionMechanismRuleTests(Catalog)
  local Board = MakeBoard(true)
  Match3RouteGraph.Check(Board.level, Catalog)
  local Ids, RandomBefore = {}, Match3Util.Encode(Board.rng)
  for _, Cell in ipairs(Board.cells) do
    Ids[#Ids + 1] = Cell.content.id
  end
  local Runtime = {}
  if 4 ~= Match3RouteMotionResolver.Advance(Board, Catalog, {routeId = "Belt"}, Runtime) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Board.cells[1].content.id ~= Ids[4] or Board.cells[2].content.id ~= Ids[1] then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= Match3RouteMotionResolver.Advance(Board, Catalog, {routeId = "Belt"}, Runtime) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Board.rng), RandomBefore)
  local Blocked = MakeBoard(false)
  local Before = Match3Util.Encode(Blocked)
  if 0 ~= Match3RouteMotionResolver.Advance(Blocked, Catalog, {routeId = "Belt"}, {}) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(Blocked), Before)
  Blocked.cells[4].content = nil
  if 3 ~= Match3RouteMotionResolver.Advance(Blocked, Catalog, {routeId = "Belt"}, {}) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Blocked.cells[1].content or 3 ~= Blocked.cells[4].content.color then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Covered = MakeBoard(true)
  Covered.cells[1].cover = require(Match3ModulePath .. "Core/Match3BoardModel").Entity(Covered, {
    type = "GreyCuteBall"
  })
  local CoverId = Covered.cells[1].cover.id
  if 4 ~= Match3RouteMotionResolver.Advance(Covered, Catalog, {routeId = "Belt"}, {}) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Covered.cells[1].cover or Covered.cells[2].cover.id ~= CoverId then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Stationary = MakeBoard(true)
  Stationary.level.routes[1].carryPolicy = "MovableContents"
  Stationary.cells[1].cover = {
    type = "Cage",
    id = 99,
    hp = 1
  }
  if 0 ~= Match3RouteMotionResolver.Advance(Stationary, Catalog, {routeId = "Belt"}, {}) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 99 ~= Stationary.cells[1].cover.id then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RopeBoard = MakeBoard(true)
  RopeBoard.level.ropes = {
    ["1,1:1,2"] = true
  }
  if 0 ~= Match3RouteMotionResolver.Advance(RopeBoard, Catalog, {routeId = "Belt"}, {}) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local InvalidCases = {
    function(Level)
      Level.routes[1].carryPolicy = nil
    end,
    function(Level)
      Level.routes[1].nodes[2].r = 0
    end,
    function(Level)
      Level.routes[1].nodes[3] = {r = 1, c = 1}
    end,
    function(Level)
      Level.routes[2] = Match3Util.Copy(Level.routes[1])
    end,
    function(Level)
      Level.routes[1].nodes[2].bogus = true
    end,
    function(Level)
      Level.routes[1].modes = {}
    end,
    function(Level)
      Level.cells[2].hole = true
    end,
    function(Level)
      Level.routes[1].nodes[2] = {r = 1, c = 4}
    end,
    function(Level)
      Level.routes[1].bLoop = nil
    end,
    function(Level)
      Level.routes[1].kind = "Portal"
    end
  }
  for _, Mutate in ipairs(InvalidCases) do
    local Level = Match3Util.Copy(MakeBoard(true).level)
    Mutate(Level)
    if Match3Failure.Try(Match3RouteGraph.Check, Level, Catalog) then
      return Match3Failure.Reject("\233\157\158\230\179\149\231\186\191\232\183\175\229\191\133\233\161\187\230\152\142\231\161\174\230\139\146\231\187\157")
    end
  end
  if Match3Failure.Try(Match3RouteMotionResolver.Advance, Board, Catalog, {routeId = "missing"}, {}) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Requests = Catalog.Get("Mechanisms", "Transmission").Turn({}, Board.level)
  if 1 ~= #Requests or Requests[1].routeId ~= "Belt" then
    return Match3Failure.Reject("Tests/Mechanisms/Match3TransmissionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3TransmissionMechanismRuleTests

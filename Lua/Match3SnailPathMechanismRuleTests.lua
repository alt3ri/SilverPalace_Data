local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3RouteQueueResolver = require(Match3ModulePath .. "Core/Match3RouteQueueResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")

local function Match3SnailPathMechanismRuleTests(Catalog)
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SnailDemoLevel"))
  for _, Blocker in ipairs({
    {
      slot = "content",
      spec = {type = "Snow", hp = 1}
    },
    {
      slot = "cover",
      spec = {type = "Cage", hp = 1}
    },
    {
      slot = "cover",
      spec = {
        type = "SingleTurnTile",
        state = 1,
        countDownVal = 3,
        turnEnabled = false
      }
    }
  }) do
    local Board = Match3BoardModel.New(Level)
    Board.routeStates["Snail.A"].nodes[2].lit = true
    Board.cells[22][Blocker.slot] = Match3BoardModel.Entity(Board, Blocker.spec)
    if Match3RouteQueueResolver.CanSettle(Board, Catalog) then
      return Match3Failure.Reject("\229\155\186\229\174\154\229\134\133\229\174\185/\233\148\129\229\174\154\232\166\134\231\155\150\229\191\133\233\161\187\230\140\161\228\189\143")
    end
  end
  local Open = Match3BoardModel.New(Level)
  Open.routeStates["Snail.A"].nodes[2].lit = true
  Open.cells[22].cover = Match3BoardModel.Entity(Open, {
    type = "SingleTurnTile",
    state = 0,
    countDownVal = 3,
    turnEnabled = false
  })
  if not Match3RouteQueueResolver.CanSettle(Open, Catalog) then
    return Match3Failure.Reject("\229\188\128\230\148\190\231\191\187\230\157\191\229\186\148\229\133\129\232\174\184")
  end
  Match3RouteQueueResolver.Settle(Open, Catalog)
  if Open.cells[22].content.type ~= "Snail" or 0 ~= Open.cells[22].cover.state then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SnailPathMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RopeLevel = Match3Util.Copy(Level)
  RopeLevel.ropes = {
    [Match3BoardModel.Edge(5, 1, 5, 2)] = true
  }
  local Roped = Match3BoardModel.New(RopeLevel)
  Roped.routeStates["Snail.A"].nodes[2].lit = true
  if Match3RouteQueueResolver.CanSettle(Roped, Catalog) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SnailPathMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local QueueLevel = Match3Util.Copy(Level)
  QueueLevel.routes[1].producer = nil
  QueueLevel.cells[21].content = {
    type = "Snail",
    routeId = "Snail.A",
    nodeIndex = 1
  }
  QueueLevel.cells[22].content = {
    type = "Snail",
    routeId = "Snail.A",
    nodeIndex = 2
  }
  QueueLevel.routes[1].initialLights = {2}
  if not Match3LevelValidator.Check(QueueLevel, Catalog) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SnailPathMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Queue = Match3BoardModel.New(QueueLevel)
  if Match3RouteQueueResolver.CanSettle(Queue, Catalog) then
    return Match3Failure.Reject("\229\144\142\232\189\166\228\184\141\232\131\189\231\169\191\232\191\135\231\188\186\229\133\137\231\154\132\229\137\141\232\189\166")
  end
  Queue.routeStates["Snail.A"].nodes[3].lit = true
  Match3RouteQueueResolver.Settle(Queue, Catalog)
  if 2 ~= Queue.cells[22].content.nodeIndex or 3 ~= Queue.cells[23].content.nodeIndex then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SnailPathMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Queue.routeStates["Snail.A"].nodes[4].lit = true
  Match3RouteQueueResolver.Settle(Queue, Catalog)
  if 1 ~= Queue.goals[1].progress or Queue.cells[22].content.type ~= "Snail" then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SnailPathMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local LoopLevel = Match3Util.Copy(Level)
  LoopLevel.routes[1].producer = nil
  LoopLevel.routes[1].nodes = {
    {r = 5, c = 1},
    {r = 5, c = 2},
    {r = 4, c = 2},
    {r = 4, c = 1}
  }
  LoopLevel.routes[1].bLoop, LoopLevel.routes[1].collectorIndex = true, 2
  LoopLevel.routes[1].initialLights = {1, 2}
  LoopLevel.cells[16].content = {
    type = "Snail",
    routeId = "Snail.A",
    nodeIndex = 4
  }
  if not Match3LevelValidator.Check(LoopLevel, Catalog) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SnailPathMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Loop = Match3BoardModel.New(LoopLevel)
  Match3RouteQueueResolver.Settle(Loop, Catalog)
  if 1 ~= Loop.goals[1].progress or not not Loop.cells[22].content then
    return Match3Failure.Reject("Tests/Mechanisms/Match3SnailPathMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Mutation in ipairs({
    function(Value)
      Value.routes[1].movementPolicy = "Unknown"
    end,
    function(Value)
      Value.routes[1].initialLights = {
        [2] = 1
      }
    end,
    function(Value)
      Value.routes[1].initialLights = {2, 2}
    end,
    function(Value)
      Value.routes[1].collectorIndex = 2
    end,
    function(Value)
      Value.routes[1].bLoop = true
    end,
    function(Value)
      Value.routes[1].nodes[2] = {r = 2, c = 2}
    end
  }) do
    local Invalid = Match3Util.Copy(Level)
    Mutation(Invalid)
    if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
      return Match3Failure.Reject("Tests/Mechanisms/Match3SnailPathMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3SnailPathMechanismRuleTests

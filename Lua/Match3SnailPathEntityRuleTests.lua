local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3RouteQueueResolver = require(Match3ModulePath .. "Core/Match3RouteQueueResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")

local function Match3SnailPathEntityRuleTests(Catalog)
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SnailSharedQueueDemoLevel"))
  Level.cells[13].ground = {type = "Ice", hp = 2}
  if not Match3LevelValidator.Check(Level, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3SnailPathEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Board = Match3BoardModel.New(Level)
  local PathA, PathB = Board.routeStates.A.nodes[2], Board.routeStates.B.nodes[2]
  if PathA.id == PathB.id or 2 ~= PathA.laneCount or 1 ~= PathA.laneIndex or 2 ~= PathB.laneIndex then
    return Match3Failure.Reject("Tests/Entities/Match3SnailPathEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Hit(Board, Catalog, function(Context)
    local Effects = {
      {
        kind = "transform",
        r = 3,
        c = 3,
        special = "LineH"
      }
    }
    return Effects
  end)
  if PathA.lit or not not PathB.lit then
    return Match3Failure.Reject("\229\143\170\230\156\137\231\156\159\229\174\158\231\167\187\233\153\164\231\130\185\228\186\174\239\188\140\231\148\159\230\136\144\231\137\185\230\174\138\230\163\139\229\173\144\228\184\141\231\173\137\229\144\140\230\182\136\233\153\164")
  end
  Board.cells[13].content.special = nil
  Match3Harness.Hit(Board, Catalog, function(Context)
    return Context:Attack({
      Context:Get(3, 3)
    }, "item")
  end)
  if not (PathA.lit and PathB.lit) or 1 ~= Board.cells[13].ground.hp then
    return Match3Failure.Reject("Tests/Entities/Match3SnailPathEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local AId, BId = Board.cells[12].content.id, Board.cells[8].content.id
  Match3RouteQueueResolver.Settle(Board, Catalog)
  if Board.cells[13].content.id ~= AId or Board.cells[8].content.id ~= BId then
    return Match3Failure.Reject("Tests/Entities/Match3SnailPathEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if PathA.lit or not PathB.lit then
    return Match3Failure.Reject("\229\133\177\228\186\171\229\141\160\231\148\168\229\148\175\228\184\128\239\188\140\228\189\134\230\156\170\232\131\189\232\191\155\229\133\165\231\154\132\232\183\175\231\186\191\228\191\157\231\149\153\232\135\170\229\183\177\231\154\132\229\133\137")
  end
  Board.routeStates.A.nodes[3].lit = true
  Match3RouteQueueResolver.Settle(Board, Catalog)
  if Board.cells[13].content.id ~= BId or PathB.lit or 1 ~= Board.goals[1].progress then
    return Match3Failure.Reject("Tests/Entities/Match3SnailPathEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Board.routeStates.B.nodes[3].lit = true
  Match3RouteQueueResolver.Settle(Board, Catalog)
  if 2 ~= Board.goals[1].progress or Board.score ~= 220 or not Match3BoardModel.Check(Board, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3SnailPathEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Mutation in ipairs({
    function(Value)
      Value.routeStates.A.nodes[2].lit = 1
    end,
    function(Value)
      Value.routeStates.A.nodes[2].laneIndex = 2
    end,
    function(Value)
      Value.routeStates.A.nodes[2].id = Value.routeStates.B.nodes[2].id
    end,
    function(Value)
      Value.routeStates.A.nodes.extra = Value.routeStates.A.nodes[2]
    end
  }) do
    local Broken = Match3Util.Copy(Board)
    Mutation(Broken)
    if Match3Failure.Try(Match3BoardModel.Check, Broken, Catalog) then
      return Match3Failure.Reject("\232\191\144\232\161\140\232\183\175\229\190\132\232\133\144\229\157\143\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
end

return Match3SnailPathEntityRuleTests

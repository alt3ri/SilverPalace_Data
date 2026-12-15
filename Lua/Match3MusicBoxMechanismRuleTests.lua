local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3RouteGraph = require(Match3ModulePath .. "Core/Match3RouteGraph")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")

local function Match3MusicBoxMechanismRuleTests(Catalog)
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3MusicBoxDemoLevel"))
  Level.routes[2] = {
    id = "Music.B",
    kind = "MusicBox",
    bLoop = false,
    retractPolicy = "OneSegmentPerAttackV1",
    nodes = {
      {r = 1, c = 1}
    }
  }
  Level.cells[1].content = {
    type = "MusicBox",
    routeId = "Music.B",
    nodeIndex = 1
  }
  if not Match3LevelValidator.Check(Level, Catalog) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3MusicBoxMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Index = Match3RouteGraph.BuildIndex(Level, Catalog)
  if Index.routes["Music.B"].retractPolicy ~= "OneSegmentPerAttackV1" then
    return Match3Failure.Reject("Tests/Mechanisms/Match3MusicBoxMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Index.routes["Music.B"].nodes[1].r = 2
  if 1 ~= Level.routes[2].nodes[1].r then
    return Match3Failure.Reject("\231\180\162\229\188\149\228\184\141\229\190\151\228\191\174\230\148\185\229\133\179\229\141\161")
  end
  local Board = Match3BoardModel.New(Level)
  Match3Harness.Hit(Board, Catalog, function(Context)
    return Context:Attack({
      Context:Get(1, 1),
      Context:Get(3, 2)
    }, "item")
  end)
  if Board.cells[1].content or Board.cells[19].content or 1 ~= Board.goals[1].progress then
    return Match3Failure.Reject("Tests/Mechanisms/Match3MusicBoxMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Level.routes[1].bLoop = true
  if not Match3LevelValidator.Check(Level, Catalog) then
    return Match3Failure.Reject("Tests/Mechanisms/Match3MusicBoxMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Loop = Match3BoardModel.New(Level)
  Match3Harness.Hit(Loop, Catalog, function(Context)
    return Context:Attack({
      Context:Get(3, 2)
    }, "item")
  end)
  if Loop.cells[19].content or not Loop.cells[12].content then
    return Match3Failure.Reject("\233\151\173\229\144\136\229\163\176\230\152\142\228\184\141\229\175\188\232\135\180\233\166\150\229\176\190\232\189\174\232\189\172\230\136\150\230\141\162\231\155\146\232\186\171\228\187\189")
  end
  local Overlap = Match3Util.Copy(Level)
  Overlap.routes[2].nodes[1] = {r = 3, c = 2}
  if Match3Failure.Try(Match3LevelValidator.Check, Overlap, Catalog) then
    return Match3Failure.Reject("\229\144\140\231\177\187\231\186\184\229\184\166\228\184\141\229\133\129\232\174\184\229\133\177\228\186\171\229\141\160\230\160\188")
  end
end

return Match3MusicBoxMechanismRuleTests

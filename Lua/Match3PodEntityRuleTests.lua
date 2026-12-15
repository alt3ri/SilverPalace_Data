local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3PodEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = {type = "Pod"}
    }
  })
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "special")
  end)
  if not Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3PodEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.score, 0)
  Board.level.collectors = {
    ["1,1"] = {"Pod"}
  }
  require(Match3ModulePath .. "Core/Match3GravityResolver").Resolve(Board, Catalog, Match3Harness.Context(Board, Catalog))
  if Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3PodEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.score, 100)
end

return Match3PodEntityRuleTests

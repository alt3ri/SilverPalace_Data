local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3AnimalEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = Match3Harness.Animal(2)
    }
  })
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "adjacent")
  end)
  if not Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3AnimalEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return RuleContext:Attack({
      RuleContext:Get(1, 1)
    }, "special")
  end)
  if Board.cells[1].content then
    return Match3Failure.Reject("Tests/Entities/Match3AnimalEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Board.score, 10)
end

return Match3AnimalEntityRuleTests

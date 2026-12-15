local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3CoinEntityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {type = "Coin"}
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  Match3Harness.Hit(Board, Catalog, function(RuleContext)
    return Catalog.Get("Abilities", "Line").Build(RuleContext, 1, 1, true, true)
  end)
  if Board.cells[2].content then
    return Match3Failure.Reject("Tests/Entities/Match3CoinEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Board.cells[3].content then
    return Match3Failure.Reject("Tests/Entities/Match3CoinEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Catalog.Get("Entities", "Coin").matchable, nil)
end

return Match3CoinEntityRuleTests

local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3LineAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 4, {
    {
      content = Match3Harness.Animal(1)
    },
    {hole = true},
    {
      content = {type = "Coin"}
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Rule = Catalog.Get("Abilities", "Line")
  Match3Harness.Eq(#Rule.Build(RuleContext, 1, 1, true, true), 3)
  Match3Harness.Eq(#Rule.Build(RuleContext, 1, 1, true, false), 4)
end

return Match3LineAbilityRuleTests

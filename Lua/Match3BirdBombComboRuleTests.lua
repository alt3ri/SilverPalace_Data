local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3BirdBombComboRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 4, {
    {
      content = Match3Harness.Animal(1, "Bird")
    },
    {
      content = Match3Harness.Animal(2, "Bomb")
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = Match3Harness.Animal(3)
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Effects = Catalog.Get("Combos", "BirdBomb").Build(RuleContext, RuleContext:Get(1, 1), RuleContext:Get(1, 2))
  Match3Harness.Eq(#Effects, 1)
  Match3Harness.Eq(Effects[1].c, 3)
  Match3Harness.Eq(Effects[1].special, "Bomb")
  Match3Harness.Eq(Effects[1].activate, true)
end

return Match3BirdBombComboRuleTests

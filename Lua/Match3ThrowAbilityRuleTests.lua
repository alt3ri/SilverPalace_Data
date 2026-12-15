local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ThrowAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(6)
    },
    {
      content = Match3Harness.Animal(2, "LineH")
    }
  })
  local Effects = Catalog.Get("Abilities", "Throw").Build(Match3Harness.Context(Board, Catalog), 3, 6)
  Match3Harness.Eq(#Effects, 1)
  Match3Harness.Eq(Effects[1].color, 6)
  Match3Harness.Eq(Board.cells[1].content.color, 1)
end

return Match3ThrowAbilityRuleTests

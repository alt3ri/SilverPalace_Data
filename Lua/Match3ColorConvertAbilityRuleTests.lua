local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ColorConvertAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(1, "Bomb")
    },
    {
      content = Match3Harness.Animal(1),
      cover = {type = "Cage", hp = 1}
    }
  })
  local Effects = Catalog.Get("Abilities", "ColorConvert").Build(Match3Harness.Context(Board, Catalog), 1, "LineH", true)
  Match3Harness.Eq(#Effects, 1)
  Match3Harness.Eq(Effects[1].c, 1)
  Match3Harness.Eq(Effects[1].activate, true)
  Match3Harness.Eq(Board.cells[1].content.special, nil)
end

return Match3ColorConvertAbilityRuleTests

local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3LineStopTraitRuleTests(Catalog)
  local Definition = Catalog.Get("Traits", "LineStop")
  Match3Harness.Eq(Definition.Query("lineStop"), true)
  Match3Harness.Eq(Definition.Query("movable"), nil)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = {type = "Coin"}
    }
  })
  Match3Harness.Eq(Match3Harness.Context(Board, Catalog):Query(1, 1, "lineStop"), true)
end

return Match3LineStopTraitRuleTests

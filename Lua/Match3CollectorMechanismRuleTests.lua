local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3CollectorMechanismRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = {type = "Pod"}
    }
  })
  local Rule = Catalog.Get("Mechanisms", "Collector")
  Match3Harness.Eq(Rule.Accepts(Board.level, Board.cells[1], Board.cells[1].content), false)
  Board.level.collectors = {
    ["1,1"] = {"Pod"}
  }
  Match3Harness.Eq(Rule.Accepts(Board.level, Board.cells[1], Board.cells[1].content), true)
end

return Match3CollectorMechanismRuleTests

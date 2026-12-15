local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ForceSwapItemRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    },
    {
      content = {type = "Pod"}
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Rule = Catalog.Get("Items", "ForceSwap")
  Match3Harness.Hit(Board, Catalog, function()
    return Rule.Build(RuleContext, {
      r = 1,
      c = 1,
      tr = 1,
      tc = 2
    })
  end)
  Match3Harness.Eq(Board.cells[1].content.color, 2)
  Match3Harness.Eq(Board.cells[2].content.color, 1)
  Match3Harness.Eq(Match3Failure.Try(Rule.Build, RuleContext, {
    r = 1,
    c = 2,
    tr = 1,
    tc = 3
  }), false)
end

return Match3ForceSwapItemRuleTests

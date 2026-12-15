local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3WandItemRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 2, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2, "Bomb")
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local Rule = Catalog.Get("Items", "Wand")
  Match3Harness.Hit(Board, Catalog, function()
    return Rule.Build(RuleContext, {
      r = 1,
      c = 1,
      direction = "LineV"
    })
  end)
  Match3Harness.Eq(Board.cells[1].content.special, "LineV")
  Match3Harness.Eq(Board.score, 0)
  if not Board.cells[1].content then
    return Match3Failure.Reject("Tests/Items/Match3WandItemRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Failure.Try(Rule.Build, RuleContext, {
    r = 1,
    c = 2,
    direction = "LineH"
  }), false)
end

return Match3WandItemRuleTests

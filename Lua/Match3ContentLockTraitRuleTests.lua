local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ContentLockTraitRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = Match3Harness.Animal(1),
      cover = {type = "Cage", hp = 1}
    }
  })
  local RuleContext = Match3Harness.Context(Board, Catalog)
  Match3Harness.Eq(RuleContext:Query(1, 1, "movable"), false)
  Match3Harness.Eq(RuleContext:Query(1, 1, "matchable"), true)
end

return Match3ContentLockTraitRuleTests

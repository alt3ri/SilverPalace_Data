local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")

local function Match3ThrowRestrictionMechanismRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 2, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2)
    }
  })
  Board.level.restrictions = {
    ["1,1"] = {specialConvertible = false, throwTarget = false}
  }
  local RuleContext = Match3Harness.Context(Board, Catalog)
  Match3Harness.Eq(RuleContext:Query(1, 1, "matchable"), true)
  Match3Harness.Eq(RuleContext:Query(1, 1, "specialConvertible"), false)
  Match3Harness.Eq(Match3Failure.Try(Catalog.Get("Items", "Wand").Build, RuleContext, {
    r = 1,
    c = 1,
    direction = "LineH"
  }), false)
  local Requests = Catalog.Get("Abilities", "Throw").Build(RuleContext, 5, 6)
  Match3Harness.Eq(#Requests, 1)
  Match3Harness.Eq(Requests[1].c, 2)
end

return Match3ThrowRestrictionMechanismRuleTests

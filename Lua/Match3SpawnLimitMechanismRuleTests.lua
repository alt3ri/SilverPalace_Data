local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3SpawnLimitMechanismRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 1, {
    {
      content = {type = "Pod"}
    }
  })
  local Rule = Catalog.Get("Mechanisms", "SpawnLimit")
  local RuleContext = Match3Harness.Context(Board, Catalog)
  Match3Harness.Eq(Rule.Allows(RuleContext, {
    entity = {type = "Pod"},
    aliveMax = 1
  }, 0), false)
  Match3Harness.Eq(Rule.Allows(RuleContext, {
    entity = {type = "Pod"},
    totalMax = 2
  }, 2), false)
  Match3Harness.Eq(Rule.Allows(RuleContext, {
    entity = {type = "Pod"},
    totalMax = 2
  }, 1), true)
end

return Match3SpawnLimitMechanismRuleTests

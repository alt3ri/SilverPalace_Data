local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3AreaAbilityRuleTests(Catalog)
  local Board = Match3Harness.Board(3, 3)
  local RuleContext = Match3Harness.Context(Board, Catalog)
  Match3Harness.Eq(#Catalog.Get("Abilities", "Area").Build(RuleContext, 2, 2, 1), 9)
  Match3Harness.Eq(#Catalog.Get("Abilities", "Area").Build(RuleContext, 1, 1, 1), 4)
end

return Match3AreaAbilityRuleTests

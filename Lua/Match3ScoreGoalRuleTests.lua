local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3ScoreGoalRuleTests(Catalog)
  local Definition = Catalog.Get("Goals", "Score")
  local Goal = {kind = "Score"}
  Match3Harness.Eq(Definition.Count(Goal, {kind = "score", amount = 100}), 100)
  Match3Harness.Eq(Definition.Count(Goal, {kind = "unrelated", type = "Unknown"}), 0)
end

return Match3ScoreGoalRuleTests

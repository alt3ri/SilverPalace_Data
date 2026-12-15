local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3EntityClearGoalRuleTests(Catalog)
  local Definition = Catalog.Get("Goals", "EntityClear")
  local Goal = {
    kind = "EntityClear",
    type = "Snow"
  }
  Match3Harness.Eq(Definition.Count(Goal, {kind = "removed", type = "Snow"}), 1)
  Match3Harness.Eq(Definition.Count(Goal, {kind = "unrelated", type = "Unknown"}), 0)
end

return Match3EntityClearGoalRuleTests

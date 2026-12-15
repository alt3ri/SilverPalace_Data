local Match3Harness = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Tests/Match3Harness")

local function Match3RescueGoalRuleTests(Catalog)
  local Rule = Catalog.Get("Goals", "Rescue")
  local Goal = {
    kind = "Rescue",
    type = "SeaPenguin",
    count = 3
  }
  Match3Harness.Eq(Rule.Count(Goal, {kind = "rescued", type = "SeaPenguin"}), 1)
  for _, Event in ipairs({
    {kind = "rescued", type = "Body"},
    {kind = "rescued", type = "SeaBear"},
    {kind = "removed", type = "SeaPenguin"},
    {kind = "collected", type = "SeaPenguin"},
    {
      kind = "damaged",
      type = "Ice",
      amount = 1
    }
  }) do
    Match3Harness.Eq(Rule.Count(Goal, Event), 0)
  end
end

return Match3RescueGoalRuleTests

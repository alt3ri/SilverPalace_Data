local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")

local function Match3DigDepthGoalRuleTests(Catalog)
  local Rule = Catalog.Get("Goals", "DigDepth")
  local Goal = {kind = "DigDepth", count = 8}
  if 4 ~= Rule.Count(Goal, {
    kind = "digAdvanced",
    amount = 4
  }) then
    return Match3Failure.Reject("Tests/Goals/Match3DigDepthGoalRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Kind in ipairs({
    "removed",
    "damaged",
    "camera",
    "collected",
    "score"
  }) do
    if 0 ~= Rule.Count(Goal, {
      kind = Kind,
      type = "DigCloud",
      amount = 3
    }) then
      return Match3Failure.Reject("Tests/Goals/Match3DigDepthGoalRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Failure.Try(Rule.Validate, Goal, {rows = 17}) then
    return Match3Failure.Reject("Tests/Goals/Match3DigDepthGoalRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Rule.Validate, Goal, {
    rows = 10,
    digMode = {}
  }) then
    return Match3Failure.Reject("Tests/Goals/Match3DigDepthGoalRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Rule.Validate(Goal, {
    rows = 17,
    digMode = {}
  })
end

return Match3DigDepthGoalRuleTests

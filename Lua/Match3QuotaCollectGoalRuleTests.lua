local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")

local function Match3QuotaCollectGoalRuleTests(Catalog)
  local Rule = Catalog.Get("Goals", "QuotaCollect")
  local Goal = {
    kind = "QuotaCollect",
    quotaId = "Dog",
    count = 3
  }
  local Level = {
    collectionQuotas = {
      Dog = {count = 3}
    }
  }
  Rule.Validate(Goal, Level)
  if 1 ~= Rule.Count(Goal, {
    kind = "quotaCollected",
    quotaId = "Dog",
    amount = 1
  }) then
    return Match3Failure.Reject("Tests/Goals/Match3QuotaCollectGoalRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Event in ipairs({
    {
      kind = "damaged",
      type = "Cupboard",
      amount = 1
    },
    {kind = "removed", type = "Cupboard"},
    {
      kind = "quotaCollected",
      quotaId = "Other",
      amount = 1
    }
  }) do
    if 0 ~= Rule.Count(Goal, Event) then
      return Match3Failure.Reject("Tests/Goals/Match3QuotaCollectGoalRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Failure.Try(Rule.Validate, Goal, {}) then
    return Match3Failure.Reject("Tests/Goals/Match3QuotaCollectGoalRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Rule.Validate, {quotaId = "Dog", count = 4}, Level) then
    return Match3Failure.Reject("Tests/Goals/Match3QuotaCollectGoalRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Rule.Validate, {
    quotaId = "Dog",
    count = 1,
    type = "Cupboard"
  }, Level) then
    return Match3Failure.Reject("Tests/Goals/Match3QuotaCollectGoalRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3QuotaCollectGoalRuleTests

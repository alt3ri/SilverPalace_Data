local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3GoalRuleTemplate = {}

function Match3GoalRuleTemplate.Count(Goal, Event)
  return Event.kind == "removed" and Event.type == Goal.type and 1 or 0
end

return Match3Failure.Expose(Match3GoalRuleTemplate)

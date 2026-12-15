local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3EntityClearGoalRule = {requiresType = true}

function Match3EntityClearGoalRule.Count(Goal, Event)
  if Event.type ~= Goal.type then
    return 0
  end
  if Event.kind == "credited" then
    return Event.amount
  end
  return Event.kind == "removed" and 1 or 0
end

return Match3Failure.Expose(Match3EntityClearGoalRule)

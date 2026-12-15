local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LayerClearGoalRule = {requiresType = true}

function Match3LayerClearGoalRule.Count(Goal, Event)
  return Event.kind == "damaged" and Event.type == Goal.type and Event.amount or 0
end

return Match3Failure.Expose(Match3LayerClearGoalRule)

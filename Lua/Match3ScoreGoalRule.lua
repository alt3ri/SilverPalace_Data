local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ScoreGoalRule = {}

function Match3ScoreGoalRule.Count(Goal, Event)
  return Event.kind == "score" and Event.amount or 0
end

return Match3Failure.Expose(Match3ScoreGoalRule)

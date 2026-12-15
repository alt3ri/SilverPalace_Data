local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AnimalCollectGoalRule = {
  configFields = {color = true}
}

function Match3AnimalCollectGoalRule.Count(Goal, Event)
  return Event.kind == "removed" and Event.type == "Animal" and (not Goal.color or Goal.color == Event.color) and 1 or 0
end

return Match3Failure.Expose(Match3AnimalCollectGoalRule)

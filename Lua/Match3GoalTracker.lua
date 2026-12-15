local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3GoalTracker = {}
local Match3ResolveTrace = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3ResolveTrace")

function Match3GoalTracker.Emit(Board, Catalog, Event, SourceState)
  Event.order = #Board.events + 1
  Event.phase = Board.phase
  Board.events[#Board.events + 1] = Event
  for GoalIndex, Goal in ipairs(Board.goals) do
    local Delta = Catalog.Get("Goals", Goal.definition.kind).Count(Goal.definition, Event)
    local PreviousProgress = Goal.progress
    Goal.progress = PreviousProgress + Delta
    if 0 ~= Delta then
      Match3ResolveTrace.RecordGoalProgress(Board, GoalIndex, Event, PreviousProgress, Goal.progress, SourceState)
    end
  end
  if Board.routeStates and Event.kind == "removed" and Event.type and Catalog.Get("Entities", Event.type).routeLightSource then
    require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3RouteQueueResolver").LightCell(Board, Catalog, Event)
  end
end

function Match3GoalTracker.AddScore(Board, Catalog, Amount)
  Board.score = Board.score + Amount
  Match3GoalTracker.Emit(Board, Catalog, {kind = "score", amount = Amount})
end

function Match3GoalTracker.Complete(Board)
  for _, Goal in ipairs(Board.goals) do
    if Goal.progress < Goal.definition.count then
      return false
    end
  end
  return true
end

return Match3Failure.Expose(Match3GoalTracker)

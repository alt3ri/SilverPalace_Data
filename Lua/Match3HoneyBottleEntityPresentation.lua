local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3HoneyBottleEntityPresentation = {
  StyleId = "Obstacle.HoneyBottle"
}
Match3HoneyBottleEntityPresentation.bSupportsActionFlights = true

function Match3HoneyBottleEntityPresentation.GetStyle(Config, Entity)
  local ValidatedReturnValue = Config.ObstacleStyles[Match3HoneyBottleEntityPresentation.StyleId]
  if not ValidatedReturnValue then
    return Match3Failure.Reject("Presentation/Entities/Match3HoneyBottleEntityPresentation.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  return ValidatedReturnValue
end

return Match3Failure.Expose(Match3HoneyBottleEntityPresentation)

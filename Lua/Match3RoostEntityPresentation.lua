local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3RoostEntityPresentation = {}
Match3RoostEntityPresentation.bSupportsActionFlights = true

function Match3RoostEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.Roost"]
end

return Match3Failure.Expose(Match3RoostEntityPresentation)

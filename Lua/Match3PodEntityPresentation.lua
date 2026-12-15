local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3PodEntityPresentation = {}

function Match3PodEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.Pod"]
end

return Match3Failure.Expose(Match3PodEntityPresentation)

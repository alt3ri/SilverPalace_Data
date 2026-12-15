local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3HoneyEntityPresentation = {}

function Match3HoneyEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.Honey"]
end

return Match3Failure.Expose(Match3HoneyEntityPresentation)

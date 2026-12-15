local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3GemCloudEntityPresentation = {}

function Match3GemCloudEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.GemCloud"]
end

return Match3Failure.Expose(Match3GemCloudEntityPresentation)

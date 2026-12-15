local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3DigCloudEntityPresentation = {}

function Match3DigCloudEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.DigCloud"]
end

return Match3Failure.Expose(Match3DigCloudEntityPresentation)

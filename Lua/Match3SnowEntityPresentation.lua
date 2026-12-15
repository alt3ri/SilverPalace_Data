local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SnowEntityPresentation = {}

function Match3SnowEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.Snow"]
end

return Match3Failure.Expose(Match3SnowEntityPresentation)

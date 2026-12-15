local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3IceEntityPresentation = {}

function Match3IceEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.Ice"]
end

return Match3Failure.Expose(Match3IceEntityPresentation)

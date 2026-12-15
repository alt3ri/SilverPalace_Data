local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SunFlaskEntityPresentation = {}

function Match3SunFlaskEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.SunFlask"]
end

return Match3Failure.Expose(Match3SunFlaskEntityPresentation)

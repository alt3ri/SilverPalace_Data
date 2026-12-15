local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SugarJarEntityPresentation = {}

function Match3SugarJarEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.SugarJar"]
end

return Match3Failure.Expose(Match3SugarJarEntityPresentation)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3CageEntityPresentation = {}

function Match3CageEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.Cage"]
end

return Match3Failure.Expose(Match3CageEntityPresentation)

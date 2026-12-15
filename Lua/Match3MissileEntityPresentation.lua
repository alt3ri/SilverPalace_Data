local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3MissileEntityPresentation = {bSupportsAttackFlights = true}

function Match3MissileEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.Missile"]
end

return Match3Failure.Expose(Match3MissileEntityPresentation)

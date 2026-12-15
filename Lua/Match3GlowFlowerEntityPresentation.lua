local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3GlowFlowerEntityPresentation = {bSupportsAttackFlights = true}

function Match3GlowFlowerEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.GlowFlower"]
end

return Match3Failure.Expose(Match3GlowFlowerEntityPresentation)

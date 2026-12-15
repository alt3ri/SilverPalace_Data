local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3CustomProducerEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.CustomProducer"
  }
}

function Match3CustomProducerEntityPresentation.GetStyle(Config)
  return Config.ObstacleStyles["Obstacle.CustomProducer"]
end

return Match3Failure.Expose(Match3CustomProducerEntityPresentation)

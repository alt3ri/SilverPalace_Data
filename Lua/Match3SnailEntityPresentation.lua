local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SnailEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.Snail"
  }
}

function Match3SnailEntityPresentation.GetStyle(Config)
  return Config.ObstacleStyles["Obstacle.Snail"]
end

return Match3Failure.Expose(Match3SnailEntityPresentation)

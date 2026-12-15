local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3CoinEntityPresentation = {}

function Match3CoinEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.Coin"]
end

return Match3Failure.Expose(Match3CoinEntityPresentation)

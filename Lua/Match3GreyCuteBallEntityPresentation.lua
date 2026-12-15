local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3GreyCuteBallEntityPresentation = {}

function Match3GreyCuteBallEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.GreyCuteBall"]
end

return Match3Failure.Expose(Match3GreyCuteBallEntityPresentation)

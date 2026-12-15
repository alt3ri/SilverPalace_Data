local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BrownCuteBallEntityPresentation = {}

function Match3BrownCuteBallEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.BrownCuteBall"]
end

return Match3Failure.Expose(Match3BrownCuteBallEntityPresentation)

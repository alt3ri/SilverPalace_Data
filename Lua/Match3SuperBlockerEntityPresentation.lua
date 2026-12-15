local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SuperBlockerEntityPresentation = {}

function Match3SuperBlockerEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.SuperBlocker"]
end

return Match3Failure.Expose(Match3SuperBlockerEntityPresentation)

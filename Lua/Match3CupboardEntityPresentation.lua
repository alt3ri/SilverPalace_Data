local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3CupboardEntityPresentation = {}

function Match3CupboardEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles[0 == Entity.state and "Obstacle.CupboardOpen" or "Obstacle.CupboardClosed"]
end

function Match3CupboardEntityPresentation.GetAppearanceKey(Entity)
  return 0 == Entity.state and "Open" or "Closed"
end

return Match3Failure.Expose(Match3CupboardEntityPresentation)

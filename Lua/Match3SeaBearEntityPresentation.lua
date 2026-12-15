local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SeaBearEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.SeaBear"
  }
}

function Match3SeaBearEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.SeaBear"]
end

function Match3SeaBearEntityPresentation.GetAppearanceKey(Entity)
  return tostring(Entity.state or 0)
end

return Match3Failure.Expose(Match3SeaBearEntityPresentation)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SeaSealEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.SeaSeal",
    "Obstacle.SeaSealVertical"
  }
}

function Match3SeaSealEntityPresentation.GetStyle(Config, Entity)
  if 10 == Entity.state then
    return Config.ObstacleStyles["Obstacle.SeaSealVertical"]
  end
  return Config.ObstacleStyles["Obstacle.SeaSeal"]
end

function Match3SeaSealEntityPresentation.GetAppearanceKey(Entity)
  return tostring(Entity.state or 0)
end

return Match3Failure.Expose(Match3SeaSealEntityPresentation)

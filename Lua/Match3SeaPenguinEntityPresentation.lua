local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SeaPenguinEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.SeaPenguin",
    "Obstacle.SeaPenguinHorizontal"
  }
}

function Match3SeaPenguinEntityPresentation.GetStyle(Config, Entity)
  if 10 == Entity.state then
    return Config.ObstacleStyles["Obstacle.SeaPenguinHorizontal"]
  end
  return Config.ObstacleStyles["Obstacle.SeaPenguin"]
end

function Match3SeaPenguinEntityPresentation.GetAppearanceKey(Entity)
  return tostring(Entity.state or 0)
end

return Match3Failure.Expose(Match3SeaPenguinEntityPresentation)

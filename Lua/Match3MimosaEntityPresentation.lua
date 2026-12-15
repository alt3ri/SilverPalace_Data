local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3MimosaEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.MimosaUp",
    "Obstacle.MimosaRight",
    "Obstacle.MimosaDown",
    "Obstacle.MimosaLeft"
  }
}
local DirectionStyles = {
  [0] = "Obstacle.MimosaUp",
  [10] = "Obstacle.MimosaRight",
  [20] = "Obstacle.MimosaDown",
  [30] = "Obstacle.MimosaLeft"
}

function Match3MimosaEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles[DirectionStyles[Entity.state]]
end

function Match3MimosaEntityPresentation.GetAppearanceKey(Entity)
  return tostring(Entity.state)
end

return Match3Failure.Expose(Match3MimosaEntityPresentation)

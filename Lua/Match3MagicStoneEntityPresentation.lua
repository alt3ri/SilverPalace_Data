local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3MagicStoneEntityPresentation = {
  bSupportsAttackFlights = true,
  RequiredStyleIds = {
    "Obstacle.MagicStoneUp",
    "Obstacle.MagicStoneRight",
    "Obstacle.MagicStoneDown",
    "Obstacle.MagicStoneLeft"
  }
}
local DirectionStyles = {
  [0] = "Obstacle.MagicStoneUp",
  [10] = "Obstacle.MagicStoneRight",
  [20] = "Obstacle.MagicStoneDown",
  [30] = "Obstacle.MagicStoneLeft"
}

function Match3MagicStoneEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles[DirectionStyles[Entity.state]]
end

function Match3MagicStoneEntityPresentation.GetAppearanceKey(Entity)
  return tostring(Entity.state)
end

return Match3Failure.Expose(Match3MagicStoneEntityPresentation)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3MimosaVineEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.MimosaVineUp",
    "Obstacle.MimosaVineRight",
    "Obstacle.MimosaVineDown",
    "Obstacle.MimosaVineLeft"
  }
}
local DirectionStyles = {
  [0] = "Obstacle.MimosaVineUp",
  [10] = "Obstacle.MimosaVineRight",
  [20] = "Obstacle.MimosaVineDown",
  [30] = "Obstacle.MimosaVineLeft"
}

function Match3MimosaVineEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles[DirectionStyles[Entity.state]]
end

function Match3MimosaVineEntityPresentation.GetAppearanceKey(Entity)
  return tostring(Entity.state)
end

return Match3Failure.Expose(Match3MimosaVineEntityPresentation)

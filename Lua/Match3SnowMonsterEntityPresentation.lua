local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SnowMonsterEntityPresentation = {
  bDrawFootprintAsParts = true,
  RequiredStyleIds = {
    "Obstacle.SnowMonsterIce",
    "Obstacle.SnowMonsterCleared"
  }
}

function Match3SnowMonsterEntityPresentation.GetPartStyle(Config, Entity)
  return Config.ObstacleStyles[Entity.partCleared and "Obstacle.SnowMonsterCleared" or "Obstacle.SnowMonsterIce"]
end

function Match3SnowMonsterEntityPresentation.GetStyle(Config, Entity)
  return Match3SnowMonsterEntityPresentation.GetPartStyle(Config, Entity)
end

function Match3SnowMonsterEntityPresentation.GetAppearanceKey(Entity)
  return Entity.partCleared and "Cleared" or "Ice"
end

return Match3Failure.Expose(Match3SnowMonsterEntityPresentation)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3IcicleEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.Icicle.Horizontal",
    "Obstacle.Icicle.Vertical"
  }
}

function Match3IcicleEntityPresentation.GetAppearanceKey(Entity)
  return Entity.edgeAxis
end

function Match3IcicleEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles[Entity.edgeAxis == "H" and "Obstacle.Icicle.Horizontal" or "Obstacle.Icicle.Vertical"]
end

return Match3Failure.Expose(Match3IcicleEntityPresentation)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3SnailPathEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.SnailPath.Off",
    "Obstacle.SnailPath.On"
  }
}

function Match3SnailPathEntityPresentation.GetAppearanceKey(Entity)
  return Entity.lit and "On" or "Off"
end

function Match3SnailPathEntityPresentation.GetStyle(Config, Entity)
  local Style = Match3Util.Copy(Config.ObstacleStyles[Entity.lit and "Obstacle.SnailPath.On" or "Obstacle.SnailPath.Off"])
  local Width = Style.SizeCells[1] / Entity.laneCount
  Style.OffsetCells[1] = Style.OffsetCells[1] + (Entity.laneIndex - 1) * Width
  Style.SizeCells[1] = Width
  return Style
end

return Match3Failure.Expose(Match3SnailPathEntityPresentation)

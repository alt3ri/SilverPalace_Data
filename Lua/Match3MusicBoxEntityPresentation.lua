local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3MusicBoxEntityPresentation = {
  RequiredStyleIds = {
    "Obstacle.MusicBox.Head",
    "Obstacle.MusicBox.Paper"
  }
}

function Match3MusicBoxEntityPresentation.GetAppearanceKey(Entity)
  return 1 == Entity.nodeIndex and "Head" or "Paper"
end

function Match3MusicBoxEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles[1 == Entity.nodeIndex and "Obstacle.MusicBox.Head" or "Obstacle.MusicBox.Paper"]
end

return Match3Failure.Expose(Match3MusicBoxEntityPresentation)

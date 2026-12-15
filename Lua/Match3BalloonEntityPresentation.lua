local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3BalloonEntityPresentation = {}
local ColorNames = {
  "Blue",
  "Green",
  "Brown",
  "Purple",
  "Red",
  "Yellow"
}
Match3BalloonEntityPresentation.RequiredStyleIds = {
  "Obstacle.Balloon.Blue",
  "Obstacle.Balloon.Green",
  "Obstacle.Balloon.Brown",
  "Obstacle.Balloon.Purple",
  "Obstacle.Balloon.Red",
  "Obstacle.Balloon.Yellow"
}

function Match3BalloonEntityPresentation.GetStyle(Config, Entity)
  local BaseStyle = Config.ObstacleStyles["Obstacle.Balloon." .. ColorNames[Entity.color]]
  if not BaseStyle then
    return Match3Failure.Reject("\230\176\148\231\144\131\231\188\186\229\176\145\233\162\156\232\137\178\230\160\183\229\188\143\239\188\154" .. tostring(Entity.color))
  end
  local Style = Match3Util.Copy(BaseStyle)
  Style.Label = Style.Label .. tostring(Entity.countDownVal)
  return Style
end

function Match3BalloonEntityPresentation.GetAppearanceKey(Entity)
  return tostring(Entity.countDownVal)
end

return Match3Failure.Expose(Match3BalloonEntityPresentation)

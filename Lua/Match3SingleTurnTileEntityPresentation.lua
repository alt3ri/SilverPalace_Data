local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3SingleTurnTileEntityPresentation = {}
Match3SingleTurnTileEntityPresentation.RequiredStyleIds = {
  "Obstacle.SingleTurnTile.Open",
  "Obstacle.SingleTurnTile.Closed"
}

function Match3SingleTurnTileEntityPresentation.GetStyle(Config, Entity)
  local StateName = 1 == Entity.state and "Closed" or "Open"
  local BaseStyle = Config.ObstacleStyles["Obstacle.SingleTurnTile." .. StateName]
  if not BaseStyle then
    return Match3Failure.Reject("\231\191\187\230\157\191\231\188\186\229\176\145\231\138\182\230\128\129\230\160\183\229\188\143\239\188\154" .. StateName)
  end
  local Style = Match3Util.Copy(BaseStyle)
  Style.Label = Style.Label .. tostring(Entity.countDownVal or 3)
  return Style
end

function Match3SingleTurnTileEntityPresentation.GetAppearanceKey(Entity)
  return (Entity.state or 0) .. ":" .. (Entity.countDownVal or 3)
end

return Match3Failure.Expose(Match3SingleTurnTileEntityPresentation)

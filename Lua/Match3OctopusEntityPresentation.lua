local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3OctopusEntityPresentation = {}
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
Match3OctopusEntityPresentation.bSupportsActionFlights = true
Match3OctopusEntityPresentation.RequiredStyleIds = {
  "Obstacle.Octopus",
  "Obstacle.Octopus.Frozen"
}
Match3OctopusEntityPresentation.FeedbackAppearanceKeys = {Normal = true, Frozen = true}

function Match3OctopusEntityPresentation.GetStyle(Config, Entity)
  local Style = Config.ObstacleStyles[Entity.frozen == true and "Obstacle.Octopus.Frozen" or "Obstacle.Octopus"]
  if Entity.frozen == true and Entity.freezeTurnsRemaining and Style.Label ~= "" then
    Style = Match3Util.Copy(Style)
    Style.Label = Style.Label .. tostring(Entity.freezeTurnsRemaining)
  end
  return Style
end

function Match3OctopusEntityPresentation.GetAppearanceKey(Entity)
  if Entity.frozen == true then
    return Entity.freezeTurnsRemaining and "Frozen:" .. Entity.freezeTurnsRemaining or "Frozen"
  end
  return "Normal"
end

function Match3OctopusEntityPresentation.GetFeedbackAppearanceKey(Entity)
  return Entity.frozen == true and "Frozen" or "Normal"
end

return Match3Failure.Expose(Match3OctopusEntityPresentation)

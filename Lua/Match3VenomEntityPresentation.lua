local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3VenomEntityPresentation = {}
Match3VenomEntityPresentation.bSupportsActionFlights = true

function Match3VenomEntityPresentation.GetStyle(Config, Entity)
  return Config.ObstacleStyles["Obstacle.Venom"]
end

return Match3Failure.Expose(Match3VenomEntityPresentation)

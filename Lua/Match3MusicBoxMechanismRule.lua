local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3MusicBoxMechanismRule = {
  minimumRouteNodes = 1,
  routeObstacleType = "MusicBox",
  allowsSharedRouteCells = false,
  routeFields = {retractPolicy = true},
  digRoutePolicy = "ActiveEdgesV1"
}

function Match3MusicBoxMechanismRule.ValidateRoute(Route)
  if Route.retractPolicy ~= "OneSegmentPerAttackV1" then
    return Match3Failure.Reject("MusicBox.retractPolicy\229\191\133\233\161\187\228\184\186OneSegmentPerAttackV1")
  end
end

return Match3Failure.Expose(Match3MusicBoxMechanismRule)

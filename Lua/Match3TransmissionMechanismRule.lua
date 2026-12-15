local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3TransmissionMechanismRule = {}
Match3TransmissionMechanismRule.allowsSharedRouteCells = false
Match3TransmissionMechanismRule.routeFields = {carryPolicy = true}
Match3TransmissionMechanismRule.digRoutePolicy = "ActiveEdgesV1"

function Match3TransmissionMechanismRule.ValidateRoute(Route)
  if Route.carryPolicy ~= "MovableContents" and Route.carryPolicy ~= "ContentsWithFollowingCovers" then
    return Match3Failure.Reject("Transmission.carryPolicy\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169MovableContents\230\136\150ContentsWithFollowingCovers\239\188\155\230\157\165\230\186\144\230\144\186\229\184\166\230\168\161\229\188\143\229\190\133\231\161\174\232\174\164")
  end
end

function Match3TransmissionMechanismRule.Turn(RuleContext, Level)
  local Routes, Effects = {}, {}
  for _, Route in ipairs(Level.routes or {}) do
    if Route.kind == "Transmission" then
      Routes[#Routes + 1] = Route
    end
  end
  table.sort(Routes, function(Left, Right)
    return Left.id < Right.id
  end)
  for _, Route in ipairs(Routes) do
    Effects[#Effects + 1] = {
      kind = "advanceRoute",
      routeId = Route.id,
      source = "turn"
    }
  end
  return Effects
end

return Match3Failure.Expose(Match3TransmissionMechanismRule)

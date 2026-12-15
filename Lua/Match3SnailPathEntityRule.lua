local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SnailPathEntityRule = {slot = "routeNode", allowsGoal = false}

function Match3SnailPathEntityRule.Validate(Entity)
  if type(Entity.routeId) ~= "string" or Entity.routeId == "" then
    return Match3Failure.Reject("\232\183\175\229\190\132\231\188\186\229\176\145\232\183\175\231\186\191\232\186\171\228\187\189")
  end
  if type(Entity.nodeIndex) ~= "number" or 0 ~= Entity.nodeIndex % 1 or not (Entity.nodeIndex > 0) then
    return Match3Failure.Reject("\232\183\175\229\190\132\229\186\143\229\143\183\230\151\160\230\149\136")
  end
  if type(Entity.lit) ~= "boolean" then
    return Match3Failure.Reject("\232\183\175\229\190\132lit\229\191\133\233\161\187\230\152\175\229\184\131\229\176\148\229\128\188")
  end
  if "number" ~= type(Entity.laneCount) or 0 ~= Entity.laneCount % 1 or not (Entity.laneCount > 0) then
    return Match3Failure.Reject("\229\133\177\228\186\171\232\183\175\229\190\132\230\149\176\230\151\160\230\149\136")
  end
  if not ("number" == type(Entity.laneIndex) and 0 == Entity.laneIndex % 1 and Entity.laneIndex >= 1) or not (Entity.laneIndex <= Entity.laneCount) then
    return Match3Failure.Reject("\229\133\177\228\186\171\232\183\175\229\190\132\229\186\143\229\143\183\230\151\160\230\149\136")
  end
end

return Match3Failure.Expose(Match3SnailPathEntityRule)

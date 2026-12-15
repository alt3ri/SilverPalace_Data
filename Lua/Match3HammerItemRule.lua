local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3HammerItemRule = {}

function Match3HammerItemRule.Build(RuleContext, Command)
  local Cell = RuleContext:Get(Command.r, Command.c)
  local bEdgeTarget = RuleContext:HasEdgeTarget(Command.r, Command.c)
  if not Cell or Cell.hole or not Cell.cover and not Cell.content and not Cell.ground and not bEdgeTarget then
    return Match3Failure.Reject("\233\148\164\229\173\144\231\155\174\230\160\135\228\184\186\231\169\186")
  end
  if not bEdgeTarget and not Cell.cover and Cell.content and not not RuleContext:Query(Command.r, Command.c, "collectible") then
    return Match3Failure.Reject("\232\177\134\232\141\154\229\133\141\231\150\171")
  end
  return RuleContext:Attack({Cell}, "item")
end

return Match3Failure.Expose(Match3HammerItemRule)

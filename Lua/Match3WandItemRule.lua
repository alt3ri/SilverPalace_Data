local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3WandItemRule = {}

function Match3WandItemRule.Build(RuleContext, Command)
  local Cell = RuleContext:Get(Command.r, Command.c)
  if not Cell or not RuleContext:Query(Command.r, Command.c, "specialConvertible") then
    return Match3Failure.Reject("\233\173\148\230\179\149\230\163\146\229\143\170\230\142\165\229\143\151\229\133\129\232\174\184\230\138\149\230\148\190\231\154\132\230\153\174\233\128\154\229\138\168\231\137\169")
  end
  if Command.direction ~= "LineH" and Command.direction ~= "LineV" then
    return Match3Failure.Reject("\229\191\133\233\161\187\230\140\135\229\174\154\230\168\170/\231\171\150\230\150\185\229\144\145")
  end
  local TransformRequest = {
    kind = "transform",
    r = Command.r,
    c = Command.c,
    special = Command.direction
  }
  local EffectRequests = {TransformRequest}
  return EffectRequests
end

return Match3Failure.Expose(Match3WandItemRule)

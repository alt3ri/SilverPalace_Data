local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ForceSwapItemRule = {}

function Match3ForceSwapItemRule.Build(RuleContext, Command)
  RuleContext:RequireSwap(Command, true)
  local SwapRequest = {
    kind = "swap",
    r = Command.r,
    c = Command.c,
    tr = Command.tr,
    tc = Command.tc
  }
  local EffectRequests = {SwapRequest}
  return EffectRequests
end

return Match3Failure.Expose(Match3ForceSwapItemRule)

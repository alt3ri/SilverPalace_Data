local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ShuffleItemRule = {}

function Match3ShuffleItemRule.Build()
  local EffectRequests = {
    {kind = "shuffle"}
  }
  return EffectRequests
end

return Match3Failure.Expose(Match3ShuffleItemRule)

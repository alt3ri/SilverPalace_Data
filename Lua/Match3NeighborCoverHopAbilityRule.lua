local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3NeighborCoverHopAbilityRule = {}

function Match3NeighborCoverHopAbilityRule.Build(RuleContext, SourceEntity, Origin)
  local Requests = {
    {
      kind = "hopCover",
      id = SourceEntity.id,
      r = Origin.r,
      c = Origin.c,
      source = "coverHop"
    }
  }
  return Requests
end

return Match3Failure.Expose(Match3NeighborCoverHopAbilityRule)

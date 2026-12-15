local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3CoverSplitAbilityRule = {}

function Match3CoverSplitAbilityRule.Build(RuleContext, SourceEntity, Origin, Parameters)
  if not Origin.content then
    return Match3Failure.Reject("\229\136\134\232\163\130\230\157\165\230\186\144\231\188\186\229\176\145\229\174\191\228\184\187")
  end
  if not Parameters or not Parameters.spec then
    return Match3Failure.Reject("\231\188\186\229\176\145\229\136\134\232\163\130\232\166\134\231\155\150\232\167\132\230\160\188")
  end
  local Requests = {
    {
      kind = "splitCover",
      id = SourceEntity.id,
      hostId = Origin.content.id,
      r = Origin.r,
      c = Origin.c,
      spec = Match3Util.Copy(Parameters.spec),
      source = "coverSplit",
      sourceEntityId = SourceEntity.id
    }
  }
  return Requests
end

return Match3Failure.Expose(Match3CoverSplitAbilityRule)

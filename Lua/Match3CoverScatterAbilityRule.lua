local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3CoverScatterAbilityRule = {}

function Match3CoverScatterAbilityRule.Build(RuleContext, SourceEntity, Origin, Parameters)
  if not (Parameters and type(Parameters.count) == "number" and 0 == Parameters.count % 1 and Parameters.count >= 1) or not (Parameters.count <= 270) then
    return Match3Failure.Reject("CoverScatter.count\229\191\133\233\161\187\228\184\1861\226\128\148270\230\149\180\230\149\176")
  end
  if type(Parameters.overflowCredit) ~= "boolean" then
    return Match3Failure.Reject("overflowCredit\229\191\133\233\161\187\230\152\190\229\188\143\229\184\131\229\176\148")
  end
  if not Parameters.spec then
    return Match3Failure.Reject("\231\188\186\229\176\145\232\166\134\231\155\150\231\137\169\232\167\132\230\160\188")
  end
  local Requests = {
    {
      kind = "scatterCovers",
      spec = Match3Util.Copy(Parameters.spec),
      count = Parameters.count,
      overflowCredit = Parameters.overflowCredit,
      sourceEntityId = SourceEntity.id,
      r = Origin.r,
      c = Origin.c,
      source = "scatter"
    }
  }
  return Requests
end

return Match3Failure.Expose(Match3CoverScatterAbilityRule)

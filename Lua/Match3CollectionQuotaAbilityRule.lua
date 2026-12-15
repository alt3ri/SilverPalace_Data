local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3CollectionQuotaAbilityRule = {}

function Match3CollectionQuotaAbilityRule.Build(RuleContext, SourceEntity, Origin, Parameters)
  if type(Parameters.quotaId) ~= "string" or not Parameters.quotaId:match("^[%w_.%-]+$") then
    return Match3Failure.Reject("\230\148\182\233\155\134\233\162\157\229\186\166ID\233\157\158\230\179\149")
  end
  if not (SourceEntity.id and Origin.r) or not Origin.c then
    return Match3Failure.Reject("\233\162\157\229\186\166\230\148\182\233\155\134\231\188\186\229\176\145\231\156\159\229\174\158\230\157\165\230\186\144\232\186\171\228\187\189/\228\189\141\231\189\174")
  end
  local Slot = Parameters.slot
  if "content" ~= Slot and "cover" ~= Slot and "ground" ~= Slot and "underlay" ~= Slot then
    return Match3Failure.Reject("\233\162\157\229\186\166\230\157\165\230\186\144\229\177\130\230\167\189\233\157\158\230\179\149")
  end
  local Requests = {
    {
      kind = "collectQuota",
      quotaId = Parameters.quotaId,
      sourceEntityId = SourceEntity.id,
      source = "collectionQuota",
      r = Origin.r,
      c = Origin.c,
      state = {
        Entity = Match3Util.Copy(SourceEntity),
        Row = Origin.r,
        Column = Origin.c,
        Slot = Slot
      }
    }
  }
  return Requests
end

return Match3Failure.Expose(Match3CollectionQuotaAbilityRule)

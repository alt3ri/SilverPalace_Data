local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3QuotaCollectGoalRule = {
  configFields = {quotaId = true}
}

function Match3QuotaCollectGoalRule.Validate(Goal, Level)
  if type(Goal.quotaId) ~= "string" then
    return Match3Failure.Reject("QuotaCollect\231\188\186\229\176\145quotaId")
  end
  local Quota = (Level.collectionQuotas or {})[Goal.quotaId]
  if not Quota then
    return Match3Failure.Reject("QuotaCollect\229\188\149\231\148\168\230\156\170\231\159\165\233\162\157\229\186\166\239\188\154" .. Goal.quotaId)
  end
  if not (Goal.count <= Quota.count) or Goal.type ~= nil or nil ~= Goal.color then
    return Match3Failure.Reject("QuotaCollect\231\155\174\230\160\135\232\182\133\232\191\135\233\162\157\229\186\166\230\136\150\230\183\183\231\148\168\228\186\134\229\174\158\228\189\147/\233\162\156\232\137\178\229\141\149\228\189\141")
  end
end

function Match3QuotaCollectGoalRule.Count(Goal, Event)
  return Event.kind == "quotaCollected" and Event.quotaId == Goal.quotaId and Event.amount or 0
end

return Match3Failure.Expose(Match3QuotaCollectGoalRule)

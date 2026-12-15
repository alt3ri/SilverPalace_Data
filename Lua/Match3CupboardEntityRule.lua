local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LayeredTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3LayeredTraitRule")
local Match3CollectionQuotaAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3CollectionQuotaAbilityRule")
local Match3CupboardEntityRule = {
  traits = {
    "Layered",
    "AdjacentHit"
  },
  maxHp = 10,
  attackTarget = true,
  sharedFootprintDamage = true,
  footprints = {
    [0] = {rows = 2, cols = 2},
    [1] = {rows = 2, cols = 2}
  },
  abilities = {
    "CollectionQuota"
  },
  configFields = {
    state = true,
    openingPolicy = true,
    cupboardDogAmount = true,
    dogPolicy = true,
    dogQuotaId = true
  }
}

function Match3CupboardEntityRule.Validate(Entity)
  if Entity.state ~= nil and 0 ~= Entity.state and 1 ~= Entity.state then
    return Match3Failure.Reject("Cupboard.state\229\191\133\233\161\187\228\184\1860/1")
  end
  if Entity.openingPolicy ~= "OpenOnly" and Entity.openingPolicy ~= "OpenAndCollect" then
    return Match3Failure.Reject("Cupboard.openingPolicy\229\191\133\233\161\187\230\152\190\229\188\143\228\184\186OpenOnly\230\136\150OpenAndCollect\239\188\155\229\174\152\230\150\185\233\166\150\230\172\161\229\188\128\231\155\150\230\137\163\229\177\130\229\173\152\229\156\168\229\134\178\231\170\129")
  end
  if not (type(Entity.cupboardDogAmount) == "number" and 0 == Entity.cupboardDogAmount % 1 and Entity.cupboardDogAmount >= 0) or not (Entity.cupboardDogAmount <= 1000000000) then
    return Match3Failure.Reject("Cupboard.cupboardDogAmount\229\191\133\233\161\187\230\152\190\229\188\143\228\184\186\233\157\158\232\180\159\230\149\180\230\149\176")
  end
  if Entity.cupboardDogAmount > 0 then
    if Entity.dogPolicy ~= "SharedCollectionQuotaV1" or type(Entity.dogQuotaId) ~= "string" then
      return Match3Failure.Reject("\233\157\158\233\155\182\231\139\151\233\165\188\229\185\178\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169SharedCollectionQuotaV1\229\143\138dogQuotaId\239\188\140\228\184\141\233\187\152\232\174\164\231\140\156\230\181\139\229\142\159\231\137\136\228\184\154\229\138\161")
    end
  elseif nil ~= Entity.dogPolicy or nil ~= Entity.dogQuotaId then
    return Match3Failure.Reject("\233\155\182\231\139\151\233\165\188\229\185\178\228\184\141\232\131\189\231\187\145\229\174\154\233\157\158\233\155\182\229\133\177\228\186\171\231\173\150\231\149\165")
  end
  if nil ~= Entity.color or nil ~= Entity.special or nil ~= Entity.throwCount then
    return Match3Failure.Reject("Cupboard\228\184\141\230\142\165\229\143\151\229\138\168\231\137\169\233\162\156\232\137\178\227\128\129\231\137\185\230\174\138\230\163\139\229\173\144\230\136\150\230\138\149\230\148\190\230\149\176\233\135\143")
  end
end

function Match3CupboardEntityRule.ValidateLevel(Entity, Level)
  if Entity.cupboardDogAmount > 0 then
    local Quota = (Level.collectionQuotas or {})[Entity.dogQuotaId]
    if not Quota then
      return Match3Failure.Reject("Cupboard.dogQuotaId\229\188\149\231\148\168\230\156\170\231\159\165\229\133\177\228\186\171\233\162\157\229\186\166")
    end
    if Quota.count ~= Entity.cupboardDogAmount then
      return Match3Failure.Reject("Cupboard\233\135\141\229\164\141\230\157\165\230\186\144\233\162\157\229\186\166\229\191\133\233\161\187\228\184\142\229\133\168\229\133\179\229\133\177\228\186\171count\228\184\128\232\135\180\239\188\140\228\184\141\232\131\189\230\140\137\231\155\146\231\155\184\229\138\160")
    end
  end
end

function Match3CupboardEntityRule.Hit(RuleContext, Entity, Cell)
  local bClosed = 0 ~= Entity.state
  if bClosed and Entity.openingPolicy == "OpenOnly" then
    local OpenResult = {
      patch = {state = 0},
      feedback = "StateChange"
    }
    return OpenResult
  end
  local HitResult = Match3LayeredTraitRule.Hit(Entity)
  if bClosed then
    HitResult.patch.state = 0
    HitResult.feedback = "StateChange"
  end
  if Entity.cupboardDogAmount > 0 and HitResult.loss then
    HitResult.effects = Match3CollectionQuotaAbilityRule.Build(RuleContext, Entity, Cell, {
      quotaId = Entity.dogQuotaId,
      slot = "content"
    })
  end
  return HitResult
end

return Match3Failure.Expose(Match3CupboardEntityRule)

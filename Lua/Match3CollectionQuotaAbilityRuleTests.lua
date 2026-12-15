local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")

local function Match3CollectionQuotaAbilityRuleTests(Catalog)
  local Ability = Catalog.Get("Abilities", "CollectionQuota")
  local Entity = {
    type = "Cupboard",
    id = 19,
    hp = 1
  }
  local Original = Match3Util.Encode(Entity)
  local Requests = Ability.Build(nil, Entity, {r = 2, c = 3}, {quotaId = "Dog", slot = "content"})
  if 1 ~= #Requests or Requests[1].kind ~= "collectQuota" or Requests[1].quotaId ~= "Dog" then
    return Match3Failure.Reject("Tests/Abilities/Match3CollectionQuotaAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 19 ~= Requests[1].sourceEntityId or 2 ~= Requests[1].state.Row or 3 ~= Requests[1].state.Column then
    return Match3Failure.Reject("Tests/Abilities/Match3CollectionQuotaAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Requests[1].state.Entity.hp = 9
  if Match3Util.Encode(Entity) ~= Original then
    return Match3Failure.Reject("\232\175\183\230\177\130\229\191\133\233\161\187\233\154\148\231\166\187\229\142\134\229\143\178\230\157\165\230\186\144")
  end
  if Match3Failure.Try(Ability.Build, nil, Entity, {r = 1, c = 1}, {quotaId = "", slot = "content"}) then
    return Match3Failure.Reject("Tests/Abilities/Match3CollectionQuotaAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Failure.Try(Ability.Build, nil, Entity, {r = 1, c = 1}, {quotaId = "Dog", slot = "invalid"}) then
    return Match3Failure.Reject("Tests/Abilities/Match3CollectionQuotaAbilityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
end

return Match3CollectionQuotaAbilityRuleTests

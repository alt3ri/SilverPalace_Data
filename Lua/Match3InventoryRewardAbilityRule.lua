local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3InventoryRewardAbilityRule = {}

function Match3InventoryRewardAbilityRule.Validate(Rewards, Catalog)
  Match3EntitySpecValidator.CheckArray(Rewards, 1, 6, "Gift.propList")
  local Seen = {}
  for _, Reward in ipairs(Rewards) do
    if type(Reward) ~= "table" then
      return Match3Failure.Reject("\229\165\150\229\138\177\233\161\185\229\191\133\233\161\187\230\152\175\232\161\168")
    end
    for Key in pairs(Reward) do
      if "item" ~= Key and "count" ~= Key then
        return Match3Failure.Reject("\230\156\170\231\159\165\229\165\150\229\138\177\229\173\151\230\174\181\239\188\154" .. tostring(Key))
      end
    end
    if type(Reward.item) ~= "string" or not not Seen[Reward.item] then
      return Match3Failure.Reject("\229\165\150\229\138\177\233\129\147\229\133\183ID\231\188\186\229\164\177\230\136\150\233\135\141\229\164\141")
    end
    if not (type(Reward.count) == "number" and 0 == Reward.count % 1 and Reward.count >= 1) or not (Reward.count <= 999) then
      return Match3Failure.Reject("\229\165\150\229\138\177\230\149\176\233\135\143\229\191\133\233\161\187\228\184\1861\226\128\148999\230\149\180\230\149\176")
    end
    if Catalog then
      Catalog.Get("Items", Reward.item)
    end
    Seen[Reward.item] = true
  end
end

function Match3InventoryRewardAbilityRule.Build(RuleContext, SourceEntity, Origin, Parameters)
  Match3InventoryRewardAbilityRule.Validate(Parameters and Parameters.rewards)
  local Requests = {
    {
      kind = "grantItems",
      rewards = Match3Util.Copy(Parameters.rewards),
      sourceEntityId = SourceEntity.id,
      r = Origin.r,
      c = Origin.c,
      source = "gift"
    }
  }
  return Requests
end

return Match3Failure.Expose(Match3InventoryRewardAbilityRule)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3InventoryRewardAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3InventoryRewardAbilityRule")
local Match3GiftEntityRule = {
  movable = true,
  matchable = true,
  attackTarget = true,
  traits = {},
  configFields = {propList = true}
}

function Match3GiftEntityRule.Validate(Entity, Catalog)
  if Entity.hp ~= nil or nil ~= Entity.special then
    return Match3Failure.Reject("Gift\230\178\161\230\156\137\232\128\144\228\185\133\230\136\150\229\138\168\231\137\169\231\137\185\230\174\138\230\163\139\229\173\144\231\138\182\230\128\129")
  end
  Match3InventoryRewardAbilityRule.Validate(Entity.propList, Catalog)
end

function Match3GiftEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {blocks = true}
  if HitRequest.source ~= "adjacent" then
    HitResult = {
      remove = true,
      loss = 1,
      effects = Match3InventoryRewardAbilityRule.Build(RuleContext, Entity, Cell, {
        rewards = Entity.propList
      })
    }
  end
  return HitResult
end

return Match3Failure.Expose(Match3GiftEntityRule)

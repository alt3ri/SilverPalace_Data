local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3DirectionalPatternAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3DirectionalPatternAbilityRule")
local Match3MagicStoneEntityRule = {
  traits = {
    "AdjacentHit"
  },
  maxHp = 3,
  attackTarget = true,
  allowsGoal = false,
  configFields = {
    state = true,
    attackOffsets = true,
    activationScope = true
  }
}

function Match3MagicStoneEntityRule.Validate(Entity)
  if 0 ~= Entity.state and 10 ~= Entity.state and 20 ~= Entity.state and 30 ~= Entity.state then
    return Match3Failure.Reject("MagicStone.state\229\191\133\233\161\187\230\152\190\229\188\143\228\184\1860/10/20/30")
  end
  if Entity.activationScope ~= "CommandV1" then
    return Match3Failure.Reject("MagicStone.activationScope\229\191\133\233\161\187\230\152\190\229\188\143CommandV1\239\188\155\229\155\158\229\144\136\232\140\131\229\155\180\229\190\133\228\186\167\229\147\129\231\161\174\232\174\164")
  end
  Match3DirectionalPatternAbilityRule.Validate(Entity.attackOffsets)
  if 8 ~= #Entity.attackOffsets then
    return Match3Failure.Reject("MagicStone.attackOffsets\229\191\133\233\161\187\230\152\190\229\188\143\233\133\141\231\189\1748\228\184\170\230\156\157\228\184\138\229\129\143\231\167\187\239\188\140\228\184\141\229\144\171\232\135\170\232\186\171\230\160\188")
  end
  if Entity.color ~= nil or nil ~= Entity.special or nil ~= Entity.throwCount then
    return Match3Failure.Reject("MagicStone\230\178\161\230\156\137\229\138\168\231\137\169\233\162\156\232\137\178/\231\137\185\230\174\138\230\163\139\229\173\144/\230\138\149\230\148\190\230\149\176\233\135\143")
  end
end

function Match3MagicStoneEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {}
  if Entity.hp > 1 then
    HitResult.loss = 1
    HitResult.patch = {
      hp = Entity.hp - 1
    }
  elseif RuleContext:CountEntityEvents("reacted", Entity.id) < 3 then
    HitResult.reaction = "DirectionalPattern"
    HitResult.feedback = "StateChange"
    HitResult.effects = Match3DirectionalPatternAbilityRule.Build(RuleContext, Cell, Entity.attackOffsets, Entity.state, Entity.id)
  end
  return HitResult
end

return Match3Failure.Expose(Match3MagicStoneEntityRule)

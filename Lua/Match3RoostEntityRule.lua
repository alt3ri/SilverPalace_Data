local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ThrowAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3ThrowAbilityRule")
local Match3RoostEntityRule = {
  traits = {
    "AdjacentHit"
  },
  attackTarget = true,
  throwPrioritySource = true,
  maxHp = 3,
  maxThrow = 81
}

function Match3RoostEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {blocks = true}
  if not Entity.ready then
    local RemainingHp = (Entity.hp or 3) - 1
    HitResult = {
      loss = 1,
      patch = {
        hp = math.max(1, RemainingHp),
        ready = RemainingHp <= 0
      }
    }
  end
  return HitResult
end

function Match3RoostEntityRule.Stable(RuleContext, Entity, Cell)
  local EffectRequests = {}
  if Entity.ready then
    local TargetRequests = Match3ThrowAbilityRule.Build(RuleContext, Entity.throwCount or 3, 6, Entity.type)
    EffectRequests[1] = {
      kind = "reset",
      r = Cell.r,
      c = Cell.c,
      hp = 3,
      ready = false,
      feedback = "StateChange"
    }
    for _, TargetRequest in ipairs(TargetRequests) do
      TargetRequest.sourceEntityId = Entity.id
      EffectRequests[#EffectRequests + 1] = TargetRequest
    end
  end
  return EffectRequests
end

return Match3Failure.Expose(Match3RoostEntityRule)

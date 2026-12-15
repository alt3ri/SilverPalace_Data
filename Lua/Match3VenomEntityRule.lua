local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3VenomTurnAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3VenomTurnAbilityRule")
local Match3VenomEntityRule = {
  traits = {
    "AdjacentHit"
  },
  venomSource = true,
  throwPrioritySource = true,
  attackTarget = true
}

function Match3VenomEntityRule.Hit()
  local HitResult = {remove = true, loss = 1}
  return HitResult
end

function Match3VenomEntityRule.Turn(RuleContext, Entity, Cell)
  return Match3VenomTurnAbilityRule.Build(RuleContext, Entity)
end

return Match3Failure.Expose(Match3VenomEntityRule)

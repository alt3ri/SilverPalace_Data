local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AttackImmuneTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3AttackImmuneTraitRule")
local Match3PodEntityRule = {
  movable = true,
  collectible = true,
  traits = {
    "AttackImmune"
  }
}

function Match3PodEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  return Match3AttackImmuneTraitRule.Hit()
end

return Match3Failure.Expose(Match3PodEntityRule)

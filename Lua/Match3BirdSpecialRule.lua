local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ColorAttackAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3ColorAttackAbilityRule")
local Match3BirdSpecialRule = {}

function Match3BirdSpecialRule.Activate(RuleContext)
  return Match3ColorAttackAbilityRule.Build(RuleContext, RuleContext:MostColor())
end

return Match3Failure.Expose(Match3BirdSpecialRule)

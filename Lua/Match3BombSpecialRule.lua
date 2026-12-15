local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AreaAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3AreaAbilityRule")
local Match3BombSpecialRule = {}

function Match3BombSpecialRule.Activate(RuleContext, Entity, Cell)
  return Match3AreaAbilityRule.Build(RuleContext, Cell.r, Cell.c, 1)
end

return Match3Failure.Expose(Match3BombSpecialRule)

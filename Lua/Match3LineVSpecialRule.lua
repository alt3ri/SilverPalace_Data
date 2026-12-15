local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LineAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3LineAbilityRule")
local Match3LineVSpecialRule = {}

function Match3LineVSpecialRule.Activate(RuleContext, Entity, Cell)
  return Match3LineAbilityRule.Build(RuleContext, Cell.r, Cell.c, false, true, "Line")
end

return Match3Failure.Expose(Match3LineVSpecialRule)

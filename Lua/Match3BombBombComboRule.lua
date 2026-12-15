local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AreaAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3AreaAbilityRule")
local Match3BombBombComboRule = {}

function Match3BombBombComboRule.Build(RuleContext, SourceCell, TargetCell)
  return Match3AreaAbilityRule.Build(RuleContext, TargetCell.r, TargetCell.c, 2)
end

return Match3Failure.Expose(Match3BombBombComboRule)

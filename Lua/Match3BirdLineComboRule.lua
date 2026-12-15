local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ColorConvertAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3ColorConvertAbilityRule")
local Match3BirdLineComboRule = {}

function Match3BirdLineComboRule.Build(RuleContext, SourceCell, TargetCell)
  local Entity = SourceCell.content.special == "Bird" and TargetCell.content or SourceCell.content
  return Match3ColorConvertAbilityRule.Build(RuleContext, Entity.color, Entity.special, true)
end

return Match3Failure.Expose(Match3BirdLineComboRule)

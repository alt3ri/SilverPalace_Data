local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LineLineComboRule = {}

function Match3LineLineComboRule.Build(RuleContext, SourceCell, TargetCell)
  local Targets = {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    if Cell.r == TargetCell.r or Cell.c == TargetCell.c then
      Targets[#Targets + 1] = Cell
    end
  end
  return RuleContext:Attack(Targets, "special", {AttackClass = "Line"})
end

return Match3Failure.Expose(Match3LineLineComboRule)

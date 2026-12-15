local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LineBombComboRule = {}

function Match3LineBombComboRule.Build(RuleContext, SourceCell, TargetCell)
  local Targets = {}
  for _, Cell in ipairs(RuleContext:Cells()) do
    if math.abs(Cell.r - TargetCell.r) <= 1 or math.abs(Cell.c - TargetCell.c) <= 1 then
      Targets[#Targets + 1] = Cell
    end
  end
  return RuleContext:Attack(Targets, "special", {AttackClass = "Line"})
end

return Match3Failure.Expose(Match3LineBombComboRule)

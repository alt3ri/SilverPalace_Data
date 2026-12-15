local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AreaAbilityRule = {}

function Match3AreaAbilityRule.Build(RuleContext, RowIndex, ColumnIndex, Radius)
  local Cells = {}
  for CurrentRowIndex = RowIndex - Radius, RowIndex + Radius do
    for CurrentColumnIndex = ColumnIndex - Radius, ColumnIndex + Radius do
      if RuleContext:Get(CurrentRowIndex, CurrentColumnIndex) then
        Cells[#Cells + 1] = {r = CurrentRowIndex, c = CurrentColumnIndex}
      end
    end
  end
  return RuleContext:Attack(Cells, "special")
end

return Match3Failure.Expose(Match3AreaAbilityRule)

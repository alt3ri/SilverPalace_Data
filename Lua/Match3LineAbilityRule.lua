local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LineAbilityRule = {}

function Match3LineAbilityRule.Build(RuleContext, RowIndex, ColumnIndex, Horizontal, RespectStop, AttackClass)
  local Targets = {
    {r = RowIndex, c = ColumnIndex}
  }
  for _, Sign in ipairs({-1, 1}) do
    local CurrentRowIndex, CurrentColumnIndex = RowIndex, ColumnIndex
    while true do
      local NextRowIndex = CurrentRowIndex + (Horizontal and 0 or Sign)
      local NextColumnIndex = CurrentColumnIndex + (Horizontal and Sign or 0)
      if RespectStop and RuleContext.BlocksEdge and RuleContext:BlocksEdge(CurrentRowIndex, CurrentColumnIndex, NextRowIndex, NextColumnIndex, "blocksLine") then
        break
      end
      CurrentRowIndex = CurrentRowIndex + (Horizontal and 0 or Sign)
      CurrentColumnIndex = CurrentColumnIndex + (Horizontal and Sign or 0)
      local Cell = RuleContext:Get(CurrentRowIndex, CurrentColumnIndex)
      if not Cell then
        break
      end
      Targets[#Targets + 1] = {r = CurrentRowIndex, c = CurrentColumnIndex}
      if RespectStop and RuleContext:Query(CurrentRowIndex, CurrentColumnIndex, "lineStop") then
        break
      end
    end
  end
  return RuleContext:Attack(Targets, "special", {AttackClass = AttackClass})
end

return Match3Failure.Expose(Match3LineAbilityRule)

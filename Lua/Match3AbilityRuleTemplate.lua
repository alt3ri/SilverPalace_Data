local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AbilityRuleTemplate = {}

function Match3AbilityRuleTemplate.Build(RuleContext, RowIndex, ColumnIndex)
  if not RuleContext:Get(RowIndex, ColumnIndex) then
    return Match3Failure.Reject("\231\155\174\230\160\135\232\182\138\231\149\140")
  end
  return RuleContext:Attack({
    {r = RowIndex, c = ColumnIndex}
  }, "special")
end

return Match3Failure.Expose(Match3AbilityRuleTemplate)

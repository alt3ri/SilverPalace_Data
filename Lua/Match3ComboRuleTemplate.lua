local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ComboRuleTemplate = {}

function Match3ComboRuleTemplate.Build(RuleContext, First, Second)
  return RuleContext:Attack({First, Second}, "special")
end

return Match3Failure.Expose(Match3ComboRuleTemplate)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SpecialRuleTemplate = {}

function Match3SpecialRuleTemplate.Activate(RuleContext, Entity, Cell)
  return RuleContext:Attack({
    {
      r = Cell.r,
      c = Cell.c
    }
  }, "special")
end

return Match3Failure.Expose(Match3SpecialRuleTemplate)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ItemRuleTemplate = {}

function Match3ItemRuleTemplate.Build(RuleContext, Command)
  local Cell = RuleContext:Get(Command.r, Command.c)
  if not Cell or not not Cell.hole then
    return Match3Failure.Reject("\230\151\160\230\149\136\231\155\174\230\160\135")
  end
  return RuleContext:Attack({Cell}, "item")
end

return Match3Failure.Expose(Match3ItemRuleTemplate)

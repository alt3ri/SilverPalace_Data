local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LineAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3LineAbilityRule")
local Match3RocketVItemRule = {}

function Match3RocketVItemRule.Build(RuleContext, Command)
  local Cell = RuleContext:Get(Command.r, Command.c)
  if not Cell or not not Cell.hole then
    return Match3Failure.Reject("\231\129\171\231\174\173\231\155\174\230\160\135\232\182\138\231\149\140/\231\169\186\230\180\158")
  end
  return Match3LineAbilityRule.Build(RuleContext, Command.r, Command.c, false, false)
end

return Match3Failure.Expose(Match3RocketVItemRule)

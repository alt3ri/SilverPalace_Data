local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3DigDepthGoalRule = {}

function Match3DigDepthGoalRule.Validate(Goal, Level)
  if not Level.digMode or not (Goal.count <= Level.rows - 9) then
    return Match3Failure.Reject("DigDepth\231\155\174\230\160\135\233\156\128\232\166\129\230\140\150\229\156\176\230\168\161\229\188\143\228\184\148\228\184\141\232\182\133\232\191\135\229\143\175\230\142\168\232\191\155\230\183\177\229\186\166")
  end
  if Goal.type ~= nil or nil ~= Goal.color then
    return Match3Failure.Reject("DigDepth\228\184\141\230\142\165\229\143\151\229\174\158\228\189\147\231\177\187\229\158\139\230\136\150\233\162\156\232\137\178\231\173\155\233\128\137")
  end
end

function Match3DigDepthGoalRule.Count(Goal, Event)
  return Event.kind == "digAdvanced" and Event.amount or 0
end

return Match3Failure.Expose(Match3DigDepthGoalRule)

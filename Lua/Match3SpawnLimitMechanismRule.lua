local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SpawnLimitMechanismRule = {}

function Match3SpawnLimitMechanismRule.Allows(RuleContext, Entry, Produced)
  if Entry.totalMax and Produced >= Entry.totalMax then
    return false
  end
  if Entry.aliveMax then
    local Count = 0
    for _, Cell in ipairs(RuleContext:Cells()) do
      if Cell.content and Cell.content.type == Entry.entity.type then
        Count = Count + 1
      end
    end
    if Count >= Entry.aliveMax then
      return false
    end
  end
  return true
end

return Match3Failure.Expose(Match3SpawnLimitMechanismRule)

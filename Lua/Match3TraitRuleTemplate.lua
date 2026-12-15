local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3TraitRuleTemplate = {}

function Match3TraitRuleTemplate.Query(Property, Entity, Slot)
  if "movable" == Property then
    return false
  end
  return nil
end

return Match3Failure.Expose(Match3TraitRuleTemplate)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3MechanismRuleTemplate = {}

function Match3MechanismRuleTemplate.Query(Level, Cell, Property)
  return nil
end

return Match3Failure.Expose(Match3MechanismRuleTemplate)

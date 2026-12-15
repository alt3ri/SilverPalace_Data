local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LineStopTraitRule = {}

function Match3LineStopTraitRule.Query(Property)
  if "lineStop" == Property then
    return true
  end
end

return Match3Failure.Expose(Match3LineStopTraitRule)

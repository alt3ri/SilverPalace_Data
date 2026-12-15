local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ContentLockTraitRule = {}

function Match3ContentLockTraitRule.Query(Property)
  if "visuallyLocked" == Property then
    return true
  end
  if "movable" == Property or "specialConvertible" == Property or "throwTarget" == Property then
    return false
  end
end

return Match3Failure.Expose(Match3ContentLockTraitRule)

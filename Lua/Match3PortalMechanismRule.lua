local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3PortalMechanismRule = {}

function Match3PortalMechanismRule.Destination(Level, RowIndex, ColumnIndex)
  local Target = (Level.portals or {})[RowIndex .. "," .. ColumnIndex]
  if Target then
    return Target.r, Target.c
  end
  return RowIndex + 1, ColumnIndex
end

return Match3Failure.Expose(Match3PortalMechanismRule)

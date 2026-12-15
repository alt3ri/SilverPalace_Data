local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3CollectorMechanismRule = {}

function Match3CollectorMechanismRule.Accepts(Level, Cell, Entity)
  local Types = (Level.collectors or {})[Cell.r .. "," .. Cell.c]
  for _, Name in ipairs(Types or {}) do
    if Name == Entity.type then
      return true
    end
  end
  return false
end

return Match3Failure.Expose(Match3CollectorMechanismRule)

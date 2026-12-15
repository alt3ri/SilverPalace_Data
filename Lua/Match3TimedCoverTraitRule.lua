local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3TimedCoverTraitRule = {}

function Match3TimedCoverTraitRule.Query(Property, Entity)
  local bClosed = 1 == Entity.state
  if "acceptsContent" == Property or "attackTransparent" == Property then
    return not bClosed
  end
  if "visuallyLocked" == Property then
    return bClosed
  end
  if bClosed and ("movable" == Property or "matchable" == Property or "colorAttackTarget" == Property or "specialConvertible" == Property or "throwTarget" == Property or "collectible" == Property) then
    return false
  end
end

return Match3Failure.Expose(Match3TimedCoverTraitRule)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3MobileCoverTraitRule = {}

function Match3MobileCoverTraitRule.Query(Property, Entity, Slot)
  if "cover" ~= Slot then
    return nil
  end
  if "followsContent" == Property or "visuallyLocked" == Property then
    return true
  end
  if "swappable" == Property or "matchable" == Property or "shuffleable" == Property or "specialConvertible" == Property or "throwTarget" == Property or "collectible" == Property then
    return false
  end
end

return Match3Failure.Expose(Match3MobileCoverTraitRule)

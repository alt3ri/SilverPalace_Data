local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3IndependentPartTraitRule = {}

function Match3IndependentPartTraitRule.Hit(PartEntity)
  local HitResult = {}
  if not PartEntity.partCleared then
    HitResult.loss = 1
    HitResult.patch = {partCleared = true}
  end
  return HitResult
end

return Match3Failure.Expose(Match3IndependentPartTraitRule)

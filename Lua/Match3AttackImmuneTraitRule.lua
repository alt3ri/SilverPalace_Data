local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AttackImmuneTraitRule = {}

function Match3AttackImmuneTraitRule.Hit()
  local HitResult = {blocks = true, feedback = "Immune"}
  return HitResult
end

return Match3Failure.Expose(Match3AttackImmuneTraitRule)

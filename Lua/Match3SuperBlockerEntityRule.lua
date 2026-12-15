local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AttackImmuneTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3AttackImmuneTraitRule")
local Match3SuperBlockerEntityRule = {
  traits = {
    "AttackImmune"
  }
}

function Match3SuperBlockerEntityRule.Hit()
  return Match3AttackImmuneTraitRule.Hit()
end

return Match3Failure.Expose(Match3SuperBlockerEntityRule)

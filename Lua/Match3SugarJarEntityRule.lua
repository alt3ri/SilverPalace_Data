local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LayeredTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3LayeredTraitRule")
local Match3SugarJarEntityRule = {
  traits = {
    "Layered",
    "AdjacentHit"
  },
  movable = true,
  maxHp = 3,
  attackTarget = true
}

function Match3SugarJarEntityRule.Hit(RuleContext, Entity)
  return Match3LayeredTraitRule.Hit(Entity)
end

return Match3Failure.Expose(Match3SugarJarEntityRule)

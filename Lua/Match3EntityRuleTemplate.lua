local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LayeredTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3LayeredTraitRule")
local Match3EntityRuleTemplate = {
  maxHp = 2,
  traits = {
    "Layered",
    "AdjacentHit"
  }
}

function Match3EntityRuleTemplate.Hit(RuleContext, Entity, Cell, HitRequest)
  return Match3LayeredTraitRule.Hit(Entity)
end

return Match3Failure.Expose(Match3EntityRuleTemplate)

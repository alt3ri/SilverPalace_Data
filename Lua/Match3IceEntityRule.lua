local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LayeredTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3LayeredTraitRule")
local Match3IceEntityRule = {
  slot = "ground",
  traits = {"Layered"},
  maxHp = 3,
  attackTarget = true,
  rescueBlocker = true
}

function Match3IceEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {blocks = true}
  if HitRequest.source ~= "adjacent" then
    HitResult = Match3LayeredTraitRule.Hit(Entity)
  end
  return HitResult
end

return Match3Failure.Expose(Match3IceEntityRule)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LayeredTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3LayeredTraitRule")
local Match3CageEntityRule = {
  slot = "cover",
  traits = {
    "ContentLock",
    "Layered"
  },
  maxHp = 1,
  attackTarget = true
}

function Match3CageEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {blocks = true}
  if HitRequest.source ~= "adjacent" then
    HitResult = Match3LayeredTraitRule.Hit(Entity)
    HitResult.blocks = HitRequest.source ~= "match"
  end
  return HitResult
end

return Match3Failure.Expose(Match3CageEntityRule)

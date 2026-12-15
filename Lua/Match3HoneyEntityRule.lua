local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LayeredTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3LayeredTraitRule")
local Match3HoneyEntityRule = {
  slot = "cover",
  traits = {
    "ContentLock",
    "Layered",
    "AdjacentHit"
  },
  maxHp = 1,
  attackTarget = true
}

function Match3HoneyEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = Match3LayeredTraitRule.Hit(Entity)
  local bContinueToContent = HitRequest.source == "match" or HitRequest.source == "special" and HitRequest.layerPolicy == "CoverAndContentV1"
  HitResult.blocks = not bContinueToContent
  return HitResult
end

return Match3Failure.Expose(Match3HoneyEntityRule)

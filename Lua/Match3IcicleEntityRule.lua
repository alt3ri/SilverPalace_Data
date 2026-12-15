local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LayeredTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3LayeredTraitRule")
local Match3IcicleEntityRule = {
  slot = "edge",
  digEdgePolicy = "VisibleEndpointV1",
  maxHp = 5,
  traits = {"Layered"},
  blocksSwap = true,
  blocksFall = true,
  blocksLine = true,
  blocksCover = true,
  runtimeFields = {edgeAxis = true}
}

function Match3IcicleEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  if HitRequest.source == "adjacent" then
    local IgnoredHit = {}
    return IgnoredHit
  end
  return Match3LayeredTraitRule.Hit(Entity)
end

return Match3Failure.Expose(Match3IcicleEntityRule)

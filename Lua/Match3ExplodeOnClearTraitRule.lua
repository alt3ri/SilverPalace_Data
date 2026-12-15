local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3LayeredTraitRule = require(Match3ModulePath .. "Rules/Traits/Match3LayeredTraitRule")
local Match3AreaAbilityRule = require(Match3ModulePath .. "Rules/Abilities/Match3AreaAbilityRule")
local Match3ExplodeOnClearTraitRule = {}

function Match3ExplodeOnClearTraitRule.Hit(RuleContext, Entity, Cell, Radius)
  if not (type(Radius) == "number" and 0 == Radius % 1 and Radius >= 1) or not (Radius <= 9) then
    return Match3Failure.Reject("\230\184\133\233\153\164\231\136\134\231\130\184\229\141\138\229\190\132\230\151\160\230\149\136")
  end
  local HitResult = Match3LayeredTraitRule.Hit(Entity)
  if HitResult.remove then
    HitResult.effects = Match3AreaAbilityRule.Build(RuleContext, Cell.r, Cell.c, Radius)
  end
  return HitResult
end

return Match3Failure.Expose(Match3ExplodeOnClearTraitRule)

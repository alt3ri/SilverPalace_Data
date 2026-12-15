local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3FootprintOwnerTraitRule = require(Match3ModulePath .. "Rules/Traits/Match3FootprintOwnerTraitRule")
local Match3UncoverRescueAbilityRule = require(Match3ModulePath .. "Rules/Abilities/Match3UncoverRescueAbilityRule")
local Match3SeaBearEntityRule = {
  slot = "underlay",
  traits = {
    "FootprintOwner"
  },
  configFields = {state = true},
  footprints = {
    [0] = {rows = 3, cols = 3}
  },
  rescuable = true
}

function Match3SeaBearEntityRule.Validate(Entity, Catalog)
  Match3FootprintOwnerTraitRule.Validate(Entity, Catalog)
end

function Match3SeaBearEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {}
  return HitResult
end

function Match3SeaBearEntityRule.Stable(RuleContext, Entity, Cell)
  return Match3UncoverRescueAbilityRule.Build(RuleContext, Entity, Cell, "underlay")
end

Match3SeaBearEntityRule.InitialStable = Match3SeaBearEntityRule.Stable
return Match3Failure.Expose(Match3SeaBearEntityRule)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3FootprintOwnerTraitRule = require(Match3ModulePath .. "Rules/Traits/Match3FootprintOwnerTraitRule")
local Match3UncoverRescueAbilityRule = require(Match3ModulePath .. "Rules/Abilities/Match3UncoverRescueAbilityRule")
local Match3SeaSealEntityRule = {
  slot = "underlay",
  traits = {
    "FootprintOwner"
  },
  configFields = {state = true},
  footprints = {
    [0] = {rows = 2, cols = 3},
    [10] = {rows = 3, cols = 2}
  },
  rescuable = true
}

function Match3SeaSealEntityRule.Validate(Entity, Catalog)
  Match3FootprintOwnerTraitRule.Validate(Entity, Catalog)
end

function Match3SeaSealEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {}
  return HitResult
end

function Match3SeaSealEntityRule.Stable(RuleContext, Entity, Cell)
  return Match3UncoverRescueAbilityRule.Build(RuleContext, Entity, Cell, "underlay")
end

Match3SeaSealEntityRule.InitialStable = Match3SeaSealEntityRule.Stable
return Match3Failure.Expose(Match3SeaSealEntityRule)

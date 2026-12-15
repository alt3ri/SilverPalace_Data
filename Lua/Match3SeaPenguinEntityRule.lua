local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3FootprintOwnerTraitRule = require(Match3ModulePath .. "Rules/Traits/Match3FootprintOwnerTraitRule")
local Match3UncoverRescueAbilityRule = require(Match3ModulePath .. "Rules/Abilities/Match3UncoverRescueAbilityRule")
local Match3SeaPenguinEntityRule = {
  slot = "underlay",
  traits = {
    "FootprintOwner"
  },
  configFields = {state = true},
  footprints = {
    [0] = {rows = 2, cols = 1},
    [10] = {rows = 1, cols = 2}
  },
  rescuable = true
}

function Match3SeaPenguinEntityRule.Validate(Entity, Catalog)
  Match3FootprintOwnerTraitRule.Validate(Entity, Catalog)
end

function Match3SeaPenguinEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {}
  return HitResult
end

function Match3SeaPenguinEntityRule.Stable(RuleContext, Entity, Cell)
  return Match3UncoverRescueAbilityRule.Build(RuleContext, Entity, Cell, "underlay")
end

Match3SeaPenguinEntityRule.InitialStable = Match3SeaPenguinEntityRule.Stable
return Match3Failure.Expose(Match3SeaPenguinEntityRule)

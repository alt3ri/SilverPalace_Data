local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ChargedReleaseTraitRule = require(Match3ModulePath .. "Rules/Traits/Match3ChargedReleaseTraitRule")
local Match3WeightedSpawnAbilityRule = require(Match3ModulePath .. "Rules/Abilities/Match3WeightedSpawnAbilityRule")
local Match3SpecialBoxEntityRule = {
  movable = true,
  attackTarget = true,
  maxHp = 3,
  traits = {
    "AdjacentHit",
    "ChargedRelease"
  },
  configFields = {itemBuilders = true}
}

function Match3SpecialBoxEntityRule.Validate(Entity, Catalog, Depth)
  Match3WeightedSpawnAbilityRule.ValidateBuilders(Entity.itemBuilders, Catalog, Depth)
end

function Match3SpecialBoxEntityRule.Query(Property, Entity)
  if Entity.ready and ("movable" == Property or "attackTarget" == Property) then
    return false
  end
end

function Match3SpecialBoxEntityRule.Hit(RuleContext, Entity)
  return Match3ChargedReleaseTraitRule.Hit(Entity)
end

function Match3SpecialBoxEntityRule.Stable(RuleContext, Entity, Cell)
  local Requests = {}
  if Entity.ready then
    Requests[1] = {
      kind = "release",
      id = Entity.id,
      r = Cell.r,
      c = Cell.c,
      slot = "content",
      ability = "WeightedSpawn",
      parameters = {
        builders = Entity.itemBuilders
      }
    }
  end
  return Requests
end

return Match3Failure.Expose(Match3SpecialBoxEntityRule)

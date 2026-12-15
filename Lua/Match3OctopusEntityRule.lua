local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3AttackImmuneTraitRule = require(Match3ModulePath .. "Rules/Traits/Match3AttackImmuneTraitRule")
local Match3VenomTurnAbilityRule = require(Match3ModulePath .. "Rules/Abilities/Match3VenomTurnAbilityRule")
local Match3TimedFreezeTraitRule = require(Match3ModulePath .. "Rules/Traits/Match3TimedFreezeTraitRule")
local Match3OctopusEntityRule = {
  traits = {
    "AttackImmune",
    "TimedFreeze"
  },
  configFields = {
    frozen = true,
    freezePolicy = true,
    freezeDurationTurns = true,
    freezeTurnsRemaining = true,
    crushPolicy = true
  },
  runtimeFields = {frozen = true, freezeTurnsRemaining = true}
}

function Match3OctopusEntityRule.Validate(Entity)
  Match3TimedFreezeTraitRule.Validate(Entity)
  if Entity.crushPolicy ~= nil and Entity.crushPolicy ~= "SpecialCrushV1" then
    return Match3Failure.Reject("Octopus.crushPolicy\230\156\170\231\159\165")
  end
end

function Match3OctopusEntityRule.Query(Property, Entity)
  if "venomSource" == Property then
    return Entity.frozen ~= true
  end
end

function Match3OctopusEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  if Entity.crushPolicy == "SpecialCrushV1" and HitRequest.source == "special" and HitRequest.attackClass == "Crush" then
    local HitResult = {
      remove = true,
      loss = 1,
      blocks = true
    }
    return HitResult
  end
  return Match3TimedFreezeTraitRule.Hit(Entity, HitRequest) or Match3AttackImmuneTraitRule.Hit()
end

function Match3OctopusEntityRule.Turn(RuleContext, Entity, Cell)
  local Requests = Match3TimedFreezeTraitRule.Turn(RuleContext, Entity, Cell)
  for _, Request in ipairs(Match3VenomTurnAbilityRule.Build(RuleContext, Entity)) do
    Requests[#Requests + 1] = Request
  end
  return Requests
end

return Match3Failure.Expose(Match3OctopusEntityRule)

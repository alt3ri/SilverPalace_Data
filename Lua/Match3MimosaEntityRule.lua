local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3DirectionalCoverAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3DirectionalCoverAbilityRule")
local Match3MimosaEntityRule = {
  traits = {
    "AdjacentHit"
  },
  attackTarget = true,
  allowsGoal = false,
  allowsDigGate = false,
  configFields = {state = true, growthPolicy = true},
  directionalCover = {memberType = "MimosaVine", maxGrowth = 2},
  digDirectionalCoverPolicy = "ActiveOwnerChainV1"
}

function Match3MimosaEntityRule.Validate(Entity)
  if 0 ~= Entity.state and 10 ~= Entity.state and 20 ~= Entity.state and 30 ~= Entity.state then
    return Match3Failure.Reject("Mimosa.state\229\191\133\233\161\187\230\152\190\229\188\143\228\184\1860/10/20/30")
  end
  if Entity.growthPolicy ~= "ValidSwapEndV1" then
    return Match3Failure.Reject("Mimosa.growthPolicy\229\191\133\233\161\187\230\152\190\229\188\143ValidSwapEndV1")
  end
  if Entity.hp ~= nil or nil ~= Entity.color or nil ~= Entity.special or nil ~= Entity.throwCount then
    return Match3Failure.Reject("Mimosa\230\178\161\230\156\137\232\128\144\228\185\133/\233\162\156\232\137\178/\231\137\185\230\174\138\230\163\139\229\173\144/\230\138\149\230\148\190\230\149\176\233\135\143")
  end
end

function Match3MimosaEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {
    reaction = "DirectionalCover",
    feedback = "StateChange",
    effects = Match3DirectionalCoverAbilityRule.Build(RuleContext, Entity, Cell, "retract", true, HitRequest.attack)
  }
  return HitResult
end

function Match3MimosaEntityRule.Turn(RuleContext, Entity, Cell)
  local Requests = {}
  if RuleContext:Status() == "playing" and not RuleContext:HasEntityEvent("coverRetracted", Entity.id) then
    Requests = Match3DirectionalCoverAbilityRule.Build(RuleContext, Entity, Cell, "grow")
  end
  return Requests
end

return Match3Failure.Expose(Match3MimosaEntityRule)

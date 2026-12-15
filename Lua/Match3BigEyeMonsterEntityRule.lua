local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ChargedReleaseTraitRule = require(Match3ModulePath .. "Rules/Traits/Match3ChargedReleaseTraitRule")
local Match3SameColorLineAbilityRule = require(Match3ModulePath .. "Rules/Abilities/Match3SameColorLineAbilityRule")
local Match3BigEyeMonsterEntityRule = {
  movable = true,
  matchable = true,
  attackTarget = true,
  maxHp = 4,
  traits = {
    "ChargedRelease"
  },
  configFields = {
    selectionPolicy = true,
    lineSpecials = true,
    releasePolicy = true,
    activationScope = true
  },
  runtimeFields = {hp = true, ready = true},
  allowsGoal = false
}

function Match3BigEyeMonsterEntityRule.Validate(Entity)
  Match3SameColorLineAbilityRule.Validate(Entity)
  if Entity.releasePolicy ~= "KeepAndRechargeV1" and Entity.releasePolicy ~= "RemoveOnReleaseV1" then
    return Match3Failure.Reject("BigEyeMonster.releasePolicy\229\191\133\233\161\187\230\152\190\229\188\143\233\128\137\230\139\169")
  end
  if Entity.activationScope ~= "CommandV1" then
    return Match3Failure.Reject("BigEyeMonster.activationScope\229\191\133\233\161\187\230\152\190\229\188\143CommandV1")
  end
  if Entity.special ~= nil or nil ~= Entity.throwCount then
    return Match3Failure.Reject("\229\164\167\231\156\188\228\187\148\228\184\141\232\131\189\230\137\191\232\189\189\229\138\168\231\137\169\231\137\185\230\174\138\230\163\139\229\173\144\230\136\150\230\138\149\230\148\190\230\149\176\233\135\143")
  end
  if nil ~= Entity.ready and type(Entity.ready) ~= "boolean" then
    return Match3Failure.Reject("ready\229\143\170\232\131\189\228\184\186\229\184\131\229\176\148\232\191\144\232\161\140\230\128\129")
  end
end

function Match3BigEyeMonsterEntityRule.Query(Property, Entity)
  if Entity.ready and ("matchable" == Property or "attackTarget" == Property) then
    return false
  end
end

function Match3BigEyeMonsterEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {blocks = true}
  if HitRequest.source ~= "adjacent" then
    HitResult = Match3ChargedReleaseTraitRule.Hit(Entity)
  end
  return HitResult
end

function Match3BigEyeMonsterEntityRule.Stable(RuleContext, Entity, Cell)
  local Requests = {}
  if Entity.ready and 0 == RuleContext:CountEntityEvents("reacted", Entity.id) then
    Requests[1] = {
      kind = "stableAbility",
      id = Entity.id,
      r = Cell.r,
      c = Cell.c,
      slot = "content",
      ability = "SameColorLine",
      reaction = "SameColorLine",
      removeSource = Entity.releasePolicy == "RemoveOnReleaseV1",
      resetPatch = Entity.releasePolicy == "KeepAndRechargeV1" and {hp = 4, ready = false} or nil,
      parameters = {
        selectionPolicy = Entity.selectionPolicy,
        lineSpecials = Entity.lineSpecials
      }
    }
  end
  return Requests
end

return Match3Failure.Expose(Match3BigEyeMonsterEntityRule)

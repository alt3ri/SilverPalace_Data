local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ChargedReleaseTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3ChargedReleaseTraitRule")
local Match3MissileEntityRule = {
  movable = true,
  attackTarget = true,
  maxHp = 3,
  traits = {
    "AdjacentHit",
    "ChargedRelease"
  },
  configFields = {attackCount = true}
}

function Match3MissileEntityRule.Validate(Entity)
  if Entity.attackCount ~= nil and (not (type(Entity.attackCount) == "number" and 0 == Entity.attackCount % 1 and Entity.attackCount >= 1) or not (Entity.attackCount <= 81)) then
    return Match3Failure.Reject("Missile.attackCount\229\191\133\233\161\187\228\184\1861\226\128\14881\230\149\180\230\149\176")
  end
end

function Match3MissileEntityRule.Query(Property, Entity)
  if "attackTarget" == Property and Entity.ready then
    return false
  end
end

function Match3MissileEntityRule.Hit(RuleContext, Entity)
  return Match3ChargedReleaseTraitRule.Hit(Entity)
end

function Match3MissileEntityRule.Stable(RuleContext, Entity, Cell)
  local EffectRequests = {}
  if Entity.ready then
    EffectRequests[1] = {
      kind = "release",
      id = Entity.id,
      r = Cell.r,
      c = Cell.c,
      slot = "content",
      ability = "TargetAttack",
      parameters = {
        count = Entity.attackCount or 1
      }
    }
  end
  return EffectRequests
end

return Match3Failure.Expose(Match3MissileEntityRule)

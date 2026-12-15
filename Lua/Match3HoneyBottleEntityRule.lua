local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ChargedReleaseTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3ChargedReleaseTraitRule")
local Match3HoneyBottleEntityRule = {
  movable = true,
  attackTarget = true,
  maxHp = 3,
  traits = {
    "AdjacentHit",
    "ChargedRelease"
  },
  configFields = {honeys = true}
}

function Match3HoneyBottleEntityRule.Validate(Entity)
  if Entity.honeys ~= nil and (not (type(Entity.honeys) == "number" and 0 == Entity.honeys % 1 and Entity.honeys >= 1) or not (Entity.honeys <= 270)) then
    return Match3Failure.Reject("HoneyBottle.honeys\229\191\133\233\161\187\228\184\1861\226\128\148270\230\149\180\230\149\176")
  end
end

function Match3HoneyBottleEntityRule.Query(Property, Entity)
  if Entity.ready and ("movable" == Property or "attackTarget" == Property) then
    return false
  end
end

function Match3HoneyBottleEntityRule.Hit(RuleContext, Entity)
  return Match3ChargedReleaseTraitRule.Hit(Entity)
end

function Match3HoneyBottleEntityRule.Stable(RuleContext, Entity, Cell)
  local Requests = {}
  if Entity.ready then
    Requests[1] = {
      kind = "release",
      id = Entity.id,
      r = Cell.r,
      c = Cell.c,
      slot = "content",
      ability = "CoverScatter",
      parameters = {
        spec = {type = "Honey", hp = 1},
        count = Entity.honeys or 1,
        overflowCredit = true
      }
    }
  end
  return Requests
end

return Match3Failure.Expose(Match3HoneyBottleEntityRule)

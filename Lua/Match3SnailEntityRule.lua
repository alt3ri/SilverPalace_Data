local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AttackImmuneTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3AttackImmuneTraitRule")
local Match3SnailEntityRule = {
  routeActor = true,
  goalKinds = {ExitCollect = true},
  configFields = {routeId = true, nodeIndex = true},
  traits = {
    "AttackImmune"
  }
}

function Match3SnailEntityRule.Validate(Entity)
  if not (type(Entity.routeId) == "string" and #Entity.routeId > 0) or not (#Entity.routeId <= 128) then
    return Match3Failure.Reject("\232\156\151\231\137\155routeId\230\151\160\230\149\136")
  end
  if type(Entity.nodeIndex) ~= "number" or 0 ~= Entity.nodeIndex % 1 or not (Entity.nodeIndex >= 1) then
    return Match3Failure.Reject("\232\156\151\231\137\155nodeIndex\230\151\160\230\149\136")
  end
  if Entity.hp ~= nil or nil ~= Entity.color or nil ~= Entity.special then
    return Match3Failure.Reject("\232\156\151\231\137\155\228\184\141\228\189\191\231\148\168hp/\233\162\156\232\137\178/\231\137\185\230\174\138\230\163\139\229\173\144")
  end
end

function Match3SnailEntityRule.Query(Property, Entity)
  if "collectible" == Property then
    return true
  end
end

function Match3SnailEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  return Match3AttackImmuneTraitRule.Hit()
end

return Match3Failure.Expose(Match3SnailEntityRule)

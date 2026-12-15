local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AnimalEntityRule = {
  routeLightSource = true,
  routeDisplaceable = true,
  movable = true,
  matchable = true,
  shuffleable = true,
  specialConvertible = true,
  specialHost = true,
  throwTarget = true,
  attackTarget = true,
  coverHost = true,
  traits = {}
}

function Match3AnimalEntityRule.Query(Property, Entity)
  if "matchable" == Property and Entity.special == "Bird" then
    return false
  end
  if ("specialConvertible" == Property or "throwTarget" == Property) and Entity.special then
    return false
  end
end

function Match3AnimalEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {blocks = true}
  if HitRequest.source ~= "adjacent" then
    HitResult = {
      remove = true,
      loss = 1,
      activate = Entity.special ~= nil
    }
  end
  return HitResult
end

return Match3Failure.Expose(Match3AnimalEntityRule)

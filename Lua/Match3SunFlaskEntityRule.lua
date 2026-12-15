local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ExplodeOnClearTraitRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Traits/Match3ExplodeOnClearTraitRule")
local Match3SunFlaskEntityRule = {
  traits = {
    "Layered",
    "AdjacentHit",
    "ExplodeOnClear"
  },
  movable = true,
  attackTarget = true,
  maxHp = 3,
  configFields = {movementPolicy = true}
}

function Match3SunFlaskEntityRule.Validate(Entity)
  if Entity.movementPolicy ~= "Fixed" and Entity.movementPolicy ~= "FallAndSwap" then
    return Match3Failure.Reject("SunFlask.movementPolicy\229\191\133\233\161\187\230\152\190\229\188\143\228\184\186Fixed\230\136\150FallAndSwap\239\188\155\229\174\152\230\150\185\231\167\187\229\138\168\230\128\167\229\190\133\231\161\174\232\174\164")
  end
  if Entity.color ~= nil or nil ~= Entity.special or nil ~= Entity.throwCount then
    return Match3Failure.Reject("SunFlask\228\184\141\233\133\141\231\189\174\229\138\168\231\137\169\233\162\156\232\137\178\227\128\129\231\137\185\230\174\138\230\163\139\229\173\144\230\136\150\230\138\149\230\148\190\230\149\176\233\135\143")
  end
end

function Match3SunFlaskEntityRule.Query(Property, Entity)
  if "movable" == Property or "swappable" == Property then
    return Entity.movementPolicy == "FallAndSwap"
  end
end

function Match3SunFlaskEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  return Match3ExplodeOnClearTraitRule.Hit(RuleContext, Entity, Cell, 1)
end

return Match3Failure.Expose(Match3SunFlaskEntityRule)

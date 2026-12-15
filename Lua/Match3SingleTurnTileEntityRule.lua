local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3AttackImmuneTraitRule = require(Match3ModulePath .. "Rules/Traits/Match3AttackImmuneTraitRule")
local Match3SingleTurnTileEntityRule = {
  slot = "cover",
  traits = {
    "TimedCover",
    "AttackImmune"
  },
  allowsEmptyContent = true,
  configFields = {
    state = true,
    countDownVal = true,
    turnEnabled = true
  },
  runtimeFields = {state = true, countDownVal = true}
}

function Match3SingleTurnTileEntityRule.Validate(Entity)
  if Entity.state ~= nil and 0 ~= Entity.state and 1 ~= Entity.state then
    return Match3Failure.Reject("SingleTurnTile.state\229\191\133\233\161\187\228\184\1860/1")
  end
  if nil ~= Entity.countDownVal and (not (type(Entity.countDownVal) == "number" and 0 == Entity.countDownVal % 1 and Entity.countDownVal >= 1) or not (Entity.countDownVal <= 3)) then
    return Match3Failure.Reject("SingleTurnTile.countDownVal\229\191\133\233\161\187\228\184\1861\226\128\1483\230\149\180\230\149\176")
  end
  if nil ~= Entity.turnEnabled and type(Entity.turnEnabled) ~= "boolean" then
    return Match3Failure.Reject("SingleTurnTile.turnEnabled\229\191\133\233\161\187\228\184\186\229\184\131\229\176\148")
  end
  if nil ~= Entity.hp then
    return Match3Failure.Reject("SingleTurnTile\228\184\141\232\131\189\231\148\168hp\232\161\168\231\164\186\229\128\146\232\174\161\230\151\182")
  end
end

function Match3SingleTurnTileEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {blocks = false}
  if 1 == Entity.state then
    HitResult = HitRequest.source == "adjacent" and {blocks = true} or Match3AttackImmuneTraitRule.Hit()
  end
  return HitResult
end

function Match3SingleTurnTileEntityRule.Turn(RuleContext, Entity, Cell)
  local Requests = {}
  if Entity.turnEnabled == false or RuleContext:Status() ~= "playing" then
    return Requests
  end
  local Count = Entity.countDownVal or 3
  local bFlip = Count <= 1
  Requests[1] = {
    kind = "patchEntity",
    id = Entity.id,
    slot = "cover",
    r = Cell.r,
    c = Cell.c,
    patch = {
      countDownVal = bFlip and 3 or Count - 1,
      state = bFlip and 1 - (Entity.state or 0) or Entity.state or 0
    },
    source = bFlip and "flip" or "countdown",
    feedback = bFlip and "StateChange" or nil
  }
  return Requests
end

return Match3Failure.Expose(Match3SingleTurnTileEntityRule)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BalloonEntityRule = {
  movable = true,
  matchable = true,
  attackTarget = true,
  traits = {},
  configFields = {countDownVal = true},
  runtimeFields = {countDownVal = true}
}

function Match3BalloonEntityRule.Validate(Entity)
  if not (type(Entity.countDownVal) == "number" and 0 == Entity.countDownVal % 1 and Entity.countDownVal >= 1) or not (Entity.countDownVal <= 999) then
    return Match3Failure.Reject("Balloon.countDownVal\229\191\133\233\161\187\228\184\1861\226\128\148999\230\149\180\230\149\176")
  end
  if Entity.hp ~= nil or nil ~= Entity.special then
    return Match3Failure.Reject("Balloon\230\178\161\230\156\137\232\128\144\228\185\133\230\136\150\229\138\168\231\137\169\231\137\185\230\174\138\230\163\139\229\173\144\231\138\182\230\128\129")
  end
end

function Match3BalloonEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {blocks = true}
  if HitRequest.source ~= "adjacent" then
    HitResult = {
      remove = true,
      loss = 1,
      movesDelta = RuleContext:Status() == "playing" and 5 or 0
    }
  end
  return HitResult
end

function Match3BalloonEntityRule.Turn(RuleContext, Entity, Cell)
  local Requests = {}
  if RuleContext:Status() ~= "playing" or RuleContext:HasEntityEvent("spawned", Entity.id) then
    return Requests
  end
  if Entity.countDownVal <= 1 then
    Requests[1] = {
      kind = "retire",
      id = Entity.id,
      slot = "content",
      r = Cell.r,
      c = Cell.c,
      source = "expired"
    }
  else
    Requests[1] = {
      kind = "patchEntity",
      id = Entity.id,
      slot = "content",
      r = Cell.r,
      c = Cell.c,
      patch = {
        countDownVal = Entity.countDownVal - 1
      },
      source = "countdown"
    }
  end
  return Requests
end

return Match3Failure.Expose(Match3BalloonEntityRule)

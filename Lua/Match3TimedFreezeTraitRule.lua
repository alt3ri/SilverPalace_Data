local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3TimedFreezeTraitRule = {}

function Match3TimedFreezeTraitRule.Validate(Entity)
  if Entity.frozen ~= nil and type(Entity.frozen) ~= "boolean" then
    return Match3Failure.Reject("frozen\229\191\133\233\161\187\228\184\186\229\184\131\229\176\148\229\128\188")
  end
  if nil ~= Entity.freezePolicy and Entity.freezePolicy ~= "LineFreezeV1" then
    return Match3Failure.Reject("\230\156\170\231\159\165freezePolicy")
  end
  if nil == Entity.freezePolicy then
    if nil ~= Entity.freezeDurationTurns or nil ~= Entity.freezeTurnsRemaining then
      return Match3Failure.Reject("\229\174\154\229\155\158\229\144\136\229\134\187\231\187\147\229\173\151\230\174\181\233\156\128\232\166\129\230\152\190\229\188\143freezePolicy=LineFreezeV1")
    end
    return
  end
  local Duration = Entity.freezeDurationTurns
  if not (type(Duration) == "number" and 0 == Duration % 1 and Duration >= 1) or not (Duration <= 99) then
    return Match3Failure.Reject("freezeDurationTurns\229\191\133\233\161\187\228\184\1861\226\128\14899\230\149\180\230\149\176\230\156\137\230\149\136\228\186\164\230\141\162\229\155\158\229\144\136")
  end
  local Remaining = Entity.freezeTurnsRemaining
  if nil ~= Remaining then
    if not (type(Remaining) == "number" and 0 == Remaining % 1 and Remaining >= 0) or not (Duration >= Remaining) then
      return Match3Failure.Reject("freezeTurnsRemaining\229\191\133\233\161\187\228\184\1860\226\128\148freezeDurationTurns\230\149\180\230\149\176")
    end
    if Remaining > 0 ~= (Entity.frozen == true) then
      return Match3Failure.Reject("\229\134\187\231\187\147\229\137\169\228\189\153\230\156\159\233\153\144\229\191\133\233\161\187\228\184\142frozen\228\184\128\232\135\180")
    end
  end
end

function Match3TimedFreezeTraitRule.Hit(Entity, HitRequest)
  if Entity.freezePolicy ~= "LineFreezeV1" or HitRequest.source ~= "special" or HitRequest.attackClass ~= "Line" then
    return nil
  end
  local HitResult = {
    blocks = true,
    patch = {
      frozen = true,
      freezeTurnsRemaining = Entity.freezeDurationTurns
    },
    reaction = "TimedFreeze",
    feedback = true == Entity.frozen and "Hit" or "StateChange"
  }
  return HitResult
end

function Match3TimedFreezeTraitRule.Turn(RuleContext, Entity, Cell)
  local Requests = {}
  if not (RuleContext:Status() == "playing" and Entity.freezePolicy == "LineFreezeV1" and Entity.frozen == true and Entity.freezeTurnsRemaining) or Entity.freezeTurnsRemaining <= 0 or RuleContext:HasEntityEvent("spawned", Entity.id) or RuleContext:HasEntityEvent("reacted", Entity.id, "TimedFreeze") then
    return Requests
  end
  local Remaining = Entity.freezeTurnsRemaining - 1
  Requests[1] = {
    kind = "patchEntity",
    id = Entity.id,
    slot = "content",
    r = Cell.r,
    c = Cell.c,
    patch = {
      frozen = Remaining > 0,
      freezeTurnsRemaining = Remaining
    },
    source = 0 == Remaining and "thaw" or "freezeCountdown",
    feedback = 0 == Remaining and "StateChange" or nil
  }
  return Requests
end

return Match3Failure.Expose(Match3TimedFreezeTraitRule)

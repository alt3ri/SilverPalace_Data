local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3NeighborCoverHopAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3NeighborCoverHopAbilityRule")
local Match3GreyCuteBallEntityRule = {
  slot = "cover",
  hostProperty = "coverHost",
  maxHp = 1,
  attackTarget = true,
  traits = {
    "MobileCover",
    "AdjacentHit"
  }
}

function Match3GreyCuteBallEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {
    remove = true,
    loss = 1,
    blocks = true
  }
  return HitResult
end

function Match3GreyCuteBallEntityRule.Turn(RuleContext, Entity, Cell)
  local Requests = {}
  if RuleContext:Status() == "playing" and not RuleContext:HasEntityEvent("spawned", Entity.id) then
    Requests = Match3NeighborCoverHopAbilityRule.Build(RuleContext, Entity, Cell)
  end
  return Requests
end

return Match3Failure.Expose(Match3GreyCuteBallEntityRule)

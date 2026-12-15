local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3CoverSplitAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3CoverSplitAbilityRule")
local Match3BrownCuteBallEntityRule = {
  slot = "cover",
  hostProperty = "coverHost",
  attackTarget = true,
  traits = {
    "MobileCover"
  },
  runtimeFields = {ready = true}
}

function Match3BrownCuteBallEntityRule.Validate(Entity)
  if Entity.hp ~= nil then
    return Match3Failure.Reject("BrownCuteBall\230\178\161\230\156\137\229\143\175\233\133\141\231\189\174\232\128\144\228\185\133\229\177\130")
  end
  if nil ~= Entity.ready and type(Entity.ready) ~= "boolean" then
    return Match3Failure.Reject("BrownCuteBall.ready\229\191\133\233\161\187\228\184\186\229\184\131\229\176\148")
  end
end

function Match3BrownCuteBallEntityRule.Query(Property, Entity)
  if "attackTarget" == Property and Entity.ready then
    return false
  end
end

function Match3BrownCuteBallEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {blocks = true}
  if not Entity.ready and HitRequest.source ~= "adjacent" and HitRequest.source ~= "match" then
    HitResult = {
      loss = 1,
      patch = {ready = true},
      blocks = true
    }
  end
  return HitResult
end

function Match3BrownCuteBallEntityRule.Stable(RuleContext, Entity, Cell)
  local Requests = {}
  if Entity.ready then
    Requests = Match3CoverSplitAbilityRule.Build(RuleContext, Entity, Cell, {
      spec = {
        type = "GreyCuteBall",
        hp = 1
      }
    })
  end
  return Requests
end

return Match3Failure.Expose(Match3BrownCuteBallEntityRule)

local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3DirectionalCoverAbilityRule = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Abilities/Match3DirectionalCoverAbilityRule")
local Match3MimosaVineEntityRule = {
  slot = "cover",
  hostProperty = "coverHost",
  traits = {
    "ContentLock"
  },
  attackTarget = true,
  allowsGoal = false,
  allowsDigGate = false,
  directionalCoverMember = true,
  digDirectionalCoverPolicy = "ActiveOwnerChainV1",
  runtimeFields = {
    ownerId = true,
    segmentIndex = true,
    state = true
  }
}

function Match3MimosaVineEntityRule.Validate(Entity)
  if type(Entity.ownerId) ~= "number" or 0 ~= Entity.ownerId % 1 or not (Entity.ownerId > 0) then
    return Match3Failure.Reject("MimosaVine\228\187\133\229\143\175\231\148\177\229\164\180\233\131\168\231\148\159\230\136\144\239\188\140\228\184\141\232\131\189\229\141\149\231\139\172\233\133\141\231\189\174")
  end
  if not ("number" == type(Entity.segmentIndex) and 0 == Entity.segmentIndex % 1 and Entity.segmentIndex >= 1) or not (Entity.segmentIndex <= 29) then
    return Match3Failure.Reject("MimosaVine.segmentIndex\229\191\133\233\161\187\228\184\1861\226\128\14829")
  end
  if 0 ~= Entity.state and 10 ~= Entity.state and 20 ~= Entity.state and 30 ~= Entity.state then
    return Match3Failure.Reject("MimosaVine\230\150\185\229\144\145\233\157\158\230\179\149")
  end
  if Entity.hp ~= nil or nil ~= Entity.color or nil ~= Entity.special then
    return Match3Failure.Reject("\232\151\164\232\148\147\228\184\141\230\152\175\232\128\144\228\185\133/\230\156\137\232\137\178\229\138\168\231\137\169")
  end
end

function Match3MimosaVineEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {blocks = true}
  if HitRequest.source ~= "adjacent" then
    local bMatch = HitRequest.source == "match"
    HitResult = {
      reaction = "DirectionalCover",
      feedback = "StateChange",
      blocks = not bMatch,
      effects = Match3DirectionalCoverAbilityRule.Build(RuleContext, Entity, Cell, "retract", not bMatch, HitRequest.attack)
    }
  end
  return HitResult
end

return Match3Failure.Expose(Match3MimosaVineEntityRule)

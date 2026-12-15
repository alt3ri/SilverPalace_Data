local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3MusicBoxEntityRule = {
  slot = "content",
  attackTarget = true,
  configFields = {routeId = true, nodeIndex = true},
  routeObstacle = {mechanism = "MusicBox", slot = "content"},
  goalKinds = {EntityClear = true}
}

function Match3MusicBoxEntityRule.Validate(Entity)
  if not (type(Entity.routeId) == "string" and #Entity.routeId > 0) or not (#Entity.routeId <= 128) then
    return Match3Failure.Reject("\229\133\171\233\159\179\231\155\146\231\188\186\229\176\145routeId")
  end
  if type(Entity.nodeIndex) ~= "number" or 0 ~= Entity.nodeIndex % 1 or not (Entity.nodeIndex >= 1) then
    return Match3Failure.Reject("\229\133\171\233\159\179\231\155\146nodeIndex\230\151\160\230\149\136")
  end
  if Entity.hp ~= nil or nil ~= Entity.color or nil ~= Entity.special then
    return Match3Failure.Reject("\229\133\171\233\159\179\231\155\146\228\184\141\228\189\191\231\148\168hp/\233\162\156\232\137\178/\231\137\185\230\174\138\230\163\139\229\173\144\229\173\151\230\174\181")
  end
end

function Match3MusicBoxEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {retractRoute = true, blocks = true}
  return HitResult
end

return Match3Failure.Expose(Match3MusicBoxEntityRule)

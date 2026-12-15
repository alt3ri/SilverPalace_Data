local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BodyEntityRule = {
  slot = "underlay",
  allowedSlots = {underlay = true, content = true},
  isFootprintBody = true,
  allowsGoal = false,
  configFields = {headItemType = true, headPos = true},
  runtimeFields = {partCleared = true}
}

function Match3BodyEntityRule.Validate(Entity, Catalog)
  if type(Entity.headItemType) ~= "string" then
    return Match3Failure.Reject("Body\231\188\186\229\176\145headItemType")
  end
  if not Catalog.Get("Entities", Entity.headItemType).footprints then
    return Match3Failure.Reject("Body\229\164\180\233\131\168\231\177\187\229\158\139\230\156\170\229\163\176\230\152\142\229\164\154\230\160\188\229\189\162\231\138\182")
  end
  if Entity.partCleared ~= nil and (Entity.partCleared ~= true or not Catalog.Get("Entities", Entity.headItemType).segmentedFootprintDamage) then
    return Match3Failure.Reject("\229\143\170\230\156\137\231\139\172\231\171\139\233\131\168\228\187\182\229\164\180\233\131\168\231\154\132Body\229\143\175\228\189\191\231\148\168\232\191\144\232\161\140\230\128\129partCleared=true")
  end
  if type(Entity.headPos) ~= "table" then
    return Match3Failure.Reject("Body\231\188\186\229\176\145headPos")
  end
  for Key in pairs(Entity.headPos) do
    if "r" ~= Key and "c" ~= Key then
      return Match3Failure.Reject("Body.headPos\230\156\170\231\159\165\229\173\151\230\174\181")
    end
  end
  for _, Axis in ipairs({"r", "c"}) do
    local Value = Entity.headPos[Axis]
    if type(Value) ~= "number" or 0 ~= Value % 1 or not (Value >= 1) then
      return Match3Failure.Reject("Body.headPos\229\191\133\233\161\187\228\184\1861\232\181\183\229\167\139\230\149\180\230\149\176")
    end
  end
  if nil ~= Entity.color or nil ~= Entity.hp or nil ~= Entity.special or nil ~= Entity.throwCount then
    return Match3Failure.Reject("Body\228\184\141\232\131\189\233\133\141\231\189\174\231\139\172\231\171\139\233\162\156\232\137\178/\232\128\144\228\185\133/\231\137\185\230\174\138/\230\138\149\230\148\190")
  end
end

function Match3BodyEntityRule.Hit(RuleContext, Entity, Cell, HitRequest)
  local HitResult = {}
  return HitResult
end

return Match3Failure.Expose(Match3BodyEntityRule)

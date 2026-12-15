local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3EntitySpecValidator = {}

function Match3EntitySpecValidator.CheckArray(Values, Minimum, Maximum, Label)
  if type(Values) ~= "table" then
    return Match3Failure.Reject(Label .. "\229\191\133\233\161\187\230\152\175\230\149\176\231\187\132")
  end
  local Count = #Values
  if not (Minimum <= Count) or not (Maximum >= Count) then
    return Match3Failure.Reject(Label .. "\230\149\176\233\135\143\232\182\138\231\149\140")
  end
  for Key in pairs(Values) do
    if not (type(Key) == "number" and 0 == Key % 1 and Key >= 1) or not (Key <= Count) then
      return Match3Failure.Reject(Label .. "\228\184\141\230\152\175\232\191\158\231\187\173\230\149\176\231\187\132")
    end
  end
  for Index = 1, Count do
    if nil == Values[Index] then
      return Match3Failure.Reject(Label .. "\228\184\141\232\131\189\230\156\137\231\169\186\230\180\158")
    end
  end
  return Count
end

function Match3EntitySpecValidator.Check(Entity, Slot, Catalog, Depth)
  Depth = Depth or 0
  if not (Depth <= 16) then
    return Match3Failure.Reject("\229\174\158\228\189\147\229\128\153\233\128\137\229\181\140\229\165\151\232\182\133\232\191\13516\229\177\130")
  end
  if type(Entity) ~= "table" or type(Entity.type) ~= "string" then
    return Match3Failure.Reject("\229\174\158\228\189\147\232\167\132\230\160\188\231\188\186\229\176\145type")
  end
  local Definition = Catalog.Get("Entities", Entity.type)
  local Allowed = {
    type = true,
    color = true,
    hp = true,
    special = true,
    throwCount = true
  }
  for Key in pairs(Entity) do
    if not Allowed[Key] and not (Definition.configFields or {})[Key] then
      return Match3Failure.Reject("\230\156\170\231\159\165\229\174\158\228\189\147\233\133\141\231\189\174\229\173\151\230\174\181\239\188\154" .. tostring(Key))
    end
  end
  if (not Definition.allowedSlots or not Definition.allowedSlots[Slot]) and (Definition.allowedSlots or (Definition.slot or "content") ~= Slot) then
    return Match3Failure.Reject("\229\174\158\228\189\147\229\177\130\231\186\167\228\184\141\231\172\166\239\188\154" .. Entity.type)
  end
  if Definition.matchable and (not (type(Entity.color) == "number" and 0 == Entity.color % 1 and Entity.color >= 1) or not (Entity.color <= 6)) then
    return Match3Failure.Reject("\229\138\168\231\137\169\233\162\156\232\137\178\230\151\160\230\149\136")
  end
  if Entity.special then
    if not Definition.specialHost then
      return Match3Failure.Reject("\229\174\158\228\189\147\228\184\141\229\133\129\232\174\184\230\137\191\232\189\189\231\137\185\230\149\136\239\188\154" .. Entity.type)
    end
    Catalog.Get("Specials", Entity.special)
  end
  if Definition.maxHp and (not (type(Entity.hp) == "number" and 0 == Entity.hp % 1 and Entity.hp >= 1) or not (Entity.hp <= Definition.maxHp)) then
    return Match3Failure.Reject("\229\174\158\228\189\147\229\177\130\230\149\176\230\151\160\230\149\136\239\188\154" .. Entity.type)
  end
  if Entity.throwCount and (not (Definition.maxThrow and type(Entity.throwCount) == "number" and 0 == Entity.throwCount % 1 and Entity.throwCount >= 1) or not (Entity.throwCount <= Definition.maxThrow)) then
    return Match3Failure.Reject("\230\138\149\230\148\190\230\149\176\233\135\143\230\151\160\230\149\136")
  end
  if Definition.Validate then
    Definition.Validate(Entity, Catalog, Depth)
  end
end

return Match3Failure.Expose(Match3EntitySpecValidator)

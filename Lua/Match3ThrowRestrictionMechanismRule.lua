local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ThrowRestrictionMechanismRule = {}

function Match3ThrowRestrictionMechanismRule.Validate(Flags, Catalog, SourcePath)
  if type(Flags) ~= "table" then
    return Match3Failure.Reject(SourcePath .. "\239\188\154\229\191\133\233\161\187\228\184\186\233\153\144\229\136\182\229\173\151\229\133\184")
  end
  for Name, Value in pairs(Flags) do
    local FieldPath = SourcePath .. "." .. tostring(Name)
    if "specialConvertible" == Name or "throwTarget" == Name then
      if false ~= Value then
        return Match3Failure.Reject(FieldPath .. "\239\188\154\231\166\129\230\173\162\230\160\135\232\174\176\229\143\170\232\131\189\229\161\171\229\134\153false\239\188\140\231\188\186\231\156\129\232\161\168\231\164\186\228\184\141\233\153\144")
      end
    elseif "prohibitAttack" == Name then
      Catalog.Get("Mechanisms", "AttackRestriction").Validate(Value, FieldPath)
    elseif "lowPriorityThrow" == Name then
      if type(Value) ~= "table" then
        return Match3Failure.Reject(FieldPath .. "\239\188\154\229\191\133\233\161\187\228\184\186\230\157\165\230\186\144\229\173\151\229\133\184")
      end
      for SourceType, bLowPriority in pairs(Value) do
        if type(SourceType) ~= "string" then
          return Match3Failure.Reject(FieldPath .. "\239\188\154\230\157\165\230\186\144ID\229\191\133\233\161\187\228\184\186\229\173\151\231\172\166\228\184\178")
        end
        if true ~= bLowPriority then
          return Match3Failure.Reject(FieldPath .. "." .. SourceType .. "\239\188\154\229\143\170\232\131\189\229\161\171\229\134\153true\239\188\140\228\184\141\228\189\191\231\148\168\230\151\182\229\136\160\233\153\164\232\175\165\233\161\185")
        end
        local bRegistered, Definition = Match3Failure.Try(Catalog.Get, "Entities", SourceType)
        if not bRegistered then
          return Match3Failure.Reject(FieldPath .. "." .. SourceType .. "\239\188\154\230\156\170\230\179\168\229\134\140\231\154\132\230\138\149\230\148\190\230\157\165\230\186\144")
        end
        if not Definition.throwPrioritySource then
          return Match3Failure.Reject(FieldPath .. "." .. SourceType .. "\239\188\154\230\157\165\230\186\144\230\156\170\229\163\176\230\152\142\228\189\142\228\188\152\229\133\136\230\138\149\230\148\190\232\131\189\229\138\155")
        end
      end
    else
      return Match3Failure.Reject(FieldPath .. "\239\188\154\230\156\170\231\159\165\230\138\149\230\148\190\233\153\144\229\136\182")
    end
  end
end

function Match3ThrowRestrictionMechanismRule.GetPriority(Level, RowIndex, ColumnIndex, SourceType)
  local Flags = (Level.restrictions or {})[RowIndex .. "," .. ColumnIndex]
  local SourcePriorities = Flags and Flags.lowPriorityThrow
  return SourcePriorities and true == SourcePriorities[SourceType] and 1 or 0
end

function Match3ThrowRestrictionMechanismRule.Query(Level, Cell, Property)
  local Flags = (Level.restrictions or {})[Cell.r .. "," .. Cell.c]
  if Flags and false == Flags[Property] then
    return false
  end
end

return Match3Failure.Expose(Match3ThrowRestrictionMechanismRule)

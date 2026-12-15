local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3AttackRestrictionMechanismRule = {
  Id = "AttackRestriction"
}

function Match3AttackRestrictionMechanismRule.Validate(Restrictions, SourcePath)
  if type(Restrictions) ~= "table" then
    return Match3Failure.Reject(SourcePath .. "\239\188\154\229\191\133\233\161\187\228\184\186\230\148\187\229\135\187\231\177\187\229\136\171\229\173\151\229\133\184")
  end
  for AttackClass, bProhibited in pairs(Restrictions) do
    local FieldPath = SourcePath .. "." .. tostring(AttackClass)
    if "Line" ~= AttackClass then
      return Match3Failure.Reject(FieldPath .. "\239\188\154\230\156\170\230\148\175\230\140\129\231\154\132\230\148\187\229\135\187\231\177\187\229\136\171\239\188\155\229\189\147\229\137\141\228\187\133\230\148\175\230\140\129\230\152\190\229\188\143Line\239\188\140\228\184\141\232\135\170\229\138\168\230\152\160\229\176\132Firecracker")
    end
    if true ~= bProhibited then
      return Match3Failure.Reject(FieldPath .. "\239\188\154\229\143\170\232\131\189\229\161\171\229\134\153true\239\188\140\228\184\141\233\153\144\229\136\182\230\151\182\229\136\160\233\153\164\232\175\165\233\161\185")
    end
  end
end

function Match3AttackRestrictionMechanismRule.QueryAttack(CellRestrictions, HitRequest)
  local Prohibited = CellRestrictions.prohibitAttack
  if Prohibited and HitRequest.attackClass and Prohibited[HitRequest.attackClass] then
    return false, "\229\155\186\229\174\154\230\160\188\231\166\129\230\173\162\230\148\187\229\135\187\231\177\187\229\136\171\239\188\154" .. HitRequest.attackClass
  end
end

return Match3Failure.Expose(Match3AttackRestrictionMechanismRule)

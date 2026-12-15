local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BirdSpecialPresentation = {bSupportsAttackFlights = true}

function Match3BirdSpecialPresentation.GetFlightOrigin(SourceStates)
  local Origin
  for _, State in ipairs(SourceStates) do
    if State.Entity.special == "Bird" then
      if Origin then
        return Match3Failure.Reject("\229\141\149\233\184\159\233\163\158\232\161\140\229\173\152\229\156\168\229\164\154\228\184\170\233\173\148\229\138\155\233\184\159\230\157\165\230\186\144\239\188\140\228\184\141\232\131\189\231\140\156\230\181\139\229\143\145\229\176\132\231\130\185")
      end
      Origin = {
        r = State.Row,
        c = State.Column
      }
    end
  end
  local ValidatedReturnValue = Origin
  if not ValidatedReturnValue then
    return Match3Failure.Reject("\229\141\149\233\184\159\233\163\158\232\161\140\231\188\186\229\176\145\231\156\159\229\174\158\233\173\148\229\138\155\233\184\159\230\157\165\230\186\144")
  end
  return ValidatedReturnValue
end

function Match3BirdSpecialPresentation.GetStyle(Config)
  return Config.SpecialStyles["Special.Bird"]
end

return Match3Failure.Expose(Match3BirdSpecialPresentation)

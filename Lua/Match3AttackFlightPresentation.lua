local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3PointFlightPresentation = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Match3PointFlightPresentation")
local Match3AttackFlightPresentation = {}

function Match3AttackFlightPresentation.Append(Packet, Record, Effect, Config, StartTime)
  if not Effect or not Effect.bEnabled then
    return StartTime
  end
  local Details = Record.Details
  local Origin = Details.Origin
  if not Origin then
    return Match3Failure.Reject("\230\148\187\229\135\187\233\163\158\232\161\140\231\188\186\229\176\145\231\156\159\229\174\158Origin\239\188\140\228\184\141\229\133\129\232\174\184\231\148\168\231\155\174\230\160\135\228\184\173\229\191\131\231\140\156\229\143\145\229\176\132\228\189\141\231\189\174")
  end
  if not Details.EntityId then
    return Match3Failure.Reject("\230\148\187\229\135\187\233\163\158\232\161\140\231\188\186\229\176\145\230\157\165\230\186\144\229\174\158\228\189\147\232\186\171\228\187\189")
  end
  return Match3PointFlightPresentation.Append(Packet, Origin, Details.Cells or {}, Effect, Config, StartTime)
end

return Match3Failure.Expose(Match3AttackFlightPresentation)

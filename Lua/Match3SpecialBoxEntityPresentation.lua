local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3SpecialBoxEntityPresentation = {
  StyleId = "Obstacle.SpecialBox"
}

function Match3SpecialBoxEntityPresentation.GetStyle(Config, Entity)
  local ValidatedReturnValue = Config.ObstacleStyles[Match3SpecialBoxEntityPresentation.StyleId]
  if not ValidatedReturnValue then
    return Match3Failure.Reject("Presentation/Entities/Match3SpecialBoxEntityPresentation.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  return ValidatedReturnValue
end

return Match3Failure.Expose(Match3SpecialBoxEntityPresentation)

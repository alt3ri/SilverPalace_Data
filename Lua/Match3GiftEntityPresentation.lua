local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3GiftEntityPresentation = {}
local ColorNames = {
  "Blue",
  "Green",
  "Brown",
  "Purple",
  "Red",
  "Yellow"
}
Match3GiftEntityPresentation.RequiredStyleIds = {
  "Obstacle.Gift.Blue",
  "Obstacle.Gift.Green",
  "Obstacle.Gift.Brown",
  "Obstacle.Gift.Purple",
  "Obstacle.Gift.Red",
  "Obstacle.Gift.Yellow"
}

function Match3GiftEntityPresentation.GetStyle(Config, Entity)
  local ValidatedReturnValue = Config.ObstacleStyles["Obstacle.Gift." .. ColorNames[Entity.color]]
  if not ValidatedReturnValue then
    return Match3Failure.Reject("Presentation/Entities/Match3GiftEntityPresentation.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  return ValidatedReturnValue
end

return Match3Failure.Expose(Match3GiftEntityPresentation)

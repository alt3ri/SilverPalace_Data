local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BigEyeMonsterEntityPresentation = {
  bSupportsActionFlights = true,
  RequiredStyleIds = {
    "Obstacle.BigEyeMonster.Blue",
    "Obstacle.BigEyeMonster.Green",
    "Obstacle.BigEyeMonster.Brown",
    "Obstacle.BigEyeMonster.Purple",
    "Obstacle.BigEyeMonster.Red",
    "Obstacle.BigEyeMonster.Yellow"
  }
}
local ColorNames = {
  "Blue",
  "Green",
  "Brown",
  "Purple",
  "Red",
  "Yellow"
}

function Match3BigEyeMonsterEntityPresentation.GetStyle(Config, Entity)
  local Style = Config.ObstacleStyles["Obstacle.BigEyeMonster." .. ColorNames[Entity.color]]
  if not Style then
    return Match3Failure.Reject("Presentation/Entities/Match3BigEyeMonsterEntityPresentation.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  return Style
end

function Match3BigEyeMonsterEntityPresentation.GetAppearanceKey(Entity)
  return Entity.ready and "Ready" or "Charging"
end

return Match3Failure.Expose(Match3BigEyeMonsterEntityPresentation)

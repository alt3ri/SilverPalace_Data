local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3BombSpecialPresentation = {}

function Match3BombSpecialPresentation.GetStyle(Config)
  return Config.SpecialStyles["Special.Bomb"]
end

return Match3Failure.Expose(Match3BombSpecialPresentation)

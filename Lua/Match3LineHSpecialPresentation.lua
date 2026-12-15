local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LineHSpecialPresentation = {}

function Match3LineHSpecialPresentation.GetStyle(Config)
  return Config.SpecialStyles["Special.LineH"]
end

return Match3Failure.Expose(Match3LineHSpecialPresentation)

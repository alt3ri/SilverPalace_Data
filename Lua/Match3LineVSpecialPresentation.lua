local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3LineVSpecialPresentation = {}

function Match3LineVSpecialPresentation.GetStyle(Config)
  return Config.SpecialStyles["Special.LineV"]
end

return Match3Failure.Expose(Match3LineVSpecialPresentation)

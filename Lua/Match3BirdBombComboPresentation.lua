local Match3BirdSpecialPresentation = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/Specials/Match3BirdSpecialPresentation")
local Match3BirdBombComboPresentation = {
  bSupportsActionFlights = true,
  GetFlightOrigin = Match3BirdSpecialPresentation.GetFlightOrigin
}
return Match3BirdBombComboPresentation

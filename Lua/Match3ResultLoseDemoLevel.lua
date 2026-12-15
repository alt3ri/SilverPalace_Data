local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ResultLoseDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3HUDDemoLevel"))
Match3ResultLoseDemoLevel.id = "ResultLoseDemo"
Match3ResultLoseDemoLevel.name = "\229\164\177\232\180\165\228\184\142\231\155\174\230\160\135\231\188\186\229\143\163\230\160\183\228\190\139"
Match3ResultLoseDemoLevel.moves = 1
Match3ResultLoseDemoLevel.goals[1].count = 3
Match3ResultLoseDemoLevel.presentationOverrides.HUD.ObstacleIntroSeconds = 0
Match3ResultLoseDemoLevel.source.adaptations = {
  "\231\139\172\231\171\139\229\164\177\232\180\165\233\161\181\230\138\128\230\156\175\230\160\183\228\190\139\239\188\155\228\184\128\230\173\165\229\134\133\228\184\141\232\182\179\228\187\165\229\174\140\230\136\144\229\133\168\233\131\168\228\184\137\228\184\170\231\155\174\230\160\135"
}
return Match3ResultLoseDemoLevel

local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ResultWinDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3HUDDemoLevel"))
Match3ResultWinDemoLevel.id = "ResultWinDemo"
Match3ResultWinDemoLevel.name = "\232\131\156\229\136\169\228\184\142\229\137\169\228\189\153\230\173\165\230\149\176\229\165\150\229\138\177\230\160\183\228\190\139"
Match3ResultWinDemoLevel.goals = {
  {
    kind = "AnimalCollect",
    color = 1,
    count = 3
  }
}
Match3ResultWinDemoLevel.presentationOverrides.HUD.ObstacleIntroSeconds = 0
Match3ResultWinDemoLevel.source.adaptations = {
  "\231\139\172\231\171\139\232\131\156\229\136\169\233\161\181\230\138\128\230\156\175\230\160\183\228\190\139\239\188\155\231\156\159\229\174\158\229\174\140\230\136\144\231\155\174\230\160\135\229\144\142\230\137\167\232\161\140\229\137\169\228\189\153\230\173\165\230\149\176\229\165\150\229\138\177"
}
return Match3ResultWinDemoLevel

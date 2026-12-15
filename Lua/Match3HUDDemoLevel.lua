local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3HUDDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3BombExplosionDemoLevel"))
Match3HUDDemoLevel.id = "HUDDemo"
Match3HUDDemoLevel.name = "HUD\231\155\174\230\160\135\233\163\158\229\133\165\227\128\129\230\187\154\229\136\134\228\184\142\229\176\145\230\173\165\229\143\141\233\166\136\230\160\183\228\190\139"
Match3HUDDemoLevel.moves = 4
Match3HUDDemoLevel.stars = {
  30,
  60,
  90
}
Match3HUDDemoLevel.goals = {
  {
    kind = "AnimalCollect",
    color = 1,
    count = 99
  },
  {
    kind = "AnimalCollect",
    count = 99
  },
  {kind = "Score", count = 999999}
}
Match3HUDDemoLevel.presentationOverrides = {
  HUD = {
    ScoreCountDurationSeconds = 0.65,
    StarFeedbackDurationSeconds = 0.4,
    GoalFlyDurationSeconds = 0.65
  }
}
Match3HUDDemoLevel.source.adaptations = {
  "\231\139\172\231\171\139HUD\230\138\128\230\156\175\230\160\183\228\190\139\239\188\140\229\159\186\228\186\142\231\130\184\229\188\185\230\149\153\231\168\139\229\184\131\229\177\128\239\188\155\233\157\158\229\174\152\230\150\185\229\133\179\229\141\161"
}
return Match3HUDDemoLevel

local SMC_S_Story = {}
SMC_S_Story.EStoryState = {
  None = 0,
  Normal = 1,
  InBattle = 2,
  BattleFailed = 3,
  GameFailed = 4,
  Quit = 9,
  InRequestEnterBattle = 20,
  InRequestQuitBattle = 21
}
return SMC_S_Story

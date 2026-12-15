local SMC_Common_RepeatableDungeonSystem = {}
SMC_Common_RepeatableDungeonSystem.SelectOption = {
  Single = 0,
  Multi = 1,
  Abandon = 2,
  Close = 3
}
SMC_Common_RepeatableDungeonSystem.WorldDungeon = {
  [_SP.DataManager.DataEnumTypeConfig.DungeonType.WorldBoss] = true,
  [_SP.DataManager.DataEnumTypeConfig.DungeonType.WorldRepeatableDungeons] = true
}
SMC_Common_RepeatableDungeonSystem.ZombieWave = {
  [_SP.DataManager.DataEnumTypeConfig.DungeonType.ZombieWave] = true
}
SMC_Common_RepeatableDungeonSystem.CharacterTutorialDungeonTypeInst = 16
SMC_Common_RepeatableDungeonSystem.BattleTutorialDungeonTypeInst = 18
return SMC_Common_RepeatableDungeonSystem

local SMC_BW_FightGuide = {}
local EFightGuideCondition = _SP.DataManager.DataEnumTypeConfig.EFightGuideCondition
SMC_BW_FightGuide.ConditionMap = {
  [EFightGuideCondition.Timer] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionTimer",
  [EFightGuideCondition.PlayerSkill] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionPlayerSkill",
  [EFightGuideCondition.UIGuideEndOrPlayerSkill] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionUIGuideAndPlayerSkill",
  [EFightGuideCondition.EnemySkill] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionEnemySkill",
  [EFightGuideCondition.BeAttack] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionBeAttack",
  [EFightGuideCondition.PlayerInput] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionPlayerInput",
  [EFightGuideCondition.EnemyTag] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionEnemyTag",
  [EFightGuideCondition.EnemyStun] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionEnemyStun",
  [EFightGuideCondition.EnemyStunPercent] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionEnemyStunPercent",
  [EFightGuideCondition.EnemyWeak] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionEnemyWeak",
  [EFightGuideCondition.EnemyExecutable] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionEnemyExecutable",
  [EFightGuideCondition.EnemyHealthPercent] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionEnemyHealthPercent",
  [EFightGuideCondition.PlayerReactorEnergyFull] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionPlayerReactorEnergyFull",
  [EFightGuideCondition.EnemyWarning] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionEnemyWarning",
  [EFightGuideCondition.PlayerUltimateReady] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionPlayerUltimateReady",
  [EFightGuideCondition.CombatTargetType] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionCombatTargetType",
  [EFightGuideCondition.OffensiveAssistSwitchCharacter] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionOffensiveAssistSwitchCharacter",
  [EFightGuideCondition.OnUIGuideStepStarted] = "Module/MainModule_BigWorld/SM_BW_FightGuide/ModuleSystem/BW_FG_FightGuideConditionOnUIGuideStepStarted"
}
return SMC_BW_FightGuide

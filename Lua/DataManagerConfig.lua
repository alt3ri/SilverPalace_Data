local DataManagerConfig = {}
DataManagerConfig.StartUpTable = {
  "C_BattleAttributeTable",
  "P_MapDataTable",
  "C_ScenarioConfig"
}
DataManagerConfig.WorldPakTable = {
  "C_InteractingObjectTypeTable",
  "P_CharacterTable",
  "C_CharacterClientTable",
  "P_DevelopAttributeTable",
  "P_LevelUpTemplateTable",
  "P_CharacterConstConfig",
  "C_FixedAttributeTable",
  "P_InsideAttributeTable",
  "C_CharacterConfig",
  "C_BigWorldNPCManagerConfig",
  "C_PlotActorManagerSystemConfig",
  "C_SilverCreatureSummonedTable",
  "C_PublicTransitConfig",
  "C_NPCCrowdConfig",
  "C_IntersectionSchedule",
  "C_ElevatorSystemConfig",
  "C_TrafficFlowConfig",
  "C_NPCFlowConfig",
  "C_NPCMonsterConfig",
  "C_MonsterUINameTable",
  "C_BattleFieldSystemTable",
  "C_BattleFieldSpecialTable",
  "C_BattleSceneStateSystemTable",
  "P_ChargeAwardTable",
  "C_VisibilityMapConfigTable",
  "C_VATManagerSystemConfig",
  "C_BattleFieldAffixTable"
}
DataManagerConfig.CommonDataFiles = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.BigWorld] = {
  "C_MonsterInfoTable",
  "C_ExposeMonsterPersonalityTable",
  "C_MonsterEnterBattleShowTable",
  "P_MotiveEffectTable",
  "P_GemTable",
  "C_TeleportPointStateConfigTable",
  "C_WantedPosterMapEventIcon"
}
DataManagerConfig[_SP.CommonDefine.ModuleType.Login] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.SingleBattle] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.BossWarTest] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.Splash] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.LoginV1] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.Home] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.DialoguePreview] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.BattleArea] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.CommonBattleTest] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.MonsterTraining] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.RoamingMode] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.Dungeon] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.Authentic] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.NPCFlow] = {}
DataManagerConfig[_SP.CommonDefine.ModuleType.Story] = {
  "P_ItemTable",
  "P_ItemTypeTable",
  "P_TmpCharacterTable",
  "P_TmpTrainingGroupTable",
  "P_TmpTalentTable",
  "P_TmpMotiveTable",
  "P_TmpMainEquipmentTable",
  "P_TmpSubEquipmentTable",
  "P_MotiveTable",
  "P_MotiveEffectTable",
  "P_MainEquipmentTable",
  "P_MainEquipmentRefineTable",
  "P_MainEquipmentEnchantTable",
  "P_MainEquipmentEnchantLvTable",
  "P_SubEquipmentTable",
  "P_SubEquipmentAttrGroupTable",
  "P_SubEquipmentAttrScaleTable",
  "P_SubEquipmentSuitTable",
  "P_EquipmentConstConfig"
}
return DataManagerConfig

local CommonDefine = {}
CommonDefine.LuaFilePath = {
  MainModuleBase = "Module/ModuleBase/GameMainModuleBase",
  MainModuleConfigBase = "Module/ModuleBase/GameMainModuleConfigBase",
  SubModuleBase = "Module/ModuleBase/GameSubModuleBase_UI",
  SubModuleBase_UI = "Module/ModuleBase/GameSubModuleBase_UI",
  SubModuleBase_TabContainerUI = "Module/ModuleBase/GameSubModuleBase_TabContainerUI",
  SubModuleBase_TabContentUI = "Module/ModuleBase/GameSubModuleBase_TabContentUI",
  SubModuleConfigBase = "Module/ModuleBase/GameSubModuleConfigBase",
  SubModuleControllerBase = "Module/ModuleBase/GameSubModuleControllerBase",
  SubModuleDynamicControllerBase = "Module/ModuleBase/GameSubModuleDynamicControllerBase",
  SubModuleDynamicListControllerBase = "Module/ModuleBase/GameSubModuleDynamicListControllerBase",
  SubModuleSystemBase = "Module/ModuleBase/GameSubModuleSystemBase",
  ViewModelLuaPath = "Global/GlobalSystem/UIManager/VM_SPGameViewModel_Lua",
  LuaTimerEvent = "Global/Common/LuaTimerEvent",
  LuaDelegate = "Global/Common/LuaDelegate",
  LuaEventDispatcher = "Global/Common/LuaEventDispatcher",
  LuaMultiCastDelegate = "Global/Common/LuaMulticastDelegate",
  WaitingList = "Global/Common/WaitingList",
  SubModuleSystemList = "Module/ModuleBase/GameSubModuleSystemListBase",
  MainModuleSubModuleList = "Module/ModuleBase/GameMainModuleSubModuleListBase",
  LuaArray = "Global/Common/LuaArray",
  LuaDoublyLinkedList = "Global/Common/LuaDoublyLinkedList",
  LuaTuple = "Global/Common/LuaTuple",
  CheckerAgent = "Global/Common/CheckerAgent",
  SuspensionPrompt_ItemBase = "Module/CommonSubModule/SubModule_GlobalFloatingPrompt/Controller/c_UMG_GFP_Popiuo_ItemBase"
}
CommonDefine.ModuleType = {
  Min = 0,
  None = 1,
  BigWorld = 2,
  UnitTest = 4,
  Login = 5,
  BattleTest = 6,
  SingleBattle = 7,
  BossWarTest = 8,
  Splash = 9,
  LoginV1 = 10,
  WP_FightTest = 12,
  Home = 13,
  DialoguePreview = 14,
  BattleArea = 15,
  MonsterTraining = 16,
  SequenceUnitTest = 17,
  InteractingObjectTest = 18,
  PlotActorUnitTest = 19,
  PuzzleTest = 20,
  VersionUpdate = 21,
  RoamingMode = 22,
  Dungeon = 23,
  Authentic = 24,
  NPCFlow = 25,
  EmptyRoamingMode = 26,
  CaseInspectTest = 27,
  MindPalace = 28,
  DestructableObject = 29,
  UINavigationTest = 30,
  WantedPoster = 31,
  GuideUnitTest = 32,
  Story = 33,
  DungeonsEnvTest = 34,
  VATTest = 35,
  RaceCharacterUnitTest = 36,
  HorseRace = 37,
  CreateRole = 38,
  CreateRoleTest = 39,
  PlayerTutorialTest = 40,
  CoffeeMake = 41,
  CasinoBalatro = 42,
  AutoFightGym = 43,
  CommonBattleTest = 44,
  StoryTest = 45,
  DungeonTest = 46,
  SnowballTest = 47,
  BattleSandbox = 48,
  DScenarioTest = 49,
  PortalTest = 50,
  TrackableTest = 51,
  HomeDecorate = 52,
  Max = 99
}
local ModuleType = CommonDefine.ModuleType
local MainWorldDefault = {MainModulePath = ""}
CommonDefine.MainWorldTypeConfig = {
  [ModuleType.None] = {MainModulePath = ""},
  [ModuleType.Splash] = {MainModulePath = ""},
  [ModuleType.Login] = {
    MainModulePath = "Module/LoginModule/LoginModule"
  },
  [ModuleType.BigWorld] = {
    MainModulePath = "Module/MainModule_BigWorld/MainModule_BigWorld"
  },
  [ModuleType.UnitTest] = {
    MainModulePath = "Module/MainModule_UnitTest/MainModule_UnitTest"
  },
  [ModuleType.SingleBattle] = {
    MainModulePath = "Module/MainModule_SingleBattle/MainModule_SingleBattle"
  },
  [ModuleType.LoginV1] = {
    MainModulePath = "Module/MainModule_LoginV1/MainModule_LoginV1"
  },
  [ModuleType.WP_FightTest] = {
    MainModulePath = "Module/MainModule_WP_FightTest/MainModule_WP_FightTest"
  },
  [ModuleType.BattleArea] = {
    MainModulePath = "Module/MainModule_BattleArea/MainModule_BattleArea"
  },
  [ModuleType.MonsterTraining] = {
    MainModulePath = "Module/MainModule_MonsterTraining/MainModule_MonsterTraining"
  },
  [ModuleType.BattleSandbox] = {
    MainModulePath = "Module/MainModule_BattleSandbox/MainModule_BattleSandbox"
  },
  [ModuleType.SequenceUnitTest] = {
    MainModulePath = "Module/MainModule_SequenceUnitTest/MainModule_SequenceUnitTest"
  },
  [ModuleType.DialoguePreview] = {
    MainModulePath = "Module/MainModule_ScenarioPreview/MainModule_ScenarioPreview"
  },
  [ModuleType.InteractingObjectTest] = {
    MainModulePath = "Module/MainModule_InteractingObjectTest/MainModule_InteractingObjectTest"
  },
  [ModuleType.PlotActorUnitTest] = {
    MainModulePath = "Module/MainModule_PlotActorUnitTest/MainModule_PlotActorUnitTest"
  },
  [ModuleType.PuzzleTest] = {
    MainModulePath = "Module/MainModule_PuzzleTest/MainModule_PuzzleTest"
  },
  [ModuleType.VersionUpdate] = {
    MainModulePath = "StartUpDev/MainModule_VersionUpdate/MainModule_VersionUpdate"
  },
  [ModuleType.Dungeon] = {
    MainModulePath = "Module/MainModule_Dungeon/MainModule_Dungeon"
  },
  [ModuleType.DScenarioTest] = {
    MainModulePath = "Module/MainModule_DScenarioTest/MainModule_DScenarioTest"
  },
  [ModuleType.PortalTest] = {
    MainModulePath = "Module/MainModule_PortalTest/MainModule_PortalTest"
  },
  [ModuleType.HomeDecorate] = {
    MainModulePath = "Module/MainModule_HomeDecoration/MainModule_HomeDecoration"
  },
  [ModuleType.TrackableTest] = {
    MainModulePath = "Module/MainModule_TrackableTest/MainModule_TrackableTest"
  },
  [ModuleType.NPCFlow] = {
    MainModulePath = "Module/MainModule_NPCFlow/MainModule_NPCFlow"
  },
  [ModuleType.CaseInspectTest] = {
    MainModulePath = "Module/MainModule_CaseInspectTest/MainModule_CaseInspectTest"
  },
  [ModuleType.MindPalace] = {
    MainModulePath = "Module/MainModule_MindPalace/MainModule_MindPalace"
  },
  [ModuleType.DestructableObject] = {
    MainModulePath = "Module/MainModule_DestructableObject/MainModule_DestructableObject"
  },
  [ModuleType.UINavigationTest] = {
    MainModulePath = "Module/MainModule_UINavigationTest/MainModule_UINavigationTest"
  },
  [ModuleType.WantedPoster] = {
    MainModulePath = "Module/MainModule_WantedPoster/MainModule_WantedPoster"
  },
  [ModuleType.GuideUnitTest] = {
    MainModulePath = "Module/MainModule_GuideUnitTest/MainModule_GuideUnitTest"
  },
  [ModuleType.Story] = {
    MainModulePath = "Module/MainModule_Story/MainModule_Story"
  },
  [ModuleType.DungeonsEnvTest] = {
    MainModulePath = "Module/MainModule_DungeonsEnvTest/MainModule_DungeonsEnvTest"
  },
  [ModuleType.VATTest] = {
    MainModulePath = "Module/MainModule_VATTest/MainModule_VATTest"
  },
  [ModuleType.RaceCharacterUnitTest] = {
    MainModulePath = "Module/MainModule_HorseRace/MainModule_HorseRace"
  },
  [ModuleType.HorseRace] = {
    MainModulePath = "Module/MainModule_HorseRace/MainModule_HorseRace"
  },
  [ModuleType.CreateRole] = {
    MainModulePath = "Module/MainModule_CreateRole/MainModule_CreateRole"
  },
  [ModuleType.CreateRoleTest] = {
    MainModulePath = "Module/MainModule_CreateRoleTest/MainModule_CreateRoleTest"
  },
  [ModuleType.PlayerTutorialTest] = {
    MainModulePath = "Module/MainModule_PlayerTutorialTest/MainModule_PlayerTutorialTest"
  },
  [ModuleType.CoffeeMake] = {
    MainModulePath = "Module/MainModule_CoffeeMake/MainModule_CoffeeMake"
  },
  [ModuleType.CasinoBalatro] = {
    MainModulePath = "Module/MainModule_CasinoBalatro/MainModule_CasinoBalatro"
  },
  [ModuleType.AutoFightGym] = {
    MainModulePath = "Module/MainModule_AutoFightGym/MainModule_AutoFightGym"
  },
  [ModuleType.CommonBattleTest] = {
    MainModulePath = "Module/MainModule_CommonBattleTest/MainModule_CommonBattleTest"
  },
  [ModuleType.StoryTest] = {
    MainModulePath = "Module/MainModule_StoryTest/MainModule_StoryTest"
  },
  [ModuleType.DungeonTest] = {
    MainModulePath = "Module/MainModule_DungeonTest/MainModule_DungeonTest"
  },
  [ModuleType.SnowballTest] = {
    MainModulePath = "Module/MainModule_SnowballTest/MainModule_SnowballTest"
  }
}
setmetatable(CommonDefine.MainWorldTypeConfig, {
  __index = function(_, key)
    _SP.Logger.LogWarn("CommonDefine Error index : " .. tostring(key))
    return MainWorldDefault
  end
})
CommonDefine.GameSystemPauseConfigPath = "/Game/LogicRes/Configs/DataAsset/DA_GameSystemPauseConfig.DA_GameSystemPauseConfig"
CommonDefine.GlobalCppSystemConfigPath = {
  ["/Script/SPGameFramework.SPNiagaraManagerSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_NiagaraManagerSystemConfig.DA_NiagaraManagerSystemConfig",
  ["/Script/SPGameFramework.ExecuteSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_ExecuteSystem.DA_ExecuteSystem",
  ["/Script/SPGameFramework.SPSkillManageSystem"] = "/Game/LogicRes/DevelopGame/BattleDevelop/Skill/DA_SkillManageSystemConfig.DA_SkillManageSystemConfig",
  ["/Script/SPGameFramework.SPGameActionSystem"] = "/Game/LogicRes/DevelopGame/BattleDevelop/GameAction/DA_GameActionSystemConfig.DA_GameActionSystemConfig",
  ["/Script/SPGameFramework.SPCameraGameSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_CameraSystemConfig.DA_CameraSystemConfig",
  ["/Script/SPGameFramework.SPLockTargetSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_SPLockConfig.DA_SPLockConfig",
  ["/Script/SPGameFramework.SPInputHubSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_InputHubSystemConfig.DA_InputHubSystemConfig",
  ["/Script/SPGameFramework.SPPostureInputBehaviorSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_PlayerInputInterpretationConfig.DA_PlayerInputInterpretationConfig",
  ["/Script/SPGameFramework.SPGameConfigReader"] = "/Game/LogicRes/Configs/DataAsset/DA_GameConfigReaderConfig.DA_GameConfigReaderConfig",
  ["/Script/SPGameFramework.SPAttackSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_AttackSystemConfig.DA_AttackSystemConfig",
  ["/Script/SPGameFramework.GameEffectSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_GameEffectSystemConfig.DA_GameEffectSystemConfig",
  ["/Script/SPGameFramework.SPBuffSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_BuffSystemConfig.DA_BuffSystemConfig",
  ["/Script/SPGameFramework.SPElementManager"] = "/Game/LogicRes/Configs/DataAsset/DA_ElementManagerConfig.DA_ElementManagerConfig",
  ["/Script/SPGameFramework.NumberPopSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_NumberPopSystemConfig.DA_NumberPopSystemConfig",
  ["/Script/SPGameFramework.SPSummonedManager"] = "/Game/LogicRes/Configs/DataAsset/DA_SummonedManagerConfig.DA_SummonedManagerConfig",
  ["/Script/SPGameFramework.SPAttackHitEffectSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_AttackHitEffectSystemConfig.DA_AttackHitEffectSystemConfig",
  ["/Script/SPGameFramework.SPPawnDataAssemblerSubFlow"] = "/Game/LogicRes/Configs/DataAsset/DA_PawnDataAssembler_Config.DA_PawnDataAssembler_Config",
  ["/Script/SPGameFramework.SPGlobalTimeSystemSubFlow"] = "/Game/LogicRes/Configs/DataAsset/DA_GlobalTimeSystemConfig.DA_GlobalTimeSystemConfig",
  ["/Script/SPGameFramework.SPSpecialMoveManager"] = "/Game/LogicRes/Configs/DataAsset/DA_SpecialMoveConfig.DA_SpecialMoveConfig",
  ["/Script/SPGameFramework.SPVehiclesManager"] = "/Game/LogicRes/Configs/DataAsset/DA_VehiclesConfig.DA_VehiclesConfig",
  ["/Script/SPGameFramework.SPShieldManageSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_ShieldManageSystemConfig.DA_ShieldManageSystemConfig",
  ["/Script/SPGameFramework.SPBlockDefenseManageSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_BlockDefenseManageSystemConfig.DA_BlockDefenseManageSystemConfig",
  ["/Script/SPGameFramework.PostProcessingSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_PostProcessingSystemConfig.DA_PostProcessingSystemConfig",
  ["/Script/SPGameFramework.SPRolePresentationSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_RolePresentationSystemConfig.DA_RolePresentationSystemConfig",
  ["/Script/SPGameFramework.SPAnimatorGameSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_AnimatorSystemConfig.DA_AnimatorSystemConfig",
  ["/Script/SPGameFramework.ScenarioPlayerManager"] = "/Game/LogicRes/Configs/DataAsset/DA_ScenarioConfig.DA_ScenarioConfig",
  ["/Script/SPGameFramework.SPPuzzleSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_PuzzleSystemConfig.DA_PuzzleSystemConfig",
  ["/Script/SPGameFramework.SPLEInstanceManager"] = "/Game/LogicRes/Configs/DataAsset/DA_SPLERuntimeOptimizationDataAsset.DA_SPLERuntimeOptimizationDataAsset",
  ["/Script/SPGameFramework.SPTransformationSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_SPTransformationSystemConfig.DA_SPTransformationSystemConfig",
  ["/Script/MainGame.SPRaceCharacterManagerSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_RaceCharacterManagerSystemConfig.DA_RaceCharacterManagerSystemConfig",
  ["/Script/SPGameFramework.SPSilverCreatureSummonedSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_SilverCreatureSystemConfig.DA_SilverCreatureSystemConfig",
  ["/Script/SPGameFramework.SPAdaptiveDifficultySystem"] = "/Game/LogicRes/Configs/DataAsset/DA_AdaptiveDifficultyConfig.DA_AdaptiveDifficultyConfig",
  ["/Script/SPGameFramework.SPQTESystem"] = "/Game/LogicRes/Configs/DataAsset/DA_QTEConfig.DA_QTEConfig",
  ["/Script/SPGameFramework.SPHitFeelPlatformSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_HitFeelPlatformConfig.DA_HitFeelPlatformConfig"
}
CommonDefine.StartUpDevCppSystemConfigPath = {
  ["/Script/SPGameFramework.SPInputHubSystem"] = "/Game/LogicRes/Configs/DataAsset/DA_InputHubSystemConfig.DA_InputHubSystemConfig"
}
CommonDefine.GlobalCppSystemList = {
  "/Script/SPGameFramework.LuaEventStack",
  "/Script/SPGameFramework.LuaEventCenter",
  "/Script/SPGameFramework.SPLoadManagerSystem",
  "/Script/SPGameFramework.SPWorldStateManager",
  "/Script/SPGameFramework.SPGlobalTimeSystemSubFlow",
  "/Script/SPGameFramework.SPGameConfigReader",
  "/Script/SPGameFramework.SPTrackUploadQueueSystem",
  "/Script/SPGameFramework.ExecuteSystem",
  "/Script/SPGameFramework.SPInputHubSystem",
  "/Script/SPGameFramework.SPPostureInputBehaviorSystem",
  "/Script/SPGameFramework.SPQTESystem",
  "/Script/SPGameFramework.SPLEInstanceManager",
  "/Script/SPGameFramework.SPElevatorSystem",
  "/Script/SPGameFramework.SPPortalManager",
  "/Script/SPGameFramework.SPRoleManagerSystem",
  "/Script/SPGameFramework.SPEnterExitBattleSystem",
  "/Script/SPGameFramework.DynamicActorPoolSystem",
  "/Script/SPGameFramework.SPCameraGameSystem",
  "/Script/SPGameFramework.SPAnimatorGameSystem",
  "/Script/SPGameFramework.SPMovableOverlapManager",
  "/Script/SPGameFramework.SPLockTargetSystem",
  "/Script/SPGameFramework.SPTargetSelectorSystem",
  "/Script/SPGameFramework.GameEffectSystem",
  "/Script/SPGameFramework.SPSkillManageSystem",
  "/Script/SPGameFramework.SPGameActionSystem",
  "/Script/SPGameFramework.SPAttackSystem",
  "/Script/SPGameFramework.SPBattleFlowCollector",
  "/Script/SPGameFramework.SPBattleRecorder",
  "/Script/SPGameFramework.SPBuffSystem",
  "/Script/SPGameFramework.SPNiagaraManagerSystem",
  "/Script/SPGameFramework.SPElementManager",
  "/Script/SPGameFramework.SPHealthWidgetSystem",
  "/Script/SPGameFramework.NumberPopSystem",
  "/Script/SPGameFramework.SPSummonedManager",
  "/Script/SPGameFramework.SPBattleMonsterPrefixSystem",
  "/Script/SPGameFramework.SPBattleMonsterSystem",
  "/Script/SPGameFramework.SPAttackHitEffectSystem",
  "/Script/SPGameFramework.SPHitFeelPlatformSystem",
  "/Script/SPGameFramework.SPAudioSystem",
  "/Script/SPGameFramework.SPGameBattleAreaSystem",
  "/Script/SPGameFramework.BigWorldNPCManagerSystem",
  "/Script/SPGameFramework.VATSingleAvatarSystem",
  "/Script/SPGameFramework.SPSpecialMoveManager",
  "/Script/SPGameFramework.SPVehiclesManager",
  "/Script/SPGameFramework.SPMonsterManageSystem",
  "/Script/SPGameFramework.InterrogateSystem",
  "/Script/SPGameFramework.SPGameUIManager",
  "/Script/SPGameFramework.InputHubMessageFilterSystem",
  "/Script/SPGameFramework.NPCFlowManager",
  "/Script/SPGameFramework.NPCCrowdManager",
  "/Script/SPGameFramework.SPCheatSystem",
  "/Script/SPGameFramework.SPCharacterMovementDebugger",
  "/Script/SPGameFramework.SPPawnDataAssemblerSubFlow",
  "/Script/SPGameFramework.ScenarioPlayerManager",
  "/Script/SPGameFramework.SPNPCDebugSystem",
  "/Script/SPGameFramework.SPSequenceManager",
  "/Script/SPGameFramework.SPCharacterInfoFacade",
  "/Script/SPGameFramework.SPShieldManageSystem",
  "/Script/SPGameFramework.SPSilverCreatureSummonedSystem",
  "/Script/SPGameFramework.SPPlotActorManagerSystem",
  "/Script/SPGameFramework.InteractingObjectManager",
  "/Script/SPGameFramework.InteractiveDamageManager",
  "/Script/SPGameFramework.SPBlockDefenseManageSystem",
  "/Script/SPGameFramework.NPCMonsterManager",
  "/Script/SPGameFramework.NPCMonsterEventSystem",
  "/Script/SPGameFramework.SPCaseInspectAlternateLightSystem",
  "/Script/SPGameFramework.SPCaseInspectObjectLightSystem",
  "/Script/SPGameFramework.PostProcessingSystem",
  "/Script/SPGameFramework.SPTODSystem",
  "/Script/SPGameFramework.SPBattleFieldSystem",
  "/Script/SPGameFramework.SPBattleSceneStateManager",
  "/Script/SPGameFramework.SPBattleMonsterActorPoolManager",
  "/Script/SPGameFramework.SPAffixSystem",
  "/Script/SPGameFramework.SPPuzzleSystem",
  "/Script/SPGameFramework.SPHorseRaceActorManager",
  "/Script/SPGameFramework.SPRolePresentationSystem",
  "/Script/SPGameFramework.SPTeamCharacterManager",
  "/Script/SPGameFramework.DestructableObjectManager",
  "/Script/SPGameFramework.SPWorldSubRegionSystem",
  "/Script/SPGameFramework.SPAsyncTraceManager",
  "/Script/SPGameFramework.SPStableGridSystem",
  "/Script/SPGameFramework.SPTeamResourcesManager",
  "/Script/SPGameFramework.SPChangeCharacterProcessSystem",
  "/Script/SPGameFramework.SPSystemFunctionController",
  "/Script/SPGameFramework.SPMonsterTrackSystem",
  "/Script/SPGameFramework.SPBattleRadarSystem",
  "/Script/SPGameFramework.SPMapSystem",
  "/Script/SPGameFramework.SPNavigationSystem",
  "/Script/SPGameFramework.BeHitPerformanceManager",
  "/Script/SPGameFramework.SPWorldRegionSystem",
  "/Script/SPGameFramework.SPWPSewerRegionStreamingManager",
  "/Script/SPGameFramework.SPChaosObjectManager",
  "/Script/SPGameFramework.SPResetPointSystem",
  "/Script/SPGameFramework.SPInteractingResetBoxSystem",
  "/Script/SPGameFramework.SPLEVisibilityManager",
  "/Script/SPGameFramework.SPDuctMananger",
  "/Script/SPGameFramework.SPGamePOITaskRegionSystem",
  "/Script/SPGameFramework.SPFunctionalNPCCollisionSystem",
  "/Script/SPGameFramework.SPTransformationSystem",
  "/Script/SPGameFramework.SPAirWallMananger",
  "/Script/SPGameFramework.SPPhotoSystem",
  "/Script/SPGameFramework.SPShareSystem",
  "/Script/SPGameFramework.SPScreenshotSystem",
  "/Script/SPGameFramework.SPTransmitSystem",
  "/Script/SPGameFramework.SPStreamingSourceActorManager",
  "/Script/SPGameFramework.SPTaskGuideLineSystem",
  "/Script/MainGame.SPHorseRaceGamePlaySystem",
  "/Script/SPGameFramework.SPAdaptiveDifficultySystem",
  "/Script/SPGameFramework.SPSubLevelManager",
  "/Script/SPGameFramework.TramSystem",
  "/Script/SPGameFramework.CableCarSystem",
  "/Script/SPGameFramework.SPInstanceConflictManager",
  "/Script/SPGameFramework.SPPlayerTutorialSystem",
  "/Script/SPGameFramework.SPCombatTutorialSystem",
  "/Script/SPGameFramework.ConstellationManagerSystem",
  "/Script/SPGameFramework.SPDataLayerSystem",
  "/Script/SPGameFramework.SPGameplayFightSystem",
  "/Script/SPGameFramework.SPStreamingSourceManager",
  "/Script/SPGameFramework.TrafficFlowManager",
  "/Script/SPGameFramework.SPIntersectionSystem",
  "/Script/SPGameFramework.SPHorsemanshipManager",
  "/Script/SPGameFramework.SPCharacterSkinShowManager",
  "/Script/MainGame.SPRaceCharacterManagerSystem",
  "/Script/SPGameFramework.SPBattleVerifyReporter",
  "/Script/SPGameFramework.SPHomeDecorationActorManager"
}
CommonDefine.CommonLoadingType = {SwitchModule = 1}
CommonDefine.LuaLogicGameInitializer = {
  {
    key = "CppEventCenter",
    path = "Global/GlobalSystem/CppEventCenter/g_CppEventCenter"
  },
  {
    key = "ThirdPartyCppEventCenter",
    path = "Global/GlobalSystem/CppEventCenter/g_ThirdPartyCppEventCenter"
  },
  {
    key = "ApplicationStateSystem",
    path = "Global/GlobalSystem/ApplicationLifecycle/g_ApplicationStateSystem"
  },
  {
    key = "VersionUpdateManager",
    path = "Global/GlobalSystem/VersionSystem/g_VersionUpdateManager"
  },
  {
    key = "LoadManager",
    path = "Global/GlobalSystem/LoadManager/g_LoadManager"
  },
  {
    key = "DataManager",
    path = "Global/GlobalSystem/DataManager/g_DataManager"
  },
  {
    key = "InitConfig",
    path = "Global/GlobalSystem/InitConfig/g_InitConfig"
  },
  {
    key = "BattleGenericIDSystem",
    path = "Global/GlobalSystem/BattleGenericIDSystem/g_BattleGenericIDSystem"
  },
  {
    key = "ModuleManager",
    path = "Global/GlobalSystem/ModuleManager/g_ModuleManager"
  },
  {
    key = "SceneManager",
    path = "Global/GlobalSystem/SceneManager/g_SceneManager"
  },
  {
    key = "LocalCacheManager",
    path = "Global/GlobalSystem/LocalCacheManager/g_LocalCacheManager"
  },
  {
    key = "NetWork",
    path = "Global/GlobalSystem/NetWorkManager/Mgr/g_NetWorkManager"
  },
  {
    key = "WorldStateSystem",
    path = "Global/GlobalSystem/WorldState/g_WorldStateSystem"
  },
  {
    key = "DataReportManager",
    path = "Global/GlobalSystem/DataReport/g_DataReportManager"
  },
  {
    key = "CameraSystem",
    path = "Global/GlobalSystem/CameraSystem/g_CameraSystem"
  },
  {
    key = "ErrorCollectSystem",
    path = "Global/GlobalSystem/ErrorCollectSystem/g_ErrorCollectSystem"
  },
  {
    key = "GameSettingSystem",
    path = "Global/GlobalSystem/GameSettingSystem/g_GameSettingSystem"
  },
  {
    key = "HitFeelSystem",
    path = "Global/GlobalSystem/HitFeelSystem/g_HitFeelSystem"
  },
  {
    key = "OtherSettingSystem",
    path = "Global/GlobalSystem/GameSettingSystem/g_OtherSettingSystem"
  },
  {
    key = "MultiLanguageManager",
    path = "Global/GlobalSystem/MultiLanguageManager/g_MultiLanguageManager"
  },
  {
    key = "MusicManager",
    path = "Global/GlobalSystem/MusicManager/g_MusicManager"
  },
  {
    key = "UIManager",
    path = "Global/GlobalSystem/UIManager/g_UIManager"
  },
  {
    key = "DynamicScaleSystem",
    path = "Global/GlobalSystem/GameSettingSystem/g_DynamicScaleSystem"
  },
  {
    key = "GameTimeClockSystem",
    path = "Global/GlobalSystem/GameTimeClockSystem/g_GameTimeClockSystem"
  },
  {
    key = "TrackSystem",
    path = "Global/GlobalSystem/TrackSystem/g_TrackSystem"
  },
  {
    key = "PaymentSystem",
    path = "Global/GlobalSystem/PaymentSystem/g_PaymentSystem"
  },
  {
    key = "SystemFunctionController",
    path = "Global/GlobalSystem/SystemFunctionController/g_SystemFunctionController"
  },
  {
    key = "GraphicsSettingSystem",
    path = "Global/GlobalSystem/GameSettingSystem/g_GraphicsSettingSystem"
  },
  {
    key = "ObjectCacheManager",
    path = "Global/GlobalSystem/ObjectCacheManager/g_ObjectCacheManager"
  },
  {
    key = "AudioSystem",
    path = "Global/GlobalSystem/AudioSystem/g_AudioSystem"
  },
  {
    key = "UIAudioManager",
    path = "Global/GlobalSystem/UIAudioManager/g_UIAudioManager"
  },
  {
    key = "PerfSightSystem",
    path = "Global/GlobalSystem/PerfSightSystem/g_PerfSightSystem"
  },
  {
    key = "LuaGCManager",
    path = "Global/GlobalSystem/LuaGCManager/g_LuaGCManager"
  },
  {
    key = "LockSystem",
    path = "Global/GlobalSystem/LockSystem/g_LockSystem"
  },
  {
    key = "UserEligibilitySystem",
    path = "Global/GlobalSystem/UserEligibilitySystem/g_UserEligibilitySystem"
  },
  {
    key = "HESDKExt",
    path = "Global/GlobalSystem/HESDKExtSystem/g_HESDKExt"
  }
}
CommonDefine.PauseGameReason = {
  None = 0,
  UISystem = 1,
  LittleGame = 2,
  Reconnecting = 3,
  NewPlayerGuide = 4,
  EnterExpose = 5,
  Scenario = 6,
  BattleDialogue = 7,
  ApplicationDeactivated = 8
}
CommonDefine.UIWindowLayer = {
  Min = 0,
  LayerInScene = 1,
  LayerLow = 2,
  LayerDefault = 3,
  LayerHigh = 4,
  LayerLoading = 5,
  LayerDialogue = 6,
  LayerTop = 7,
  LayerDebug = 8,
  LayerSpecialTop = 9,
  Max = 10
}
CommonDefine.WidgetLuaBindingType = {
  None = 0,
  uint8 = 1,
  FLinearColor = 2,
  FText = 3,
  bool = 4,
  Image_SetBrushFromTexture = 5,
  float = 6,
  FVector2D = 7,
  FSlateColor = 8,
  int32 = 9,
  Widget_SetRenderTransformAngle = 10,
  double = 11,
  SPCommonUserWidget_NativeSetIcon = 12,
  ETextJustifyType = 13
}
CommonDefine.StartBattlePrepareTime = 1.5
CommonDefine.CheckGarbageCollection_SafetyMargin = 800000
CommonDefine.CheckGarbageCollection_SafetyMargin_Less = 650000
return CommonDefine

local SMC_Common_DetectiveGuideCharacterTutorial = {}
SMC_Common_DetectiveGuideCharacterTutorial.WidgetPanelList = {
  {
    WidgetName = "UMG_CharBattleTutorial_LevelTutorial",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/CharacterTutorial/UMG_CharBattleTutorial_LevelTutorial_V2.UMG_CharBattleTutorial_LevelTutorial_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuideCharacterTutorial/Controller/c_UMG_CharBattleTutorial_LevelTutorial_V2"
  },
  {
    WidgetName = "UMG_BattleTutorialInfo_LevelTutorial",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/BattleTutorialInfo/UMG_BattleTutorialInfo_LevelTutorial.UMG_BattleTutorialInfo_LevelTutorial_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuideUI/BattleTutorialInfo/Controller/c_UMG_BattleTutorialInfo_LevelTutorial"
  }
}
return SMC_Common_DetectiveGuideCharacterTutorial

local SMC_Common_CharacterTutorialUI = {}
SMC_Common_CharacterTutorialUI.WidgetPanelList = {
  {
    WidgetName = "CharacterTutorialList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharBattleTutorial/UMG_CharBattleTutorial_SkillsList.UMG_CharBattleTutorial_SkillsList_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTutorialUI/Controller/c_UMG_CharacterTutorial_SkillsList",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterTutorialUI
  },
  {
    WidgetName = "CharacterTutorialTaskDetail",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharBattleTutorial/UMG_CharBattleTutorial_Task.UMG_CharBattleTutorial_Task_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTutorialUI/Controller/c_UMG_CharacterTutorial_TaskDetail",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterTutorialUI
  },
  {
    WidgetName = "CharacterTutorialToastGroup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharBattleTutorial/UMG_CharBattleTutorial_TeachingComplete.UMG_CharBattleTutorial_TeachingComplete_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTutorialUI/Controller/c_UMG_CharacterTutorial_ToastGroup"
  },
  {
    WidgetName = "CharacterTutorialToastTutorial",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharBattleTutorial/UMG_CharBattleTutorial_Teaching.UMG_CharBattleTutorial_Teaching_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTutorialUI/Controller/c_UMG_CharacterTutorial_ToastTutorial"
  },
  {
    WidgetName = "UMG_CharBattleTutorial_Specialty",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharBattleTutorial/UMG_CharBattleTutorial_Specialty.UMG_CharBattleTutorial_Specialty_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterTutorialUI/Controller/c_UMG_CharBattleTutorial_Specialty",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharBattleTutorial_Progress
  }
}
SMC_Common_CharacterTutorialUI.CommonIconPath = {
  Sprint = "/Game/UI/Common/Atlas/Icon/HUDOperation/icon_submodule_charactor_sprint.icon_submodule_charactor_sprint",
  Execution = "/Game/UI/Common/Atlas/Icon/HUDOperation/icon_submodule_charactor_ultimate.icon_submodule_charactor_ultimate",
  Block = "/Game/UI/Common/Atlas/Icon/HUDOperation/T_HUDOperation_Block.T_HUDOperation_Block"
}
return SMC_Common_CharacterTutorialUI

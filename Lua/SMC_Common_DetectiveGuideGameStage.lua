local SMC_Common_DetectiveGuideGameStage = {}
SMC_Common_DetectiveGuideGameStage.WidgetPanelList = {
  {
    WidgetName = "UMG_DetectiveGuide_GameStage",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/GameStage/UMG_DetectiveGuide_GameStage_Main.UMG_DetectiveGuide_GameStage_Main_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuideGameStage/Controller/c_UMG_DetectiveGuide_GameStage_New"
  }
}
return SMC_Common_DetectiveGuideGameStage

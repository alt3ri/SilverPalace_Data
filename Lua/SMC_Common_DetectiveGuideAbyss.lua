local SMC_Common_DetectiveGuideAbyss = {}
SMC_Common_DetectiveGuideAbyss.WidgetPanelList = {
  {
    WidgetName = "UMG_DetectiveGuideUI_AbyssPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/Abyss_New/UMG_DetectiveGuideUI_AbyssPanel_New_V2.UMG_DetectiveGuideUI_AbyssPanel_New_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuideAbyss/Controller/c_UMG_DetectiveGuideUI_AbyssPanel_New_V2"
  }
}
SMC_Common_DetectiveGuideAbyss.EntryControllerLuaPath = {
  AbyssEntrance = "Module/CommonSubModule/SubModule_DetectiveGuideAbyss/Controller/EntryController/lt_DGA_EntryController_AbyssEntrance"
}
return SMC_Common_DetectiveGuideAbyss

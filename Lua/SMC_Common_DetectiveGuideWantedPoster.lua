local SMC_Common_DetectiveGuideWantedPoster = {}
SMC_Common_DetectiveGuideWantedPoster.WantedPosterNPCID = 10021
SMC_Common_DetectiveGuideWantedPoster.WantedPosterGroupID = 1
SMC_Common_DetectiveGuideWantedPoster.WidgetPanelList = {
  {
    WidgetName = "UMG_DetectiveGuide_WantedPoster_New",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/DetectiveGuide_WantedPoster/UMG_DetectiveGuide_WantedPoster_V3.UMG_DetectiveGuide_WantedPoster_V3_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuideWantedPoster/Controller/c_UMG_DetectiveGuide_WantedPoster_V3"
  }
}
SMC_Common_DetectiveGuideWantedPoster.DynamicWidgetList = {
  {
    ControllerName = "UMG_DetectiveGuide_WantedPoster_Item",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DetectiveGuideUI/DetectiveGuide_WantedPoster/UMG_DetectiveGuide_WantedPoster_Item.UMG_DetectiveGuide_WantedPoster_Item_C",
    LuaFile = "Module/CommonSubModule/SubModule_DetectiveGuideWantedPoster/Controller/c_UMG_DetectiveGuide_WantedPoster_Item"
  }
}
return SMC_Common_DetectiveGuideWantedPoster

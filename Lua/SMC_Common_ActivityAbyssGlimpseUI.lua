local SMC_Common_ActivityAbyssGlimpseUI = {}
SMC_Common_ActivityAbyssGlimpseUI.WidgetPanelList = {
  {
    WidgetName = "UMG_ActivityAbyssGlimpse_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityAbyssGlimpse/UMG_ActivityAbyssGlimpse_Main.UMG_ActivityAbyssGlimpse_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityAbyssGlimpseUI/Controller/c_UMG_ActivityAbyssGlimpse_Main",
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityAbyssGlimpseUI
  }
}
SMC_Common_ActivityAbyssGlimpseUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_Activity_Common_Title",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Title.UMG_Activity_Common_Title_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Title"
  },
  {
    ControllerName = "UMG_Activity_Common_UnlockTips",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_UnlockTips.UMG_Activity_Common_UnlockTips_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_UnlockTips"
  }
}
return SMC_Common_ActivityAbyssGlimpseUI

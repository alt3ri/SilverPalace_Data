local SMC_UINT_UIPoolV2Test = {}
SMC_UINT_UIPoolV2Test.WidgetPanelList = {
  {
    WidgetName = "UMG_UIPollV2Test_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UINavigationTest/SM_UINT_UIPoolV2Test/UMG_UIPollV2Test_Main.UMG_UIPollV2Test_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UINavigationTest/SM_UINT_UIPoolV2Test/Controller/c_UMG_UIPollV2Test_Main"
  }
}
SMC_UINT_UIPoolV2Test.DynamicWidgetList = {
  {
    ControllerName = "UMG_UIPollV2Test_Item_WithCtrl",
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UINavigationTest/SM_UINT_UIPoolV2Test/UMG_UIPollV2Test_Item_WithCtrl.UMG_UIPollV2Test_Item_WithCtrl_C",
    LuaFile = "Module/MainModule_UINavigationTest/SM_UINT_UIPoolV2Test/Controller/c_UMG_UIPollV2Test_Item_WithCtrl"
  }
}
return SMC_UINT_UIPoolV2Test

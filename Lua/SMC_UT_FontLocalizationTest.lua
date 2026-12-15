local SMC_UT_FontLocalizationTest = {}
SMC_UT_FontLocalizationTest.WidgetPanelList = {
  {
    WidgetName = "UMG_FontLocalizationTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_FontLocalizationTest/UMG_FontLocalizationTest_Main.UMG_FontLocalizationTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_FontLocalizationTest/Controller/c_UMG_FontLocalizationTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_UT_FontLocalizationTest

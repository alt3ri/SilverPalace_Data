local SMC_UT_SPButtonTest = {}
SMC_UT_SPButtonTest.WidgetPanelList = {
  {
    WidgetName = "UMG_SPButtonTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_SPButtonTest/UMG_SPButtonTest_Main.UMG_SPButtonTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_SPButtonTest/Controller/c_UMG_SPButtonTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_UT_SPButtonTest

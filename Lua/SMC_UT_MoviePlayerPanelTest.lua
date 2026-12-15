local SMC_UT_MoviePlayerPanelTest = {}
SMC_UT_MoviePlayerPanelTest.ViewModelPath = ""
SMC_UT_MoviePlayerPanelTest.WidgetPanelList = {
  {
    WidgetName = "UMG_MoviePlayerPanelTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_MoviePlayerPanelTest/UMG_MoviePlayerPanelTest_Main.UMG_MoviePlayerPanelTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_MoviePlayerPanelTest/Controller/c_UMG_MoviePlayerPanelTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_UT_MoviePlayerPanelTest

local SMC_UT_ProgressBarTest = {}
SMC_UT_ProgressBarTest.ViewModelPath = ""
SMC_UT_ProgressBarTest.WidgetPanelList = {
  {
    WidgetName = "UMG_ProgressBarTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_ProgressBarTest/UMG_ProgressBarTest_Main.UMG_ProgressBarTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_ProgressBarTest/Controller/c_UMG_ProgressBarTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_UT_ProgressBarTest

local SMC_UT_Match3GameTest = {}
SMC_UT_Match3GameTest.ViewModelPath = ""
SMC_UT_Match3GameTest.WidgetPanelList = {
  {
    WidgetName = "UMG_Match3GameTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    ZOrder = 0,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_Match3GameTest/UMG_Match3GameTest_Main.UMG_Match3GameTest_Main_C",
    LuaFile = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/Controller/c_UMG_Match3GameTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_UT_Match3GameTest

local SMC_UT_TransitionTest = {}
SMC_UT_TransitionTest.WidgetPanelList = {
  {
    WidgetName = "UMG_TransitionTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_TransitionTest/UMG_TransitionTest_Main.UMG_TransitionTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_TransitionTest/Controller/c_UMG_TransitionTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_UT_TransitionTest

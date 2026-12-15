local SMC = {}
SMC.ViewModelPath = ""
SMC.WidgetPanelList = {
  {
    WidgetName = "UMG_FallViewEntranceTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_FallViewEntranceTest/UMG_FallViewEntranceTest_Main.UMG_FallViewEntranceTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_FallViewEntranceTest/Controller/c_UMG_FallViewEntranceTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC

local SMC_UT_DragRegionReceiveTest = {}
SMC_UT_DragRegionReceiveTest.WidgetPanelList = {
  {
    WidgetName = "UMG_DragRegionReceiveTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_DragRegionReceiveTest/UMG_DragRegionReceiveTest_Main.UMG_DragRegionReceiveTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_DragRegionReceiveTest/Controller/c_UMG_DragRegionReceiveTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_UT_DragRegionReceiveTest

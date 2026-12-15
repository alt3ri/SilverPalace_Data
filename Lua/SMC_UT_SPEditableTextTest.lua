local SMC_UT_SPEditableTextTest = {}
SMC_UT_SPEditableTextTest.WidgetPanelList = {
  {
    WidgetName = "UMG_SPEditableTextTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_SPEditableTextTest/UMG_SPEditableTextTest_Main.UMG_SPEditableTextTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_SPEditableTextTest/Controller/c_UMG_SPEditableTextTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_UT_SPEditableTextTest

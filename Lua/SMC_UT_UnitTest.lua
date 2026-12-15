local SMC_UT_UnitTest = {}
SMC_UT_UnitTest.WidgetPanelList = {
  {
    WidgetName = "UMG_UnitTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerSpecialTop,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_UnitTest/UMG_UnitTest_Main.UMG_UnitTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_UnitTest/Controller/c_UMG_UnitTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_UT_UnitTest.ViewModelVariableTable = {}
SMC_UT_UnitTest.ViewModelVariableTable.MainWidget_TestTextValue = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_UT_UnitTest

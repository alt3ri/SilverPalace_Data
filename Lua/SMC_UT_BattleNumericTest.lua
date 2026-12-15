local SMC_UT_BattleNumericTest = {}
SMC_UT_BattleNumericTest.ViewModelPath = ""
SMC_UT_BattleNumericTest.WidgetPanelList = {
  {
    WidgetName = "UMG_BattleNumericTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_BattleNumericTest/UMG_BattleNumericTest_Main.UMG_BattleNumericTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_BattleNumericTest/Controller/c_UMG_BattleNumericTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_UT_BattleNumericTest

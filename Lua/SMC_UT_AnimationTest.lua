local SMC_UT_AnimationTest = {}
SMC_UT_AnimationTest.ViewModelPath = ""
SMC_UT_AnimationTest.WidgetPanelList = {
  {
    WidgetName = "UMG_AnimationTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_AnimationTest/UMG_AnimationTest_Main.UMG_AnimationTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_AnimationTest/Controller/c_UMG_AnimationTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_UT_AnimationTest

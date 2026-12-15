local SMC_UT_FireWorksViewTest = {}
SMC_UT_FireWorksViewTest.ViewModelPath = ""
SMC_UT_FireWorksViewTest.WidgetPanelList = {
  {
    WidgetName = "UMG_FireWorksViewTest_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_UnitTest/SM_UT_FireWorksViewTest/UMG_FireWorksViewTest_Main.UMG_FireWorksViewTest_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_UnitTest/SM_UT_FireWorksViewTest/Controller/c_UMG_FireWorksViewTest_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      },
      {
        LogicKey = "LK_Look",
        TriggerType = UE.ESPUIInputTriggerType.Continuous,
        bCutOffInput = true
      }
    }
  }
}
return SMC_UT_FireWorksViewTest

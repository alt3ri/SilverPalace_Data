local SMC_Common_BeginnerGameStage = {}
SMC_Common_BeginnerGameStage.WidgetPanelList = {
  {
    WidgetName = "UMG_Beginner_GameStage_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Beginner_GameStage/UMG_Beginner_GameStage_Main.UMG_Beginner_GameStage_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BeginnerGameStage/Controller/c_UMG_Beginner_GameStage_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BeginnerGameStage,
    bBindingDebug = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_E",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Q",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_BeginnerGameStage.Bg01BPPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Beginner_GameStage/Img_Beginner_GameStage_BG_.Img_Beginner_GameStage_BG_"
SMC_Common_BeginnerGameStage.Bg02BPPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/Beginner_GameStage/Img_Beginner_GameStage_BG_3.Img_Beginner_GameStage_BG_3"
return SMC_Common_BeginnerGameStage

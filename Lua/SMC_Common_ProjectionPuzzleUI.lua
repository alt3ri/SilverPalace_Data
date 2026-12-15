local SMC_Common_ProjectionPuzzleUI = {}
SMC_Common_ProjectionPuzzleUI.WidgetPanelList = {
  {
    WidgetName = "UMG_ProjectionPuzzle_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ProjectionPuzzle/UMG_ProjectionPuzzle_Main.UMG_ProjectionPuzzle_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ProjectionPuzzleUI/Controller/c_UMG_ProjectionPuzzle_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ProjectionPuzzleMainUI
  },
  {
    WidgetName = "UMG_ProjectionPuzzle_Fight_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ProjectionPuzzle/Widgets/UMG_ProjectionPuzzle_Fight_List.UMG_ProjectionPuzzle_Fight_List_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ProjectionPuzzleUI/Controller/c_UMG_ProjectionPuzzle_Fight_List",
    InputBindingList = {
      {
        LogicKey = "LK_Key_L",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_1",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_2",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_3",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Up",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Left",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Down",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_ProjectionPuzzle_Fight_Num",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ProjectionPuzzle/Widgets/UMG_ProjectionPuzzle_Fight_Num.UMG_ProjectionPuzzle_Fight_Num_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ProjectionPuzzleUI/Controller/c_UMG_ProjectionPuzzle_Fight_Num"
  }
}
return SMC_Common_ProjectionPuzzleUI

local SMC_BW_DungeonLevelSelectUI = {}
SMC_BW_DungeonLevelSelectUI.WidgetPanelList = {
  {
    WidgetName = "UMG_DungeonLevelSelectUI_Main_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_DungeonLevelSelectUI/DungeonLevelSelectUI_V2/UMG_DungeonLevelSelectUI_Main_V2.UMG_DungeonLevelSelectUI_Main_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_DungeonLevelSelectUI/Controller/c_UMG_DungeonLevelSelectUI_Main_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DungeonsLvSelectUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_DungeonLevelSelectUI_Popup_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_DungeonLevelSelectUI/DungeonLevelSelectUI_V2/UMG_DungeonLevelSelectUI_Popup_V2.UMG_DungeonLevelSelectUI_Popup_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_DungeonLevelSelectUI/Controller/c_UMG_DungeonLevelSelectUI_Popup_V2",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
return SMC_BW_DungeonLevelSelectUI

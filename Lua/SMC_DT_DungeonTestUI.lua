local SMC_DT_DungeonTestUI = {}
SMC_DT_DungeonTestUI.WidgetPanelList = {
  {
    WidgetName = "UMG_DungeonTestUI_Entrance",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_DungeonTest/SM_DT_DungeonTestUI/UMG_DungeonTestUI_Entrance.UMG_DungeonTestUI_Entrance_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/Controller/c_UMG_DungeonTestUI_Entrance",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DTUI_Entrance
  },
  {
    WidgetName = "UMG_DungeonTestUI_Pause",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_DungeonTest/SM_DT_DungeonTestUI/UMG_DungeonTestUI_Pause.UMG_DungeonTestUI_Pause_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/Controller/c_UMG_DungeonTestUI_Pause",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DTUI_Pause
  },
  {
    WidgetName = "UMG_DungeonTestUI_Victory",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_DungeonTest/SM_DT_DungeonTestUI/UMG_DungeonTestUI_Victory.UMG_DungeonTestUI_Victory_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/Controller/c_UMG_DungeonTestUI_Victory",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DTUI_Victory
  },
  {
    WidgetName = "UMG_DungeonTestUI_Defeated",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_DungeonTest/SM_DT_DungeonTestUI/UMG_DungeonTestUI_Defeated.UMG_DungeonTestUI_Defeated_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/Controller/c_UMG_DungeonTestUI_Defeated",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DTUI_Defeated
  }
}
SMC_DT_DungeonTestUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_DungeonTestUI_CharacterHeadIcon",
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_DungeonTest/SM_DT_DungeonTestUI/UMG_DungeonTestUI_CharacterHeadIcon.UMG_DungeonTestUI_CharacterHeadIcon_C",
    LuaFile = "Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/Controller/c_UMG_DungeonTestUI_CharacterHeadIcon"
  },
  {
    ControllerName = "UMG_DungeonTestUI_CharacterSlot",
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_DungeonTest/SM_DT_DungeonTestUI/UMG_DungeonTestUI_CharacterSlot.UMG_DungeonTestUI_CharacterSlot_C",
    LuaFile = "Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/Controller/c_UMG_DungeonTestUI_CharacterSlot"
  },
  {
    ControllerName = "UMG_DungeonTestUI_DungeonInfo",
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_DungeonTest/SM_DT_DungeonTestUI/UMG_DungeonTestUI_DungeonInfo.UMG_DungeonTestUI_DungeonInfo_C",
    LuaFile = "Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/Controller/c_UMG_DungeonTestUI_DungeonInfo"
  },
  {
    ControllerName = "UMG_DungeonTestUI_InputBox",
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_DungeonTest/SM_DT_DungeonTestUI/UMG_DungeonTestUI_InputBox.UMG_DungeonTestUI_InputBox_C",
    LuaFile = "Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/Controller/c_UMG_DungeonTestUI_InputBox"
  },
  {
    ControllerName = "UMG_DungeonTestUI_PauseButton",
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_DungeonTest/SM_DT_DungeonTestUI/UMG_DungeonTestUI_PauseButton.UMG_DungeonTestUI_PauseButton_C",
    LuaFile = "Module/MainModule_DungeonTest/SM_DT_DungeonTestUI/Controller/c_UMG_DungeonTestUI_PauseButton"
  }
}
return SMC_DT_DungeonTestUI

local SMC_Common_MainMenu = {}
SMC_Common_MainMenu.WidgetPanelList = {
  {
    WidgetName = "UMG_MainMenu",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MainMenu/UMG_MainMenu_V2.UMG_MainMenu_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_MainMenu/Controller/c_UMG_MainMenu_K2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MainMenu,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 1
      },
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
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
SMC_Common_MainMenu.AudioIDs = {14067, 14068}
SMC_Common_MainMenu.AudioBigWorld = 30017
SMC_Common_MainMenu.StoreUIJumpID = 26001
SMC_Common_MainMenu.SystemDisableToastID = 1011220083
SMC_Common_MainMenu.ViewModelVariableTable = {}
SMC_Common_MainMenu.ViewModelVariableTable.PlayerName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.PlayerUID = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Level = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.NowExp = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.MaxExp = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Exp = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.WorldLevel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.LevelVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Left_1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Left_2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Left_3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Left_4 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Left_5 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Left_6 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Left_7 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Left_8 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Left_9 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Right_1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Right_2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Right_3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Right_4 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Right_5 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Right_6 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Right_7 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Right_8 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Right_9 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Left_1 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Left_2 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Left_3 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Left_4 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Left_5 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Left_6 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Left_7 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Left_8 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Left_9 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Name_Right_10 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Right_1 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Right_2 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Right_3 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Right_4 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Right_5 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Right_6 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Right_7 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Right_8 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_1 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_2 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_3 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_4 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_5 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Left_1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Left_2 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Left_3 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Left_4 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Left_5 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Left_6 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Left_7 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Left_8 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Left_9 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Left_1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Left_2 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Left_3 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Left_4 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Left_5 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Left_6 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Left_7 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Left_8 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Left_9 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Right_9 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Right_10 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Right_1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Right_2 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Right_3 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Right_4 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Right_5 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Right_6 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Right_7 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Right_8 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Right_9 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Right_10 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Right_1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Right_2 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Right_3 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Right_4 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Right_5 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Right_6 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Right_7 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Right_8 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Right_9 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Banned_Right_10 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Top_1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Top_2 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Top_3 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Top_4 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Top_5 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Enabled_Left_1 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_MainMenu.ViewModelVariableTable.Enabled_Left_2 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_MainMenu.ViewModelVariableTable.Enabled_Left_3 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_MainMenu.ViewModelVariableTable.Enabled_Left_4 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_MainMenu.ViewModelVariableTable.Enabled_Left_5 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_MainMenu.ViewModelVariableTable.Enabled_Left_6 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_MainMenu.ViewModelVariableTable.Enabled_Left_7 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_MainMenu.ViewModelVariableTable.Enabled_Left_8 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_MainMenu.ViewModelVariableTable.Enabled_Left_9 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_MainMenu.ViewModelVariableTable.WidgetSwitcher_Top_1 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_MainMenu.ViewModelVariableTable.WidgetSwitcher_Top_2 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_MainMenu.ViewModelVariableTable.WidgetSwitcher_Top_3 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_MainMenu.ViewModelVariableTable.WidgetSwitcher_Top_4 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_MainMenu.ViewModelVariableTable.WidgetSwitcher_Top_5 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_MainMenu.ViewModelVariableTable.BigWorldTime = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.WorldLevelTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.SText_GetAwayFromStack = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MainMenu.ViewModelVariableTable.Vis_GetAwayFromStack_Hover = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.LevelMaxVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_6 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Lock_Top_6 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.WidgetSwitcher_Top_6 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Left_1 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Left_2 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Left_3 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Left_4 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Left_5 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Left_6 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Left_7 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Left_8 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Left_9 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Right_1 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Right_2 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Right_3 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Right_4 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Right_5 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Right_6 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Right_7 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Right_8 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Right_9 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Opac_Right_10 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_Focus_1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_Focus_2 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_Focus_3 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_Focus_4 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_Focus_5 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MainMenu.ViewModelVariableTable.Visibility_Top_Img_Focus = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_MainMenu

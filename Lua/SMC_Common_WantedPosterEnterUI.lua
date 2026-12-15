local SMC_Common_WantedPosterEnterUI = {}
SMC_Common_WantedPosterEnterUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BW_WPUI_Outsiders_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEnterUI/UMG_BW_WPUI_Outsiders_Main.UMG_BW_WPUI_Outsiders_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterEnterUI/Controller/c_UMG_BW_WPUI_Outsiders_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterEnterUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_BW_WPUI_Content",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEnterUI/UMG_BW_WPUI_Content.UMG_BW_WPUI_Content_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterEnterUI/Controller/c_UMG_BW_WPUI_Content",
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Left",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Right",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Menu",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_X",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 1
      }
    }
  },
  {
    WidgetName = "UMG_BW_WPUI_Tips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEnterUI/UMG_BW_WPUI_Tips.UMG_BW_WPUI_Tips_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterEnterUI/Controller/c_UMG_BW_WPUI_Tips"
  }
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable = {}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_Difficulty = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_NeedLevel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_NeedLevelNumber = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_Exp = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_ExpNumber = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_Blessing = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_Relics = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_Reward = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_FirstReward = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_RefreshReward = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_BtnStart = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_BtnFinish = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_BtnContinue = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_UnlockTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_Blessing = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_Relics = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_Reward = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_FirstReward = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_RefreshReward = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_NewSubTipsLevel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_NewSubTipsContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_WantedName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_TipsBtn = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Color_Relic_2 = {
  Value = {
    R = 0.238398,
    G = 0.020289,
    B = 0.023153,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Color_Relic_3 = {
  Value = {
    R = 0.031896,
    G = 0.246201,
    B = 0.296138,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Color_Relic_4 = {
  Value = {
    R = 0.205079,
    G = 0.095307,
    B = 0.456411,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Color_Relic_5 = {
  Value = {
    R = 0.791298,
    G = 0.520996,
    B = 0.095307,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_StartBtn = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_ContinueBtn = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_UnlockMsg = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_Unlock = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_Lock = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_New = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_BT_Level = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_BT_MaxExp = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_BT_CurExp = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.BT_Percent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_Grade = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Vis_MaxLevel = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterEnterUI.ViewModelVariableTable.Text_PassGamepadTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_WantedPosterEnterUI

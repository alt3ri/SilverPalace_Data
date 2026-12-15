local SMC_Common_Roulette = {}
local InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
SMC_Common_Roulette.SmallWheelDirection = {
  Up = 1,
  Right = 2,
  Down = 3,
  Left = 4
}
SMC_Common_Roulette.SmallWheelInputLogicKey = {
  Left = {
    [SMC_Common_Roulette.SmallWheelDirection.Up] = InputLogicKey.LK_Gamepad_D_Up,
    [SMC_Common_Roulette.SmallWheelDirection.Right] = InputLogicKey.LK_Gamepad_D_Right,
    [SMC_Common_Roulette.SmallWheelDirection.Down] = InputLogicKey.LK_Gamepad_D_Down,
    [SMC_Common_Roulette.SmallWheelDirection.Left] = InputLogicKey.LK_Gamepad_D_Left
  },
  Right = {
    [SMC_Common_Roulette.SmallWheelDirection.Up] = InputLogicKey.LK_Gamepad_Y,
    [SMC_Common_Roulette.SmallWheelDirection.Right] = InputLogicKey.LK_Gamepad_B,
    [SMC_Common_Roulette.SmallWheelDirection.Down] = InputLogicKey.LK_Gamepad_A,
    [SMC_Common_Roulette.SmallWheelDirection.Left] = InputLogicKey.LK_Gamepad_X
  }
}
SMC_Common_Roulette.WidgetPanelList = {
  {
    WidgetName = "UMG_Roulette_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Roulette/UMG_Roulette_Main.UMG_Roulette_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Roulette/Controller/c_UMG_Roulette_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RouletteUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_RightAxis",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_D_Up",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Down",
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
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_X",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_Roulette.AudioIDs = {14078, 14080}
SMC_Common_Roulette.ViewModelVariableTable = {}
SMC_Common_Roulette.ViewModelVariableTable.OperationTips_Text = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Roulette.ViewModelVariableTable.CenterTips_Text = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Roulette.ViewModelVariableTable.CenterTips_Shortcutkey = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Roulette.ViewModelVariableTable.IconColor_01 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.IconColor_02 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.IconColor_03 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.IconColor_04 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.IconColor_05 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.IconColor_06 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.IconColor_07 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.IconColor_08 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.PrevIewColor_10 = {
  Value = {
    R = 1.0,
    G = 1.0,
    B = 1.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.PrevIewColor_6 = {
  Value = {
    R = 1.0,
    G = 1.0,
    B = 1.0,
    A = 0.6
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.PrevIewColor_3 = {
  Value = {
    R = 1.0,
    G = 1.0,
    B = 1.0,
    A = 0.3
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Roulette.ViewModelVariableTable.Vis_Icon_1 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Roulette.ViewModelVariableTable.Vis_Icon_2 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Roulette.ViewModelVariableTable.Vis_Icon_3 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Roulette.ViewModelVariableTable.Vis_Icon_4 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Roulette.ViewModelVariableTable.Vis_Icon_5 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Roulette.ViewModelVariableTable.Vis_Icon_6 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Roulette.ViewModelVariableTable.Vis_Icon_7 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Roulette.ViewModelVariableTable.Vis_Icon_8 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_Roulette

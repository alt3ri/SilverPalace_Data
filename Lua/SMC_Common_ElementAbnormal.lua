local SMC_Common_ElementAbnormal = {}
SMC_Common_ElementAbnormal.WidgetPanelList = {
  {
    WidgetName = "UMG_MainElementAbnormal",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ElementAbnormal/UMG_MainElementAbnormal.UMG_MainElementAbnormal_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ElementAbnormal/Controller/c_UMG_MainElementAbnormal",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ElementAbnormal,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    },
    bShowHomeButton = false
  }
}
SMC_Common_ElementAbnormal.AudioIDs = {14342}
SMC_Common_ElementAbnormal.ViewModelVariableTable = {}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_MainTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_TipTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_Tip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_ListTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Gravity = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Active_Gravity = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_HighLevel_Gravity = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Color_Gravity = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Corrosion = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Active_Corrosion = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_HighLevel_Corrosion = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Color_Corrosion = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Fire = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Active_Fire = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_HighLevel_Fire = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Color_Fire = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Radiation = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Active_Radiation = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_HighLevel_Radiation = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Color_Radiation = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Thunder = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Active_Thunder = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_HighLevel_Thunder = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Color_Thunder = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Ice = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Active_Ice = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_HighLevel_Ice = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Color_Ice = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Burst = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Active_Burst = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_HighLevel_Burst = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Color_Burst = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Silver = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Active_Silver = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_HighLevel_Silver = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Color_Silver = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_Level_Gravity = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_Level_Corrosion = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_Level_Fire = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_Level_Radiation = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_Level_Thunder = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_Level_Ice = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Text_Level_Burst = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Level_Silver = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Buttom_Gravity = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Line_Gravity = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Buttom_Corrosion = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Line_Corrosion = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Buttom_Fire = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Line_Fire = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Buttom_Radiation = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Line_Radiation = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Buttom_Thunder = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Line_Thunder = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Buttom_Ice = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Line_Ice = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Buttom_Burst = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_Normal_Line_Burst = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_SliverLight_Gravity = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_SliverLight_Corrosion = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_SliverLight_Fire = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_SliverLight_Radiation = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_SliverLight_Thunder = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_SliverLight_Ice = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_SliverLight_Burst = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ElementAbnormal.ViewModelVariableTable.Vis_SliverLight_Sliver = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_ElementAbnormal

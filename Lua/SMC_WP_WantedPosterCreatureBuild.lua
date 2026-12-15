local SMC_WP_WantedPosterCreatureBuild = {}
SMC_WP_WantedPosterCreatureBuild.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_CreatureBuild",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterCreatureBuild/UMG_WP_CreatureBuild.UMG_WP_CreatureBuild_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterCreatureBuild/Controller/c_UMG_WP_CreatureBuild",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterViewCreatureBuild,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_D_Down",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Up",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 1
      }
    }
  }
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable = {}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Text_Name = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Text_Level = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Text_SkillTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Text_SkillDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Text_Type_1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Text_Type_2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Text_Type_3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_Main = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_1 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_2 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_3 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_4 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Vis_Type3 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Vis_Slot_4 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_Template_1 = {
  Value = {
    R = 0.226966,
    G = 0.226966,
    B = 0.234551,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_Template_2 = {
  Value = {
    R = 0.078187,
    G = 0.274677,
    B = 0.116971,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_Template_3 = {
  Value = {
    R = 0.097587,
    G = 0.274677,
    B = 0.361307,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_Template_4 = {
  Value = {
    R = 0.23074,
    G = 0.122139,
    B = 0.48515,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_Template_5 = {
  Value = {
    R = 0.527115,
    G = 0.309469,
    B = 0.057805,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_Template_6 = {
  Value = {
    R = 0.238398,
    G = 0.020289,
    B = 0.023153,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_TextColor_Template_1 = {
  Value = {
    R = 0.208637,
    G = 0.208637,
    B = 0.208637,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_TextColor_Template_2 = {
  Value = {
    R = 0.187821,
    G = 0.610496,
    B = 0.270498,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_TextColor_Template_3 = {
  Value = {
    R = 0.300544,
    G = 0.730461,
    B = 0.806952,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_TextColor_Template_4 = {
  Value = {
    R = 0.450786,
    G = 0.238398,
    B = 0.904661,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_TextColor_Template_5 = {
  Value = {
    R = 1.0,
    G = 0.603828,
    B = 0.082283,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Vis_Detail = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Vis_Empty = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Color_Name = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Vis_Type2 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Vis_Slot1_Quality = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Vis_Slot2_Quality = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Vis_Slot3_Quality = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Vis_Slot4_Quality = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Bool_Slot_1 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Bool_Slot_2 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Bool_Slot_3 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Bool_Slot_4 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterCreatureBuild.ViewModelVariableTable.Creature_Text_Empty = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_WP_WantedPosterCreatureBuild

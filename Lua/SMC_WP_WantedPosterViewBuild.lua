local SMC_WP_WantedPosterViewBuild = {}
SMC_WP_WantedPosterViewBuild.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_Hilbert_Souvenir_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_HilbertHotel/UMG_WP_Hilbert_Souvenir_V2.UMG_WP_Hilbert_Souvenir_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterViewBuild/Controller/c_UMG_WP_Hilbert_Souvenir_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterViewBuild,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_WP_WantedPosterViewBuild.TabIconPath = {
  [1] = "/Game/UI/Common/Atlas/Icon/WantedPoster/WantedPoster_Tab/icon_wantedposter_bless.icon_wantedposter_bless",
  [2] = "/Game/UI/Common/Atlas/Icon/WantedPoster/WantedPoster_Tab/icon_wantedposter_relic.icon_wantedposter_relic"
}
SMC_WP_WantedPosterViewBuild.BondLevelNumPath = {
  [1] = "/Game/UI/Common/Atlas/Icon/WantedPoster/LevelIcon/img_level_1.img_level_1",
  [2] = "/Game/UI/Common/Atlas/Icon/WantedPoster/LevelIcon/img_level_2.img_level_2",
  [3] = "/Game/UI/Common/Atlas/Icon/WantedPoster/LevelIcon/img_level_3.img_level_3",
  [4] = "/Game/UI/Common/Atlas/Icon/WantedPoster/LevelIcon/img_level_4.img_level_4",
  [5] = "/Game/UI/Common/Atlas/Icon/WantedPoster/LevelIcon/img_level_5.img_level_5",
  [6] = "/Game/UI/Common/Atlas/Icon/WantedPoster/LevelIcon/img_level_6.img_level_6",
  [7] = "/Game/UI/Common/Atlas/Icon/WantedPoster/LevelIcon/img_level_7.img_level_7",
  [8] = "/Game/UI/Common/Atlas/Icon/WantedPoster/LevelIcon/img_level_8.img_level_8",
  [9] = "/Game/UI/Common/Atlas/Icon/WantedPoster/LevelIcon/img_level_9.img_level_9",
  [10] = "/Game/UI/Common/Atlas/Icon/WantedPoster/LevelIcon/img_level_10.img_level_10"
}
SMC_WP_WantedPosterViewBuild.SubPageList = {
  {
    SubModule = "WantedPosterViewBlessingBuild",
    WidgetName = "UMG_BW_WPUI_Panel_Nev",
    PageName = 1910000114,
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterViewBlessingBuild
  },
  {
    SubModule = "WantedPosterViewBuildRelic",
    WidgetName = "UMG_BW_WPUI_blessingBuild_Relic",
    PageName = 1910000120,
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterViewBuildRelic
  }
}
SMC_WP_WantedPosterViewBuild.BlessingBGPath = {
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue] = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_blue.img_bg_shop_blue",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple] = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_gold_purple.img_bg_shop_gold_purple",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold] = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_gold_blue.img_bg_shop_gold_blue"
}
SMC_WP_WantedPosterViewBuild.PageHub = {
  SubModule = "WantedPosterViewBuild",
  WidgetName = "UMG_BW_WPUI_Up_Tab",
  PageName = "\230\158\132\231\173\145\230\159\165\231\156\139",
  SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterViewBuild
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable = {}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Quality_Color = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Bond_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Blessing_Amount = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Blessing_Content = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Left_Switch_Index = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Right_Switch_Index = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Left_Switch_Enable = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Right_Switch_Enable = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Text_Name = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Text_Level = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Text_SkillTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Text_SkillDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Text_Type_1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Text_Type_2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Text_Type_3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_Main = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_1 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_2 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_3 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_4 = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Vis_Type3 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Vis_Slot_4 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_Template_1 = {
  Value = {
    R = 0.226966,
    G = 0.226966,
    B = 0.234551,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_Template_2 = {
  Value = {
    R = 0.078187,
    G = 0.274677,
    B = 0.116971,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_Template_3 = {
  Value = {
    R = 0.097587,
    G = 0.274677,
    B = 0.361307,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_Template_4 = {
  Value = {
    R = 0.23074,
    G = 0.122139,
    B = 0.48515,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_Template_5 = {
  Value = {
    R = 0.527115,
    G = 0.309469,
    B = 0.057805,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_Template_6 = {
  Value = {
    R = 0.238398,
    G = 0.020289,
    B = 0.023153,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_TextColor_Template_1 = {
  Value = {
    R = 0.208637,
    G = 0.208637,
    B = 0.208637,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_TextColor_Template_2 = {
  Value = {
    R = 0.187821,
    G = 0.610496,
    B = 0.270498,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_TextColor_Template_3 = {
  Value = {
    R = 0.300544,
    G = 0.730461,
    B = 0.806952,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_TextColor_Template_4 = {
  Value = {
    R = 0.450786,
    G = 0.238398,
    B = 0.904661,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_TextColor_Template_5 = {
  Value = {
    R = 1.0,
    G = 0.603828,
    B = 0.082283,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Vis_Detail = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Vis_Empty = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Color_Name = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Vis_Type2 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Vis_Slot1_Quality = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Vis_Slot2_Quality = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Vis_Slot3_Quality = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Vis_Slot4_Quality = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Bool_Slot_1 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Bool_Slot_2 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Bool_Slot_3 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Creature_Bool_Slot_4 = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterViewBuild.ViewModelVariableTable.Gamepad_Vis_Tip = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_WP_WantedPosterViewBuild

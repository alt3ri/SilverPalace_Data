local SMC_WP_WantedPosterViewBlessingBuild = {}
SMC_WP_WantedPosterViewBlessingBuild.WidgetPanelList = {
  {
    WidgetName = "UMG_BW_WPUI_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterViewBuild/UMG_BW_WPUI_Panel.UMG_BW_WPUI_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterViewBlessingBuild/Controller/c_UMG_BW_WPUI_Panel",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterViewBlessingBuild,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_BW_WPUI_Panel_Nev",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterViewBuild/UMG_BW_WPUI_Panel_Nev.UMG_BW_WPUI_Panel_Nev_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterViewBlessingBuild/Controller/c_UMG_BW_WPUI_Panel_Nev",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterViewBlessingBuild,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_B",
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
SMC_WP_WantedPosterViewBlessingBuild.BondLevelNumPath = {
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
SMC_WP_WantedPosterViewBlessingBuild.BlessingBGPath = {
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue] = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_blue.img_bg_shop_blue",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple] = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_gold_purple.img_bg_shop_gold_purple",
  [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold] = "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_gold_blue.img_bg_shop_gold_blue"
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable = {}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.Quality_Color = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.Bond_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.Blessing_Amount = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.Blessing_Content = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.Left_Switch_Index = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.Right_Switch_Index = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.Left_Switch_Enable = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.Right_Switch_Enable = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.BlessingListTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.Empty = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.BondBlessEmpty = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterViewBlessingBuild.ViewModelVariableTable.BlessingText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_WP_WantedPosterViewBlessingBuild

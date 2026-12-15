local SMC_WP_WantedPosterHUD = {}
SMC_WP_WantedPosterHUD.WidgetPanelList = {
  {
    WidgetName = "UMG_WPUI_ProgressTips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterFullScreenNotice/UMG_WPUI_Ending_V3.UMG_WPUI_Ending_V3_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterHUD/Controller/c_UMG_WPUI_ProgressTips",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_WP_HilbertHotelExploreHUD",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterHUD/UMG_WP_HilbertHotelExploreHUD_V3.UMG_WP_HilbertHotelExploreHUD_V3_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterHUD/Controller/c_UMG_WP_HilbertHotelExploreHUD_V3"
  },
  {
    WidgetName = "UMG_WP_Horde_HUDIntegralTop",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Horde/UMG_Horde_HUDIntegralTop.UMG_Horde_HUDIntegralTop_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterHUD/Controller/c_UMG_WP_Horde_HUDIntegralTop"
  },
  {
    WidgetName = "UMG_WP_HilbertHUDInfo_DifficultyText_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/CommonUI_Rogue/UMG_WP_HilbertHUDInfo_DifficultyText_V2.UMG_WP_HilbertHUDInfo_DifficultyText_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterHUD/Controller/c_UMG_WP_HilbertHUDInfo_DifficultyText_V2"
  },
  {
    WidgetName = "UMG_WP_ReactorWidget",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterHUD/UMG_WP_WantedPosterHUD_ReactorWidget.UMG_WP_WantedPosterHUD_ReactorWidget_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterHUD/Controller/c_UMG_WP_ReactorWidget",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterReactorUI
  }
}
SMC_WP_WantedPosterHUD.TaskState = {
  Start = 1,
  Success = 2,
  Failed = 3
}
SMC_WP_WantedPosterHUD.StepState = {
  Start = 1,
  Finished = 2,
  Failed = 3
}
SMC_WP_WantedPosterHUD.ActionState = {Start = 1, Finished = 2}
SMC_WP_WantedPosterHUD.InitReactorEnergyPercentage = 100
SMC_WP_WantedPosterHUD.RomanNumIconPaths = {
  [1] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_Number_1.MI_UIFX_ReactorBall_Number_1",
  [2] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_Number_2.MI_UIFX_ReactorBall_Number_2",
  [3] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_Number_3.MI_UIFX_ReactorBall_Number_3"
}
SMC_WP_WantedPosterHUD.RomanNumBgIconPaths = {
  [1] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/UIController/ReactorWidget/T_Reactor_Number01_Bg.T_Reactor_Number01_Bg",
  [2] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/UIController/ReactorWidget/T_Reactor_Number02_Bg.T_Reactor_Number02_Bg",
  [3] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/UIController/ReactorWidget/T_Reactor_Number03_Bg.T_Reactor_Number03_Bg"
}
SMC_WP_WantedPosterHUD.ProgressBarIconPaths = {
  [1] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_1.MI_UIFX_ReactorBall_1",
  [2] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_2.MI_UIFX_ReactorBall_2",
  [3] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_3.MI_UIFX_ReactorBall_3"
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable = {}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.StaticText_TaskNavTitle = {
  Value = "\230\142\162\231\180\162\228\184\173",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.Text_TaskNavProgress = {
  Value = "<S_Highlight24_O>1</>/12",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.Text_ProgressTipTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.Text_ProgressTipProgress = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.Text_TaskDesc_LeftTop = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.Temp_EntryDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.SwitcherIndex_ProgressTip = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.Vis_BattleStart = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.Vis_BattleEnd = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.MoneyCount = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterHUD.ViewModelVariableTable.Text_Countdown = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_WP_WantedPosterHUD

local SMC_WP_WantedPosterMapUI = {}
SMC_WP_WantedPosterMapUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_WPRR_Map",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterMap/UMG_WP_WPRR_Map.UMG_WP_WPRR_Map_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterMapUI/Controller/c_UMG_WP_WPRR_Map",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterMapUI,
    InputBindingList = {
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  },
  {
    WidgetName = "UMG_WP_WPRR_MapMessage",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterMap/UMG_WP_WPRR_MapMessage.UMG_WP_WPRR_MapMessage_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterMapUI/Controller/c_UMG_WP_WPRR_MapMessage",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterMapUI,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_D_Left",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Right",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Look",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  }
}
SMC_WP_WantedPosterMapUI.ViewModelVariableTable = {}
SMC_WP_WantedPosterMapUI.ViewModelVariableTable.Zoom = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_WP_WantedPosterMapUI.ViewModelVariableTable.Zoom0 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_WP_WantedPosterMapUI.ViewModelVariableTable.CurStepStr = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterMapUI.ViewModelVariableTable.StepCountStr = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterMapUI.ViewModelVariableTable.Schedule = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_WP_WantedPosterMapUI

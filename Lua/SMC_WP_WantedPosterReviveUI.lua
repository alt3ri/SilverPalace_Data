local SMC_WP_WantedPosterReviveUI = {}
SMC_WP_WantedPosterReviveUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BW_WPUI_RolePopup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterReviveUI/UMG_BW_WPUI_RolePopup.UMG_BW_WPUI_RolePopup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterReviveUI/Controller/c_UMG_BW_WPUI_RolePopup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterReviveUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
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
        LogicKey = "LK_Gamepad_RS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_X",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_WP_WantedPosterReviveUI.ViewModelVariableTable = {}
SMC_WP_WantedPosterReviveUI.ViewModelVariableTable.TextTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterReviveUI.ViewModelVariableTable.TextConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterReviveUI.ViewModelVariableTable.TextCancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterReviveUI.ViewModelVariableTable.TextSelectTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterReviveUI.ViewModelVariableTable.TextCost = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterReviveUI.ViewModelVariableTable.Vis_OverlayTips = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterReviveUI.ViewModelVariableTable.Vis_ConfirmButton = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterReviveUI.ViewModelVariableTable.Vis_ConfirmGrey = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterReviveUI.ViewModelVariableTable.Vis_GreyText = {
  Value = 3,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_WP_WantedPosterReviveUI

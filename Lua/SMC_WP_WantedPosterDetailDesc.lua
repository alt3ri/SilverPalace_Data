local SMC_WP_WantedPosterDetailDesc = {}
SMC_WP_WantedPosterDetailDesc.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_WPDD_Bond",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterDetailDesc/UMG_WP_WPDD_Bond.UMG_WP_WPDD_Bond_C",
    ZOrder = 3,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterDetailDesc/Controller/c_UMG_WP_WPDD_Bond",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterDetailDesc,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  },
  {
    WidgetName = "UMG_WP_WPDD_Normal",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterDetailDesc/UMG_WP_WPDD_Normal.UMG_WP_WPDD_Normal_C",
    ZOrder = 3,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterDetailDesc/Controller/c_UMG_WP_WPDD_Normal",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterDetailDesc,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_WP_WPDD_Gem",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_WantedPosterDetailDesc/UMG_WP_WPDD_Gem.UMG_WP_WPDD_Gem_C",
    ZOrder = 3,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_WantedPosterDetailDesc/Controller/c_UMG_WP_WPDD_Gem",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterDetailDesc,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    bBindingDebug = true
  }
}
SMC_WP_WantedPosterDetailDesc.EDetailDescType = {
  Bless = 1,
  Relic = 2,
  Creature = 3,
  Bond = 4
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable = {}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.StaticText_NextStage = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.LinearColor_Entry = {
  Value = {
    R = 0.0,
    G = 0.0,
    B = 0.0,
    A = 0.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.Text_Name = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.Text_Desc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.StaticText_Tip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.SwitcherIndex_Icon = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.Vis_NextBondStage = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.TempText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.Text_BondType = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.Vis_NextArrow = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.Vis_QualityBG = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.Vis_BondAffix = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_WP_WantedPosterDetailDesc.ViewModelVariableTable.Vis_CurDesc = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_WP_WantedPosterDetailDesc

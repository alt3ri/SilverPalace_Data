local SMC_Common_GuideTips = {}
SMC_Common_GuideTips.WidgetPanelList = {
  {
    WidgetName = "UMG_GuideTips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideTips/UMG_GuideTips.UMG_GuideTips_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideTips/Controller/c_UMG_GuideTips",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GuideTipsUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_GuideTips_2K",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideTips/UMG_GuideTips_2K.UMG_GuideTips_2K_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideTips/Controller/c_UMG_GuideTips_2K",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GuideTipsUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_None",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_GuideTips_Movie_Slot",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideTips/UMG_GuideTips_Movie_Slot.UMG_GuideTips_Movie_Slot_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GuideTips/Controller/c_UMG_GuideTips_Movie_Slot"
  },
  {
    WidgetName = "UMG_GuideTips_Slot",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideTips/UMG_GuideTips_Slot.UMG_GuideTips_Slot_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GuideTips/Controller/c_UMG_GuideTips_Slot"
  }
}
SMC_Common_GuideTips.ViewModelVariableTable = {}
SMC_Common_GuideTips.ViewModelVariableTable.GuideTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideTips.ViewModelVariableTable.GuideContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideTips.ViewModelVariableTable.ButtonLeftVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideTips.ViewModelVariableTable.ButtonRightVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideTips.ViewModelVariableTable.ButtonConfirmVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideTips.ViewModelVariableTable.ButtonConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideTips.ViewModelVariableTable.ButtonLeftNotVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideTips.ViewModelVariableTable.ButtonRightNotVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideTips.ViewModelVariableTable.GuideRender = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_GuideTips.ViewModelVariableTable.GamePadLeftVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideTips.ViewModelVariableTable.GamePadRightVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideTips.ViewModelVariableTable.GamePadLeftTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideTips.ViewModelVariableTable.GamePadRightTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideTips.ViewModelVariableTable.IsShowLR = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_GuideTips

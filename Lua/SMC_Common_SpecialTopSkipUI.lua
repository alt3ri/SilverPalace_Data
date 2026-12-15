local SMC_Common_SpecialTopSkipUI = {}
SMC_Common_SpecialTopSkipUI.WidgetPanelList = {
  {
    WidgetName = "UMG_SpecialTop_SkipUI",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerSpecialTop,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_SpecialTopSkipUI/UMG_SpecialTop_SkipUI.UMG_SpecialTop_SkipUI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_SpecialTopSkipUI/Controller/c_UMG_SpecialTop_SkipUI",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SpecialTopSkipUI
  }
}
return SMC_Common_SpecialTopSkipUI

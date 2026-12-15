local SMC_HD_HomeDecorationHUD = {}
SMC_HD_HomeDecorationHUD.WidgetPanelList = {
  {
    WidgetName = "UMG_RealtySystem_HUD_FuncEntry",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/HUD/UMG_RealtySystem_HUD_FuncEntry.UMG_RealtySystem_HUD_FuncEntry_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HomeDecoration/SM_HD_HomeDecorationHUD/Controller/c_UMG_RealtySystem_HUD_FuncEntry",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HUD_RealtyFuncEntry
  }
}
return SMC_HD_HomeDecorationHUD

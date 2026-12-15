local SMC_Common_CompendiumUIEquipment = {}
SMC_Common_CompendiumUIEquipment.WidgetPanelList = {
  {
    WidgetName = "UMG_CompendiumUI_Equipment",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CompendiumUI/UMG_CompendiumUI_Equipment.UMG_CompendiumUI_Equipment_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CompendiumUI/SubModule_CompendiumUIEquipment/Controller/c_UMG_CompendiumUI_Equipment",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CompendiumUIEquipment,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_CompendiumUIEquipment

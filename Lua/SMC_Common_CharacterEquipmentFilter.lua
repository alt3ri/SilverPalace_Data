local SMC_Common_CharacterEquipmentFilter = {}
SMC_Common_CharacterEquipmentFilter.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterEquipmentFilter",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipmentFilter/UMG_CharacterEquipmentFilter.UMG_CharacterEquipmentFilter_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipmentFilter/Controller/c_UMG_CharacterEquipmentFilter",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.EquipmentFilterUI
  },
  {
    WidgetName = "UMG_CharacterEquipmentFilter_Popup_PriAttr",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipmentFilter/UMG_CharacterEquipmentFilter_Popup_PriAttr.UMG_CharacterEquipmentFilter_Popup_PriAttr_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipmentFilter/Controller/c_UMG_CharacterEquipmentFilter_Popup_PriAttr",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterEquipmentFilter_Popup_SecAttr",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipmentFilter/UMG_CharacterEquipmentFilter_Popup_SecAttr.UMG_CharacterEquipmentFilter_Popup_SecAttr_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipmentFilter/Controller/c_UMG_CharacterEquipmentFilter_Popup_SecAttr",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterEquipmentFilter_Popup_SetSelection",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipmentFilter/UMG_CharacterEquipmentFilter_Popup_SetSelection.UMG_CharacterEquipmentFilter_Popup_SetSelection_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipmentFilter/Controller/c_UMG_CharacterEquipmentFilter_Popup_SetSelection",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterEquipmentFilter_Popup_CoreEquip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterEquipmentFilter/UMG_CharacterEquipmentFilter_Popup_CoreEquip.UMG_CharacterEquipmentFilter_Popup_CoreEquip_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterEquipmentFilter/Controller/c_UMG_CharacterEquipmentFilter_Popup_CoreEquip",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MainEquipmentFilterUI
  }
}
SMC_Common_CharacterEquipmentFilter.StateContextConfig = {
  [_SP.DataManager.DataEnumTypeConfig.EquipFilterType.IsLock] = {"is_lock", 1011910017},
  [_SP.DataManager.DataEnumTypeConfig.EquipFilterType.Equiped] = {"has_owner", 1011910020}
}
SMC_Common_CharacterEquipmentFilter.TabType = {Attribute = 1, State = 2}
SMC_Common_CharacterEquipmentFilter.EquipFilterTabConfig = {
  [SMC_Common_CharacterEquipmentFilter.TabType.Attribute] = {TitleName = 1011910010},
  [SMC_Common_CharacterEquipmentFilter.TabType.State] = {TitleName = 1011910011}
}
SMC_Common_CharacterEquipmentFilter.CoreEnchantNoAvatarId = {NoEnchant = -1, CommonEnchant = 0}
SMC_Common_CharacterEquipmentFilter.CoreEnchantTitle = {
  [SMC_Common_CharacterEquipmentFilter.CoreEnchantNoAvatarId.NoEnchant] = 1011910033,
  [SMC_Common_CharacterEquipmentFilter.CoreEnchantNoAvatarId.CommonEnchant] = 1011910034
}
return SMC_Common_CharacterEquipmentFilter

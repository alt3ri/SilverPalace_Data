local SMC_Common_GoodsClickPopup = {}
SMC_Common_GoodsClickPopup.WidgetPanelList = {
  {
    WidgetName = "UMG_PurchasePopup_Basic",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/PurchasePopup/UMG_PurchasePopup_Basic.UMG_PurchasePopup_Basic_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Basic",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GoodsClickPopupUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_PurchasePopup_Character",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/PurchasePopup/UMG_PurchasePopup_Character.UMG_PurchasePopup_Character_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Character",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GoodsClickPopupUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_PurchasePopup_Consumable",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/PurchasePopup/UMG_PurchasePopup_Consumable.UMG_PurchasePopup_Consumable_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Consumable",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GoodsClickPopupUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_PurchasePopup_Present",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/PurchasePopup/UMG_PurchasePopup_Present.UMG_PurchasePopup_Present_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Present",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GoodsClickPopupUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_PurchasePopup_Weapon",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/PurchasePopup/UMG_PurchasePopup_Weapon.UMG_PurchasePopup_Weapon_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Weapon",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GoodsClickPopupUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_PurchasePopup_Equipment",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/PurchasePopup/UMG_PurchasePopup_Equipment.UMG_PurchasePopup_Equipment_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Equipment",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GoodsClickPopupUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_PurchasePopup_Equipment_Core",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StoreUI/PurchasePopup/UMG_PurchasePopup_Equipment_Core.UMG_PurchasePopup_Equipment_Core_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GoodsClickPopup/Controller/c_UMG_PurchasePopup_Equipment_Core",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GoodsClickPopupUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_GoodsClickPopup.FakeMotiveShowType = 33
return SMC_Common_GoodsClickPopup

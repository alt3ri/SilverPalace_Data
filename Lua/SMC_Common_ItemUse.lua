local SMC_Common_ItemUse = {}
local ConsumeItemPopWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Bag/UMG_BagConsumeItemPop.UMG_BagConsumeItemPop_C"
SMC_Common_ItemUse.WidgetPanelList = {
  {
    WidgetName = "UMG_ItemUse_Blood",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = ConsumeItemPopWidgetPath,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemUse/Controller/c_UMG_ItemUse_Blood",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ItemUseUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_ItemUse_PermanentLiquid",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = ConsumeItemPopWidgetPath,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemUse/Controller/c_UMG_ItemUse_PermanentLiquid",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ItemUseUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_ItemUse_LiquidSilver",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = ConsumeItemPopWidgetPath,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemUse/Controller/c_UMG_ItemUse_LiquidSilver",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ItemUseUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_ItemUse_TeamBuff",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = ConsumeItemPopWidgetPath,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemUse/Controller/c_UMG_ItemUse_TeamBuff",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ItemUseUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Bag_BuffDetails",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Bag/UMG_Bag_BuffDetails.UMG_Bag_BuffDetails_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_ItemUse/Controller/c_UMG_Bag_BuffDetails",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_ItemUse.SystemFunctionGroupName = "ItemUseUI"
SMC_Common_ItemUse.UseResultTimeoutSeconds = 5
SMC_Common_ItemUse.Type2Widget = {
  [_SP.DataManager.DataEnumTypeConfig.ItemEffectType.Blood] = "UMG_ItemUse_Blood",
  [_SP.DataManager.DataEnumTypeConfig.ItemEffectType.PermanentLiquid] = "UMG_ItemUse_PermanentLiquid",
  [_SP.DataManager.DataEnumTypeConfig.ItemEffectType.LiquidSilver] = "UMG_ItemUse_LiquidSilver",
  [_SP.DataManager.DataEnumTypeConfig.ItemEffectType.TeamBuff] = "UMG_ItemUse_TeamBuff"
}
return SMC_Common_ItemUse

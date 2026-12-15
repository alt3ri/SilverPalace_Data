local SMC_BW_UrbanMemoryUI = {}
SMC_BW_UrbanMemoryUI.WidgetPanelList = {
  {
    WidgetName = "UMG_UrbanMemoryUI_Submit_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_UrbanMemoryUI/UMG_UrbanMemoryUI_Submit_Main_V2.UMG_UrbanMemoryUI_Submit_Main_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_UrbanMemoryUI/Controller/c_UMG_UrbanMemoryUI_Submit_Main_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CoreCollectionSubmitUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_UrbanMemoryUI_ObtainItemsUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_UrbanMemoryUI/UMG_UrbanMemoryUI_ObtainItemsUI_V2.UMG_UrbanMemoryUI_ObtainItemsUI_V2_C",
    ZOrder = 10,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_UrbanMemoryUI/Controller/c_UMG_UrbanMemoryUI_ObtainItemsUI_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.UrbanMemoryObtainItemsUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_BW_UrbanMemoryUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_UrbanMemoryUI_Submit_OverView_Item",
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_UrbanMemoryUI/UMG_UrbanMemoryUI_Submit_OverView_Item.UMG_UrbanMemoryUI_Submit_OverView_Item_C",
    LuaFile = "Module/MainModule_BigWorld/SM_BW_UrbanMemoryUI/Controller/c_UMG_UrbanMemoryUI_Submit_OverView_Item"
  }
}
SMC_BW_UrbanMemoryUI.RewardStateEnum = {
  Claimed = 0,
  Unfinished = 1,
  Claimable = 2
}
return SMC_BW_UrbanMemoryUI

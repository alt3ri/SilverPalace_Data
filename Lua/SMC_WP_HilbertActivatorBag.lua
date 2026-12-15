local SMC_WP_HilbertActivatorBag = {}
SMC_WP_HilbertActivatorBag.WidgetPanelList = {
  {
    WidgetName = "UMG_WP_HilbertActivatorBag",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_WantedPoster/SM_WP_HilbertHotel/UMG_WP_HilbertActivatorBag_V3.UMG_WP_HilbertActivatorBag_V3_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_WantedPoster/SM_WP_HilbertActivatorBag/Controller/c_UMG_WP_HilbertActivatorBag_V3",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HilbertActivatorBagUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_WP_HilbertActivatorBag

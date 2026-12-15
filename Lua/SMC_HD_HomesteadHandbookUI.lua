local SMC_HD_HomesteadHandbookUI = {}
SMC_HD_HomesteadHandbookUI.WidgetPanelList = {
  {
    WidgetName = "UMG_RenoHB_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/RenoHB/UMG_RenoHB_Panel.UMG_RenoHB_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_HomeDecoration/SM_HD_HomesteadHandbookUI/Controller/c_UMG_RenoHB_Panel",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HomesteadHandbookUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Q",
        TriggerType = UE.ESPUIInputTriggerType.Interval
      },
      {
        LogicKey = "LK_Key_E",
        TriggerType = UE.ESPUIInputTriggerType.Interval
      }
    },
    bShowHomeButton = false
  }
}
return SMC_HD_HomesteadHandbookUI

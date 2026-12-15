local SMC_BW_HuntNodeMonsterDetailUI = {}
SMC_BW_HuntNodeMonsterDetailUI.WidgetPanelList = {
  {
    WidgetName = "UMG_HuntDetailsUI_MonsterDetails_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_HuntDetailUI/UMG_HuntDetailsUI_MonsterDetails_Popup.UMG_HuntDetailsUI_MonsterDetails_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_HuntNodeMonsterDetailUI/Controller/c_UMG_HuntDetailsUI_MonsterDetails_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HuntNodeMonsterDetailUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_BW_HuntNodeMonsterDetailUI

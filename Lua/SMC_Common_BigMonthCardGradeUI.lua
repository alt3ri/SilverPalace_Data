local SMC_Common_BigMonthCardGradeUI = {}
SMC_Common_BigMonthCardGradeUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BigMonthCardGrade_ObtainItemsUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMonthCard/UMG_BigMonthCard_ObtainItemsUI.UMG_BigMonthCard_ObtainItemsUI_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BigMonthCardGradeUI/Controller/c_UMG_BigMonthCardGrade_ObtainItemsUI",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardGradeUI
  }
}
SMC_Common_BigMonthCardGradeUI.EnmBigMonthCardGrade = {
  ENM_BIG_MONTH_CARD_GRADE_NONE = 0,
  ENM_BIG_MONTH_CARD_GRADE_PAID = 1,
  ENM_BIG_MONTH_CARD_GRADE_PRIME = 2
}
return SMC_Common_BigMonthCardGradeUI

local SMC_Common_GuideCheckListUI = {}
SMC_Common_GuideCheckListUI.WidgetPanelList = {
  {
    WidgetName = "UMG_GuideList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideCheckListUI/UMG_GuideList.UMG_GuideList_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GuideCheckListUI/Controller/c_UMG_GuideList",
    bBindingDebug = true
  }
}
SMC_Common_GuideCheckListUI.AudioIDs = {
  14048,
  14270,
  14269,
  14039
}
SMC_Common_GuideCheckListUI.ViewModelVariableTable = {}
SMC_Common_GuideCheckListUI.ViewModelVariableTable.TextBlock_TaskTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_GuideCheckListUI

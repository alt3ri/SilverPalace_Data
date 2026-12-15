local SMC_Common_PuzzleUI = {}
SMC_Common_PuzzleUI.WidgetPanelList = {}
SMC_Common_PuzzleUI.WidgetPanelList_Dynamic = {
  {
    WidgetName = "UMG_PuzzleUI_Hint",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_PuzzleUI/UMG_PuzzleUI_Hint.UMG_PuzzleUI_Hint_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_PuzzleUI/Controller/c_UMG_PuzzleUI_Hint"
  }
}
SMC_Common_PuzzleUI.ViewModelVariableTable = {}
SMC_Common_PuzzleUI.ViewModelVariableTable.SwitcherIndex_Countdown = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_PuzzleUI.ViewModelVariableTable.Text_Countdown = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_PuzzleUI.ViewModelVariableTable.Text_Hint = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_PuzzleUI

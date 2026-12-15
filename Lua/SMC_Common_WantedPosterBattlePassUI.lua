local SMC_Common_WantedPosterBattlePassUI = {}
SMC_Common_WantedPosterBattlePassUI.WantedPosterGroupID = 1
SMC_Common_WantedPosterBattlePassUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WPUI_BattlePass_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterBattlePassUI/UMG_WPUI_BattlePass_Main.UMG_WPUI_BattlePass_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterBattlePassUI/Controller/c_UMG_WPUI_BattlePass_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterBattlePassUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  }
}
SMC_Common_WantedPosterBattlePassUI.ViewModelVariableTable = {}
SMC_Common_WantedPosterBattlePassUI.ViewModelVariableTable.Int_BtnType = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_WantedPosterBattlePassUI.ViewModelVariableTable.Text_Exp = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterBattlePassUI.ViewModelVariableTable.Text_Level = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterBattlePassUI.ViewModelVariableTable.Text_Title = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterBattlePassUI.ViewModelVariableTable.Float_Percent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
return SMC_Common_WantedPosterBattlePassUI

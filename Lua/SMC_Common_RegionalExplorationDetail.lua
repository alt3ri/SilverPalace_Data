local SMC_Common_RegionalExplorationDetail = {}
SMC_Common_RegionalExplorationDetail.WidgetPanelList = {
  {
    WidgetName = "UMG_RegionalExplorationDetail",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RegionalExplorationDetail/UMG_RegionalExplorationDetail_V2.UMG_RegionalExplorationDetail_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RegionalExplorationDetail/Controller/c_UMG_RegionalExplorationDetail",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RegionalExplorationDetail,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_RegionalExplorationDetail_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RegionalExplorationDetail/UMG_RUMG_RegionalExplorationDetail_Popup_V2.UMG_RUMG_RegionalExplorationDetail_Popup_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RegionalExplorationDetail/Controller/c_UMG_RegionalExplorationDetail_Popup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  }
}
SMC_Common_RegionalExplorationDetail.AudioIDs = {
  14310,
  14036,
  14029,
  14062
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable = {}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.SubRegionName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.ExplorationName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.ExplorationValue = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.DefaultSwitchBtnVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_1_Locked_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_2_Locked_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_3_Locked_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_4_Locked_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_1_Finished_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_2_Finished_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_3_Finished_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_4_Finished_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_1_Got_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_2_Got_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_3_Got_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_4_Got_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.KeyTipsVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.PopUpBtnVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_1_Name = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_2_Name = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_3_Name = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_4_Name = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.POIName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.TitleText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_1_Opac = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_2_Opac = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_3_Opac = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_4_Opac = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Text_KeyPrompt = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_1_Prompt_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_2_Prompt_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_3_Prompt_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Reward_4_Prompt_Visi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Progress_Reward_Percent = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.float
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Slider_Reward_Value = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.float
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Button_Page_Pre_bIsEnabled = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.Button_Page_Next_bIsEnabled = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_RegionalExplorationDetail.ViewModelVariableTable.UMG_Popup_Top_TextBlock_Title_Text = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_RegionalExplorationDetail

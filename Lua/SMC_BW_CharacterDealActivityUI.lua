local SMC_BW_CharacterDealActivityUI = {}
SMC_BW_CharacterDealActivityUI.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterDealActivityUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_CharacterDealActivityUI/UMG_CharacterDealActivityUI_Main.UMG_CharacterDealActivityUI_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_CharacterDealActivityUI/Controller/c_UMG_CharacterDealActivityUI_Main",
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterDealActivityUI,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_X",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable = {}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable.Text_Claim = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable.Text_Owned = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable.Button_Short_Black_Text = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable.Button_Short_Gold_Text = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable.Text_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable.Text_Subtitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable.Txt_NameTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable.Txt_Identity = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable.Text_CD = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CharacterDealActivityUI.ViewModelVariableTable.SwitcherIndex = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
return SMC_BW_CharacterDealActivityUI

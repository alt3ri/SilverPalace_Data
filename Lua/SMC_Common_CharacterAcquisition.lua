local SMC_Common_CharacterAcquisition = {}
SMC_Common_CharacterAcquisition.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterAcquisition_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterShow/SubModule_CharacterAcquisition/UMG_CharacterAcquisition_Popup.UMG_CharacterAcquisition_Popup_C",
    ZOrder = 3,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterAcquisition/Controller/c_UMG_CharacterAcquisition_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterAcquisitionUI,
    bExclusiveInput = true,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_CharacterAcquisition.ViewModelVariableTable = {}
SMC_Common_CharacterAcquisition.ViewModelVariableTable.Identity = {
  Value = "False",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_CharacterAcquisition.ViewModelVariableTable.ShowCharacterInfo = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_CharacterAcquisition.ViewModelVariableTable.HasReward = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_CharacterAcquisition.ViewModelVariableTable.CharacterType = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_CharacterAcquisition.ViewModelVariableTable.CharacterName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_CharacterAcquisition.ViewModelVariableTable.ShowSSRUI = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_CharacterAcquisition.ViewModelVariableTable.Vis_GamePad_B = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_CharacterAcquisition.ViewModelVariableTable.Vis_GamePad_LS = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_CharacterAcquisition

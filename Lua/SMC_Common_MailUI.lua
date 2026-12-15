local SMC_Common_MailUI = {}
SMC_Common_MailUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Mail_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MailUI/UMG_Mail_Main_V2.UMG_Mail_Main_V2_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_MailUI/Controller/c_UMG_Mail_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MailUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_Mail_Toast",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MailUI/UMG_Mail_Toast.UMG_Mail_Toast_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_MailUI/Controller/c_UMG_Mail_Toast"
  }
}
SMC_Common_MailUI.DynamicWidgetList = {
  {
    WidgetName = "UMG_Mail_Main_Panel",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_MailUI/UMG_Mail_Main_Panel.UMG_Mail_Main_Panel_C",
    LuaFile = "Module/CommonSubModule/SubModule_MailUI/Controller/c_UMG_Mail_Main_Panel",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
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
      },
      {
        LogicKey = "LK_Look",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  }
}
SMC_Common_MailUI.AudioIDs = {
  14361,
  14008,
  14062
}
SMC_Common_MailUI.ViewModelVariableTable = {}
SMC_Common_MailUI.ViewModelVariableTable.Switcher_MailPanel = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_MailUI.ViewModelVariableTable.Switcher_PCOrPhone = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_MailUI.ViewModelVariableTable.Text_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MailUI.ViewModelVariableTable.Text_Sender = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MailUI.ViewModelVariableTable.Text_SendTime = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MailUI.ViewModelVariableTable.Text_Description = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MailUI.ViewModelVariableTable.Text_Appendix = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MailUI.ViewModelVariableTable.Text_ClickAndGO = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MailUI.ViewModelVariableTable.Visibility_OverlayGo = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MailUI.ViewModelVariableTable.Visibility_OverlayAppendix = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MailUI.ViewModelVariableTable.Text_SystemTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MailUI.ViewModelVariableTable.Text_MailNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MailUI.ViewModelVariableTable.Text_ToastTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MailUI.ViewModelVariableTable.Visibility_TipsBtn = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_MailUI.ViewModelVariableTable.Text_GamepadGoTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_MailUI.ViewModelVariableTable.Text_NoItemTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_MailUI

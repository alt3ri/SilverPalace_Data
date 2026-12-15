local SMC_LV1_UserLogin = {}
SMC_LV1_UserLogin.LocIDs = {
  PreDownload = 1010000210,
  PreDownloadProgress = 1010000211,
  PreDownloadCompleteToast = 1010000206,
  PreDownloadConfirmContent = 1010000207,
  PreDownloadSize = 1010000208,
  PreDownloadFinished = 1010000209,
  Confirm = 1010000034,
  Cancel = 1010000033
}
SMC_LV1_UserLogin.WidgetPanelList = {
  {
    WidgetName = "UMG_UserLogin_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_LoginV1/SM_LV1_UserLogin/UMG_UserLogin_Main.UMG_UserLogin_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_LoginV1/SM_LV1_UserLogin/Controller/c_UMG_UserLogin_Main",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_UserLogin_login",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_LoginV1/SM_LV1_UserLogin/UMG_UserLogin_login.UMG_UserLogin_login_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_LoginV1/SM_LV1_UserLogin/Controller/c_UMG_UserLogin_login",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Login_Queue",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_LoginV1/SM_LV1_UserLogin/UMG_Login_Queue_V2.UMG_Login_Queue_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_LoginV1/SM_LV1_UserLogin/Controller/c_UMG_Login_Queue",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_UserLogin_Select_Server_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_LoginV1/SM_LV1_UserLogin/UMG_UserLogin_Select_Server_Popup.UMG_UserLogin_Select_Server_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_LoginV1/SM_LV1_UserLogin/Controller/c_UMG_UserLogin_Select_Server_Popup",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_UserLogin_Best_Server_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_LoginV1/SM_LV1_UserLogin/UMG_UserLogin_Best_Server_Popup.UMG_UserLogin_Best_Server_Popup_C",
    ZOrder = 2,
    LuaFile = "Module/MainModule_LoginV1/SM_LV1_UserLogin/Controller/c_UMG_UserLogin_Best_Server_Popup",
    bBindingDebug = true
  }
}
SMC_LV1_UserLogin.ViewModelVariableTable = {}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_Notice = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_Version = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_Setting = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_LoginChange = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_ResRestore = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_Exit = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_AccountInputPrompt = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_PasswordInputPrompt = {
  Value = "None",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Tools_Visibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_Start = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_SeverName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_Disclaimer = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_LoginPrompt = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_LoginWithConnectBtn = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_LoginWithoutConnectBtn = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_ShowWaitingNumber = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_ShonRemainingTime = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.I_QueueSwitch_Active = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_LV1_UserLogin.ViewModelVariableTable.Login_Visibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_LV1_UserLogin.ViewModelVariableTable.GameName_Visibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_LV1_UserLogin.ViewModelVariableTable.FrameFocus_Visibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_LV1_UserLogin.ViewModelVariableTable.StartBtn_Visibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_PromptTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_PromptContent = {
  Value = "\231\155\174\229\137\141\230\142\146\229\156\168:<img id=\"Login_Queue\"/><S_Login_Yellow_22>999</>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_ShowWaingNumber = {
  Value = "\231\155\174\229\137\141\230\142\146\229\156\168:<img id=\"Login_Queue\"/><S_Login_Yellow_22>999</>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_ShowWaitingCountdown = {
  Value = "\233\162\132\232\174\161\231\173\137\229\190\133:<img id=\"Login_Time\"/>\232\174\161\231\174\151\228\184\173...",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_Confirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_Cancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_LV1_UserLogin.ViewModelVariableTable.ResRestoreBtn_Visibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_LV1_UserLogin.ViewModelVariableTable.ToolsOcclusion_Visibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_LV1_UserLogin.ViewModelVariableTable.Text_Visibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_LV1_UserLogin.ViewModelVariableTable.KeepCollapsed_Visibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_LV1_UserLogin

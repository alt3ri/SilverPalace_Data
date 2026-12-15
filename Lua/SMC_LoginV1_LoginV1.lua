local Login_LoginSubModuleConfig = {}
Login_LoginSubModuleConfig.WidgetPanelList = {
  {
    WidgetName = "UMG_Login_LogOut",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_LoginV1/SM_LoginV1_LoginV1/UMG_Login_LogOut_V2.UMG_Login_LogOut_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_LoginV1/SM_LoginV1_LoginV1/Controller/c_UMG_Login_LogOut",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Login_ServerSelect",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_LoginV1/SM_LoginV1_LoginV1/UMG_Login_ServerSelectV1.UMG_Login_ServerSelectV1_C",
    ZOrder = 3,
    LuaFile = "Module/MainModule_LoginV1/SM_LoginV1_LoginV1/Controller/c_UMG_Login_ServerSelectV1",
    bExclusiveInput = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Login_LimitAge",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_LoginV1/SM_LoginV1_LoginV1/UMG_Login_AnnouncementV1.UMG_Login_AnnouncementV1_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_LoginV1/SM_LoginV1_LoginV1/Controller/c_UMG_Login_LimitAge"
  }
}
Login_LoginSubModuleConfig.ViewModelVariableTable = {}
Login_LoginSubModuleConfig.ViewModelVariableTable.InputID = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.InputPassword = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.CurServerName = {
  Value = "Server1",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.ServerName1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.ServerName2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.ServerName3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.SwitLoginIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
Login_LoginSubModuleConfig.ViewModelVariableTable.AnnouncementConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginWithConnectText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginWithoutConnectText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.ChooseServerText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.ButtonConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.IsInputStateAccountVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
Login_LoginSubModuleConfig.ViewModelVariableTable.IsBtnClearAccountInputVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
Login_LoginSubModuleConfig.ViewModelVariableTable.IsInMobileStateVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
Login_LoginSubModuleConfig.ViewModelVariableTable.IsInPCStateVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
Login_LoginSubModuleConfig.ViewModelVariableTable.IsInputStateCodeVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
Login_LoginSubModuleConfig.ViewModelVariableTable.SwitCodeWaitingTimeIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
Login_LoginSubModuleConfig.ViewModelVariableTable.CodeWaitingTimeStr = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.DownloadResourceSizeStr = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginLogOutTitle = {
  Value = "\233\128\128\229\135\186\231\153\187\229\189\149",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginLogOutQuitAndClearStr = {
  Value = "\233\128\128\229\135\186\229\185\182\230\184\133\233\153\164\231\153\187\233\153\134\232\174\176\229\189\149",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginLogOutQuitAndClearDesc = {
  Value = "\228\184\139\230\172\161\229\134\141\230\148\185\232\174\190\229\164\135\233\156\128\232\166\129\233\135\141\230\150\176\231\153\187\233\153\134\229\189\147\229\137\141\229\184\144\229\143\183",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginLogOutQuitAndSaveStr = {
  Value = "\233\128\128\229\135\186\229\185\182\228\191\157\231\149\153\231\153\187\233\153\134\232\174\176\229\189\149",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginLogOutQuitAndSaveDesc = {
  Value = "\228\184\139\230\172\161\230\173\163\229\156\168\230\148\185\232\174\190\229\164\135\230\148\175\230\140\129\232\135\170\229\138\168\231\153\187\233\153\134\229\189\147\229\137\141\229\184\144\229\143\183\239\188\140\232\175\183\231\161\174\228\191\157\232\174\190\229\164\135\229\143\175\228\191\161",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginPromptText = {
  Value = "199****9999\231\153\187\229\133\165\230\184\184\230\136\143",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.DownloadTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.DownloadContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.BoxTapToStartVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
Login_LoginSubModuleConfig.ViewModelVariableTable.Language_BtnCloseListVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
Login_LoginSubModuleConfig.ViewModelVariableTable.HotUpdatePercent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
Login_LoginSubModuleConfig.ViewModelVariableTable.HotUpdateStateTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.HotUpdateDetail = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.HotUpdatePercentText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.HotUpdateBoxVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginOut_Log_Reserve = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginOut_Log_Clean = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginOut_Button_Exit = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LoginOut_Button_Cancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LimitAgeContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LimitAgeTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.LimitAgeButtonConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
Login_LoginSubModuleConfig.ViewModelVariableTable.ButtonCancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return Login_LoginSubModuleConfig

local SMC_Common_Team_V2 = {}
SMC_Common_Team_V2.WidgetPanelList = {
  {
    WidgetName = "UMG_TeamMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/Team_V2/UMG_Team_Main_V2.UMG_Team_Main_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Team_V2/Controller/c_UMG_Team_Main_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TeamShow,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_RS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_TeamShow",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/Team_V2/UMG_Team_TeamShow_V2.UMG_Team_TeamShow_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Team_V2/Controller/c_UMG_Team_TeamShow_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TeamShow
  },
  {
    WidgetName = "UMG_SelectList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/Team_V2/UMG_Team_SelectList_V2.UMG_Team_SelectList_V2_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Team_V2/Controller/c_UMG_Team_SelectList_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TeamShow
  },
  {
    WidgetName = "UMG_TeamList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/Team_V2/UMG_Team_TeamList_V2.UMG_Team_TeamList_V2_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Team_V2/Controller/c_UMG_Team_TeamList_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TeamShow
  },
  {
    WidgetName = "UMG_Team_Rename",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/Team_V2/UMG_Team_Rename_Popup.UMG_Team_Rename_Popup_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Team_V2/Controller/c_UMG_Team_Rename_V2",
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
SMC_Common_Team_V2.IconPath = {
  IdentityType = "/Game/UI/Common/Atlas/Icon/Character/CharacterType/",
  AttributeType = "/Game/UI/Common/Atlas/Icon/Character/CharacterAttribute/"
}
SMC_Common_Team_V2.TextEnum = {
  Null = 0,
  Join = 1,
  Change = 2,
  Quite = 3
}
SMC_Common_Team_V2.TeamMaxNum = 14
SMC_Common_Team_V2.LimitInputNum = 20
SMC_Common_Team_V2.TeamLayerEnum = {
  TeamShow = 0,
  SelectList = 1,
  TeamList = 2,
  TeamList_SelectList = 3
}
return SMC_Common_Team_V2

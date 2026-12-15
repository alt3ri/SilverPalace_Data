local SMC_Common_AffinityUI = {}
SMC_Common_AffinityUI.WidgetPanelList = {
  {
    WidgetName = "UMG_AffinityUI_SetUp",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/SubModule_AffinityUI_SetUp/UMG_AffinityUI_SetUp_Main.UMG_AffinityUI_SetUp_Main_C",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AffinityMainUI,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_SetUp_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_AffinityUI_MainUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/UMG_AffinityUI_MainUI_V2.UMG_AffinityUI_MainUI_V2_C",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AffinityMainUI,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_MainUI",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Q",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_E",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_AffinityUI_InformationDisplay_List_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/UMG_AffinityUI_InformationDisplay_List_V2.UMG_AffinityUI_InformationDisplay_List_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_InformationDisplay_List_V2"
  },
  {
    WidgetName = "UMG_AffinityUI_AwardList_Item_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/UMG_AffinityUI_AwardList_Item_V2.UMG_AffinityUI_AwardList_Item_V2_C",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AffinityMainUI,
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_AwardList_Item_V2"
  },
  {
    WidgetName = "UMG_AffinityUI_Intelligence_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/UMG_AffinityUI_Intelligence_List.UMG_AffinityUI_Intelligence_List_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_Intelligence_List"
  },
  {
    WidgetName = "UMG_AffinityUI_Intelligence_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/UMG_AffinityUI_Intelligence_Popup.UMG_AffinityUI_Intelligence_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_Intelligence_Popup"
  },
  {
    WidgetName = "UMG_AffinityUI_Play_List_V2",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/UMG_AffinityUI_Play_List_V2.UMG_AffinityUI_Play_List_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_Play_List_V2",
    SystemName = nil,
    SystemFunctionType = nil,
    bExclusiveInput = false,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None
  },
  {
    WidgetName = "UMG_AffinityUI_Date_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/SubModule_AffinityUI_Date/UMG_AffinityUI_Date_Main.UMG_AffinityUI_Date_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_Date_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_AffinityUI_Date_Location_Screen",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/SubModule_AffinityUI_Date/UMG_AffinityUI_Date_Location_Screen.UMG_AffinityUI_Date_Location_Screen_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_Date_Location_Screen",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_AffinityUI_Date_Location_Screen_V2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/SubModule_AffinityUI_Date/UMG_AffinityUI_Date_Location_Screen_V2.UMG_AffinityUI_Date_Location_Screen_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_Date_Location_Screen_V2",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_AffinityUI_Memoir_Screen",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/SubModule_AffinityUI_Memoir/UMG_AffinityUI_Memoir_Screen.UMG_AffinityUI_Memoir_Screen_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_Memoir_Screen",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_AffinityUI_OutDoor_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/SubModule_AffinityUI_OutDoor/UMG_AffinityUI_OutDoor_Main.UMG_AffinityUI_OutDoor_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_OutDoor_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_AffinityUI_Memoir_Item_Detail",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/SubModule_AffinityUI_Memoir/UMG_AffinityUI_Memoir_Item_Detail.UMG_AffinityUI_Memoir_Item_Detail_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_Memoir_Item_Detail",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.None
  }
}
SMC_Common_AffinityUI.LocIDs = {DisplayOnlyAppointmentComingSoon = 1951000167}
SMC_Common_AffinityUI.SpotNonePath = {
  [1] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/SubModule_AffinityUI/Date/T_AffinityUI_Spot_None1.T_AffinityUI_Spot_None1",
  [2] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/SubModule_AffinityUI/Date/T_AffinityUI_Spot_None2.T_AffinityUI_Spot_None2"
}
SMC_Common_AffinityUI.AvatarListControllerPath = "Module/CommonSubModule/SubModule_AffinityUI/Controller/lt_AffinityUI_AvatarList"
SMC_Common_AffinityUI.ScheduleControllerPath = "Module/CommonSubModule/SubModule_AffinityUI/Controller/lt_AffinityUI_GiftGiving_Schedule_Item_V2"
SMC_Common_AffinityUI.LanguagePromptsPath = "Module/CommonSubModule/SubModule_AffinityUI/Controller/c_UMG_AffinityUI_LanguagePrompts_Tips_V2"
SMC_Common_AffinityUI.IconPath = {
  AvatarIconPath = "/Game/UI/Common/Atlas/Icon/Character/CharacterHead/"
}
SMC_Common_AffinityUI.AvatarListParentType = {PC = 1, Mobile = 2}
SMC_Common_AffinityUI.PageInfoList = {
  {
    Name = 1951000007,
    Icon = "/Game/UI/Common/Atlas/Icon/AffinityUI/Icon/T_AffinityUI_Icon_Profile.T_AffinityUI_Icon_Profile",
    WidgetName = "UMG_AffinityUI_InformationDisplay_List_V2"
  },
  {
    Name = 1951000008,
    Icon = "/Game/UI/Common/Atlas/Icon/AffinityUI/Icon/T_AffinityUI_Icon_Reward.T_AffinityUI_Icon_Reward",
    WidgetName = "UMG_AffinityUI_AwardList_Item_V2"
  },
  {
    Name = 1951000010,
    Icon = "/Game/UI/Common/Atlas/Icon/AffinityUI/Icon/T_AffinityUI_Icon_Archive.T_AffinityUI_Icon_Archive",
    WidgetName = "UMG_AffinityUI_Play_List_V2"
  },
  {
    Name = 1951000009,
    WidgetName = "UMG_AffinityUI_InformationDisplay_List_V2",
    SubWidgetName = "UMG_AffinityUI_Intelligence_Popup"
  }
}
SMC_Common_AffinityUI.SortTransList = {
  [1] = 1951000103,
  [2] = 1010700060,
  [3] = 1010700061
}
SMC_Common_AffinityUI.DataKeyTransMap = {
  Identity = 1951000017,
  BloodType = 1951000018,
  Preference = 1951000019,
  Interests = 1951000020,
  Description = 1010800006
}
SMC_Common_AffinityUI.LabelIconPathList = {
  "/Game/UI/VX/Icon/AffinityUI/MI_AffinityUI_IconAnim_Calm.MI_AffinityUI_IconAnim_Calm",
  "/Game/UI/VX/Icon/AffinityUI/MI_AffinityUI_IconAnim_Exquisite.MI_AffinityUI_IconAnim_Exquisite",
  "/Game/UI/VX/Icon/AffinityUI/MI_AffinityUI_IconAnim_RelyOn.MI_AffinityUI_IconAnim_RelyOn"
}
SMC_Common_AffinityUI.Stage2RichText = {
  [1] = "icon_affinitylvl_low",
  [2] = "icon_affinitylvl_mid",
  [3] = "icon_affinitylvl_high"
}
SMC_Common_AffinityUI.Stage2Color = {
  _SP.UIUtil.HexToFLinearColor("#245233FF"),
  _SP.UIUtil.HexToFLinearColor("#692F9AFF"),
  _SP.UIUtil.HexToFLinearColor("#CA302EFF")
}
SMC_Common_AffinityUI.IntelligenceDisplayType = {
  [2] = 1,
  [3] = 3
}
SMC_Common_AffinityUI.AffinityUIIcon = {
  [1] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/SubModule_AffinityUI/T_AffinityUI_Icon_Bar_Small_1.T_AffinityUI_Icon_Bar_Small_1",
  [2] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/SubModule_AffinityUI/T_AffinityUI_Icon_Bar_Small_2.T_AffinityUI_Icon_Bar_Small_2",
  [3] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/SubModule_AffinityUI/T_AffinityUI_Icon_Bar_Small_3.T_AffinityUI_Icon_Bar_Small_3"
}
return SMC_Common_AffinityUI

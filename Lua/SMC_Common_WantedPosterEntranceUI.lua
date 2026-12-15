local SMC_Common_WantedPosterEntranceUI = {}
SMC_Common_WantedPosterEntranceUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WPUI_Entrance_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEntranceUI/UMG_WPUI_Entrance_Main.UMG_WPUI_Entrance_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterEntranceUI/Controller/c_UMG_WPUI_Entrance_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterEntranceUI,
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_WPUI_Entrance_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEntranceUI/UMG_WPUI_Entrance_Panel.UMG_WPUI_Entrance_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterEntranceUI/Controller/c_UMG_WPUI_Entrance_Panel",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterEntranceUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_WPUI_Entrance_AreaInfo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEntranceUI/UMG_WPUI_Entrance_Popup_InformationPanel.UMG_WPUI_Entrance_Popup_InformationPanel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterEntranceUI/Controller/c_UMG_WPUI_Entrance_AreaInfo",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterEntranceUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_D_Left",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_D_Right",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 1
      }
    }
  },
  {
    WidgetName = "UMG_WPUI_Entrance_RoleList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEntranceUI/UMG_WPUI_Entrance_RoleList_V2.UMG_WPUI_Entrance_RoleList_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterEntranceUI/Controller/c_UMG_WPUI_Entrance_RoleList_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterEntranceUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_WPUI_Entrance_MultipleTeam",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEntranceUI/UMG_WPUI_HilbertQuickTeam_V2.UMG_WPUI_HilbertQuickTeam_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterEntranceUI/Controller/c_UMG_WPUI_Entrance_MultipleTeam_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterEntranceUI
  },
  {
    WidgetName = "UMG_WPUI_Entrance_Tips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEntranceUI/UMG_WPUI_Entrance_Tips.UMG_WPUI_Entrance_Tips_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterEntranceUI/Controller/c_UMG_WPUI_Entrance_Tips",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterEntranceUI
  },
  {
    WidgetName = "UMG_WPUI_Entrance_LevelDetails_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterEntranceUI/UMG_WPUI_Entrance_LevelDetails_Popup.UMG_WPUI_Entrance_LevelDetails_Popup_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterEntranceUI/Controller/c_UMG_WPUI_Entrance_LevelDetails_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterEntranceUI
  }
}
SMC_Common_WantedPosterEntranceUI.IconPathList = {
  CreatureBuild = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_WantedPosterUI/Hotel/T_Hotel_Img_WeekReward.T_Hotel_Img_WeekReward",
  CreatureResearch = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_WantedPosterUI/Hotel/T_Hotel_Img_PointsLevel.T_Hotel_Img_PointsLevel",
  CreatureLevel = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_WantedPosterUI/Hotel/T_Hotel_Img_Vip.T_Hotel_Img_Vip"
}
SMC_Common_WantedPosterEntranceUI.TeamTabType = {Choose = 1, Preview = 2}
SMC_Common_WantedPosterEntranceUI.LevelInfoTabType = {Mechanis = 1, Enemy = 2}
return SMC_Common_WantedPosterEntranceUI

local SMC_Common_PlatformUI = {}
SMC_Common_PlatformUI.WidgetPanelList = {}
SMC_Common_PlatformUI.OperationUIInfo = {
  FullScreenDefault = {
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_PlatformUI/UMG_Common_OperationTip.UMG_Common_OperationTip_C",
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/OperationTip/It_CSM_PUI_FullScreenDefaultController"
  }
}
SMC_Common_PlatformUI.TabUIConfig = {
  Default = {
    WidgetPath_PC = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_PlatformUI/UMG_PUI_TabList_PC.UMG_PUI_TabList_PC_C",
    WidgetPath_Mobile = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_PlatformUI/UMG_PUI_TabList_Mobile.UMG_PUI_TabList_Mobile_C",
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Tab/lt_CSM_PUI_TabDefaultController"
  }
}
SMC_Common_PlatformUI.WidgetControllerConfig = {
  UniFallView = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/It_CSM_PUI_UniFallView"
  },
  GeneralToolbar = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/It_CSM_PUI_GeneralToolbar"
  },
  WPHH_HeroGemSlotGroup = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/It_CSM_PUI_WPHH_HeroGemSlotGroup"
  },
  WPHH_HilbertAvatarSlot = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/It_CSM_PUI_WPHH_HilbertAvatarSlot"
  },
  UMG_WP_HilbertActivatorItem = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/It_CSM_PUI_UMG_WP_HilbertActivatorItem"
  },
  Activity_UnlockTipsRed = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/It_CSM_PUI_AUI_UnlockTipsRed"
  },
  Activity_UnlockTipsYellow = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/It_CSM_PUI_AUI_UnlockTipsYellow"
  },
  Activity_Reward = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/It_CSM_PUI_AUI_Reward"
  },
  Activity_Common_Title = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/It_CSM_PUI_AUI_ActivityTitle"
  },
  UMG_Common_Currency_Cell = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/It_CSM_PUI_UMG_Common_Currency_Cell"
  },
  UMG_HUDCommon_TraceInfo_New = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_UMG_HUDCommon_TraceInfo_New"
  },
  WantedPoster_BlessCard = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_BlessCard"
  },
  WantedPoster_RelicCard = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_RelicCard"
  },
  WantedPoster_GemItemList_Slot = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_GemItemList_Slot"
  },
  WantedPoster_GemItem_Mini = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/It_CSM_PUI_WP_GemItem_Mini"
  },
  WantedPoster_HeroGemGroup = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_HeroGemGroup"
  },
  WantedPoster_HeroGemGroupItem = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_HeroGemGroupItem"
  },
  WantedPoster_HUDInfo = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_HilbertHUDInfo"
  },
  WantedPoster_BlessItem = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_BlessItem"
  },
  WantedPoster_RelicItem = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_RelicItem"
  },
  WantedPoster_GemItem = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_GemItem"
  },
  WantedPoster_TeamInfo = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_TeamInfo"
  },
  WantedPoster_ReactorInfo = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_ReactorInfo"
  },
  WantedPoster_ElementEntrance = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_ElementEntrance"
  },
  WantedPoster_AvatarGemList = {
    LuaFilePath = "Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/WantedPoster/lt_CSM_PUI_WP_AvatarGemList"
  }
}
SMC_Common_PlatformUI.CountdownColor = {
  Default = "FFFFFFFF",
  LessThanOneHour = "F61D16FF",
  Normal = "E0A12CFF"
}
return SMC_Common_PlatformUI

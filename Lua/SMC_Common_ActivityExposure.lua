local SMC_Common_ActivityExposure = {}
SMC_Common_ActivityExposure.LazyWidgetPanelList = {
  {
    WidgetName = "UMG_ActivityWantedPoster_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityWantedPoster/UMG_ActivityWantedPoster_Main.UMG_ActivityWantedPoster_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityWantedPoster_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityExposure
  },
  {
    WidgetName = "UMG_ActivityWantedPoster_Reward_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityWantedPoster/UMG_ActivityWantedPoster_Reward_Item.UMG_ActivityWantedPoster_Reward_Item_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityWantedPoster_Reward_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityExposure
  },
  {
    WidgetName = "UMG_ActivityWantedNotice_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityWantedNotice/UMG_ActivityWantedNotice_Main.UMG_ActivityWantedNotice_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityWantedNotice_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityExposure
  },
  {
    WidgetName = "UMG_ActivityExpose_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExpose/UMG_ActivityExpose_Main.UMG_ActivityExpose_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityExpose_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityExposure
  },
  {
    WidgetName = "UMG_ActivityExpose_Character_Bg",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExpose/Character/UMG_ActivityExpose_Character_Bg.UMG_ActivityExpose_Character_Bg_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityExpose_Character_Bg"
  },
  {
    WidgetName = "UMG_ActivityExpose_SeniorCharacter_Bg",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExpose/Character/UMG_ActivityExpose_SeniorCharacter_Bg.UMG_ActivityExpose_SeniorCharacter_Bg_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityExpose_Character_Bg"
  },
  {
    WidgetName = "UMG_ActivityExpose_DramaTask_Bg_ResurrectionPuzzle",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExpose/Drama/UMG_ActivityExpose_DramaTask_Bg_ResurrectionPuzzle.UMG_ActivityExpose_DramaTask_Bg_ResurrectionPuzzle_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityExpose_DramaTask_Bg_ResurrectionPuzzle"
  },
  {
    WidgetName = "UMG_ActivityExpose_DramaTask_Bg_MainTaskOrigin",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExpose/Drama/UMG_ActivityExpose_DramaTask_Bg_MainTaskOrigin.UMG_ActivityExpose_DramaTask_Bg_MainTaskOrigin_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityExpose_DramaTask_Bg_MainTaskOrigin"
  },
  {
    WidgetName = "UMG_ActivityAbyssGift_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityAbyssGift/UMG_ActivityAbyssGift_Main.UMG_ActivityAbyssGift_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityAbyssGift_Main"
  }
}
SMC_Common_ActivityExposure.WidgetPanelList = {}
SMC_Common_ActivityExposure.DefaultActivityWidgetName = "UMG_ActivityWantedPoster_Main"
SMC_Common_ActivityExposure.LazyWidgetDependencies = {
  UMG_ActivityWantedPoster_Main = {
    "UMG_ActivityWantedPoster_Reward_Popup"
  },
  UMG_ActivityWantedNotice_Main = {
    "UMG_ActivityWantedPoster_Reward_Popup"
  }
}
SMC_Common_ActivityExposure.DynamicWidgetList = {
  {
    ControllerName = "UMG_Activity_Common_UnlockTips",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_UnlockTips.UMG_Activity_Common_UnlockTips_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_UnlockTips"
  },
  {
    ControllerName = "UMG_ActivityExpose_Rewards_Weapon",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExpose/UMG_ActivityExpose_Rewards_Weapon.UMG_ActivityExpose_Rewards_Weapon_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityExpose_Rewards_Weapon"
  },
  {
    ControllerName = "UMG_Avatar_List",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Avatar_List.UMG_Activity_Common_Avatar_List_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Avatar_List"
  },
  {
    ControllerName = "UMG_UnlockTips",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_UnlockTips.UMG_Activity_Common_UnlockTips_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_UnlockTips"
  },
  {
    ControllerName = "UMG_CharacterInfo",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_CharacterInfo.UMG_Activity_Common_CharacterInfo_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_CharacterInfo"
  },
  {
    ControllerName = "UMG_ActivityAbyssGift_Bg",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityAbyssGift/UMG_ActivityAbyssGift_Bg.UMG_ActivityAbyssGift_Bg_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityAbyssGift_Bg"
  },
  {
    ControllerName = "UMG_ActivityExpose_Rewards_Normal",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExpose/UMG_ActivityExpose_Rewards_Normal.UMG_ActivityExpose_Rewards_Normal_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityExposure/Controller/c_UMG_ActivityExpose_Rewards_Normal"
  },
  {
    ControllerName = "UMG_Activity_Common_Title",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/UMG_Activity_Common_Title.UMG_Activity_Common_Title_C",
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivityCommonUI/Controller/c_UMG_Activity_Common_Title"
  }
}
SMC_Common_ActivityExposure.WantedNoticeShopEntranceNameID = 1831100003
SMC_Common_ActivityExposure.WantedNoticeDetectiveEntranceNameID = 1831100013
SMC_Common_ActivityExposure.WantedNoticeSystemLockedID = 1000012137
SMC_Common_ActivityExposure.TrackButtonName = {
  Wantedposter = {
    RuleDesc = "1",
    ClickTask = "2",
    RewardPreview = "3",
    BattlePassLevel = "4"
  },
  Hunt = {
    RuleDesc = "1",
    ClickTask = "2",
    RewardPreview = "3",
    GotoNoticeBoard = "4",
    OpenDetectiveManual = "5",
    WantedShopEntrance = "6"
  }
}
SMC_Common_ActivityExposure.TrackTaskStatus = {
  Received = "1",
  Receivable = "2",
  Locked = "3",
  Unlocked = "4"
}
SMC_Common_ActivityExposure.TrackRedDot = {None = 0, Has = 1}
SMC_Common_ActivityExposure.FakeMotiveShowType = 33
return SMC_Common_ActivityExposure

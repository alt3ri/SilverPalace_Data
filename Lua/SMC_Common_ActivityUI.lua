local SMC_Common_ActivityUI = {}
SMC_Common_ActivityUI.ActivityQuerySources = {
  ActivityTask = {
    SystemName = "ActivityTask",
    DelegateName = "OnActivityTaskDataUpdateDelegate"
  },
  SignInActivity = {
    SystemName = "SignInActivity",
    DelegateName = "OnActivityQueryFinished"
  },
  SkinBlindBox = {
    SystemName = "SkinBlindBox",
    DelegateName = "OnActivityQueryFinished"
  },
  MultiRewardActivity = {
    SystemName = "MultiRewardActivity",
    DelegateName = "OnActivityQueryFinished"
  },
  AbyssSystem = {
    SystemName = "AbyssMain",
    DelegateName = "OnActivityQueryFinished"
  }
}
local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
SMC_Common_ActivityUI.ActivityQuerySourcesBySystemType = {
  [SystemFunctionType.ActivityTaskUI] = {
    "ActivityTask"
  },
  [SystemFunctionType.ActivityLevelUI] = {
    "ActivityTask"
  },
  [SystemFunctionType.ActivityCharacterTrialUI] = {
    "ActivityTask"
  },
  [SystemFunctionType.ActivityExposure] = {
    "ActivityTask"
  },
  [SystemFunctionType.SignInActivityUI] = {
    "SignInActivity"
  },
  [SystemFunctionType.Activity_SkinBlindBoxUI] = {
    "SkinBlindBox"
  },
  [SystemFunctionType.MultiRewardActivityUI] = {
    "MultiRewardActivity"
  },
  [SystemFunctionType.ActivityAbyssGlimpseUI] = {
    "AbyssSystem"
  }
}
SMC_Common_ActivityUI.CurrencyAddItemIDs = {
  PaidDiamond = _SP.DataManager.DataEnumTypeConfig.CurrencyType.RMBDiamond,
  BlindBoxCoin = 21100012
}
SMC_Common_ActivityUI.LocIDs = {CurrencyInsufficientTitle = 1010700182, CurrencyRechargeConfirm = 1010700230}
SMC_Common_ActivityUI.TrackSource = {
  Unknown = 0,
  BigWorldActivityButton = 1,
  MainMenuActivityButton = 2
}
SMC_Common_ActivityUI.TrackSourceByPreviousGroup = {
  MainHUD_BigWorld = SMC_Common_ActivityUI.TrackSource.BigWorldActivityButton,
  MainHUD_MainMenu = SMC_Common_ActivityUI.TrackSource.MainMenuActivityButton
}
SMC_Common_ActivityUI.TrackButtonName = {
  ActivityTab = 1,
  LimitTab = 3,
  NormalTab = 4,
  ClickExit = 5,
  EcsExit = 6,
  OtherExit = 7
}
SMC_Common_ActivityUI.TrackRewardGet = {Got = 0, NotGot = 1}
SMC_Common_ActivityUI.TrackRedDot = {None = 0, Has = 1}
SMC_Common_ActivityUI.TrackActionName = "ActivityCenter"
SMC_Common_ActivityUI.TrackExposureScene = {
  ActivityPage = "activity_page",
  Popup = "popup",
  Banner = "banner"
}
SMC_Common_ActivityUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Activity_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/UMG_Activity_Main.UMG_Activity_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ActivityUI/Controller/c_UMG_Activity_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityMain,
    bBindingDebug = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_ActivityUI

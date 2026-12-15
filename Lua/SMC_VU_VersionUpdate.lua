local SMC_VU_VersionUpdate = {}
SMC_VU_VersionUpdate.t = 1
SMC_VU_VersionUpdate.ErrorCodes = {
  ClientUrlRequestFailed = -21001,
  ClientUrlResponseInvalid = -21002,
  ClientUrlRegionInvalid = -21003,
  ClientUrlConfigInvalid = -21004,
  VersionRequestFailed = -21005,
  VersionResponseInvalid = -21006,
  VersionDataInvalid = -21007,
  VersionServiceFailed = -21008,
  SdkPlatformUnavailable = -21009,
  CdnAddressInvalid = -21010,
  FileInfoMissing = -21101,
  ZipInfoInvalid = -21102,
  ResourceMembershipInvalid = -21104,
  DuplicateResource = -21105,
  IoStoreInvalid = -21107,
  BaseMetadataInvalid = -21108,
  ZipBuildInvalid = -21109,
  EmptyResourceList = -21110,
  DuplicateSoResource = -21111,
  DownloadPlanFailed = -21112,
  AuditFlagInvalid = -21113,
  NetworkUnavailable = -21201,
  DiskSpaceInsufficient = -21202,
  SoMountFailed = -21203,
  SoStartFailed = -21204,
  SoTimeout = -21205,
  SoStageFailed = -21206,
  SoResultInvalid = -21207,
  SoUnmountFailed = -21208,
  BaseDownloadUrlFailed = -21209,
  BaseDownloadParamsFailed = -21210,
  UnknownDownloadFailed = -21211,
  BaseStageFailed = -21212,
  PreDownloadRequestFailed = -21301,
  PreDownloadResponseInvalid = -21302,
  PreDownloadCompatibilityFailed = -21303,
  FormalVerificationFailed = -21304,
  ReleaseStateChanging = -21305,
  PreDownloadContextMissing = -21306,
  PreDownloadNotReady = -21307
}
SMC_VU_VersionUpdate.LocIDs = {
  Error = 1040,
  Prompt = 1010000050,
  Confirm = 1010000085,
  Cancel = 1010000033,
  ExitGame = 1010000016,
  SdkPlatformUnavailable = 1010000212,
  VersionInfoInvalid = 1010000196,
  VersionRequestFailed = 1010000089,
  CdnWhitelist = 1010000003,
  DownloadFailure = {
    Network = 1010000051,
    Verify = 1010000185,
    Extract = 1010000198,
    NotFound = 1010000199,
    Cleanup = 1010000200,
    MobileExtract = 1010000201,
    Unknown = 1010000088
  }
}
SMC_VU_VersionUpdate.WidgetPanelList = {
  {
    WidgetName = "UMG_VersionUpdate_LogoShower",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/MainModule_VersionUpdate/SM_VU_VersionUpdate/UMG_VersionUpdate_LogoShower.UMG_VersionUpdate_LogoShower_C",
    ZOrder = 0,
    LuaFile = "StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/Controller/c_UMG_VersionUpdate_LogoShower"
  },
  {
    WidgetName = "UMG_VersionUpdate_MainWidget",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/MainModule_VersionUpdate/SM_VU_VersionUpdate/UMG_VersionUpdate_MainWidget.UMG_VersionUpdate_MainWidget_C",
    ZOrder = 0,
    LuaFile = "StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/Controller/c_UMG_VersionUpdate_MainWidget",
    CloseInputEventType = 1
  },
  {
    WidgetName = "UMG_Popup_Dialog",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/MainModule_VersionUpdate/SM_VU_VersionUpdate/UMG_Popup_Dialog_Dev.UMG_Popup_Dialog_Dev_C",
    ZOrder = 2,
    LuaFile = "StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/Controller/c_UMG_Popup_Dialog_Dev",
    CloseInputEventType = 1,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Login_Announcement",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/MainModule_VersionUpdate/SM_VU_VersionUpdate/UMG_Login_Announcement_V2.UMG_Login_Announcement_V2_C",
    ZOrder = 1,
    LuaFile = "StartUpDev/MainModule_VersionUpdate/SM_VU_VersionUpdate/Controller/c_UMG_Login_Announcement",
    CloseInputEventType = 1
  }
}
SMC_VU_VersionUpdate.ViewModelVariableTable = {}
SMC_VU_VersionUpdate.ViewModelVariableTable.HotUpdatePercent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_VU_VersionUpdate.ViewModelVariableTable.ImageAlphaPercent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_VU_VersionUpdate.ViewModelVariableTable.HotUpdatePercentText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.HotUpdatePercentDetail = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.HotUpdateVersionNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.LanguageRender = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_VU_VersionUpdate.ViewModelVariableTable.Render = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_VU_VersionUpdate.ViewModelVariableTable.Language_1 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_VU_VersionUpdate.ViewModelVariableTable.Language_2 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_VU_VersionUpdate.ViewModelVariableTable.Language_3 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_VU_VersionUpdate.ViewModelVariableTable.Language_4 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_VU_VersionUpdate.ViewModelVariableTable.DiaTipsTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.DiaTipsContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.DiaButtonConfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.DiaButtonCancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.AnnouncementAgree = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.LoginPromptText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.AnnouncementRefuse = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.AnnouncementTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.UMGDownLoadText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.UMGDownLoaded = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.ShowDownLoaded = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_VU_VersionUpdate.ViewModelVariableTable.AnnouncementContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_VU_VersionUpdate.ViewModelVariableTable.SwitcherIndex_Button = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
return SMC_VU_VersionUpdate

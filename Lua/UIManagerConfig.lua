local UIManagerConfig = {}
UIManagerConfig.LayerWidgetName = {
  [_SP.CommonDefine.UIWindowLayer.LayerLow] = "CanvasPanel_LayerLow",
  [_SP.CommonDefine.UIWindowLayer.LayerInScene] = "CanvasPanel_LayerInScene",
  [_SP.CommonDefine.UIWindowLayer.LayerDefault] = "CanvasPanel_LayerDefault",
  [_SP.CommonDefine.UIWindowLayer.LayerHigh] = "CanvasPanel_LayerHigh",
  [_SP.CommonDefine.UIWindowLayer.LayerLoading] = "CanvasPanel_LayerLoading",
  [_SP.CommonDefine.UIWindowLayer.LayerDialogue] = "CanvasPanel_LayerDialogue",
  [_SP.CommonDefine.UIWindowLayer.LayerTop] = "CanvasPanel_LayerTop",
  [_SP.CommonDefine.UIWindowLayer.LayerDebug] = "CanvasPanel_LayerDebug",
  [_SP.CommonDefine.UIWindowLayer.LayerSpecialTop] = "CanvasPanel_LayerSpecialTop"
}
UIManagerConfig.CPPAssetPath = {
  [UE.ESPUIManagerCPPAssetPath.FontThemeConfig] = "/Game/Font/Localization/DA_SPTextFontThemes.DA_SPTextFontThemes",
  [UE.ESPUIManagerCPPAssetPath.FontLanguageRangePreset] = "/Game/Font/Localization/DA_SPFontLanguageRangePresets.DA_SPFontLanguageRangePresets",
  [UE.ESPUIManagerCPPAssetPath.GMCurveWidgetClass] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/UMG_Common_CurveWidget.UMG_Common_CurveWidget_C",
  [UE.ESPUIManagerCPPAssetPath.GMInputWidgetClass] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/UMG_Common_GMUIPara.UMG_Common_GMUIPara_C",
  [UE.ESPUIManagerCPPAssetPath.GMCommandItemWidgetClass] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/UMG_Common_CommandItem.UMG_Common_CommandItem_C",
  [UE.ESPUIManagerCPPAssetPath.GMComboBoxWidgetClass] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GM/UMG_Common_GMCombobox.UMG_Common_GMCombobox_C",
  [UE.ESPUIManagerCPPAssetPath.UIControllerMainWidget] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_UIControllerMain.UMG_UIControllerMain_C",
  [UE.ESPUIManagerCPPAssetPath.CommonStyleSet] = "/Game/Font/Common/Chinese_Simplified/DT_RichTextData_Chinese_Simplified.DT_RichTextData_Chinese_Simplified"
}
UIManagerConfig.TextLocalizationWhitelist = {}
UIManagerConfig.FontResidentCache = {
  MaxResidentMB = 72,
  PreloadOnInitialize = true,
  AllowSynchronousCacheMiss = false
}
UIManagerConfig.MartianText = {
  LanguageType = _SP.MultiLanguageManager.Config.LanguageType.c_en,
  FontPath = "/Game/Font/Common/Martian/SPUIFont_Martian.SPUIFont_Martian"
}
UIManagerConfig.NavigationTrackPerformance = {
  bOptimizationEnabled = true,
  PositionTolerancePixels = 1.0,
  WorldPositionToleranceCm = 0.01,
  SlowAttributeInterval = 0.1
}
UIManagerConfig.TransitionWidgetAudio = {ShowAudioID = 250315, HideAudioID = 250318}
UIManagerConfig.LayerRootOrderRegistry = {
  MaxRootOrdersPerBand = 256,
  ProactiveCompactThreshold = 156,
  MinConfiguredZOrder = -10,
  MaxConfiguredZOrder = 100
}
UIManagerConfig.EventAudioTypeToAudioID = {}
UIManagerConfig.WidgetMemoryAudit = {
  bAutoMonitor = false,
  bTraceUILoader = true,
  bTraceWidgetLifecycle = true,
  bTraceSceneWidget = true,
  bTracePool = true,
  bMonitorWidgetOpen = false,
  bUseNativeLibrary = true,
  bUseConsoleFallback = true,
  bVerboseLog = true,
  IntervalSeconds = 0.5,
  MinTotalMB = 0.0,
  StopDelaySeconds = 1.0,
  MaxSessionSeconds = 30.0,
  OutputDirectory = ""
}
UIManagerConfig.UINavigationEvent = {
  None = -1,
  Up = 0,
  Down = 1,
  Left = 2,
  Right = 3,
  Enter = 4,
  Exit = 5,
  Custome1 = 6,
  Custome2 = 7,
  RThumb_Top = 8,
  RThumb_Bottom = 9,
  RThumb_Left = 10,
  RThumb_Right = 11,
  LB = 12,
  RB = 13,
  LT = 14,
  RT = 15,
  Special_Left = 16,
  Special_Right = 17,
  LK_Gamepad_D_Up = 18,
  LK_Gamepad_D_Down = 19,
  LK_Gamepad_D_Left = 20,
  LK_Gamepad_D_Right = 21,
  RS = 23,
  LS = 24,
  LThumb_Move = 25,
  RThumb_Move = 26
}
UIManagerConfig.BPType = {
  DropItem = {
    BPPath = "/Game/UI/Common/UIBP_P/CommonUI/Item/UMG_Common_ItemIcon_Mini_2K.UMG_Common_ItemIcon_Mini_2K_C",
    BPNum = 10,
    needPre = true
  },
  ShowItem = {
    BPPath = "/Game/UI/Common/UIBP_P/CommonUI/Item/UMG_Common_ItemIcon_Small_Down_2K.UMG_Common_ItemIcon_Small_Down_2K_C",
    BPNum = 10,
    needPre = true
  },
  CommonToast = {
    BPPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/UMG_Common_Toast.UMG_Common_Toast_C",
    BPNum = 3,
    needPre = false
  },
  CommonItemGet = {
    BPPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_ItemGetItem.UMG_ItemGetItem_C",
    BPNum = 12,
    needPre = false
  },
  TaskMainTabItem = {
    BPPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_TaskSystem/UMG_TaskTab_Item.UMG_TaskTab_Item_C",
    BPNum = 10,
    needPre = false
  },
  NavItem = {
    BPPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Navigation/UMG_Navigation.UMG_Navigation_C",
    BPNum = 4,
    needPre = false
  },
  NavEnemyItem = {
    BPPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Navigation/UMG_EnemyMark.UMG_EnemyMark_C",
    BPNum = 5,
    needPre = false
  },
  CharacterItem = {
    BPPath = "/Game/UI/Common/UIBP_P/CommonUI/UMG_Common_ItemIcon_Small.UMG_Common_ItemIcon_Small_C",
    BPNum = 10,
    needPre = false
  },
  NavEncounterItem = {
    BPPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_DeclareWar/UMG_DeclareWar_Icon.UMG_DeclareWar_Icon_C",
    BPNum = 1,
    needPre = false
  }
}
UIManagerConfig.PathResidentPoolCounts = {
  ["/Game/UI/Common/UIBP_P/CommonUserWidget/Item/UMG_Common_Item_Large.UMG_Common_Item_Large_C"] = 150,
  ["/Game/UI/Common/UIBP_P/CommonUserWidget/Item/UMG_Common_Item_Medium.UMG_Common_Item_Medium_C"] = 40,
  ["/Game/UI/Common/UIBP_P/CommonUserWidget/Item/UMG_Common_Item_Small.UMG_Common_Item_Small_C"] = 40,
  ["/Game/UI/Common/UIBP_P/CommonUserWidget/Tab/UMG_Common_Tab_Primary.UMG_Common_Tab_Primary_C"] = 50,
  ["/Game/UI/Common/UIBP_P/CommonUserWidget/TopBar/UMG_Common_Currency_Cell.UMG_Common_Currency_Cell_C"] = 15
}
UIManagerConfig.AudioEventInfo = {
  [UE.ESPMVVMEventAudioType.None] = 0,
  [UE.ESPMVVMEventAudioType.MakeSure] = 14007,
  [UE.ESPMVVMEventAudioType.LevelUp] = 14003,
  [UE.ESPMVVMEventAudioType.Clicked] = 14005,
  [UE.ESPMVVMEventAudioType.RoleSelected] = 14009,
  [UE.ESPMVVMEventAudioType.Plus] = 14004,
  [UE.ESPMVVMEventAudioType.Reduce] = 14002,
  [UE.ESPMVVMEventAudioType.Back] = 14012,
  [UE.ESPMVVMEventAudioType.TopChanged] = 14014,
  [UE.ESPMVVMEventAudioType.Select] = 14013,
  [UE.ESPMVVMEventAudioType.ItemSelect] = 14006,
  [UE.ESPMVVMEventAudioType.Lock] = 14011,
  [UE.ESPMVVMEventAudioType.UnLock] = 14010,
  [UE.ESPMVVMEventAudioType.Switch] = 14001,
  [UE.ESPMVVMEventAudioType.SideSwitch] = 14001
}
UIManagerConfig.ECloseInputEventType = {
  Block = 1,
  Close = 2,
  None = 3
}
UIManagerConfig.BottomPlayerInfoWidgetPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/UMG_Common_BottomPlayerInfo.UMG_Common_BottomPlayerInfo_C"
UIManagerConfig.LoadingWidgetPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/UMG_Common_LoadingUI.UMG_Common_LoadingUI_C"
UIManagerConfig.ToastWidgetPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/UMG_Common_Toast.UMG_Common_Toast_C"
UIManagerConfig.DialogWidgetPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/UMG_Common_Dialog.UMG_Common_Dialog_C"
UIManagerConfig.DialogWidgetPath_Hover = "/Game/StartUpDev/UI/UIBP_P/CommonUI/UMG_Popup_Confirm_Text_StartUp.UMG_Popup_Confirm_Text_StartUp_C"
UIManagerConfig.UINavigationFocusTexturePath = "/Game/StartUpDev/UI/Atlas/CommonUI/img_UINavigation_Focus.img_UINavigation_Focus"
UIManagerConfig.SceneWidgetBaseMaterialInstancePath = "/Game/MasterMaterial/Shaders/MainMaterialInstance/UI/MIT_UIFX_Widget3DPassThroughAFT.MIT_UIFX_Widget3DPassThroughAFT"
UIManagerConfig.SceneWidgetBaseMaterialInstancePath_NPC = "/Game/MasterMaterial/Shaders/MainMaterialInstance/UI/MIT_UIFX_Widget3DPassThrough.MIT_UIFX_Widget3DPassThrough"
UIManagerConfig.CommonItemSpecialState = {
  None = 0,
  Forbidden = 1,
  WaitToReceive = 2,
  Received = 3
}
UIManagerConfig.CommonItemTagGroup = {
  Motive = "CharacterMotive",
  Equip = "CharacterEquipment",
  Character = "CharacterIdentity",
  Comsumables = "Consumables",
  RealtySystem = "RealtySystem",
  CoreEquip = "CharacterCoreEquipment"
}
UIManagerConfig.CommonItemCornerTagType = {
  [1] = "Check",
  [2] = "TextTag"
}
UIManagerConfig.WidgetPreparationBudget = {PC = 25.0, Mobile = 15.0}
return UIManagerConfig

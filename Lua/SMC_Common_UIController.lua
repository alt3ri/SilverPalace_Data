local SMC_Common_UIController = {}
SMC_Common_UIController.WidgetPanelList = {
  {
    WidgetName = "UMG_MainUIController",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_MainUIController.UMG_MainUIController_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_MainUIController",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.UIController
  },
  {
    WidgetName = "UMG_TouchWidget",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_TouchWidget.UMG_TouchWidget_C",
    ZOrder = -2,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_TouchWidget"
  },
  {
    WidgetName = "UMG_ActivityButtonList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_ActivityButtonList_2K.UMG_ActivityButtonList_2K_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_ActivityButtonList",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityButtonList
  },
  {
    WidgetName = "UMG_ActivityButtonList_Left",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_ActivityButtonList_Left.UMG_ActivityButtonList_Left_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_ActivityButtonList_Left",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityButtonList_Left
  },
  {
    WidgetName = "UMG_Chat_Entry",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_Chat_Entry.UMG_Chat_Entry_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_Chat_Entry"
  },
  {
    WidgetName = "UMG_CommonUIController",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/PC/UIBP_P/CommonSubModule/SubModule_UIController/UMG_CommonUIController.UMG_CommonUIController_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_CommonUIController"
  },
  {
    WidgetName = "UMG_CharacterBuff",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_CharacterBuff.UMG_CharacterBuff_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_CharacterBuff_V2"
  },
  {
    WidgetName = "UMG_CommonAction_Speed",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_CommonAction_Speed.UMG_CommonAction_Speed_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_CommonAction_Speed",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RideSpeedUI,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_StatusBar",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_StatusBar.UMG_StatusBar_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_StatusBar",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterStatusBar
  },
  {
    WidgetName = "UMG_StreetRestoration_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_StreetRestorationUI/UMG_StreetRestoration_Popup.UMG_StreetRestoration_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_StreetRestorationPopupUI/Controller/c_UMG_StreetRestoration_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.StreetRestorationPopup
  },
  {
    WidgetName = "UMG_Common_Operation",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLoW,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_Common_Operation.UMG_Common_Operation_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_Common_Operation",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.OperationTip
  },
  {
    WidgetName = "UMG_Controller_Quit",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_Controller_Quit.UMG_Controller_Quit_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_Controller_Quit",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ControllerQuit,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_Menu",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Ride_HUD",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/Ride/UMG_Ride_HUD.UMG_Ride_HUD_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/Ride/c_UMG_Ride_HUD",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_HUDCommon_TraceInfo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/TraceInfo/UMG_HUDCommon_TraceInfo_New.UMG_HUDCommon_TraceInfo_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_HUDCommon_TraceInfo"
  },
  {
    WidgetName = "UMG_HUD_Countdown",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/Countdown/UMG_HUD_Countdown_New.UMG_HUD_Countdown_New_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/Countdown/c_UMG_HUD_Countdown"
  },
  {
    WidgetName = "UMG_HealthBar",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_HealthBar.UMG_HealthBar_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/Battle/c_UMG_HealthBar",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BattleHealthUI
  },
  {
    WidgetName = "UMG_ReactorWidget",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/UMG_ReactorWidget_Character.UMG_ReactorWidget_Character_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/Battle/c_UMG_ReactorWidget_New",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BattleReactorUI
  },
  {
    WidgetName = "UMG_MainHeadList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/PC/UIBP_P/CommonSubModule/SubModule_UIController/UMG_MainHeadList_PC.UMG_MainHeadList_PC_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/Battle/c_UMG_MainHeadList_New_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MainHeadList
  },
  {
    WidgetName = "UMG_Skills_StaminaBar",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Common/UMG_Skills_StaminaBar.UMG_Skills_StaminaBar_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/Battle/c_UMG_Skills_StaminaBar"
  },
  {
    WidgetName = "UMG_Skills_MouseKey",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkillsUI/Common/UMG_Skills_MouseKey.UMG_Skills_MouseKey_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_Skills_MouseKey",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_CharacterSkillsUI_SkillNoticeIcon
  },
  {
    WidgetName = "UMG_Operation_HorseFly",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/Operation/UMG_Operation_HorseFly.UMG_Operation_HorseFly_C",
    ZOrder = -1,
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Operation/Controller/c_UMG_Operation_HorseFly",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_HorseFlyShow,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Q",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_UIController.DynamicWidgetList = {
  {
    ControllerName = "UMG_Ride_FlyingHorse",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UIController/Ride/UMG_Ride_FlyingHorse.UMG_Ride_FlyingHorse_C",
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/Ride/c_UMG_Ride_FlyingHorse"
  },
  {
    ControllerName = "UMG_Head_Mobile",
    WidgetPath = "/Game/UI/Mobile/UIBP_P/CommonSubModule/SubModule_UIController/UMG_MainHeadList_Mobile_Item.UMG_MainHeadList_Mobile_Item_C",
    LuaFile = "Module/CommonSubModule/SubModule_UIController/Controller/Battle/c_UMG_Head_Mobile"
  }
}
SMC_Common_UIController.IconPath = {
  RoleNumIconPath = "/Game/UI/Common/Atlas/Icon/Team/CharacterNum/",
  AttributeIconPath = "/Game/UI/Common/Atlas/Icon/Character/CharacterAttribute/"
}
SMC_Common_UIController.ETraceInfoIconType = {
  None = -1,
  Normal = 0,
  Fight = 1,
  Finish = 2
}
SMC_Common_UIController.RomanNumIconPaths = {
  [1] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_Number_1.MI_UIFX_ReactorBall_Number_1",
  [2] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_Number_2.MI_UIFX_ReactorBall_Number_2",
  [3] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_Number_3.MI_UIFX_ReactorBall_Number_3"
}
SMC_Common_UIController.RomanNumBgIconPaths = {
  [1] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/UIController/ReactorWidget/T_Reactor_Number01_Bg.T_Reactor_Number01_Bg",
  [2] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/UIController/ReactorWidget/T_Reactor_Number02_Bg.T_Reactor_Number02_Bg",
  [3] = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/UIController/ReactorWidget/T_Reactor_Number03_Bg.T_Reactor_Number03_Bg"
}
SMC_Common_UIController.ProgressBarIconPaths = {
  [1] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_1.MI_UIFX_ReactorBall_1",
  [2] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_2.MI_UIFX_ReactorBall_2",
  [3] = "/Game/UI/VX/Icon/Reactor/MI_UIFX_ReactorBall_3.MI_UIFX_ReactorBall_3"
}
SMC_Common_UIController.EReactorChangeType = {
  ValueChanged = 1,
  RoleChanged = 2,
  Activated = 3,
  Depleted = 4,
  RoleChangedDepleted = 5
}
SMC_Common_UIController.PauseTickSystemNameMap = {
  [UE.ESPGameSystemPauseType.UIOpen] = {
    "HorseRiding",
    "SpecialMove"
  },
  [UE.ESPGameSystemPauseType.EnterBattle] = {
    "HorseRiding"
  }
}
SMC_Common_UIController.PauseTickControllerNameMap = {
  [UE.ESPGameSystemPauseType.UIOpen] = {
    "UMG_Ride_HUD"
  },
  [UE.ESPGameSystemPauseType.EnterBattle] = {
    "UMG_Ride_HUD"
  }
}
SMC_Common_UIController.ViewModelVariableTable = {}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorMPRender = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorMaxHp = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorCurHp = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorHPPrencent = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorXuxianRender = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorNumChargeRender = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorNumBoomRender = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorLossHpPrecent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorProgressBarVirtualRender = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorNumChargeActiveWidgetIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorNumBoomActiveWidgetIndex = {
  Value = 5,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorProgressVirtualPrecent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.ReactorMixRender = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorRoleLV = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorTipsRender = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorTipsRenderOUse = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.Speed = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.SpeedVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.WidgetSwitcher_RidingTips = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_UIController.ViewModelVariableTable.WidgetSwitcher_DriftLevel = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_UIController.ViewModelVariableTable.RideBarRender = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.DriftVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.DriftLevelVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.ReactorMixValue = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorImagePercentRender = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorAddHpPrecent = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorAddHpRender = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.Text_Operation1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.Text_Operation2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.Text_Operation3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.Text_Operation4 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.Text_Operation5 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.PreciousItemName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.PreciousItemDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.PreciousItemQualityIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_UIController.ViewModelVariableTable.ReactorBreatheRender = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.ShowReactorLevel1 = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.ShowReactorLevel2 = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.ShowReactorLevel3 = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.RideStaminaProgress = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.RideDriftProgress = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.PreciousItem_Vis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.ElementPro = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.ClueName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.EvidenceDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.EvidenceName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.PreciousItem_OperationVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.PreciousItem_OperationText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.CaseStaticText_0 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.CaseStaticText_1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.GemEffectVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.GemEffectType = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorLevel1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorLevel2 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorLevel3 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.UMGQuitBtnVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Text_Operation6 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.Vis_Operation1 = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_Operation2 = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_Operation3 = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_Operation4 = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_Operation5 = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_Operation6 = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_OperationHold1 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_OperationHold2 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_OperationHold3 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_OperationHold4 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_OperationHold5 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.Vis_OperationHold6 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.RedBlood = {
  Value = {
    R = 1.0,
    G = 0.054902,
    B = 0.054902,
    A = 0.74902
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_UIController.ViewModelVariableTable.NearDeath_Loop = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.WhiteBlood = {
  Value = {
    R = 1.0,
    G = 1.0,
    B = 1.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_UIController.ViewModelVariableTable.BloodBar = {
  Value = {
    R = 1.0,
    G = 1.0,
    B = 1.0,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_UIController.ViewModelVariableTable.RideStaminaProgress_Fly = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.RideStaminaProgress_Ground = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_UIController.ViewModelVariableTable.UMGQuitTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorWidget_Level1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorWidget_Level2 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_UIController.ViewModelVariableTable.UMG_ReactorWidget_Level3 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_UIController

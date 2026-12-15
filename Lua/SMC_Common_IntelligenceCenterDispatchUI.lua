local SMC_Common_IntelligenceCenterDispatchUI = {}
SMC_Common_IntelligenceCenterDispatchUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Intelligence_Center_Character_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Intelligence_Center/Dispatch/UMG_Intelligence_Center_Character_List.UMG_Intelligence_Center_Character_List_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelligenceCenterDispatchUI/Controller/c_UMG_Intelligence_Center_Character_List",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_IntelCenterDepatchUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_RealtySystem_Tip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/PDSU/UMG_RealtySystem_Tip.UMG_RealtySystem_Tip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_IntelligenceCenterDispatchUI/Controller/c_UMG_IntelligenceCenterSystem_Tip",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Escape",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_IntelligenceCenterDispatchUI.ECommonPopupType = {
  PurchaseSuccess = 1,
  PatrolBegun = 2,
  EmployeeStationed = 3
}
SMC_Common_IntelligenceCenterDispatchUI.LocID = {
  CharacterList_Title = 1920100124,
  RoleItemLevel = 1920100183,
  StationPopHintContent = 1920100140,
  PatrolTeamFull = 1920100131,
  PatrolPopHintTitle = 1920100134,
  PatrolPopHintContent = 1920100135,
  Income = 1890000040,
  StationingState = 1890000159,
  AssistingState = 1920100195,
  InteriorStationingState = 1920100195
}
SMC_Common_IntelligenceCenterDispatchUI.StationingTextIDByHouseType = {
  [_SP.CommonEnumType.EnmHouseType.Intel] = SMC_Common_IntelligenceCenterDispatchUI.LocID.StationingState,
  [_SP.CommonEnumType.EnmHouseType.LandMark] = SMC_Common_IntelligenceCenterDispatchUI.LocID.AssistingState,
  [_SP.CommonEnumType.EnmHouseType.Interior] = SMC_Common_IntelligenceCenterDispatchUI.LocID.InteriorStationingState
}
SMC_Common_IntelligenceCenterDispatchUI.TextID_PurchaseSuccess = 1920100227
SMC_Common_IntelligenceCenterDispatchUI.TextID_PatrolBegun = 1920100228
SMC_Common_IntelligenceCenterDispatchUI.TextID_EmployeeStationed = 1920100229
SMC_Common_IntelligenceCenterDispatchUI.CommonPopup = {
  [SMC_Common_IntelligenceCenterDispatchUI.ECommonPopupType.PurchaseSuccess] = {
    LocID = SMC_Common_IntelligenceCenterDispatchUI.TextID_PurchaseSuccess,
    ActiveWidgetIndex = 0
  },
  [SMC_Common_IntelligenceCenterDispatchUI.ECommonPopupType.PatrolBegun] = {
    LocID = SMC_Common_IntelligenceCenterDispatchUI.TextID_PatrolBegun,
    ActiveWidgetIndex = 1
  },
  [SMC_Common_IntelligenceCenterDispatchUI.ECommonPopupType.EmployeeStationed] = {
    LocID = SMC_Common_IntelligenceCenterDispatchUI.TextID_EmployeeStationed,
    ActiveWidgetIndex = 2
  }
}
return SMC_Common_IntelligenceCenterDispatchUI

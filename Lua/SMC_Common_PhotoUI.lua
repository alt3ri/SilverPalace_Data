local SMC_Common_PhotoUI = {}
SMC_Common_PhotoUI.WidgetPanelList = {
  {
    WidgetName = "UMG_PhotoUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_PhotoUI/UMG_PhotoUI_Main.UMG_PhotoUI_Main_C",
    ZOrder = -9,
    LuaFile = "Module/CommonSubModule/SubModule_PhotoUI/Controller/c_UMG_PhotoUI_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.PhotoUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Space",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_R",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_M",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_RightAxis",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_LT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_MouseWheel"
      }
    }
  },
  {
    WidgetName = "UMG_PhotoUI_SidePopup_L",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_PhotoUI/UMG_PhotoUI_SidePopup_L.UMG_PhotoUI_SidePopup_L_C",
    ZOrder = -8,
    LuaFile = "Module/CommonSubModule/SubModule_PhotoUI/Controller/c_UMG_PhotoUI_SidePopup_L",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_Space",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_D_Up",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_D_Down",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_D_Left",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_D_Right",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  },
  {
    WidgetName = "UMG_PhotoUI_Share",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_PhotoUI/UMG_PhotoUI_Share.UMG_PhotoUI_Share_C",
    ZOrder = -6,
    LuaFile = "Module/CommonSubModule/SubModule_PhotoUI/Controller/c_UMG_PhotoUI_Share",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_PhotoUI_SidePopup_Line",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_PhotoUI/Item/UMG_PhotoUI_SidePopup_Line.UMG_PhotoUI_SidePopup_Line_C",
    ZOrder = -7,
    LuaFile = "Module/CommonSubModule/SubModule_PhotoUI/Controller/c_UMG_PhotoUI_SidePopup_Line"
  }
}
SMC_Common_PhotoUI.DynamicWidgetList = {
  {
    ControllerName = "UMG_PhotoUI_Select",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_PhotoUI/UMG_PhotoUI_Select.UMG_PhotoUI_Select_C",
    LuaFile = "Module/CommonSubModule/SubModule_PhotoUI/Controller/c_UMG_PhotoUI_Select"
  }
}
SMC_Common_PhotoUI.LocID = {
  PCSavePhotoSucess = 1011800018,
  PhoneSavePhotoSucess = 1011800012,
  CapturePhotoSucess = 1011800016,
  CapturePhotoFail = 1011800017,
  SaveProcessing = 1011800020,
  PermissionDenied = 1011800019,
  HideSelf = 1011800001,
  HideNPC = 1011800002,
  HideMonster = 1011800003,
  SilverCreature = 1011800004,
  PlayerInfo = 1011800009,
  GameLogo = 1011800010,
  UIDFmtInfo = 1011800008,
  OnCameraRotated = 1011800005,
  OnCameraZoomed = 1011800006,
  OnCameraMoved = 1011800007,
  SearchTarget = 1011800014,
  FindTarget = 1011800015,
  ButtonConfirmText = 1011800011,
  CapturePhotoSucessToTask = 1011800022,
  OnGamepadCameraRotated = 1011800016,
  OnGamepadCameraZoomed = 1011800016,
  OnGamepadCameraMoved = 1011800016
}
SMC_Common_PhotoUI.EPhotoMode = {
  None = 0,
  Normal = 1,
  Task = 2
}
SMC_Common_PhotoUI.HideModelInfo2Index = {
  [1] = {
    Name = SMC_Common_PhotoUI.LocID.HideSelf,
    HideModelType = 1
  },
  [2] = {
    Name = SMC_Common_PhotoUI.LocID.HideNPC,
    HideModelType = 2
  },
  [3] = {
    Name = SMC_Common_PhotoUI.LocID.HideMonster,
    HideModelType = 3
  }
}
SMC_Common_PhotoUI.HideModelInfo2IndexInSequencePhoto = {
  [1] = {
    Name = SMC_Common_PhotoUI.LocID.HideNPC,
    HideModelType = 2
  }
}
SMC_Common_PhotoUI.NormalPhotoPrompt = {
  [1] = {
    Name = SMC_Common_PhotoUI.LocID.OnCameraRotated
  },
  [2] = {
    Name = SMC_Common_PhotoUI.LocID.OnCameraZoomed
  },
  [3] = {
    Name = SMC_Common_PhotoUI.LocID.OnCameraMoved
  }
}
SMC_Common_PhotoUI.TaskPhotoPrompt = {
  [1] = {
    Name = SMC_Common_PhotoUI.LocID.OnCameraRotated
  },
  [2] = {
    Name = SMC_Common_PhotoUI.LocID.OnCameraZoomed
  }
}
SMC_Common_PhotoUI.EShareInfo = {
  None = 0,
  PlayerInfo = 1,
  GameLogo = 2
}
SMC_Common_PhotoUI.ShareInfo2Index = {
  [1] = {
    Name = SMC_Common_PhotoUI.LocID.PlayerInfo,
    Type = SMC_Common_PhotoUI.EShareInfo.PlayerInfo
  },
  [2] = {
    Name = SMC_Common_PhotoUI.LocID.GameLogo,
    Type = SMC_Common_PhotoUI.EShareInfo.GameLogo
  }
}
SMC_Common_PhotoUI.PointWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_PhotoUI/UMG_PhotoUI_Point.UMG_PhotoUI_Point_C"
SMC_Common_PhotoUI.PointWidgetPoolCount = 3
SMC_Common_PhotoUI.SelectFrameConfig = {
  PaddingRatioX = 0,
  PaddingRatioTop = 0,
  PaddingRatioBottom = 0,
  MinWidth = 80,
  MinHeight = 120,
  SizeEpsilon = 0.5,
  PivotEpsilon = 0.002,
  bDebug = false
}
SMC_Common_PhotoUI.TaskPhotoStyle = {
  SearchSize = UE.FVector2D(84, 84),
  FoundSize = UE.FVector2D(116, 116)
}
SMC_Common_PhotoUI.ESaveFailedReason = {
  None = 0,
  SaveProcessing = 1,
  PermissionDenied = 2
}
SMC_Common_PhotoUI.FindInTime = 0.25
SMC_Common_PhotoUI.EnumPhotoDirection = {
  Top = 1,
  Right = 2,
  Bottom = 3,
  Left = 4
}
SMC_Common_PhotoUI.TopOpenInterval = -45
SMC_Common_PhotoUI.TopClosedInterval = 45
SMC_Common_PhotoUI.RightOpenInterval = 45
SMC_Common_PhotoUI.RightClosedInterval = 135
SMC_Common_PhotoUI.BottomOpenInterval = 135
SMC_Common_PhotoUI.BottomClosedInterval = 225
SMC_Common_PhotoUI.TopVector = UE.FVector2D(0, 1)
SMC_Common_PhotoUI.RightVector = UE.FVector2D(1, 0)
SMC_Common_PhotoUI.BottomVector = UE.FVector2D(0, -1)
SMC_Common_PhotoUI.LeftVector = UE.FVector2D(-1, 0)
SMC_Common_PhotoUI.PhotoCharacterToastID = {
  [UE.EPhotoCharacterResult.InvalidPawnID] = 1011800051,
  [UE.EPhotoCharacterResult.CapacityExceeded] = 1011800052,
  [UE.EPhotoCharacterResult.SafePositionNotFound] = 1000012211,
  [UE.EPhotoCharacterResult.Pending] = 1970000030
}
SMC_Common_PhotoUI.ETrackButtonName_Main = {
  ShowSelf = 1,
  HideNPC = 2,
  HideMonster = 3,
  TakePhoto = 4,
  HideUI = 5,
  ShowUI = 6,
  Close = 7,
  Escape = 8
}
SMC_Common_PhotoUI.ETrackButtonName_Finalized = {
  PlayerInfo = 1,
  GameLogo = 2,
  Save = 3,
  Close = 4
}
SMC_Common_PhotoUI.ETrackModelType = {
  Self = 1,
  NPC = 2,
  Monster = 3
}
SMC_Common_PhotoUI.TrackHideSettingMap = {
  [_SP.DataManager.DataEnumTypeConfig.EPhotoSetting.HideSelf] = 1,
  [_SP.DataManager.DataEnumTypeConfig.EPhotoSetting.HideNpc] = 2,
  [_SP.DataManager.DataEnumTypeConfig.EPhotoSetting.HideMonster] = 3
}
SMC_Common_PhotoUI.ETrackType = {On = 1, Off = 2}
return SMC_Common_PhotoUI

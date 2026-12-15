local SMC_BW_InspectItemUI = {}
SMC_BW_InspectItemUI.bBindingDebug = true
SMC_BW_InspectItemUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BW_IIUI_CloseEye",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/UMG_BW_IIUI_CloseEye.UMG_BW_IIUI_CloseEye_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_CloseEye"
  },
  {
    WidgetName = "UMG_BW_IIUI_ViewPhoto",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/UMG_BW_IIUI_ViewPhoto.UMG_BW_IIUI_ViewPhoto_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_ViewPhoto"
  },
  {
    WidgetName = "UMG_BW_IIUI_SelectFile",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/UMG_BW_IIUI_SelectFile.UMG_BW_IIUI_SelectFile_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_SelectFile",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_BW_IIUI_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/Common/UMG_BW_IIUI_Main_New.UMG_BW_IIUI_Main_New_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_Main",
    InputBindingList = {
      {LogicKey = "LK_None"}
    }
  },
  {
    WidgetName = "UMG_BW_IIUI_PureEnjoyment",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/Common/UMG_BW_IIUI_PureEnjoyment.UMG_BW_IIUI_PureEnjoyment_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_PureEnjoyment",
    InputBindingList = {
      {LogicKey = "LK_None"}
    }
  },
  {
    WidgetName = "UMG_BW_IIUI_Settlement",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/Common/UMG_BW_IIUI_Settlement_New.UMG_BW_IIUI_Settlement_New_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_Settlement",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_BW_IIUI_InspectItem_New",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/Common/UMG_BW_IIUI_InspectItem.UMG_BW_IIUI_InspectItem_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_InspectItem_New",
    InputBindingList = {
      {LogicKey = "LK_None"}
    }
  },
  {
    WidgetName = "UMG_BW_IIUI_CluePointPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/Common/UMG_BW_IIUI_CluePointPanel.UMG_BW_IIUI_CluePointPanel_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_CluePointPanel"
  },
  {
    WidgetName = "UMG_BW_IIUI_HIdeUI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/Common/UMG_BW_IIUI_HIdeUI.UMG_BW_IIUI_HIdeUI_C",
    ZOrder = -1,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_HIdeUI",
    InputBindingList = {
      {LogicKey = "LK_None"}
    }
  },
  {
    WidgetName = "UMG_BW_IIUI_DragPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/Common/UMG_BW_IIUI_DragPanel.UMG_BW_IIUI_DragPanel_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_DragPanel"
  },
  {
    WidgetName = "UMG_BW_IIUI_CrosshairPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/Common/UMG_BW_IIUI_CrosshairPanel.UMG_BW_IIUI_CrosshairPanel_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_CrosshairPanel",
    InputBindingList = {
      {
        LogicKey = "LK_Key_E",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_BW_IIUI_RightMouseListener",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/Common/UMG_BW_IIUI_RightMouseListener.UMG_BW_IIUI_RightMouseListener_C",
    ZOrder = -2,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/c_UMG_BW_IIUI_RightMouseListener"
  }
}
SMC_BW_InspectItemUI.InvestigateSceneState = {
  None = 1,
  Investigating = 2,
  InvestigationEnd = 3,
  EndScene = 4
}
SMC_BW_InspectItemUI.CrossHairState = {Normal = 1, CanInteract = 2}
SMC_BW_InspectItemUI.CaseInspectState = {
  None = 1,
  SelectFile = 2,
  ViewPhoto = 3,
  InvestigateScene = 4,
  InspectItem = 5,
  ObserveNPC = 6,
  Settlement = 7,
  Enjoyment = 8
}
SMC_BW_InspectItemUI.CaseInspectStateUIConfig = {
  [SMC_BW_InspectItemUI.CaseInspectState.SelectFile] = {
    Type = "Main",
    WidgetName = "UMG_BW_IIUI_SelectFile"
  },
  [SMC_BW_InspectItemUI.CaseInspectState.ViewPhoto] = {
    Type = "Sub",
    WidgetName = "UMG_BW_IIUI_ViewPhoto"
  },
  [SMC_BW_InspectItemUI.CaseInspectState.InvestigateScene] = {
    Type = "Main",
    WidgetName = "UMG_BW_IIUI_Main"
  },
  [SMC_BW_InspectItemUI.CaseInspectState.InspectItem] = {
    Type = "Sub",
    WidgetName = "UMG_BW_IIUI_InspectItem_New"
  },
  [SMC_BW_InspectItemUI.CaseInspectState.ObserveNPC] = {
    Type = "Main",
    WidgetName = "UMG_BW_IIUI_Main"
  },
  [SMC_BW_InspectItemUI.CaseInspectState.Settlement] = {
    Type = "Sub",
    WidgetName = "UMG_BW_IIUI_Settlement"
  },
  [SMC_BW_InspectItemUI.CaseInspectState.Enjoyment] = {
    Type = "Sub",
    WidgetName = "UMG_BW_IIUI_PureEnjoyment"
  }
}
SMC_BW_InspectItemUI.ECaseInspectInputEnum = {
  ZoomCamera = 1,
  RotateItem = 2,
  MoveCamera = 3,
  MoveCrosshair = 4,
  SwitchFocusClue = 5,
  CollectClue = 6,
  PrevCamera = 7,
  NextCamera = 8,
  MoveCameraInViewport = 9,
  MoveTool = 10
}
SMC_BW_InspectItemUI.CaseInspectStateInputMap = {
  [SMC_BW_InspectItemUI.CaseInspectState.InvestigateScene] = {
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCrosshair] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.CollectClue] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCameraInViewport] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveTool] = true
  },
  [SMC_BW_InspectItemUI.CaseInspectState.InspectItem] = {
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.RotateItem] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.CollectClue] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.SwitchFocusClue] = true
  },
  [SMC_BW_InspectItemUI.CaseInspectState.ObserveNPC] = {
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.ZoomCamera] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCamera] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCrosshair] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.CollectClue] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.PrevCamera] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.NextCamera] = true
  },
  [SMC_BW_InspectItemUI.CaseInspectState.Enjoyment] = {
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.ZoomCamera] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCamera] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.PrevCamera] = true,
    [SMC_BW_InspectItemUI.ECaseInspectInputEnum.NextCamera] = true
  }
}
SMC_BW_InspectItemUI.HideUIInputMap = {
  [SMC_BW_InspectItemUI.ECaseInspectInputEnum.ZoomCamera] = true,
  [SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCamera] = true,
  [SMC_BW_InspectItemUI.ECaseInspectInputEnum.RotateItem] = true,
  [SMC_BW_InspectItemUI.ECaseInspectInputEnum.PrevCamera] = true,
  [SMC_BW_InspectItemUI.ECaseInspectInputEnum.NextCamera] = true,
  [SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCameraInViewport] = true
}
SMC_BW_InspectItemUI.InputLogicKeyToCaseInspectInputEnum = {
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.RotateItem,
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCamera,
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.PrevCamera,
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.NextCamera,
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCameraInViewport
  },
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCamera
  },
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Mouse1] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.ZoomCamera
  },
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.ZoomCamera
  },
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.CollectClue
  },
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LeftAxis] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCrosshair,
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.RotateItem
  },
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RightAxis] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.SwitchFocusClue,
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCamera,
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.MoveCameraInViewport
  },
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.PrevCamera
  },
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.NextCamera
  },
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_W] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.PrevCamera
  },
  [_SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_S] = {
    SMC_BW_InspectItemUI.ECaseInspectInputEnum.NextCamera
  }
}
SMC_BW_InspectItemUI.ClueStateWidgetPosInterSpeed = 9999
SMC_BW_InspectItemUI.CluePointBPPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_InspectItemUI/Common/UMG_BW_IIUI_ClueDot.UMG_BW_IIUI_ClueDot_C"
SMC_BW_InspectItemUI.ViewModelVariableTable = {}
SMC_BW_InspectItemUI.ViewModelVariableTable.Investigate_ProgressPercent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_InspectItemUI.ViewModelVariableTable.Investigate_CountDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.CluePanel_CountDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.CluePanel_Title = {
  Value = "\231\186\191\231\180\162",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.InvestigateTitleText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.InspectButtonText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.InspectCompleteText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.SelectFile_CloseButtonVis = {
  Value = 2,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_InspectItemUI.ViewModelVariableTable.Platform_SwitcherIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_InspectItemUI.ViewModelVariableTable.GetTipEntryDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.HintText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.HintShrinkButtonText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.EndButtonVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_InspectItemUI.ViewModelVariableTable.SwitcherIndex_ProgressBar = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_InspectItemUI.ViewModelVariableTable.HintVis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_InspectItemUI.ViewModelVariableTable.HintVFXVis = {
  Value = 2,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_InspectItemUI.ViewModelVariableTable.SwitcherIndex_OperationMobile = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_InspectItemUI.ViewModelVariableTable.TempText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.Vis_ExitButton_Main = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_HideUIButtonTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_Crosshair_Main = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_SkipButtonTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_GuideButtonTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.Vis_FinishedButton_InspectItem = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_FinishedButton_InspectItem = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_SettlementTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.Vis_ContinueButton = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_ContinueButton = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_ExitButton = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.Vis_SkipButton_Main = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_InspectItemUI.ViewModelVariableTable.Vis_TouchWidget_ObserveNPC = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_InspectItemUI.ViewModelVariableTable.SwitcherIndex_SettlementButton = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_InspectItemUI.ViewModelVariableTable.Vis_HideUICloseBtn = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_SkipTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_HideUITip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_ShowUITip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_ExitButtonTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_InspectItemUI.ViewModelVariableTable.StaticText_ExitTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_BW_InspectItemUI

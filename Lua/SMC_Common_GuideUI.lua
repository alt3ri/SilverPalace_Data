local SMC_Common_GuideUI = {}
SMC_Common_GuideUI.WidgetPanelList = {
  {
    WidgetName = "UMG_GuideUI_HighlightDesc",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/UMG_GuideUI_HighlightDesc.UMG_GuideUI_HighlightDesc_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_HighlightDesc"
  },
  {
    WidgetName = "UMG_GuideUI_HighlightMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/UMG_GuideUI_HighlightMain.UMG_GuideUI_HighlightMain_C",
    ZOrder = 3,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_HighlightMain",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  },
  {
    WidgetName = "UMG_GuideUI_Toast",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/UMG_GuideUI_Toast.UMG_GuideUI_Toast_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_Toast"
  },
  {
    WidgetName = "UMG_GuideUI_FullScreenMask",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/UMG_GuideUI_FullScreenMask.UMG_GuideUI_FullScreenMask_C",
    ZOrder = 4,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_FullScreenMask"
  },
  {
    WidgetName = "UMG_GuideUI_Highlight_Slot",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/UMG_GuideUI_Highlight_Slot.UMG_GuideUI_Highlight_Slot_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_Highlight_Slot",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  },
  {
    WidgetName = "UMG_GuideUI_Toast_GuideBar",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/UMG_GuideUI_Toast_GuideBar.UMG_GuideUI_Toast_GuideBar_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_Toast_GuideBar"
  },
  {
    WidgetName = "UMG_GuideUI_Arrow",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/UMG_GuideUI_Arrow.UMG_GuideUI_Arrow_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_GuideUI_Arrow"
  },
  {
    WidgetName = "UMG_Custom_Gesture_Balatro_1",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/Custom_Gesture/UMG_Custom_Gesture_Balatro_1.UMG_Custom_Gesture_Balatro_1_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_Custom_Gesture_Balatro_1"
  },
  {
    WidgetName = "UMG_Custom_Gesture_Balatro_2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/Custom_Gesture/UMG_Custom_Gesture_Balatro_2.UMG_Custom_Gesture_Balatro_2_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_Custom_Gesture_Balatro_2"
  },
  {
    WidgetName = "UMG_Custom_Gesture_Balatro_3",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/Custom_Gesture/UMG_Custom_Gesture_Balatro_3.UMG_Custom_Gesture_Balatro_3_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_Custom_Gesture_Balatro_3"
  },
  {
    WidgetName = "UMG_Custom_Gesture_BigWorld",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/Custom_Gesture/UMG_Custom_Gesture_BigWorld.UMG_Custom_Gesture_BigWorld_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_Custom_Gesture_BigWorld"
  },
  {
    WidgetName = "UMG_Custom_Gesture_LockPicking",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/Custom_Gesture/UMG_Custom_Gesture_LockPicking.UMG_Custom_Gesture_LockPicking_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_Custom_Gesture_LockPicking"
  },
  {
    WidgetName = "UMG_Custom_Gesture_Safe",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/Custom_Gesture/UMG_Custom_Gesture_Safe.UMG_Custom_Gesture_Safe_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_Custom_Gesture_Safe"
  },
  {
    WidgetName = "UMG_Custom_Gesture_Time",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GuideUI/Custom_Gesture/UMG_Custom_Gesture_Time.UMG_Custom_Gesture_Time_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_GuideUI/Controller/c_UMG_Custom_Gesture_Time"
  }
}
SMC_Common_GuideUI.GuideTextFrameConfig = {
  [_SP.DataManager.DataEnumTypeConfig.GuideTextFrameType.Normal] = {
    WidgetName = "UMG_GuideUI_HighlightDesc",
    SlotName = "Slot_Desc"
  },
  [_SP.DataManager.DataEnumTypeConfig.GuideTextFrameType.Toast] = {
    WidgetName = "UMG_GuideUI_Toast",
    SlotName = "Slot_Toast"
  },
  [_SP.DataManager.DataEnumTypeConfig.GuideTextFrameType.Battle] = {
    WidgetName = "UMG_GuideUI_Toast_GuideBar",
    SlotName = "Slot_ToastBar"
  }
}
SMC_Common_GuideUI.AudioIDs = {
  14039,
  14269,
  14270
}
SMC_Common_GuideUI.ViewModelVariableTable = {}
SMC_Common_GuideUI.ViewModelVariableTable.ToastText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideUI.ViewModelVariableTable.ToastPercent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_GuideUI.ViewModelVariableTable.HighlightDescText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideUI.ViewModelVariableTable.HighlightPercent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_GuideUI.ViewModelVariableTable.HighlightSkipText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideUI.ViewModelVariableTable.ShortcutTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideUI.ViewModelVariableTable.ShortcutContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideUI.ViewModelVariableTable.ShortcutButtonText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideUI.ViewModelVariableTable.ImageTextTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideUI.ViewModelVariableTable.ImageTextContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideUI.ViewModelVariableTable.ImageTextButtonText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_GuideUI.ViewModelVariableTable.ShortcutPercent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_GuideUI.ViewModelVariableTable.ToastFinishImageVis = {
  Value = 2,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideUI.ViewModelVariableTable.HighLightFinishImageVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideUI.ViewModelVariableTable.HighlightSkipVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideUI.ViewModelVariableTable.ToastProgressBarVis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideUI.ViewModelVariableTable.HighlightArrowTopVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideUI.ViewModelVariableTable.HighlightArrowBottomVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideUI.ViewModelVariableTable.HighlightArrowLeftVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideUI.ViewModelVariableTable.HighlightArrowRightVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideUI.ViewModelVariableTable.HighlightProgressBarVis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideUI.ViewModelVariableTable.ShortcutSkipTextVis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_GuideUI.ViewModelVariableTable.GuideText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_GuideUI

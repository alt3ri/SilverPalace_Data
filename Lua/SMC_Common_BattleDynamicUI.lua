local SMC_Common_BattleDynamicUI = {}
SMC_Common_BattleDynamicUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Common_QTEMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QTE/QTE/UMG_Common_QTEMain.UMG_Common_QTEMain_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BattleDynamicUI/QTE/Controller/c_UMG_Common_QTEMain"
  },
  {
    WidgetName = "UMG_BattleDynamicUI_PopupConfirm",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BattleDynamicUI/UMG_BattleDynamicUI_PopupConfirm.UMG_BattleDynamicUI_PopupConfirm_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BattleDynamicUI/Popup/Controller/c_UMG_BattleDynamicUI_PopupConfirm",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_BattleDynamicUI_PopupDifficultySelect",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BattleDynamicUI/UMG_BattleDynamicUI_PopupDifficultySelect.UMG_BattleDynamicUI_PopupDifficultySelect_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BattleDynamicUI/Popup/Controller/c_UMG_BattleDynamicUI_PopupDifficultySelect",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_FoolProof_Pop",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BattleDynamicUI/UMG_FoolProof_Pop.UMG_FoolProof_Pop_C",
    ZOrder = 10,
    LuaFile = "Module/CommonSubModule/SubModule_BattleDynamicUI/Controller/c_UMG_FoolProof_Pop"
  },
  {
    WidgetName = "UMG_HardLockMark",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerInScene,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUI/UMG_HardLockMark.UMG_HardLockMark_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_BattleDynamicUI/LockWidget/Controller/c_UMG_LockWidget"
  },
  {
    WidgetName = "UMG_ExecutionMark",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerInScene,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUI/UMG_ExecutionMark.UMG_ExecutionMark_C",
    ZOrder = 3,
    LuaFile = "Module/CommonSubModule/SubModule_BattleDynamicUI/LockWidget/Controller/c_UMG_ExecutionMark"
  },
  {
    WidgetName = "UMG_BattleDynamicUI_NumberPop",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerInScene,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BattleDynamicUI/UMG_BattleDynamicUI_NumberPop.UMG_BattleDynamicUI_NumberPop_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_BattleDynamicUI/NumberPop/Controller/c_UMG_BattleDynamicUI_NumberPop"
  }
}
SMC_Common_BattleDynamicUI.WidgetPanelList_Dynamic = {
  WidgetName = "UMG_Common_QTE_Group",
  WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
  WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QTE/QTE/UMG_Common_QTE_Group.UMG_Common_QTE_Group_C",
  ZOrder = 0,
  LuaFile = "Module/CommonSubModule/SubModule_BattleDynamicUI/QTE/Controller/c_UMG_Common_QTE_Group",
  SystemName = "DynamicUILoader"
}
SMC_Common_BattleDynamicUI.ExecutionMarkWidgetInfo = {
  WidgetName = "UMG_ExecutionMark",
  WindowLayer = UE.ESPGameUIWindowLayer.LayerInScene,
  WidgetPath = "/Game/UI/Common/UIBP_P/CommonUI/UMG_ExecutionMark.UMG_ExecutionMark_C",
  ZOrder = 3,
  LuaFile = "Module/CommonSubModule/SubModule_BattleDynamicUI/LockWidget/Controller/c_UMG_ExecutionMark"
}
SMC_Common_BattleDynamicUI.ChildPos = {
  [1] = "Slot_QTE_L",
  [2] = "Slot_QTE_R",
  [3] = "Slot_QTE_Gamepad_L",
  [4] = "Slot_QTE_Gamepad_C",
  [5] = "Slot_QTE_Gamepad_R"
}
SMC_Common_BattleDynamicUI.DirectionType = {
  [_SP.DataManager.DataEnumTypeConfig.DirectionType.Up] = 270,
  [_SP.DataManager.DataEnumTypeConfig.DirectionType.Down] = 90,
  [_SP.DataManager.DataEnumTypeConfig.DirectionType.Left] = 180,
  [_SP.DataManager.DataEnumTypeConfig.DirectionType.Right] = 0
}
SMC_Common_BattleDynamicUI.GamepadDirectionType = {
  [_SP.DataManager.DataEnumTypeConfig.DirectionType.Up] = 90,
  [_SP.DataManager.DataEnumTypeConfig.DirectionType.Down] = 270,
  [_SP.DataManager.DataEnumTypeConfig.DirectionType.Left] = 0,
  [_SP.DataManager.DataEnumTypeConfig.DirectionType.Right] = 180
}
SMC_Common_BattleDynamicUI.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = false}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = false}
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = true},
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {NumberPopMaxActiveEntries = 2048, NumberPopMaterialLayers = false}
  }
}
SMC_Common_BattleDynamicUI.FoolProof_PopType = {Block = 0, Dodge = 1}
SMC_Common_BattleDynamicUI.FoolProof_PopData = {
  [SMC_Common_BattleDynamicUI.FoolProof_PopType.Block] = {
    ImgTextID = 1000012180,
    PopTextID = 1000012181,
    HandleImgTextID = "<RickTextImage_Input Key=\"StrafeSkill\"/>"
  },
  [SMC_Common_BattleDynamicUI.FoolProof_PopType.Dodge] = {
    ImgTextID = 1000012178,
    PopTextID = 1000012179,
    HandleImgTextID = "<RickTextImage_Input Key=\"Dodge\"/>"
  }
}
return SMC_Common_BattleDynamicUI

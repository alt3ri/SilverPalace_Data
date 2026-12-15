local SMC_BW_CaseUI = {}
SMC_BW_CaseUI.WidgetPanelList = {
  {
    WidgetName = "UMG_ClueBoardMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/UMG_ClueBoard_Main.UMG_ClueBoard_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_ClueBoardMain",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ClueBoard,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Menu",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RT",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Look",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  },
  {
    WidgetName = "UMG_View_Case_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/UMG_View_Case_Main.UMG_View_Case_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_View_Case_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_X",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_ClueDragMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/UMG_Clue_Drag_Main.UMG_Clue_Drag_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_ClueDragMain",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CaseMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/UMG_Case_Main.UMG_Case_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_CaseMain",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CaseBoard,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RB",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Switch_Case_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/UMG_Switch_Case_Main.UMG_Switch_Case_Main_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_Switch_Case_Main"
  }
}
SMC_BW_CaseUI.DetailsType = {
  Clue = 1,
  Conclusion = 2,
  Story = 3
}
SMC_BW_CaseUI.DetailsTypeToPanelData = {
  [SMC_BW_CaseUI.DetailsType.Clue] = {
    WidgetName = "UMG_ClueDetails",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/UMG_Clue_Popup.UMG_Clue_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_ClueDetails"
  },
  [SMC_BW_CaseUI.DetailsType.Conclusion] = {
    WidgetName = "UMG_ConclusionDetails",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/UMG_Clue_Popup.UMG_Clue_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_ConclusionDetails"
  },
  [SMC_BW_CaseUI.DetailsType.Story] = {
    WidgetName = "UMG_StoryDetails",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/UMG_Stage_Popup.UMG_Stage_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_CaseUI/Controller/c_UMG_StoryDetails",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_BW_CaseUI.ClueBoardWidget = {}
SMC_BW_CaseUI.ClueBoardWidget[_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Clue] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_Widget/UMG_ClueBoard_Clue.UMG_ClueBoard_Clue_C"
SMC_BW_CaseUI.ClueBoardWidget[_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Conclusion] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_Widget/UMG_ClueBoard_Conclusion.UMG_ClueBoard_Conclusion_C"
SMC_BW_CaseUI.ClueBoardWidget[_SP.DataManager.DataEnumTypeConfig.BoardNodeType.Board] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_Widget/UMG_ClueBoard_MainStage.UMG_ClueBoard_MainStage_C"
SMC_BW_CaseUI.ClueBoardWidget[_SP.DataManager.DataEnumTypeConfig.BoardNodeType.AddButton] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_Widget/UMG_ClueBoard_AddButton.UMG_ClueBoard_AddButton_C"
SMC_BW_CaseUI.ClueBoardWidget[_SP.DataManager.DataEnumTypeConfig.BoardNodeType.SavePoint] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_Widget/UMG_ClueBoardNew_SavePoint.UMG_ClueBoardNew_SavePoint_C"
SMC_BW_CaseUI.ZoomMgrPath = "Module/MainModule_BigWorld/SM_BW_CaseUI/ModuleSystem/lt_BW_CUI_ZoomMgr"
SMC_BW_CaseUI.CaseBoardWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/ClueBoard_Panel/%s.%s_C"
SMC_BW_CaseUI.LineWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/ClueBoard_Panel/UMG_CaseBoard__Line.UMG_CaseBoard__Line_C"
SMC_BW_CaseUI.CaseListLinePath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoard/ClueBoard_Panel/UMG_CaseList_Line.UMG_CaseList_Line_C"
SMC_BW_CaseUI.LineActionPath = "Module/MainModule_BigWorld/SM_BW_CaseUI/ModuleSystem/UIStep/lt_BW_CUI_LineAction"
SMC_BW_CaseUI.AnimationActionPath = "Module/MainModule_BigWorld/SM_BW_CaseUI/ModuleSystem/UIStep/lt_BW_CUI_AnimationAction"
SMC_BW_CaseUI.CameraMoveActionPath = "Module/MainModule_BigWorld/SM_BW_CaseUI/ModuleSystem/UIStep/lt_BW_CUI_CameraMoveAction"
SMC_BW_CaseUI.StateType = {
  Start = 1,
  UIOp = 2,
  UIAnim = 3,
  DragClue = 4,
  Drama = 5,
  FirstOpen = 6
}
SMC_BW_CaseUI.eNodeDirection = {Pre = 1, Post = 2}
SMC_BW_CaseUI.GamepadZoomState = {
  None = 1,
  LT = 2,
  RT = 3
}
SMC_BW_CaseUI.ClueCardImagePath = "/Game/UI/Common/Atlas/Icon/CluePanel/Clue_Base/icon_cluepanel_clue_base_%d.icon_cluepanel_clue_base_%d"
SMC_BW_CaseUI.ClueBoardImagePath = "/Game/UI/Common/Atlas/Icon/CluePanel/Clue/icon_cluepanel_clue_%d.icon_cluepanel_clue_%d"
SMC_BW_CaseUI.ClueDetailImagePath = "/Game/UI/Common/Atlas/Icon/CluePanel/Clue_B/icon_cluepanel_clue_b_%d_0.icon_cluepanel_clue_b_%d_0"
SMC_BW_CaseUI.ConclusionDetailImagePath = "/Game/UI/Common/Atlas/Icon/CluePanel/Clue_B/icon_cluepanel_clue_b_%d_0.icon_cluepanel_clue_b_%d_0"
SMC_BW_CaseUI.ConclusionBoardImagePath = "/Game/UI/Common/Atlas/Icon/CluePanel/Conclusion/icon_cluepanel_conclusion_%d.icon_cluepanel_conclusion_%d"
SMC_BW_CaseUI.State_Video_CaseVideo = 30307
SMC_BW_CaseUI.BoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
SMC_BW_CaseUI.BoardVerticalAlignment = _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment
SMC_BW_CaseUI.ViewModelVariableTable = {}
SMC_BW_CaseUI.ViewModelVariableTable.Zoom = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_CaseUI.ViewModelVariableTable.Zoom_0 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_CaseUI.ViewModelVariableTable.SidebarVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.CaseListVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.CaseName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.ClueName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.DetailName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.DetailDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.DragTestVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.LowLayerVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_0 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.StoryVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.TouchVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.SidebarButtonVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.ClueEmptyStateVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.ChapterNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.ChapterName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.CaseType = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_CaseUI.ViewModelVariableTable.ChapterTypeName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.SubVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.CaseDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.PerformDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.AddBtnName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.Panel_Stage_Visibilty = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.Panel_Stage_Visibilty1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.CluePanelState = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_CaseUI.ViewModelVariableTable.SwichCaseBtnVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.ClueListPanelState = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_CaseUI.ViewModelVariableTable.ClueBtnVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_4 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_5 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_6 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_7 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_8 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_9 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.Stage_PopUp_Swticher_Index = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_CaseUI.ViewModelVariableTable.StaticText_10 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_CaseUI.ViewModelVariableTable.MaskVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_BW_CaseUI

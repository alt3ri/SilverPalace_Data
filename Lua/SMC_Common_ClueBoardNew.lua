local SMC_Common_ClueBoardNew = {}
SMC_Common_ClueBoardNew.DetailsType = {
  Clue = 1,
  Conclusion = 2,
  Story = 3,
  Ending = 4
}
SMC_Common_ClueBoardNew.LineWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/CaseBoardNew_MainPanel/UMG_CaseBoardNew_Line.UMG_CaseBoardNew_Line_C"
SMC_Common_ClueBoardNew.StateType = {
  Start = 1,
  UIOp = 2,
  UIAnim = 3,
  DragClue = 4,
  Drama = 5,
  FirstOpen = 6,
  TruthReview = 7,
  SwitchCase = 8,
  Sidebar = 9
}
SMC_Common_ClueBoardNew.FSMClassPath = "Module/CommonSubModule/SubModule_ClueBoardNew/ModuleSystem/FSM/lt_CSM_CBN_FSM"
SMC_Common_ClueBoardNew.eNodeDirection = {Pre = 1, Post = 2}
SMC_Common_ClueBoardNew.GamepadZoomState = {
  None = 1,
  LT = 2,
  RT = 3
}
SMC_Common_ClueBoardNew.BoardNodeType = _SP.DataManager.DataEnumTypeConfig.BoardNodeType
SMC_Common_ClueBoardNew.BoardVerticalAlignment = _SP.DataManager.DataEnumTypeConfig.BoardVerticalAlignment
SMC_Common_ClueBoardNew.ClueBoardConnectionConfigIndex = _SP.DataManager.DataEnumTypeConfig.BoardNodeType.Line - 1
SMC_Common_ClueBoardNew.State_Video_CaseVideo = 30307
SMC_Common_ClueBoardNew.State_Video_CaseVideoExit = 30310
SMC_Common_ClueBoardNew.ClueBoardImagePath = "/Game/UI/Common/Atlas/Icon/CluePanel/Clue/icon_cluepanel_clue_%d.icon_cluepanel_clue_%d"
SMC_Common_ClueBoardNew.ClueDetailImagePath = "/Game/UI/Common/Atlas/Icon/CluePanel/Clue_B/icon_cluepanel_clue_b_%d_0.icon_cluepanel_clue_b_%d_0"
SMC_Common_ClueBoardNew.ConclusionDetailImagePath = "/Game/UI/Common/Atlas/Icon/CluePanel/Clue_B/icon_cluepanel_clue_b_%d_0.icon_cluepanel_clue_b_%d_0"
SMC_Common_ClueBoardNew.ConclusionBoardImagePath = "/Game/UI/Common/Atlas/Icon/CluePanel/Conclusion/icon_cluepanel_conclusion_%d.icon_cluepanel_conclusion_%d"
SMC_Common_ClueBoardNew.SwitchCaseSlotTag = "CaseSwitch_Cell"
SMC_Common_ClueBoardNew.WidgetPanelList = {
  {
    WidgetName = "UMG_ClueBoardNew_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_MainPanel/UMG_ClueBoardNew_Panel.UMG_ClueBoardNew_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_ClueBoardNew_Panel",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ClueBoard,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Interval,
        IntervalTime = 0.4
      },
      {
        LogicKey = "LK_Gamepad_Menu",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_CaseBoardNew_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/CaseBoardNew_MainPanel/UMG_CaseBoardNew_Main.UMG_CaseBoardNew_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_CaseBoardNew_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CaseBoard,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_ClueBoardNew_DetailPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_DetailPanel/UMG_ClueBoardNew_DetailPanel.UMG_ClueBoardNew_DetailPanel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_ClueBoardNew_DetailPanel"
  },
  {
    WidgetName = "UMG_ClueBoardNew_ClueBase",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_ClueBase/UMG_ClueBoardNew_ClueBase.UMG_ClueBoardNew_ClueBase_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_ClueBoardNew_ClueBase",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_ClueBoardNew_CaseVideo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_CaseVideoPanel/UMG_ClueBoardNew_CaseVideo.UMG_ClueBoardNew_CaseVideo_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_ClueBoardNew_CaseVideo"
  },
  {
    WidgetName = "UMG_ClueBoardNew_SwitchCase",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_SwitchCase/UMG_ClueBoardNew_SwitchCase.UMG_ClueBoardNew_SwitchCase_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_ClueBoardNew_SwitchCase",
    bShowHomeButton = false
  },
  {
    WidgetName = "UMG_ClueBoardNew_Dynamic",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/CaseBoardNew_MainPanel/UMG_CaseBoard_New_Empty.UMG_CaseBoard_New_Empty_C",
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_ClueBoardNew_Dynamic"
  },
  {
    WidgetName = "UMG_ClueBoardNew_Review",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_ReviewPanel/UMG_ClueBoardNew_Review.UMG_ClueBoardNew_Review_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_ClueBoardNew_Review",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_ClueBoardNew_RewardPopup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_RewardPopup/UMG_ClueBoardNew_RewardPopup.UMG_ClueBoardNew_RewardPopup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_ClueBoardNew_RewardPopup",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_ClueBoardNew_Entrance",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_MainPanel/UMG_ClueBoardNew_Entrance.UMG_ClueBoardNew_Entrance_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_ClueBoardNew_Entrance"
  },
  {
    WidgetName = "UMG_ClueBoardNew_RollBackShow",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ClueBoardNew/ClueBoardNew_MainPanel/UMG_ClueBoardNew_RollBackShow.UMG_ClueBoardNew_RollBackShow_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_Common_UMGPathWidget"
  }
}
return SMC_Common_ClueBoardNew

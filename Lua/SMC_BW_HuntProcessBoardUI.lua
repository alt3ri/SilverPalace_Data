local SMC_BW_HuntProcessBoardUI = {}
SMC_BW_HuntProcessBoardUI.DetectiveNotebookLayoutConstants = {
  MaxColumnCount = 3,
  MaxEventSlotsPerColumn = 5,
  ProgressRibbonStageDrivenMinSlots = 2,
  ProgressRibbonStageDrivenMaxSlots = 4,
  OccupiedSlotKeyStride = 100,
  DisplayShowColumnMinStage = {
    1,
    2,
    3
  },
  ProgressRibbonEntryReward = 0,
  ProgressRibbonEntryTruth = 1,
  ProgressRibbonEntryNormal = 2,
  PipelineMergeTailStageCount = 2
}
SMC_BW_HuntProcessBoardUI.DetectiveNotebookNodeDisplayState = {
  Lock = 1,
  Collected = 2,
  Get = 3
}
SMC_BW_HuntProcessBoardUI.HuntNotebookPageState = {Unclaimed = 1, Claimed = 2}
SMC_BW_HuntProcessBoardUI.HuntNotebookPhaseState = {
  NotReached = 1,
  Completable = 2,
  Completed = 3
}
SMC_BW_HuntProcessBoardUI.NotebookPresentationBlockFocusList = {
  {
    SubModuleName = "HuntDetailUI"
  }
}
SMC_BW_HuntProcessBoardUI.DetectiveNotebookUiConstants = {
  Text_SystemTitle = 1831100013,
  Text_EmptyPlaceholder = 1831100022,
  Text_InfoButton = 1831100021,
  Text_TrackConclusion = 1831100015,
  Text_TruthNode = 1831100042,
  Text_ProgressPrefix = 1831100041,
  HelpSystemJumpId = 10613
}
SMC_BW_HuntProcessBoardUI.WidgetPanelList = {
  {
    WidgetName = "UMG_HuntFlowUI_DetectiveNotebookNew",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_HuntFlowUI/UMG_HuntFlowUI_DetectiveNotebookNew.UMG_HuntFlowUI_DetectiveNotebookNew_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/c_UMG_HuntProcessBoardUI_DetectiveNotebookNew",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HuntProcessBoardUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_HuntFlowUI_Right_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_HuntFlowUI/UMG_HuntFlowUI_Right_Panel_V2.UMG_HuntFlowUI_Right_Panel_V2_C",
    ZOrder = 1,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/Controller/c_UMG_HuntFlowUI_Right_Panel",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
return SMC_BW_HuntProcessBoardUI

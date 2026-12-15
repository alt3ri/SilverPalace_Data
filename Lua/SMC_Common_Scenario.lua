local SMC_Common_Scenario = {}
SMC_Common_Scenario.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      ShowRadius = 2000,
      HideRadius = 3000,
      CreateRadius = 4000,
      DestroyRadius = 5000,
      BMaxPreparedNum = 3,
      CMaxPreparedNum = 4,
      FMaxPreparedNum = 4,
      DPlayerPoolNum = 50,
      DPlayerPlotActorCreateMaxNum = 50
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      ShowRadius = 3000,
      HideRadius = 4000,
      CreateRadius = 5000,
      DestroyRadius = 6000,
      BMaxPreparedNum = 4,
      CMaxPreparedNum = 5,
      FMaxPreparedNum = 5,
      DPlayerPoolNum = 60,
      DPlayerPlotActorCreateMaxNum = 60
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      ShowRadius = 4500,
      HideRadius = 5500,
      CreateRadius = 6500,
      DestroyRadius = 7500,
      BMaxPreparedNum = 5,
      CMaxPreparedNum = 6,
      FMaxPreparedNum = 6,
      DPlayerPoolNum = 70,
      DPlayerPlotActorCreateMaxNum = 70
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      ShowRadius = 6000,
      HideRadius = 7000,
      CreateRadius = 8000,
      DestroyRadius = 9000,
      BMaxPreparedNum = 6,
      CMaxPreparedNum = 7,
      FMaxPreparedNum = 7,
      DPlayerPoolNum = 80,
      DPlayerPlotActorCreateMaxNum = 80
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      ShowRadius = 7000,
      HideRadius = 8000,
      CreateRadius = 9000,
      DestroyRadius = 10000,
      BMaxPreparedNum = 7,
      CMaxPreparedNum = 8,
      FMaxPreparedNum = 8,
      DPlayerPoolNum = 90,
      DPlayerPlotActorCreateMaxNum = 90
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      ShowRadius = 800,
      HideRadius = 1600,
      CreateRadius = 2000,
      DestroyRadius = 3000,
      BMaxPreparedNum = 2,
      CMaxPreparedNum = 3,
      FMaxPreparedNum = 3,
      DPlayerPoolNum = 10,
      DPlayerPlotActorCreateMaxNum = 10
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      ShowRadius = 1500,
      HideRadius = 2500,
      CreateRadius = 3000,
      DestroyRadius = 4000,
      BMaxPreparedNum = 3,
      CMaxPreparedNum = 4,
      FMaxPreparedNum = 4,
      DPlayerPoolNum = 20,
      DPlayerPlotActorCreateMaxNum = 20
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      ShowRadius = 3000,
      HideRadius = 4000,
      CreateRadius = 5000,
      DestroyRadius = 6000,
      BMaxPreparedNum = 4,
      CMaxPreparedNum = 5,
      FMaxPreparedNum = 5,
      DPlayerPoolNum = 30,
      DPlayerPlotActorCreateMaxNum = 30
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      ShowRadius = 4000,
      HideRadius = 5000,
      CreateRadius = 6000,
      DestroyRadius = 7000,
      BMaxPreparedNum = 5,
      CMaxPreparedNum = 6,
      FMaxPreparedNum = 6,
      DPlayerPoolNum = 40,
      DPlayerPlotActorCreateMaxNum = 40
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      ShowRadius = 5000,
      HideRadius = 6000,
      CreateRadius = 7000,
      DestroyRadius = 8000,
      BMaxPreparedNum = 6,
      CMaxPreparedNum = 7,
      FMaxPreparedNum = 7,
      DPlayerPoolNum = 50,
      DPlayerPlotActorCreateMaxNum = 50
    }
  },
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = {
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Lowest] = {
      ShowRadius = 4000,
      HideRadius = 5000,
      CreateRadius = 6000,
      DestroyRadius = 7000,
      BMaxPreparedNum = 5,
      CMaxPreparedNum = 5,
      FMaxPreparedNum = 5,
      DPlayerPoolNum = 60,
      DPlayerPlotActorCreateMaxNum = 60
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Low] = {
      ShowRadius = 5000,
      HideRadius = 6000,
      CreateRadius = 7000,
      DestroyRadius = 8000,
      BMaxPreparedNum = 6,
      CMaxPreparedNum = 6,
      FMaxPreparedNum = 6,
      DPlayerPoolNum = 70,
      DPlayerPlotActorCreateMaxNum = 70
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Middle] = {
      ShowRadius = 6000,
      HideRadius = 7000,
      CreateRadius = 8000,
      DestroyRadius = 9000,
      BMaxPreparedNum = 7,
      CMaxPreparedNum = 7,
      FMaxPreparedNum = 7,
      DPlayerPoolNum = 80,
      DPlayerPlotActorCreateMaxNum = 80
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.High] = {
      ShowRadius = 7000,
      HideRadius = 8000,
      CreateRadius = 9000,
      DestroyRadius = 10000,
      BMaxPreparedNum = 8,
      CMaxPreparedNum = 8,
      FMaxPreparedNum = 8,
      DPlayerPoolNum = 90,
      DPlayerPlotActorCreateMaxNum = 90
    },
    [_SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel.Highest] = {
      ShowRadius = 8000,
      HideRadius = 9000,
      CreateRadius = 10000,
      DestroyRadius = 11000,
      BMaxPreparedNum = 9,
      CMaxPreparedNum = 9,
      FMaxPreparedNum = 9,
      DPlayerPoolNum = 100,
      DPlayerPlotActorCreateMaxNum = 100
    }
  }
}
SMC_Common_Scenario.WidgetPanelList = {
  {
    WidgetName = "UMG_Scenario_Dialogue",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_Dialogue.UMG_Scenario_Dialogue_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_Dialogue",
    bAsyncLoad = false,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_Menu",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RightAxis",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_F",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_L",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Communicate",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Communicate.UMG_Communicate_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Communicate",
    bAsyncLoad = false,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Scenario_DialogueB",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_DialogueB.UMG_Scenario_DialogueB_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_DialogueB",
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_RS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RightAxis",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Look",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  },
  {
    WidgetName = "UMG_Scenario_DialogueB_BlackBorder",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_DialogueB_BlackBorder.UMG_Scenario_DialogueB_BlackBorder_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_DialogueB_BlackBorder",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Scenario_DialogueF1_2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_DialogueF1_2.UMG_Scenario_DialogueF1_2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_DialogueF1_2",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Scenario_DialogueF1",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_DialogueF1.UMG_Scenario_DialogueF1_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_DialogueF1",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Scenario_Story",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_Story.UMG_Scenario_Story_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_Story",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Scenario_Story_2",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_Story_2.UMG_Scenario_Story_2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_Story",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Scenario_Story_3",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_Story_3.UMG_Scenario_Story_3_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/DynamicController/c_UMG_Scenario_MultiText",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Scenario_Summary",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_Description.UMG_Scenario_Description_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_Summary",
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_RightAxis",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Key_F",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  },
  {
    WidgetName = "UMG_Scenario_InteractingObjectList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_InteractingObjectList.UMG_Scenario_InteractingObjectList_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_InteractingObjectList",
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Key_W",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_S",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LeftAxis",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Gamepad_RightAxis",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      },
      {
        LogicKey = "LK_Key_MouseWheel"
      },
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Scenario_DialogueB_FadeOut",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/UMG_Scenario_DialogueB_FadeOut.UMG_Scenario_DialogueB_FadeOut_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_DialogueB_FadeOut"
  },
  {
    WidgetName = "UMG_Scenario_Review_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/Scenario_Review/UMG_Scenario_Review_Main.UMG_Scenario_Review_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_Review_Main",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Key_F",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Space",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_W",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_S",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_MouseWheel",
        bCutOffInput = true
      }
    }
  }
}
SMC_Common_Scenario.DynamicWidgetList = {
  {
    ControllerName = "UMG_Scenario_Review_Item",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Scenario/Scenario_Review/Item/UMG_Scenario_Review_Item.UMG_Scenario_Review_Item_C",
    LuaFile = "Module/CommonSubModule/SubModule_Scenario/Controller/c_UMG_Scenario_Review_Item"
  }
}
SMC_Common_Scenario.Summary_CancelDescId = 1000012152
SMC_Common_Scenario.Summary_ConfirmDescId = 1000012153
SMC_Common_Scenario.Player_SkipTitleId = 1000012135
SMC_Common_Scenario.ViewModelVariableTable = {}
SMC_Common_Scenario.ViewModelVariableTable.DialogueContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.SpeakerName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.HandleVisiable = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Scenario.ViewModelVariableTable.CommContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.CommSpeaker = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.CommSpeakerVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Scenario.ViewModelVariableTable.CommSpeakerOpac = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_Scenario.ViewModelVariableTable.CommHadeVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Scenario.ViewModelVariableTable.NextLineSwitcherIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_Scenario.ViewModelVariableTable.F1DialogueContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.SkipButtonVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Scenario.ViewModelVariableTable.AutoOpacity = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_Scenario.ViewModelVariableTable.NotAutoOpacity = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_Scenario.ViewModelVariableTable.TextViewVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Scenario.ViewModelVariableTable.ChapterTitleNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.ChapterTitleName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.Customize_Txt1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.Customize_Txt2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.Customize_Txt3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.Customize_Txt4 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.Customize_OptTxt1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.Customize_OptTxt2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.Customize_OptTxt3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.Customize_SRTxt_PlatformKey = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.DialogueContentSizeSupport = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.SpeakerNameSizeSupport = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.TextSummaryTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.TextSummaryContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.TextSummaryButtonContinue = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.TextSummaryButtonSkip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.ViewModelVariableTable.Customize_OptTxt4 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Scenario.EQTEType = {Normal = 0, DirectSlider = 1}
SMC_Common_Scenario.EQTEDirectSlider = {
  None = 0,
  Up = 1,
  Down = 2,
  Left = 3,
  Right = 4
}
SMC_Common_Scenario.QTEInfo = {
  F = {
    QTESliderDirect = SMC_Common_Scenario.EQTEDirectSlider.None,
    QTEType = SMC_Common_Scenario.EQTEType.Normal,
    InputKeyIcon_PC = "<img id=\"F\"/>",
    InputKeyIcon_Gamepad = 1000001001,
    InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_F
  },
  W = {
    QTESliderDirect = SMC_Common_Scenario.EQTEDirectSlider.Up,
    QTESliderUIAngle = 90,
    QTEType = SMC_Common_Scenario.EQTEType.DirectSlider,
    InputKeyIcon_PC = "<img id=\"W\"/>",
    InputKeyIcon_Gamepad = 1000001014,
    InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_W
  },
  S = {
    QTESliderDirect = SMC_Common_Scenario.EQTEDirectSlider.Down,
    QTESliderUIAngle = 270,
    QTEType = SMC_Common_Scenario.EQTEType.DirectSlider,
    InputKeyIcon_PC = "<img id=\"S\"/>",
    InputKeyIcon_Gamepad = 1000001015,
    InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_S
  },
  A = {
    QTESliderDirect = SMC_Common_Scenario.EQTEDirectSlider.Left,
    QTESliderUIAngle = 0,
    QTEType = SMC_Common_Scenario.EQTEType.DirectSlider,
    InputKeyIcon_PC = "<img id=\"A\"/>",
    InputKeyIcon_Gamepad = 1000001017,
    InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_A
  },
  D = {
    QTESliderDirect = SMC_Common_Scenario.EQTEDirectSlider.Right,
    QTESliderUIAngle = 180,
    QTEType = SMC_Common_Scenario.EQTEType.DirectSlider,
    InputKeyIcon_PC = "<img id=\"D\"/>",
    InputKeyIcon_Gamepad = 1000001016,
    InputLogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_D
  }
}
SMC_Common_Scenario.Defualt_QTE_Gesture_Finger_Img = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/QTE/UMG_QTE_Gesture_Finger.UMG_QTE_Gesture_Finger"
SMC_Common_Scenario.ScenarioShowAspect = 2.3703703703703702
SMC_Common_Scenario.ScenarioSafeAspect = 1.7777777777777777
SMC_Common_Scenario.LocID = {
  TitleText_GiftGiving = 1951000001,
  BtnText_ClearChoose = 1951000023,
  BtnText_GiftGiving = 1951000024,
  ViewText_MaxLevel = 1951000011,
  ViewText_Upperlimit = 1951000012,
  ViewText_UpperlimitHint = 1951000013,
  ViewText_RewardHint = 1951000025,
  ViewText_GiftGivingCountNotEnough = 1951000026,
  ViewText_NeedFinishTaskLimit = 1951000108,
  ViewText_MaxLevelLimit = 1951000109,
  ViewText_MessageTitle = 1951000027,
  ViewText_MessageContent = 1951000028,
  ViewText_NPCGoodMood = 1951000031,
  ViewText_NPCCanReceive = 1951000032,
  ViewText_PlayerCanGiving = 1951000033,
  ViewText_NPCCanExtraReceive = 1951000034,
  ViewText_AffinityLevel = 1951000014,
  InfoText_GiftGiving = 1951000044,
  InfoText_ChangeNPC = 1951000045,
  InfoText_Leave = 1951000046
}
SMC_Common_Scenario.TextColor = _SP.UIUtil.HexToFLinearColor("#0A0B0CFF")
return SMC_Common_Scenario

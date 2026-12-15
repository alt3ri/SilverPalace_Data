local SMC_Common_BottomPopup = {}
SMC_Common_BottomPopup.bBindingDebug = true
SMC_Common_BottomPopup.WidgetPanelList = {
  {
    WidgetName = "UMG_BottomPopupPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BottomPopup/UMG_BottomPopupPanel.UMG_BottomPopupPanel_C",
    ZOrder = 100,
    LuaFile = "Module/CommonSubModule/SubModule_BottomPopup/Controller/c_UMG_BottomPopupPanel"
  }
}
SMC_Common_BottomPopup.BottomPopupType = {
  Guide = 1,
  POIExit = 2,
  Achievement = 3,
  MapBoundary = 4,
  HorseRaceOutOfTrack = 5,
  GetHuntTask = 6,
  Duct = 7,
  RegionProgressReward = 8,
  SystemUnlock = 9
}
SMC_Common_BottomPopup.BottomPopupUIInfoTable = {
  [SMC_Common_BottomPopup.BottomPopupType.Guide] = {
    WidgetName = "UMG_GuideUI_ShortCutTips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BottomPopup/UMG_GuideUI_ShortCutTips.UMG_GuideUI_ShortCutTips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BottomPopup/Controller/c_UMG_GuideUI_ShortCutTips",
    InputBindingList = {
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  },
  [SMC_Common_BottomPopup.BottomPopupType.POIExit] = {
    WidgetName = "UMG_PuzzleUI_Tips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BottomPopup/UMG_PuzzleUI_Tips.UMG_PuzzleUI_Tips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BottomPopup/Controller/c_UMG_PuzzleUI_Tips"
  },
  [SMC_Common_BottomPopup.BottomPopupType.Achievement] = {
    WidgetName = "UMG_Achievement_Name_Title",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BottomPopup/UMG_Achievement_Name_Title_V2.UMG_Achievement_Name_Title_V2_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BottomPopup/Controller/c_UMG_Achievement_Name_Title"
  },
  [SMC_Common_BottomPopup.BottomPopupType.MapBoundary] = {
    WidgetName = "UMG_PuzzleUI_Tips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BottomPopup/UMG_PuzzleUI_Tips.UMG_PuzzleUI_Tips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BottomPopup/Controller/c_UMG_MapBoundary_Tips"
  },
  [SMC_Common_BottomPopup.BottomPopupType.HorseRaceOutOfTrack] = {
    WidgetName = "UMG_PuzzleUI_Tips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BottomPopup/UMG_PuzzleUI_Tips.UMG_PuzzleUI_Tips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BottomPopup/Controller/c_UMG_HorseRaceOutOfTrack"
  },
  [SMC_Common_BottomPopup.BottomPopupType.GetHuntTask] = {
    WidgetName = "UMG_RegionalReward_Accepted",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BottomPopup/UMG_RegionalReward_Accepted.UMG_RegionalReward_Accepted_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BottomPopup/Controller/c_UMG_RegionalReward_Accepted",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_Menu",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      },
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      },
      {
        LogicKey = "LK_Key_M",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  [SMC_Common_BottomPopup.BottomPopupType.Duct] = {
    WidgetName = "UMG_Air_Duct_UnLock",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BottomPopup/UMG_Air_Duct_UnLock.UMG_Air_Duct_UnLock_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BottomPopup/Controller/c_UMG_Air_Duct_UnLock"
  },
  [SMC_Common_BottomPopup.BottomPopupType.RegionProgressReward] = {
    WidgetName = "UMG_Regional_Progress_Reward",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Regional_Progress/UMG_Regional_Progress_Reward.UMG_Regional_Progress_Reward_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BottomPopup/Controller/c_UMG_Regional_Progress_Reward"
  },
  [SMC_Common_BottomPopup.BottomPopupType.SystemUnlock] = {
    WidgetName = "UMG_Feature_Aativated",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BottomPopup/UMG_Feature_Aativated.UMG_Feature_Aativated_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BottomPopup/Controller/c_UMG_Feature_Aativated",
    InputBindingList = {
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  }
}
SMC_Common_BottomPopup.LoadTimeOutTime = 20
SMC_Common_BottomPopup.CreateTimeOutTime = 20
SMC_Common_BottomPopup.WidgetTimeOutTime = 20
SMC_Common_BottomPopup.InterruptLimitTime = 0.1
SMC_Common_BottomPopup.INDEX_RESET_THRESHOLD = 1.0E12
SMC_Common_BottomPopup.ITEM_GET_AUDIO_EVENT_ID = 14028
SMC_Common_BottomPopup.CLUE_GET_AUDIO_EVENT_ID = 14315
SMC_Common_BottomPopup.AudioIDs = {
  SMC_Common_BottomPopup.ITEM_GET_AUDIO_EVENT_ID,
  SMC_Common_BottomPopup.CLUE_GET_AUDIO_EVENT_ID
}
SMC_Common_BottomPopup.ViewModelVariableTable = {}
SMC_Common_BottomPopup.ViewModelVariableTable.ShortcutTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BottomPopup.ViewModelVariableTable.ShortcutContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BottomPopup.ViewModelVariableTable.ShortcutButtonText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_BottomPopup.ViewModelVariableTable.ShortcutPercent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_BottomPopup.ViewModelVariableTable.ShortcutSkipTextVis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_BottomPopup.ViewModelVariableTable.SPTextBlock_Tips_Text = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_Common_BottomPopup

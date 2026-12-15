local SMC_BW_BigMap = {}
SMC_BW_BigMap.UpdateDelayTime = 0.5
SMC_BW_BigMap.WidgetPanelList = {
  {
    WidgetName = "UMG_BigMap_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap.UMG_BigMap_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/c_UMG_BigMap_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMapPanel,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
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
        LogicKey = "LK_Key_M",
        TriggerType = UE.ESPUIInputTriggerType.Click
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
    WidgetName = "UMG_BigMap_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_Panel_New.UMG_BigMap_Panel_New_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/c_UMG_BigMap_Panel_New"
  },
  {
    WidgetName = "UMG_BigMap_Air_Duct_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Air_Duct/UMG_BigMap_Air_Duct_Panel.UMG_BigMap_Air_Duct_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/c_UMG_BigMap_Air_Duct_Panel",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_BigMap_Task_GamePad_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_Task_GamePad_List.UMG_BigMap_Task_GamePad_List_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/c_UMG_BigMap_Task_GamePad_List",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_BigMap_TaskList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_Task_List.UMG_BigMap_Task_List_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/c_UMG_BigMap_Task_List",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_RegionalExploration_BigMap_Tittle",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_RegionalExploration_BigMap_Tittle.UMG_RegionalExploration_BigMap_Tittle_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/c_UMG_RegionalExploration_BigMap_Tittle"
  }
}
SMC_BW_BigMap.TagWidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_SmallMap_2K/UMG_MiniMap_Icon.UMG_MiniMap_Icon_C"
SMC_BW_BigMap.RegionWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_Name.UMG_BigMap_Name_C"
SMC_BW_BigMap.SubRegionWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_Explore.UMG_BigMap_Explore_C"
SMC_BW_BigMap.MaskWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_BigMap_Mask.UMG_BigMap_Mask_C"
SMC_BW_BigMap.RangeWidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_Map_Range.UMG_Map_Range_C"
SMC_BW_BigMap.HouseInteriorButlerRewardIcon = "/Game/UI/Common/Atlas/Icon/Navigation_Hud/T_Navigation_Hud_Regional_Box.T_Navigation_Hud_Regional_Box"
SMC_BW_BigMap.TipsType2WidgetName = {
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.NPC] = "UMG_BigMap_NPC",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Task] = "UMG_BigMap_Task",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Boss] = "UMG_BigMap_Dungeon",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.House] = "UMG_BigMap_House",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Teleport] = "UMG_BigMap_Teleport",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.POITask] = "UMG_BigMap_RegionalEvents",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.ZombieWave] = "UMG_BigMap_Horde",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Shop] = "UMG_BigMap_Shop",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.HorseNpc] = "UMG_BigMap_HorseRace",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.UrbanMemory] = "UMG_BigMap_UrbanMemory",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Duct] = "UMG_BigMap_Duct",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Hunt] = "UMG_HuntFlowUI_Right_Panel",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.IntelGame] = "UMG_IntelligenceCenter_Game",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.CoreCollectionTrack] = "UMG_BigMap_CoreCollectionTrack",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.Abyss] = "UMG_BigMap_Abyss",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.GoTrack] = "UMG_BigMap_GoTrack",
  [_SP.DataManager.DataEnumTypeConfig.TagTipsType.WantedEntrance] = "UMG_BigMap_WantedPoster"
}
SMC_BW_BigMap.SideComponentType = {
  RegionEventTarget = 1,
  HordeInfo = 2,
  DungeonCost = 3,
  HorseRaceBestScore = 4,
  HorseRaceReward = 5,
  UrbanMemoryLockInfo = 6,
  IntelligenceCenterGameList = 7,
  HuntNodeDetail = 8,
  AbyssProgress = 9,
  ClusterNightmareUnLock = 10,
  HouseViewDetails = 11,
  InteriorBulterTips = 12,
  AirDuctUnLockCost = 13
}
SMC_BW_BigMap.SideComponentInfoMap = {
  [SMC_BW_BigMap.SideComponentType.RegionEventTarget] = {
    WidgetName = "UMG_BigMap_Popup_POI",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Popup_RegionalEvents.UMG_BigMap_Popup_RegionalEvents_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Popup_RegionalEvents",
    AttachSlot = "Overlay_TopInfo_1"
  },
  [SMC_BW_BigMap.SideComponentType.ClusterNightmareUnLock] = {
    WidgetName = "UMG_BigMap_Popup_ClusterNightmare_UnLock",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Popup_ClusterNightmare_UnLock.UMG_BigMap_Popup_ClusterNightmare_UnLock_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Popup_ClusterNightmare_UnLock",
    AttachSlot = "Overlay_MidInfo_1"
  },
  [SMC_BW_BigMap.SideComponentType.HordeInfo] = {
    WidgetName = "UMG_BigMap_Popup_Horde",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Popup_Horde.UMG_BigMap_Popup_Horde_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Popup_Horde",
    AttachSlot = "Overlay_BottomInfo_1",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_LS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  [SMC_BW_BigMap.SideComponentType.DungeonCost] = {
    WidgetName = "UMG_BigMap_Popup_DungeonCost",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Popup_Cost.UMG_BigMap_Popup_Cost_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Popup_DungeonCost",
    AttachSlot = "Overlay_BottomInfo_1"
  },
  [SMC_BW_BigMap.SideComponentType.HorseRaceBestScore] = {
    WidgetName = "UMG_HorseRace_RaceInfo_BestScore",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_HorseRaceUI_RaceInfo_Score.UMG_HorseRaceUI_RaceInfo_Score_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Popup_HorseRace_BestScore",
    AttachSlot = "Overlay_MidInfo_1"
  },
  [SMC_BW_BigMap.SideComponentType.HorseRaceReward] = {
    WidgetName = "UMG_HorseRace_RaceInfo_Reward",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_HorseRaceUI/UMG_HorseRaceUI_RaceInfo_Reward.UMG_HorseRaceUI_RaceInfo_Reward_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Popup_HorseRace_Reward",
    AttachSlot = "Overlay_BottomInfo_1"
  },
  [SMC_BW_BigMap.SideComponentType.UrbanMemoryLockInfo] = {
    WidgetName = "UMG_BigMap_Popup_UrbanMemory",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Popup_UrbanMemory.UMG_BigMap_Popup_UrbanMemory_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Popup_UrbanMemory",
    AttachSlot = "Overlay_MidInfo_1"
  },
  [SMC_BW_BigMap.SideComponentType.IntelligenceCenterGameList] = {
    WidgetName = "IntelligenceCenter_GameList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/UMG_Intelligence_Center_Map_Panel.UMG_Intelligence_Center_Map_Panel_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_IntelligenceCenter_GameList",
    AttachSlot = "Overlay_UpperLeft_Info"
  },
  [SMC_BW_BigMap.SideComponentType.HuntNodeDetail] = {
    WidgetName = "UMG_BigMap_Popup_HuntNodeDetail",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup_DetectiveNotebookSlot_V2.UMG_BigMap_Common_Popup_DetectiveNotebookSlot_V2_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Popup_HuntNodeDetail",
    AttachSlot = "Overlay_TopInfo_2"
  },
  [SMC_BW_BigMap.SideComponentType.AbyssProgress] = {
    WidgetName = "UMG_AbyssEntranceUI_CurrentProgress",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_AbyssEntranceUI_CurrentProgress.UMG_AbyssEntranceUI_CurrentProgress_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Popup_AbyssProgress",
    AttachSlot = "Overlay_TopInfo_1"
  },
  [SMC_BW_BigMap.SideComponentType.HouseViewDetails] = {
    WidgetName = "UMG_BigMap_ViewEstateDetail",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_ViewEstateDetail.UMG_BigMap_ViewEstateDetail_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_ViewEstateDetail",
    AttachSlot = "Overlay_MidInfo_2",
    AttachSlotHorizontalAlignment = UE.EHorizontalAlignment.HAlign_Fill
  },
  [SMC_BW_BigMap.SideComponentType.InteriorBulterTips] = {
    WidgetName = "UMG_BigMap_InteriorBulterTips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUserWidget/CommonUI/UMG_Common_Function_Tip.UMG_Common_Function_Tip_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_InteriorBulterTips",
    AttachSlot = "Overlay_BottomInfo_1",
    AttachSlotHorizontalAlignment = UE.EHorizontalAlignment.HAlign_Center
  },
  [SMC_BW_BigMap.SideComponentType.AirDuctUnLockCost] = {
    WidgetName = "UMG_BigMap_Popup_Air_Duct_UnLock",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Popup_Air_Duct_UnLock.UMG_BigMap_Popup_Air_Duct_UnLock_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Popup_Air_Duct_UnLock",
    AttachSlot = "Overlay_TopInfo_1"
  }
}
SMC_BW_BigMap.WidgetName2PanelData_Side = {
  UMG_BigMap_NPC = {
    WidgetName = "UMG_BigMap_NPC",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_NPC"
  },
  UMG_BigMap_Task = {
    WidgetName = "UMG_BigMap_Task",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Task"
  },
  UMG_BigMap_Dungeon = {
    WidgetName = "UMG_BigMap_Dungeon",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Dungeon",
    Components = {
      SMC_BW_BigMap.SideComponentType.DungeonCost
    }
  },
  UMG_BigMap_Horde = {
    WidgetName = "UMG_BigMap_Horde",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Horde",
    Components = {
      SMC_BW_BigMap.SideComponentType.HordeInfo
    }
  },
  UMG_BigMap_House = {
    WidgetName = "UMG_BigMap_House",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_House",
    Components = {
      SMC_BW_BigMap.SideComponentType.HouseViewDetails,
      SMC_BW_BigMap.SideComponentType.InteriorBulterTips
    }
  },
  UMG_BigMap_Teleport = {
    WidgetName = "UMG_BigMap_Teleport",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Teleport"
  },
  UMG_BigMap_RegionalEvents = {
    WidgetName = "UMG_BigMap_RegionalEvents",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_POI",
    Components = {
      SMC_BW_BigMap.SideComponentType.ClusterNightmareUnLock,
      SMC_BW_BigMap.SideComponentType.RegionEventTarget
    }
  },
  UMG_BigMap_Shop = {
    WidgetName = "UMG_BigMap_Shop",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Shop"
  },
  UMG_BigMap_HorseRace = {
    WidgetName = "UMG_BigMap_HorseRace",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_HorseRace",
    Components = {
      SMC_BW_BigMap.SideComponentType.HorseRaceBestScore,
      SMC_BW_BigMap.SideComponentType.HorseRaceReward,
      SMC_BW_BigMap.SideComponentType.IntelligenceCenterGameList
    }
  },
  UMG_BigMap_UrbanMemory = {
    WidgetName = "UMG_BigMap_UrbanMemory",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_UrbanMemory",
    Components = {
      SMC_BW_BigMap.SideComponentType.UrbanMemoryLockInfo
    }
  },
  UMG_BigMap_Duct = {
    WidgetName = "UMG_BigMap_Duct",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Duct",
    Components = {
      SMC_BW_BigMap.SideComponentType.AirDuctUnLockCost
    }
  },
  UMG_HuntFlowUI_Right_Panel = {
    WidgetName = "UMG_HuntFlowUI_Right_Panel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Hunt",
    Components = {
      SMC_BW_BigMap.SideComponentType.HuntNodeDetail
    }
  },
  UMG_IntelligenceCenter_Game = {
    WidgetName = "UMG_IntelligenceCenter_Game",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_IntelligenceCenter_Game",
    Components = {
      SMC_BW_BigMap.SideComponentType.IntelligenceCenterGameList
    }
  },
  UMG_BigMap_CoreCollectionTrack = {
    WidgetName = "UMG_BigMap_CoreCollectionTrack",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_CoreCollectionTrack"
  },
  UMG_BigMap_Abyss = {
    WidgetName = "UMG_BigMap_Abyss",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_Abyss",
    Components = {
      SMC_BW_BigMap.SideComponentType.AbyssProgress
    }
  },
  UMG_BigMap_GoTrack = {
    WidgetName = "UMG_BigMap_GoTrack",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_GoTrack"
  },
  UMG_BigMap_WantedPoster = {
    WidgetName = "UMG_BigMap_WantedPoster",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BigMap_2K/Common_Popup_R/UMG_BigMap_Common_Popup.UMG_BigMap_Common_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Side_WantedPoster"
  }
}
SMC_BW_BigMap.ExtraSideUIType2Components = {}
SMC_BW_BigMap.ViewModelVariableTable = {}
SMC_BW_BigMap.ViewModelVariableTable.Zoom = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_BigMap.ViewModelVariableTable.Zoom_0 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_BigMap.ViewModelVariableTable.MapName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.TagName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Describe = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Position = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.TaskColor = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_BigMap.ViewModelVariableTable.TagRewardVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.TrackBtn = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.LowLayerVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.FloorListVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.PointerVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.SliderVisibility = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.RewardTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.IndoorNameVisibility = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.IndoorName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.DungeonCostText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.DungeonCostNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.FrameFocusVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.SelectFloorVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.GamepadZoomVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.SelectFloorUpTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.SelectFloorDownTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.GamepadZoomTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Unlock = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.StaticText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Produce = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.UnlockVisibility = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.Text_RegionName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Text_RegionStaticProgress = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Text_RegionPercent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Vis_RegionTaskList = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.Vis_RegionGamepadTip = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.Vis_RegionGamepadTip_LB = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.Text_RegionGamepadInput = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_FirstRewardsTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_RepeatRewardsTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_UMG_StarIcon_CountStr1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_UMG_StarIcon_CountStr2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_UMG_StarIcon_CountStr3 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_StarProgress1 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_StarProgress2 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_StarProgress3 = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_SRichTextHighestScore = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_BoxFirstRewardVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_BoxRepeatRewardVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_UMG_StarIcon_Swit1 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_UMG_StarIcon_Swit2 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_BigMap.ViewModelVariableTable.Horde_UMG_StarIcon_Swit3 = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_BigMap.ViewModelVariableTable.Float_RegionHigh = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_BigMap.ViewModelVariableTable.POI_Text_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.POI_Text_Position = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.POI_Text_Desc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.POI_Text_TargetTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.POI_Text_Target = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.POI_Text_RewardTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.POI_Text_Btn = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.POI_Vis_Reward = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.Vis_CommonTitle = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.Txt_HouseAddress = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Txt_HouseTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Txt_HouseContent = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.JumpBtn = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Vis_RegionGamepadTip_Btn = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.Vis_RegionGamepadTip_BtnHover = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.ViewModelVariableTable.Text_SituationTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.Text_SituationValue = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.StaticText_0 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_BigMap.ViewModelVariableTable.POI_Vis_NavBtn = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_BigMap.LocID = {GoHome = 1925100010}
return SMC_BW_BigMap

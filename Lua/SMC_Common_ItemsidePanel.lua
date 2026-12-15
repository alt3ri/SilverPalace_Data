local SMC_Common_ItemsidePanel = {}
SMC_Common_ItemsidePanel.WidgetPanelList = {
  {
    WidgetName = "UMG_NormalItemGetList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_NormalItemGetList.UMG_NormalItemGetList_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_NormalItemGetList"
  },
  {
    WidgetName = "UMG_PreciousItemGetPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_PreciousItemGetPanel.UMG_PreciousItemGetPanel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_PreciousItemGetPanel"
  }
}
SMC_Common_ItemsidePanel.MaxDisplayCount = 5
SMC_Common_ItemsidePanel.PreciousItemType = {
  Item = 1,
  Creature = 2,
  Character = 3,
  Clue = 4,
  Evidence = 5,
  Collection = 6,
  Affinity = 7,
  HuntProgress = 8,
  HouseUnlock = 9,
  AffinityFunctionUnlock = 10,
  VehicleUnlock = 11,
  Gossip = 12,
  NewspaperMessage = 13
}
SMC_Common_ItemsidePanel.NormalItemType = {Item = 1, Affinity = 2}
SMC_Common_ItemsidePanel.MobileDisplayState = {
  Idle = 1,
  PlayingPrecious = 2,
  PlayingNormal = 3
}
SMC_Common_ItemsidePanel.NormalItemPath = {
  [SMC_Common_ItemsidePanel.NormalItemType.Item] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_ItemGetItem.UMG_ItemGetItem_C",
  [SMC_Common_ItemsidePanel.NormalItemType.Affinity] = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_AffinityUI/Common/UMG_AffinityUI_AddPrompts_Item.UMG_AffinityUI_AddPrompts_Item_C"
}
SMC_Common_ItemsidePanel.CoflictStstemFunctionTables = {
  LK_Key_H = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ActivityButtonList_Left,
  LK_Gamepad_View = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.MiniMap
}
SMC_Common_ItemsidePanel.PreciousUIInfoTable = {
  [SMC_Common_ItemsidePanel.PreciousItemType.Item] = {
    WidgetName = "UMG_GetPreciousItemTip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_GetPreciousItemTip.UMG_GetPreciousItemTip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_GetPreciousItemTip",
    WaitingTime = 2
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.Creature] = {
    WidgetName = "UMG_GetSilverCreatureTip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_GetSilverCreatureTip.UMG_GetSilverCreatureTip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_GetSilverCreatureTip",
    WaitingTime = 2,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.Character] = {
    WidgetName = "UMG_GetPreciousItemTip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_GetPreciousItemTip.UMG_GetPreciousItemTip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_GetPreciousItemTip",
    WaitingTime = 2
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.Clue] = {
    WidgetName = "UMG_GetClueSide",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_GetClueSide.UMG_GetClueSide_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_GetClueSide",
    WaitingTime = 4,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.Evidence] = {
    WidgetName = "UMG_GetPhysicalEvidenceSide",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_GetPhysicalEvidenceSide.UMG_GetPhysicalEvidenceSide_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_GetPhysicalEvidenceSide",
    WaitingTime = 4
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.Collection] = {
    WidgetName = "UMG_GetCollectionTip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_Collection_PackageTips.UMG_Collection_PackageTips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_Collection_Tips",
    WaitingTime = 2,
    InputBindingList = {
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      },
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.Affinity] = {
    WidgetName = "UMG_AffinityUI_AddNotification",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_AffinityUI_AddNotification.UMG_AffinityUI_AddNotification_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_AffinityUI_AddNotification",
    WaitingTime = 4,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      },
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.HuntProgress] = {
    WidgetName = "UMG_RegionalReward_ProgressFeedback",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_RegionalReward_ProgressFeedback.UMG_RegionalReward_ProgressFeedback_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_RegionalReward_ProgressFeedback",
    WaitingTime = 2,
    InputBindingList = {
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.HouseUnlock] = {
    WidgetName = "UMG_RealtySystem_Inform",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_RealtySystem_Inform.UMG_RealtySystem_Inform_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_RealtySystem_Inform",
    WaitingTime = 3,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      },
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.AffinityFunctionUnlock] = {
    WidgetName = "UMG_AffinityUI_NewFeatureNotification",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_AffinityUI_NewFeatureNotification.UMG_AffinityUI_NewFeatureNotification_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_AffinityUI_NewFeatureNotification",
    WaitingTime = 2
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.VehicleUnlock] = {
    WidgetName = "UMG_GetPreciousItemTip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_GetPreciousItemTip.UMG_GetPreciousItemTip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_GetPreciousItemTip",
    WaitingTime = 2
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.Gossip] = {
    WidgetName = "UMG_Collection_PackageTips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_Collection_PackageTips.UMG_Collection_PackageTips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_Collection_Tips",
    WaitingTime = 4,
    InputBindingList = {
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      },
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  },
  [SMC_Common_ItemsidePanel.PreciousItemType.NewspaperMessage] = {
    WidgetName = "UMG_NewsPaper_Tips",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_NewsPaper_Tips.UMG_NewsPaper_Tips_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemsidePanel/Controller/c_UMG_NewsPaper_Tips",
    WaitingTime = 3,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      },
      {
        LogicKey = "LK_Key_H",
        TriggerType = UE.ESPUIInputTriggerType.Click,
        bCutOffInput = true
      }
    }
  }
}
SMC_Common_ItemsidePanel.LoadTimeOutTime = 10
SMC_Common_ItemsidePanel.CreateTimeOutTime = 10
SMC_Common_ItemsidePanel.CharacterIdentityIcon = {
  [1] = 1600001011,
  [2] = 1600001012,
  [3] = 1600001013,
  [4] = 1600001014,
  [5] = 1600001015,
  [6] = 1600001016
}
SMC_Common_ItemsidePanel.AffinityStageColor = {
  [1] = _SP.UIUtil.HexToFLinearColor("#245233FF"),
  [2] = _SP.UIUtil.HexToFLinearColor("#692F9AFF"),
  [3] = _SP.UIUtil.HexToFLinearColor("#CA302EFF")
}
SMC_Common_ItemsidePanel.WidgetTimeOutTime = 30
SMC_Common_ItemsidePanel.OverlayName = "C1_PreciousItemTip"
SMC_Common_ItemsidePanel.ITEM_GET_AUDIO_EVENT_ID = 14028
SMC_Common_ItemsidePanel.CLUE_GET_AUDIO_EVENT_ID = 14315
SMC_Common_ItemsidePanel.TextID_DiscoverHouse = 1920100245
SMC_Common_ItemsidePanel.TextID_NewspaperNewMessage = 1990600012
SMC_Common_ItemsidePanel.GossipDefaultIconPath = "/Game/UI/Common/Atlas/Icon/CompendiumUI/T_CompendiumUI_Information.T_CompendiumUI_Information"
SMC_Common_ItemsidePanel.ViewModelVariableTable = {}
SMC_Common_ItemsidePanel.ViewModelVariableTable.PreciousItemName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.PreciousItemDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.PreciousItemBtnTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.PreciousItem_Vis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.PreciousItemBtnTip_Vis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.SilverCreature_Quality = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.SilverCreatureName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.SilverCreatureDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.SilverCreatureBtnTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.SilverCreature_Vis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.SilverCreatureBtnTip_Vis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.PreciousItemNew_Vis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.Element_Vis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.CharacterRare = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.ClueName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.CaseStaticText_Clue = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.EvidenceName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.EvidenceDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.CaseStaticText_Evidence = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.Clue_Vis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_ItemsidePanel.ViewModelVariableTable.Evidence_Vis = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_ItemsidePanel

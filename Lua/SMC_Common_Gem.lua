local SMC_Common_Gem = {}
SMC_Common_Gem.WidgetPanelList = {
  {
    WidgetName = "UMG_Gem_Equip",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Gem/UMG_Gem_Equip.UMG_Gem_Equip_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Gem/Controller/c_UMG_Gem_Equip",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.GemUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_D_Right",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Gem_Equip_CharacterList",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Gem/UMG_Gem_Equip_CharacterList.UMG_Gem_Equip_CharacterList_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Gem/Controller/c_UMG_Gem_Equip_CharacterList"
  },
  {
    WidgetName = "UMG_Gem_Equip_CharacterList_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Gem/UMG_Gem_Equip_CharacterList_List.UMG_Gem_Equip_CharacterList_List_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Gem/Controller/c_UMG_Gem_Equip_CharacterList_List",
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Gem_Equip_SelecteGem",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Gem/UMG_Gem_Equip_SelecteGem.UMG_Gem_Equip_SelecteGem_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Gem/Controller/c_UMG_Gem_Equip_SelecteGem"
  },
  {
    WidgetName = "UMG_Gem_Equip_GemInfo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Gem/UMG_Gem_Equip_GemInfo.UMG_Gem_Equip_GemInfo_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Gem/Controller/c_UMG_Gem_Equip_GemInfo"
  },
  {
    WidgetName = "UMG_Team_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Gem/UMG_Team_List_Gem.UMG_Team_List_Gem_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Gem/Controller/c_UMG_Team_List_Gem",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_X",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_Y",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Team_ListPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Gem/UMG_Team_ListPanel_Gem.UMG_Team_ListPanel_Gem_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Gem/Controller/c_UMG_Team_ListPanel_Gem"
  },
  {
    WidgetName = "UMG_Team_Rename",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Gem/UMG_Team_Rename_Gem.UMG_Team_Rename_Gem_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Gem/Controller/c_UMG_Team_Rename_Gem",
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_A",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Gamepad_View",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  },
  {
    WidgetName = "UMG_Gem_Popup_CostRule",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDialogue,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Gem/UMG_Gem_Popup_CostRule.UMG_Gem_Popup_CostRule_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Gem/Controller/c_UMG_Gem_Popup_CostRule",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    InputBindingList = {
      {
        LogicKey = "LK_Look",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  }
}
SMC_Common_Gem.Element2TransID = {
  1700000001,
  1700000002,
  1700000003,
  1700000004,
  1700000005,
  1700000006,
  1700000007
}
SMC_Common_Gem.ElementTypeStr = {
  "Fire",
  "Ice",
  "Thunder",
  "Gravity",
  "Radiation",
  "Silver",
  "BlackIron"
}
SMC_Common_Gem.TeamMaxNum = 14
SMC_Common_Gem.AudioIDs = {
  14371,
  14372,
  14282,
  14280
}
SMC_Common_Gem.ViewModelVariableTable = {}
SMC_Common_Gem.ViewModelVariableTable.GemSystemTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.PCOrMobile = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_Gem.ViewModelVariableTable.TeamName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamCostTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamCost = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.GemName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.GemDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.CostTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.CostTipVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.InfoBtnState = {
  Value = 3,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_Gem.ViewModelVariableTable.GemLimitVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.GemDescVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.GemSourceVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.OperateName = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.NotHasGemTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.RecommendGem = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.InfoBtnVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.InfoBtnOpac = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_Gem.ViewModelVariableTable.AllTeamListTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.AllTeamListNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.RecommendBtnVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.RecommendBtnOpac = {
  Value = 1.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_Gem.ViewModelVariableTable.DefaultCostRuleBtnVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.GemCostRuleTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.GemCostRuleDesc = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.KeyTipsVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.GemListTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.GemLimitTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.GemDescTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.GemSourceTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.GemLockVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.DefaultBackBtnIndex = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_Gem.ViewModelVariableTable.InfoShowIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_Gem.ViewModelVariableTable.InfoNoShowTips = {
  Value = "1",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.InfoAttributeTxt1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.InfoAttributeTxt2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.InfoAttributeVisi1 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.InfoAttributeVisi2 = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.InfoCharEquipTxt = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.InfoCharEquipVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.Text_CheckAllGem = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.Gem_NotTmpInfoVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.Gem_NotTmpClickVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.RecommendBtnGrayVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.RecommendBtnIndex = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_Gem.ViewModelVariableTable.TeamListShow = {
  Value = false,
  Type = _SP.CommonDefine.WidgetLuaBindingType.bool
}
SMC_Common_Gem.ViewModelVariableTable.TeamList_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamList_Num = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamRename_Des = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamRename_Num = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamRename_Cancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamRename_Tips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamRename_OK = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamRename_Hint = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamRename_Name = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamRename_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Gem.ViewModelVariableTable.TeamRename_TipsVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Gem.ViewModelVariableTable.BtnFilterVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_Gem

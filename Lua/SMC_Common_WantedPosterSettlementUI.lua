local SMC_Common_WantedPosterSettlementUI = {}
SMC_Common_WantedPosterSettlementUI.WidgetPanelList = {
  {
    WidgetName = "UMG_WPUI_SecondComfirm",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterSettlementUI/UMG_WPUI_SecondComfirm_V2.UMG_WPUI_SecondComfirm_V2_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterSettlementUI/Controller/c_UMG_WPUI_SecondComfirm_V2",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterSecondComfirm,
    bExclusiveInput = true,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_BW_WPUI_Settlement",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_WantedPosterSettlementUI/UMG_BW_WPUI_Settlement.UMG_BW_WPUI_Settlement_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_WantedPosterSettlementUI/Controller/c_UMG_BW_WPUI_Settlement",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterSettlement,
    bExclusiveInput = true,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_B",
        TriggerType = UE.ESPUIInputTriggerType.Click
      },
      {
        LogicKey = "LK_Move",
        TriggerType = UE.ESPUIInputTriggerType.Continuous
      }
    }
  }
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable = {}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_LevelTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_Level = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_Exp = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_FinishTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_ProgressTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_Progress = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_Name = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_Diff = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_ContinueTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_GetTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_GetNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SecondTitle = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SecondTip = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SecondComfirm = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SecondCancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_Blessing_3 = {
  Value = {
    R = 0.031896,
    G = 0.246201,
    B = 0.296138,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_Blessing_4 = {
  Value = {
    R = 0.205079,
    G = 0.095307,
    B = 0.456411,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_Blessing_5 = {
  Value = {
    R = 0.791298,
    G = 0.520996,
    B = 0.095307,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_BondUp_1 = {
  Value = {
    R = 0.165132,
    G = 0.165132,
    B = 0.165132,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_BondUp_2 = {
  Value = {
    R = 0.187821,
    G = 0.610496,
    B = 0.270498,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_BondUp_3 = {
  Value = {
    R = 0.031896,
    G = 0.246201,
    B = 0.296138,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_BondUp_4 = {
  Value = {
    R = 0.205079,
    G = 0.095307,
    B = 0.456411,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_BondUp_5 = {
  Value = {
    R = 0.577581,
    G = 0.417885,
    B = 0.07036,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SettlementRole = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SettlementBless = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SettlementBlessNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SettlementBond = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SettlementBondNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SettlementRelics = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SettlementRelicsNum = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SettlementSC = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_SettlementSC_Num = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Vis_SettlementBless = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Vis_SettlementBond = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Vis_SettlementRelics = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Vis_SettlementSC = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Vis_SettlementFinish = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Vis_SettlementFail = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_Relic_2 = {
  Value = {
    R = 0.238398,
    G = 0.020289,
    B = 0.023153,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_Relic_3 = {
  Value = {
    R = 0.031896,
    G = 0.246201,
    B = 0.296138,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_Relic_4 = {
  Value = {
    R = 0.205079,
    G = 0.095307,
    B = 0.456411,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_Relic_5 = {
  Value = {
    R = 0.791298,
    G = 0.520996,
    B = 0.095307,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_Creature_3 = {
  Value = {
    R = 0.165132,
    G = 0.53948,
    B = 0.745404,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_Creature_4 = {
  Value = {
    R = 0.332452,
    G = 0.158961,
    B = 0.760525,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Color_Creature_5 = {
  Value = {
    R = 0.863157,
    G = 0.502887,
    B = 0.122139,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Text_Handle_Key = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Vis_Handle = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterSettlementUI.ViewModelVariableTable.Vis_NotHandle = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_WantedPosterSettlementUI.IconPathList = {
  CreatureVip = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_WantedPosterUI/Rogue/RogueHilbertBag/T_RogueHilbertBag_Icon_Vip.T_RogueHilbertBag_Icon_Vip",
  CreatureEveryWeek = "/Game/UI/Common/Atlas/Sprites/MainModule/MainModule_WantedPosterUI/Rogue/RogueHilbertBag/T_RogueHilbertBag_Icon_EveryWeek.T_RogueHilbertBag_Icon_EveryWeek"
}
return SMC_Common_WantedPosterSettlementUI

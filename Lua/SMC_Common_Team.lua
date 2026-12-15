local SMC_Common_Team = {}
SMC_Common_Team.WidgetPanelList = {
  {
    WidgetName = "UMG_Team_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/UMG_Team_Main.UMG_Team_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Team/Controller/c_UMG_Team_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TeamShow,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Team_MainPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/UMG_Team_MainPanel.UMG_Team_MainPanel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Team/Controller/c_UMG_Team_MainPanel",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Team_Select",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/UMG_Team_Select.UMG_Team_Select_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Team/Controller/c_UMG_Team_Select",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.TeamShow,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_D_Down",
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
    WidgetName = "UMG_Team_SelectPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/UMG_Team_SelectPanel.UMG_Team_SelectPanel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Team/Controller/c_UMG_Team_SelectPanel",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Team_List",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/UMG_Team_List.UMG_Team_List_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_Team/Controller/c_UMG_Team_List",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true,
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Team_ListPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/UMG_Team_ListPanel.UMG_Team_ListPanel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Team/Controller/c_UMG_Team_ListPanel",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_Team_Rename",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/UMG_Team_Rename.UMG_Team_Rename_C",
    ZOrder = 2,
    LuaFile = "Module/CommonSubModule/SubModule_Team/Controller/c_UMG_Team_Rename",
    bExclusiveInput = true,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bBindingDebug = true,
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
    WidgetName = "UMG_ElementEntrance",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_Team_2K/UMG_ElementEntrance.UMG_ElementEntrance_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_Team/Controller/c_UMG_ElementEntrance",
    bBindingDebug = true,
    InputBindingList = {
      {
        LogicKey = "LK_Gamepad_RS",
        TriggerType = UE.ESPUIInputTriggerType.Click
      }
    }
  }
}
SMC_Common_Team.IconPath = {
  IdentityType = "/Game/UI/Common/Atlas/Icon/Character/CharacterType/",
  AttributeType = "/Game/UI/Common/Atlas/Icon/Character/CharacterAttribute/"
}
SMC_Common_Team.TextEnum = {
  Null = 0,
  Join = 1,
  Change = 2,
  Quite = 3
}
SMC_Common_Team.TeamMaxNum = 14
SMC_Common_Team.ViewModelVariableTable = {}
SMC_Common_Team.ViewModelVariableTable.TeamRename_Num = {
  Value = "0",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamRename_Name = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamList_Num = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_BtnIsEnable = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_FastFormation = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamSelect_ButtonType = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamSelect_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamRename_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamRename_Des = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamRename_Hint = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamList_Title = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamSelect_Details = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamList_BtnIsEnable = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamList_FastFormation = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamHasMainChar = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.PCOrMobile = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_Team.ViewModelVariableTable.CharacterElement1 = {
  Value = {
    R = 0.665387,
    G = 0.095307,
    B = 0.035601,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Team.ViewModelVariableTable.CharacterElement2 = {
  Value = {
    R = 0.124772,
    G = 0.571125,
    B = 0.838799,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Team.ViewModelVariableTable.CharacterElement3 = {
  Value = {
    R = 0.768151,
    G = 0.527115,
    B = 0.059511,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Team.ViewModelVariableTable.CharacterElement4 = {
  Value = {
    R = 0.318547,
    G = 0.138432,
    B = 0.838799,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Team.ViewModelVariableTable.CharacterElement5 = {
  Value = {
    R = 0.270498,
    G = 0.527115,
    B = 0.025187,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Team.ViewModelVariableTable.CharacterElement6 = {
  Value = {
    R = 0.854993,
    G = 0.854993,
    B = 0.854993,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Team.ViewModelVariableTable.CharacterElement7 = {
  Value = {
    R = 0.854993,
    G = 0.854993,
    B = 0.854993,
    A = 1.0
  },
  Type = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_EnableButtonVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_FightButtonVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_LevelTipsVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamList_EnableButtonVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamList_FightButtonVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamList_LevelTipsVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.KeyTipsVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_LevelTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamList_LevelTips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_GemBtn = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.SortTypeText = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.SortOrderIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_Team.ViewModelVariableTable.SortTypeVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.HasFilterIndex = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_Common_Team.ViewModelVariableTable.TeamRename_OK = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamRename_Cancel = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamRename_Tips = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_BtnIsEnable_Fight = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamSelect_NoSelectTip_1 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamSelect_NoSelectTip_2 = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamList_BtnIsEnable_Fight = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_InListBtnVis = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamSelect_OK = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.TeamRename_TipsVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.Element_Vis_Tip = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.Element_Vis_Active = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.Element_Vis_Deactive = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.Element_Text_Name = {
  Value = "Visible",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.Element_Float_Opacity = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_NotTmpInfoVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_NotTmpClickVisi = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_BtnJeweledVisi = {
  Value = 4,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamMain_PresetTeamDataVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.GamepadVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_Common_Team.ViewModelVariableTable.TeamSelecte_FilterGamepadTip = {
  Value = "<img id=\"Gamepad_DPad_Down\"/>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_Common_Team.ViewModelVariableTable.DetailsBtnVisi = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
return SMC_Common_Team

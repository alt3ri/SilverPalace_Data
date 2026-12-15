local SMC_BW_ExposeObserveUI = {}
SMC_BW_ExposeObserveUI.bBindingDebug = true
SMC_BW_ExposeObserveUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BW_EOUI_ObserveInfo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_ExposeObserveUI/UMG_BW_EOUI_ObserveInfo.UMG_BW_EOUI_ObserveInfo_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_ExposeObserveUI/Controller/c_UMG_BW_EOUI_ObserveInfo",
    bBindingDebug = true
  },
  {
    WidgetName = "UMG_BW_EOUI_ObserveBarrage",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_ExposeObserveUI/UMG_BW_EOUI_ObserveBarrage.UMG_BW_EOUI_ObserveBarrage_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_ExposeObserveUI/Controller/c_UMG_BW_EOUI_ObserveBarrage"
  },
  {
    WidgetName = "UMG_BW_EOUI_MainPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_ExposeObserveUI/UMG_BW_EOUI_MainPanel.UMG_BW_EOUI_MainPanel_C",
    ZOrder = -2,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_ExposeObserveUI/Controller/c_UMG_BW_EOUI_MainPanel"
  },
  {
    WidgetName = "UMG_BW_EOUI_FocusBar",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_ExposeObserveUI/UMG_BW_EOUI_FocusBar.UMG_BW_EOUI_FocusBar_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_ExposeObserveUI/Controller/c_UMG_BW_EOUI_FocusBar",
    bBindingDebug = true
  }
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable = {}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.ExposeButtonVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.MonsterInfoVis = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.SwitcherIndex_ObserveState = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.StaticText_Identify = {
  Value = "\232\167\130\229\175\159\233\137\180\229\174\154",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.StaticText_ExitObserveButton_Normal = {
  Value = "<S_Yellow14_A>\230\157\190\229\188\128</><img id=\"RightMouseButton\"/><S_White22>/\229\143\150\230\182\136</>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.StaticText_ExitObserveButton_Danger = {
  Value = "<img id=\"RightMouseButton\"/>\229\143\150\230\182\136",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.StaticText_ExposeButton = {
  Value = "<img id=\"LeftMouseButton\"/><S_White_28_A>\230\143\173\229\143\145</>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.ExposeProgress = {
  Value = "0<S_White_28_A>%</>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.HumanInfoText_Name = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.HumanInfoText_Area = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.HumanInfoText_Desc = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.MonsterInfoText_Name = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.MonsterInfoText_Organization = {
  Value = "\229\190\133\233\133\141\231\189\174",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.StaticText_MonsterInfoCharacter = {
  Value = "<S_Yellow20_B>\230\128\167\230\160\188/</><S_Yellow14_B>C</><S_Yellow9_B>HARACTER</>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.StaticText_MonsterInfoMonster = {
  Value = "<S_Yellow20_B>\229\143\175\232\131\189\233\129\173\233\129\135/</><S_Yellow14_B>E</><S_Yellow9_B>NCOUNTER</>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.StaticText_MonsterInfoReward = {
  Value = "<S_Yellow20_B>\229\143\175\232\131\189\232\142\183\229\190\151/</><S_Yellow14_B>D</><S_Yellow9_B>ROPPED</>",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.SwitcherIndex_Platform = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.SwitcherIndex_Progress = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.ProgressPercent = {
  Value = 0.0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.double
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.Vis_ProgressChange = {
  Value = 2,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.StaticText_MonsterDanger = {
  Value = "\229\141\177\233\153\169\231\173\137\231\186\167",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.Vis_RedVFX = {
  Value = 1,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.Vis_Warning = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.uint8
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.SwitcherIndex_DropState = {
  Value = 0,
  Type = _SP.CommonDefine.WidgetLuaBindingType.int32
}
SMC_BW_ExposeObserveUI.ViewModelVariableTable.StaticText_NoDrop = {
  Value = "",
  Type = _SP.CommonDefine.WidgetLuaBindingType.FText
}
return SMC_BW_ExposeObserveUI

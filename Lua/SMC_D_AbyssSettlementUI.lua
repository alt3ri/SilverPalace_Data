local SMC_D_AbyssSettlementUI = {}
SMC_D_AbyssSettlementUI.WidgetPanelList = {
  {
    WidgetName = "UMG_AbyssSettlementUI_BattleResults_Defeated",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_Dungeon/SM_D_AbyssSettlementUI_New/UMG_AbyssSettlementUI_BattleResults_Defeated_New.UMG_AbyssSettlementUI_BattleResults_Defeated_New_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_Dungeon/SM_D_AbyssSettlementUI/Controller/c_UMG_AbyssSettlementUI_BattleResults_Defeated",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AbyssSettlementUI
  },
  {
    WidgetName = "UMG_AbyssSettlementUI_BattleResults_Victory",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_Dungeon/SM_D_AbyssSettlementUI_New/UMG_AbyssSettlementUI_BattleResults_Victory_V3.UMG_AbyssSettlementUI_BattleResults_Victory_V3_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_Dungeon/SM_D_AbyssSettlementUI/Controller/c_UMG_AbyssSettlementUI_BattleResults_Victory",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.AbyssSettlementUI
  }
}
return SMC_D_AbyssSettlementUI

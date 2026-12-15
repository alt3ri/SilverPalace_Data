local SMC_Common_GameDungeonSettlementUI = {}
SMC_Common_GameDungeonSettlementUI.WidgetPanelList = {
  {
    WidgetName = "UMG_Dungeon_Settlement_Victory",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameDungeonUI/UMG_Dungeon_Settlement_Victory.UMG_Dungeon_Settlement_Victory_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GameDungeonSettlementUI/Controller/c_UMG_Dungeon_Settlement_Victory",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_GameDungeonSettlementUI,
    bExclusiveInput = true
  },
  {
    WidgetName = "UMG_Dungeon_WorldLevel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_GameDungeonUI/UMG_Dungeon_WorldLevel.UMG_Dungeon_WorldLevel_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_GameDungeonSettlementUI/Controller/c_UMG_GameDungeonSettlementUI_WorldLevel",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SFT_GameDungeonSettlementUI,
    bExclusiveInput = true
  }
}
return SMC_Common_GameDungeonSettlementUI

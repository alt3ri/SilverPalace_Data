local SMC_Common_BattleRadarUI = {}
SMC_Common_BattleRadarUI.WidgetPanelList = {
  {
    WidgetName = "UMG_BattleRadarUI_MiniMap",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_BattleRadarUI/UMG_BattleRadarUI_MiniMap.UMG_BattleRadarUI_MiniMap_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_BattleRadarUI/Controller/c_UMG_BattleRadarUI_MiniMap",
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.BattleRadarUI
  }
}
SMC_Common_BattleRadarUI.MapMode = {RotateMode = 1, FixedMode = 2}
SMC_Common_BattleRadarUI.CombatRadarSwitchSettingID = _SP.DataManager.DataEnumTypeConfig.ESettingID.CombatRadarSwitch
return SMC_Common_BattleRadarUI

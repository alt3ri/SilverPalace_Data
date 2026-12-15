local SMC_Common_ExplorationAbilityUI = {}
SMC_Common_ExplorationAbilityUI.WidgetPanelList = {
  {
    WidgetName = "UMG_ExplorationAbility_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ExplorationAbilityUI/UMG_ExplorationAbility_Main.UMG_ExplorationAbility_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ExplorationAbilityUI/Controller/c_UMG_ExplorationAbility_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ExplorationAbilityUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_ExplorationAbility_SkillDesc_Popup",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ExplorationAbilityUI/UMG_ExplorationAbility_SkillDesc_Popup.UMG_ExplorationAbility_SkillDesc_Popup_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ExplorationAbilityUI/Controller/c_UMG_ExplorationAbility_SkillDesc_Popup",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ExplorationAbilityUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  }
}
return SMC_Common_ExplorationAbilityUI

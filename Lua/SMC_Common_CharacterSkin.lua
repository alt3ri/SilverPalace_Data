local SMC_Common_CharacterSkin = {}
SMC_Common_CharacterSkin.SKIN_SHOW_EXIT_TIMEOUT_SECONDS = 1.5
SMC_Common_CharacterSkin.WidgetPanelList = {
  {
    WidgetName = "UMG_CharacterSkin_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterSkin/UMG_CharacterSkin_Main.UMG_CharacterSkin_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterSkin/Controller/c_UMG_CharacterSkin_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.CharacterSkin,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close
  },
  {
    WidgetName = "UMG_CharacterIdentity_ViewPortrait_New",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_CharacterIdentity/UMG_CharacterIdentity_ViewPortrait.UMG_CharacterIdentity_ViewPortrait_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_CharacterIdentity/Controller/c_UMG_CharacterIdentity_ViewPortrait",
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bExclusiveInput = true
  }
}
return SMC_Common_CharacterSkin

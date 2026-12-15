local SMC_Common_HomesteadButlerUI = {}
SMC_Common_HomesteadButlerUI.WidgetPanelList = {
  {
    WidgetName = "UMG_RealtySystem_Invite_Main",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/Invite/UMG_RealtySystem_Invite_Main.UMG_RealtySystem_Invite_Main_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HomesteadButlerUI/Controller/c_UMG_RealtySystem_Invite_Main",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HomesteadButlerUI,
    CloseInputEventType = _SP.UIManager.UIManagerConfig.ECloseInputEventType.Close,
    bShowHomeButton = false
  }
}
SMC_Common_HomesteadButlerUI.HeadBgIcons = {
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Gold] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_01.img_common_headlist_quality_01",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Purple] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_02.img_common_headlist_quality_02",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Blue] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_03.img_common_headlist_quality_03",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.Green] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_03.img_common_headlist_quality_03",
  [_SP.DataManager.DataEnumTypeConfig.ItemRare.White] = "/Game/UI/Common/Atlas/Sprites/Common/HeadList/img_common_headlist_quality_03.img_common_headlist_quality_03"
}
SMC_Common_HomesteadButlerUI.AffinityStageIcons = {
  "/Game/UI/Common/Atlas/Sprites/CommonSubModule/SubModule_AffinityUI/T_AffinityUI_Icon_Bar_Small_1.T_AffinityUI_Icon_Bar_Small_1",
  "/Game/UI/Common/Atlas/Sprites/CommonSubModule/SubModule_AffinityUI/T_AffinityUI_Icon_Bar_Small_2.T_AffinityUI_Icon_Bar_Small_2",
  "/Game/UI/Common/Atlas/Sprites/CommonSubModule/SubModule_AffinityUI/T_AffinityUI_Icon_Bar_Small_3.T_AffinityUI_Icon_Bar_Small_3"
}
SMC_Common_HomesteadButlerUI.AffinityStage2RichText = {
  "icon_affinitylvl_low",
  "icon_affinitylvl_mid",
  "icon_affinitylvl_high"
}
return SMC_Common_HomesteadButlerUI

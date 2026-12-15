local SMC_Common_SkinBlindBoxShowUI = {}
SMC_Common_SkinBlindBoxShowUI.WidgetPanelList = {
  {
    WidgetName = "UMG_SkinMysteryBox_StingerFrame",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBox/UMG_SkinMysteryBox_StingerFrame.UMG_SkinMysteryBox_StingerFrame_C",
    ZOrder = 1,
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SkinBlindBoxShowUI,
    LuaFile = "Module/CommonSubModule/SubModule_SkinBlindBoxShowUI/Controller/c_UMG_SkinMysteryBox_StingerFrame",
    bExclusiveInput = true
  }
}
return SMC_Common_SkinBlindBoxShowUI

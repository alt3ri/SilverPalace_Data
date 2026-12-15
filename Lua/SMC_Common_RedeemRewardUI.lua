local DataEnumTypeConfig = _SP.DataManager.DataEnumTypeConfig
local SMC_Common_RedeemRewardUI = {}
SMC_Common_RedeemRewardUI.WidgetPanelList = {
  {
    WidgetName = "UMG_RedeemRewardMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RedeemRewardUI/UMG_RedeemRewardMain.UMG_RedeemRewardMain_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RedeemRewardUI/Controller/c_UMG_RedeemRewardMain",
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RedeemRewardUI
  }
}
SMC_Common_RedeemRewardUI.InsufficientToastTransID = {
  [DataEnumTypeConfig.StaminaType.Common] = 1910000144,
  [DataEnumTypeConfig.StaminaType.IntelCenter] = 1690000102
}
return SMC_Common_RedeemRewardUI

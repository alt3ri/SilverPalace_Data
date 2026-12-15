local SMC_Common_HitState = {}
SMC_Common_HitState.WidgetPanelList = {
  {
    WidgetName = "UMG_HitState",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerInScene,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_HitState/UMG_HitState.UMG_HitState_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_HitState/Controller/c_UMG_HitState"
  }
}
return SMC_Common_HitState

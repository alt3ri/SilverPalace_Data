local SMC_Common_ItemIcon = {}
SMC_Common_ItemIcon.WidgetPanelList = {
  {
    WidgetName = "UMG_ItemIcon_ItemGet",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemIcon/UMG_ItemIcon_ItemGet.UMG_ItemIcon_ItemGet_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_ItemIcon/Controller/c_UMG_ItemIcon_ItemGet"
  }
}
return SMC_Common_ItemIcon

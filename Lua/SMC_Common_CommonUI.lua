local SMC_Common_CommonUI = {}
SMC_Common_CommonUI.WidgetPanelList = {}
SMC_Common_CommonUI.TabIconListPath = {
  UMG_Common_TabIconList_PC = {
    WidgetName = "UMG_Common_TabIconList_PC",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUI/Tab/UMG_Common_TabIconList_PC.UMG_Common_TabIconList_PC_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CommonUI/Controller/c_UMG_Common_TabIconList_PC"
  },
  UMG_Common_TabIconList_Phone = {
    WidgetName = "UMG_Common_TabIconList_Phone",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonUI/Tab/UMG_Common_TabIconList_Phone.UMG_Common_TabIconList_Phone_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_CommonUI/Controller/c_UMG_Common_TabIconList_Phone"
  }
}
return SMC_Common_CommonUI

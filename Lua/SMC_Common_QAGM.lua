local SMC_Common_QAGM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleConfigBase)
SMC_Common_QAGM.WidgetPanelList = {
  {
    WidgetName = "UMG_Common_QAGMEntrance",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDebug,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QAGM/UMG_Common_QAGMEntrance.UMG_Common_QAGMEntrance_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_QAGM/Controller/c_UMG_Common_QAGMEntrance",
    bAsyncLoad = false
  },
  {
    WidgetName = "UMG_Common_QAGMPanel",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerDebug,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QAGM/UMG_QAGM_PreviewHost.UMG_QAGM_PreviewHost_C",
    ZOrder = 1,
    LuaFile = "Module/CommonSubModule/SubModule_QAGM/Controller/c_UMG_QAGM_PreviewHost",
    bAsyncLoad = false
  }
}
SMC_Common_QAGM.DynamicWidgetList = {
  {
    ControllerName = "UMG_QAGM_Panel",
    WidgetNameInWidgetTree = "QAGMPanelInstance",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QAGM/UMG_QAGM_Panel.UMG_QAGM_Panel_C",
    LuaFile = "Module/CommonSubModule/SubModule_QAGM/Controller/c_UMG_QAGM_Panel"
  },
  {
    ControllerName = "UMG_QAGM_CompactPanel",
    WidgetNameInWidgetTree = "QAGMCompactInstance",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QAGM/UMG_QAGM_CompactPanel.UMG_QAGM_CompactPanel_C",
    LuaFile = "Module/CommonSubModule/SubModule_QAGM/Controller/c_UMG_QAGM_CompactPanel"
  },
  {
    ControllerName = "UMG_QAGM_CommandCard",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QAGM/UMG_QAGM_CommandCard.UMG_QAGM_CommandCard_C",
    LuaFile = "Module/CommonSubModule/SubModule_QAGM/Controller/c_UMG_QAGM_CommandCard"
  },
  {
    ControllerName = "UMG_QAGM_NavigationButton",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QAGM/UMG_QAGM_NavigationButton.UMG_QAGM_NavigationButton_C",
    LuaFile = "Module/CommonSubModule/SubModule_QAGM/Controller/c_UMG_QAGM_NavigationButton"
  },
  {
    ControllerName = "UMG_QAGM_Tab",
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_QAGM/UMG_QAGM_Tab.UMG_QAGM_Tab_C",
    LuaFile = "Module/CommonSubModule/SubModule_QAGM/Controller/c_UMG_QAGM_Tab"
  }
}
SMC_Common_QAGM.bAsyncLoadViewModel = true
return SMC_Common_QAGM

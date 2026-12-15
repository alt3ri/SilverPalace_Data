local SMC_Common_UIManager = {}
SMC_Common_UIManager.WidgetPanelList = {
  {
    WidgetName = "GeneralTransition",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerLoading,
    WidgetPath = "/Game/UI/VX/VX_Common/UMG/UMG_GeneralTransitions.UMG_GeneralTransitions_C",
    ZOrder = 0,
    LuaFile = _SP.CommonDefine.LuaFilePath.SubModuleControllerBase
  },
  {
    WidgetName = "UINavigationTrackPoint",
    WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerTop,
    WidgetPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/WBP_UINavigationTrackPoint.WBP_UINavigationTrackPoint_C",
    ZOrder = 0,
    LuaFile = _SP.CommonDefine.LuaFilePath.SubModuleControllerBase
  }
}
SMC_Common_UIManager.AxisThreshold = 0.6
SMC_Common_UIManager.AxisInitialInterval = 0.5
SMC_Common_UIManager.AxisMinInterval = 0.3
SMC_Common_UIManager.AxisIntervalDecay = 0.2
SMC_Common_UIManager.AxisThreshold_Right = 0.6
SMC_Common_UIManager.AxisInitialInterval_Right = 0.5
SMC_Common_UIManager.AxisMinInterval_Right = 0.3
SMC_Common_UIManager.AxisIntervalDecay_Right = 0.2
return SMC_Common_UIManager

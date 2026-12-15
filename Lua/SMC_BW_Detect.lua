local BigWorld_DetectModuleConfig = {}
BigWorld_DetectModuleConfig.WidgetPanelList = {
  {
    WidgetName = "UMG_DetectCaseListMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_Detect/UMG_DetectCaseListMain.UMG_DetectCaseListMain_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_Detect/Controller/c_UMG_DetectCaseListMain"
  },
  {
    WidgetName = "UMG_DetectCaseMain",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/MainModule_BigWorld/SM_BW_Detect/UMG_DetectCaseMain.UMG_DetectCaseMain_C",
    ZOrder = 0,
    LuaFile = "Module/MainModule_BigWorld/SM_BW_Detect/Controller/c_UMG_DetectCaseMain"
  }
}
BigWorld_DetectModuleConfig.KeyCodeMouse0 = UE.ELogicKey.LK_Key_Mouse2
BigWorld_DetectModuleConfig.KeyCodeO = UE.ELogicKey.LK_Key_Q
return BigWorld_DetectModuleConfig

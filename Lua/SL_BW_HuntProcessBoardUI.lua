local SL_BW_HuntProcessBoardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_HuntProcessBoardUI.value = {
  {
    SystemName = "FlowChartDataSystem",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/ModuleSystem/s_BW_HPUI_FlowChartDataSystem"
  },
  {
    SystemName = "RightPanelSystem",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_HuntProcessBoardUI/ModuleSystem/s_BW_HPUI_RightPanelSystem"
  }
}
return SL_BW_HuntProcessBoardUI

local SL_BW_InspectItemUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_InspectItemUI.value = {
  {
    SystemName = "InspectItemUISystem",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_InspectItemUI/ModuleSystem/s_BW_IIUI_InspectItemUISystem"
  },
  {
    SystemName = "CaseInspectInput",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_InspectItemUI/ModuleSystem/s_BW_IIUI_CaseInspectInput"
  },
  {
    SystemName = "ToolSystem",
    SystemPath = "/Module/MainModule_BigWorld/SM_BW_InspectItemUI/ModuleSystem/s_BW_IIUI_ToolSystem"
  }
}
return SL_BW_InspectItemUI

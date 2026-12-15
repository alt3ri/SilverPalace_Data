local SL_Common_PlatformUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_PlatformUI.value = {
  {
    SystemName = "OperationTip",
    SystemPath = "/Module/CommonSubModule/SubModule_PlatformUI/ModuleSystem/s_CSM_PUI_OperationTip"
  },
  {
    SystemName = "Tab",
    SystemPath = "/Module/CommonSubModule/SubModule_PlatformUI/ModuleSystem/s_CSM_PUI_Tab"
  },
  {
    SystemName = "GenerateWidgetController",
    SystemPath = "/Module/CommonSubModule/SubModule_PlatformUI/ModuleSystem/s_CSM_PUI_GenerateWidgetController"
  }
}
return SL_Common_PlatformUI

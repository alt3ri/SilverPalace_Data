local SL_Common_RedDotUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_RedDotUI.value = {
  {
    SystemName = "RedDotWidgetCreateSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_RedDotUI/ModuleSystem/s_CSM_RDUI_RedDotWidgetCreateSystem"
  },
  {
    SystemName = "RedDotGMDebugSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_RedDotUI/ModuleSystem/s_CSM_RDUI_RedDotGMDebugSystem"
  },
  {
    SystemName = "RedDotWidgetRegisterSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_RedDotUI/ModuleSystem/s_CSM_RDUI_RedDotWidgetRegisterSystem"
  }
}
return SL_Common_RedDotUI

local SL_Common_GachaUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_GachaUI.value = {
  {
    SystemName = "GachaUI",
    SystemPath = "/Module/CommonSubModule/SubModule_GachaUI/ModuleSystem/s_CSM_GUI_GachaUI"
  },
  {
    SystemName = "GachaRecord",
    SystemPath = "/Module/CommonSubModule/SubModule_GachaUI/ModuleSystem/s_CSM_GUI_GachaRecord"
  },
  {
    SystemName = "UILoader",
    SystemPath = "/Module/CommonSubModule/SubModule_GachaUI/ModuleSystem/s_CSM_GUI_UILoader"
  }
}
return SL_Common_GachaUI

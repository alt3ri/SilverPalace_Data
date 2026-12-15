local SL_Common_AffinityUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_AffinityUI.value = {
  {
    SystemName = "AffinityMainUI",
    SystemPath = "/Module/CommonSubModule/SubModule_AffinityUI/ModuleSystem/s_CSM_AUI_AffinityMainUI"
  },
  {
    SystemName = "DisplayController",
    SystemPath = "/Module/CommonSubModule/SubModule_AffinityUI/ModuleSystem/s_CSM_AUI_DisplayController"
  }
}
return SL_Common_AffinityUI

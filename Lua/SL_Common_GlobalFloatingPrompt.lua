local SL_Common_GlobalFloatingPrompt = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_GlobalFloatingPrompt.value = {
  {
    SystemName = "FloatingWindowSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_GlobalFloatingPrompt/ModuleSystem/s_CSM_GFP_FloatingWindowSystem"
  },
  {
    SystemName = "FloatingDescTipManager",
    SystemPath = "/Module/CommonSubModule/SubModule_GlobalFloatingPrompt/ModuleSystem/s_CSM_GFP_FloatingDescTipManager"
  }
}
return SL_Common_GlobalFloatingPrompt

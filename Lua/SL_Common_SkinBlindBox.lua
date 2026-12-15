local SL_Common_SkinBlindBox = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_SkinBlindBox.value = {
  {
    SystemName = "BlindBoxTableReader",
    SystemPath = "/Module/CommonSubModule/SubModule_SkinBlindBox/ModuleSystem/s_CSM_SSB_BlindBoxTableReader"
  },
  {
    SystemName = "SkinBlindBox",
    SystemPath = "/Module/CommonSubModule/SubModule_SkinBlindBox/ModuleSystem/s_CSM_SSB_SkinBlindBox"
  },
  {
    SystemName = "RedDot",
    SystemPath = "/Module/CommonSubModule/SubModule_SkinBlindBox/ModuleSystem/s_CSM_SSB_RedDot"
  },
  {
    SystemName = "GMCommands",
    SystemPath = "/Module/CommonSubModule/SubModule_SkinBlindBox/ModuleSystem/s_CSM_SSB_GMCommands"
  }
}
return SL_Common_SkinBlindBox

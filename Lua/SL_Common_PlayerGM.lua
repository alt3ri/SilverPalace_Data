local SL_Common_PlayerGM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_PlayerGM.value = {
  {
    SystemName = "PlayerGM",
    SystemPath = "/Module/CommonSubModule/SubModule_PlayerGM/ModuleSystem/s_CSM_PGM_PlayerGM"
  },
  {
    SystemName = "PlayerGMUI",
    SystemPath = "/Module/CommonSubModule/SubModule_PlayerGM/ModuleSystem/s_CSM_PGM_PlayerGMUI"
  }
}
return SL_Common_PlayerGM

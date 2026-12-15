local SL_Common_PlayerTutorial = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_PlayerTutorial.value = {
  {
    SystemName = "PlayerTutorialSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_PlayerTutorial/ModuleSystem/s_CSM_PT_PlayerTutorialSystem"
  },
  {
    SystemName = "PlayerTutorialDebug",
    SystemPath = "/Module/CommonSubModule/SubModule_PlayerTutorial/ModuleSystem/s_CSM_PT_PlayerTutorialDebug"
  }
}
return SL_Common_PlayerTutorial

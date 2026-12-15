local SL_Common_Team = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Team.value = {
  {
    SystemName = "TeamUISystem",
    SystemPath = "/Module/CommonSubModule/SubModule_Team/ModuleSystem/s_CSM_T_TeamUISystem"
  },
  {
    SystemName = "TeamCharacterManager",
    SystemPath = "/Module/CommonSubModule/SubModule_Team/ModuleSystem/s_CSM_T_TeamCharacterManager"
  }
}
return SL_Common_Team

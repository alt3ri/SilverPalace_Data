local SL_Common_IntelCenter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_IntelCenter.value = {
  {
    SystemName = "Stamina",
    SystemPath = "/Module/CommonSubModule/SubModule_IntelCenter/ModuleSystem/s_CSM_IC_Stamina"
  },
  {
    SystemName = "Gameplay",
    SystemPath = "/Module/CommonSubModule/SubModule_IntelCenter/ModuleSystem/s_CSM_IC_Gameplay"
  },
  {
    SystemName = "CharacterNetwork",
    SystemPath = "/Module/CommonSubModule/SubModule_IntelCenter/ModuleSystem/s_CSM_IC_CharacterNetwork"
  },
  {
    SystemName = "Collect",
    SystemPath = "/Module/CommonSubModule/SubModule_IntelCenter/ModuleSystem/s_CSM_IC_Collect"
  }
}
return SL_Common_IntelCenter

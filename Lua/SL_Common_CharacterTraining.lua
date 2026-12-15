local SL_Common_CharacterTraining = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_CharacterTraining.value = {
  {
    SystemName = "Data",
    SystemPath = "/Module/CommonSubModule/SubModule_CharacterTraining/ModuleSystem/s_CSM_CT_Data"
  },
  {
    SystemName = "Sequence",
    SystemPath = "/Module/CommonSubModule/SubModule_CharacterTraining/ModuleSystem/s_CSM_CT_Sequence"
  },
  {
    SystemName = "Switcher",
    SystemPath = "/Module/CommonSubModule/SubModule_CharacterTraining/ModuleSystem/s_CSM_CT_Switcher"
  }
}
return SL_Common_CharacterTraining

local SL_Common_PassiveObject = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_PassiveObject.value = {
  {
    SystemName = "PassiveObject",
    SystemPath = "Module/CommonSubModule/SubModule_PassiveObject/ModuleSystem/s_Common_PassiveObject"
  },
  {
    SystemName = "TODFeature",
    SystemPath = "Module/CommonSubModule/SubModule_PassiveObject/ModuleSystem/s_CSM_PO_TODFeature"
  }
}
return SL_Common_PassiveObject

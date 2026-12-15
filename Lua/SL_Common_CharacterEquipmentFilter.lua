local SL_Common_CharacterEquipmentFilter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_CharacterEquipmentFilter.value = {
  {
    SystemName = "CharacterEquipmentFilterSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_CharacterEquipmentFilter/ModuleSystem/s_CSM_CEF_CharacterEquipmentFilterSystem"
  },
  {
    SystemName = "CoreEquipmentFilterSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_CharacterEquipmentFilter/ModuleSystem/s_CSM_CEF_CoreEquipmentFilterSystem"
  }
}
return SL_Common_CharacterEquipmentFilter

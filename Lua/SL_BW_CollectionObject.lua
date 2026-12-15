local SL_BW_CollectionObject = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_BW_CollectionObject.value = {
  {
    SystemName = "CollectionSystem",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/s_BW_CO_CollectionSystem"
  },
  {
    SystemName = "WorldCollectionSystem",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/s_BW_CO_WorldCollectionSystem"
  },
  {
    SystemName = "DynamicCollectionSystem",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/s_BW_CO_DynamicCollectionSystem"
  },
  {
    SystemName = "CollectionUISystem",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/s_BW_CO_CollectionUISystem"
  },
  {
    SystemName = "EnrichmentAreaTrack",
    SystemPath = "Module/MainModule_BigWorld/SM_BW_CollectionObject/ModuleSystem/s_BW_CO_EnrichmentAreaTrack"
  }
}
return SL_BW_CollectionObject

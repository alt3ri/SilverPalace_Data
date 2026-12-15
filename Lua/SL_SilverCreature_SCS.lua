local SL_SilverCreature_SCS = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_SilverCreature_SCS.value = {
  {
    SystemName = "SCSSystem",
    SystemPath = "Module/CommonSubModule/SubModule_SilverCreature/ModuleSystem/s_Common_SPSilverCreatureSummoned"
  },
  {
    SystemName = "SCData",
    SystemPath = "/Module/CommonSubModule/SubModule_SilverCreature/ModuleSystem/s_CSM_SC_SCData"
  },
  {
    SystemName = "UIEventDispatcher",
    SystemPath = "/Module/CommonSubModule/SubModule_SilverCreature/ModuleSystem/s_CSM_SC_UIEventDispatcher"
  }
}
return SL_SilverCreature_SCS

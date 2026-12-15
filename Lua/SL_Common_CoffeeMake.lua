local SL_Common_CoffeeMake = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_CoffeeMake.value = {
  {
    SystemName = "CoffeeMakeSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/s_CSM_CM_CoffeeMakeSystem"
  },
  {
    SystemName = "CoffeeMakeProcessV2",
    SystemPath = "/Module/CommonSubModule/SubModule_CoffeeMake/ModuleSystem/s_CSM_CM_CoffeeMakeProcessV2"
  }
}
return SL_Common_CoffeeMake

local SL_Common_Affix = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Affix.value = {
  {
    SystemName = "ExpressionParser",
    SystemPath = "/Module/CommonSubModule/SubModule_Affix/ModuleSystem/s_CSM_A_ExpressionParser"
  },
  {
    SystemName = "AffixSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_Affix/ModuleSystem/s_CSM_A_AffixSystem"
  },
  {
    SystemName = "AffixCollector",
    SystemPath = "/Module/CommonSubModule/SubModule_Affix/ModuleSystem/s_CSM_A_AffixCollector"
  }
}
return SL_Common_Affix

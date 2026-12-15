local SL_Common_QAGM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_QAGM.value = {
  {
    SystemName = "QAGMProfileSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_QAGM/ModuleSystem/s_CSM_QAGM_ProfileSystem"
  },
  {
    SystemName = "QAGMTriggerSystem",
    SystemPath = "/Module/CommonSubModule/SubModule_QAGM/ModuleSystem/s_CSM_QAGM_TriggerSystem"
  },
  {
    SystemName = "QAGMOperator",
    SystemPath = "/Module/CommonSubModule/SubModule_QAGM/ModuleSystem/s_CSM_QAGM_Operator"
  },
  {
    SystemName = "QAGMStableIdAllocator",
    SystemPath = "/Module/CommonSubModule/SubModule_QAGM/ModuleSystem/s_CSM_QAGM_StableIdAllocator"
  },
  {
    SystemName = "QAGMMacroRegistry",
    SystemPath = "/Module/CommonSubModule/SubModule_QAGM/ModuleSystem/s_CSM_QAGM_MacroRegistry"
  },
  {
    SystemName = "QAGMLayoutAdapter",
    SystemPath = "/Module/CommonSubModule/SubModule_QAGM/ModuleSystem/s_CSM_QAGM_LayoutAdapter"
  },
  {
    SystemName = "QAGMExecutionService",
    SystemPath = "/Module/CommonSubModule/SubModule_QAGM/ModuleSystem/s_CSM_QAGM_ExecutionService"
  }
}
return SL_Common_QAGM

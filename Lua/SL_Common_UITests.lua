local SL_Common_UITests = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_UITests.value = {
  {
    SystemName = "FlowManager",
    SystemPath = "/Module/CommonSubModule/SubModule_UITests/ModuleSystem/s_CSM_UIT_FlowManager"
  },
  {
    SystemName = "ActionManager",
    SystemPath = "/Module/CommonSubModule/SubModule_UITests/ModuleSystem/s_CSM_UIT_ActionManager"
  },
  {
    SystemName = "StepManager",
    SystemPath = "/Module/CommonSubModule/SubModule_UITests/ModuleSystem/s_CSM_UIT_StepManager"
  }
}
return SL_Common_UITests

local SL_Common_Scenario = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemList)
SL_Common_Scenario.value = {
  {
    SystemName = "ScenarioSys",
    SystemPath = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/s_Common_Scenario"
  },
  {
    SystemName = "ScenarioUISys",
    SystemPath = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/s_Common_ScenarioUI"
  },
  {
    SystemName = "MultiTextStory",
    SystemPath = "Module/CommonSubModule/SubModule_Scenario/ModuleSystem/ScenarioTest/s_Common_MultiTextStory"
  },
  {
    SystemName = "Dialogue",
    SystemPath = "/Module/CommonSubModule/SubModule_Scenario/ModuleSystem/s_CSM_S_Dialogue"
  },
  {
    SystemName = "ScenarioGM",
    SystemPath = "/Module/CommonSubModule/SubModule_Scenario/ModuleSystem/s_CSM_S_ScenarioGM"
  }
}
return SL_Common_Scenario

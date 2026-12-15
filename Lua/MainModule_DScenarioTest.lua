local MainModule_DScenarioTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_DScenarioTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_DScenarioTest/MainModuleConfig_DScenarioTest"):New()
MainModule_DScenarioTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_DScenarioTest/SubModuleList_DScenarioTest"):New()

function MainModule_DScenarioTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_DScenarioTest:OnInitialize(FromModule, ToModule)
end

return MainModule_DScenarioTest

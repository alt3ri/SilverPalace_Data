local SM_DST_DScenarioTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_DST_DScenarioTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_DScenarioTest/SM_DST_DScenarioTest/SMC_DST_DScenarioTest"):New()
SM_DST_DScenarioTest.SystemListConfig = _SP.MakeClass("Module/MainModule_DScenarioTest/SM_DST_DScenarioTest/SL_DST_DScenarioTest"):New()

function SM_DST_DScenarioTest:OnInitialize(MainModuleConfig)
end

function SM_DST_DScenarioTest:OnUnInitialize()
end

return SM_DST_DScenarioTest

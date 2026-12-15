local SM_CIT_CaseInspectTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_CIT_CaseInspectTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_CaseInspectTest/SM_CIT_CaseInspectTest/SMC_CIT_CaseInspectTest"):New()
SM_CIT_CaseInspectTest.SystemListConfig = _SP.MakeClass("Module/MainModule_CaseInspectTest/SM_CIT_CaseInspectTest/SL_CIT_CaseInspectTest"):New()

function SM_CIT_CaseInspectTest:OnConstruct(MainModuleConfig)
end

function SM_CIT_CaseInspectTest:OnInitialize(MainModuleConfig)
end

function SM_CIT_CaseInspectTest:OnUnInitialize()
end

return SM_CIT_CaseInspectTest

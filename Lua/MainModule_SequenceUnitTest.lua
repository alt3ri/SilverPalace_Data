local MainModule_SequenceUnitTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_SequenceUnitTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_SequenceUnitTest/MainModuleConfig_SequenceUnitTest"):New()
MainModule_SequenceUnitTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_SequenceUnitTest/SubModuleList_SequenceUnitTest"):New()

function MainModule_SequenceUnitTest:OnConstruct()
end

function MainModule_SequenceUnitTest:OnInitialize()
end

function MainModule_SequenceUnitTest:OnUnInitialize()
end

return MainModule_SequenceUnitTest

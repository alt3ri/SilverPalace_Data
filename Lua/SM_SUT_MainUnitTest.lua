local SM_SUT_MainUnitTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_SUT_MainUnitTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_SequenceUnitTest/SM_SUT_MainUnitTest/SMC_SUT_MainUnitTest"):New()
SM_SUT_MainUnitTest.SystemListConfig = _SP.MakeClass("Module/MainModule_SequenceUnitTest/SM_SUT_MainUnitTest/SL_SUT_MainUnitTest"):New()

function SM_SUT_MainUnitTest:OnInitialize(MainModuleConfig)
end

function SM_SUT_MainUnitTest:OnUnInitialize()
end

function SM_SUT_MainUnitTest:NeedAutoTickSystem()
  return true
end

return SM_SUT_MainUnitTest

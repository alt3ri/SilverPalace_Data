local SM_UT_SpineTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_SpineTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_SpineTest/SMC_UT_SpineTest"):New()
SM_UT_SpineTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_SpineTest/SL_UT_SpineTest"):New()

function SM_UT_SpineTest:OnInitialize(MainModuleConfig)
end

function SM_UT_SpineTest:OnUnInitialize()
end

function SM_UT_SpineTest:DoTest()
  self:OpenWidget("UMG_SpineTest")
end

return SM_UT_SpineTest

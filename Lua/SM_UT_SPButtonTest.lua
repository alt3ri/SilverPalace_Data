local SM_UT_SPButtonTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_SPButtonTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_SPButtonTest/SMC_UT_SPButtonTest"):New()
SM_UT_SPButtonTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_SPButtonTest/SL_UT_SPButtonTest"):New()

function SM_UT_SPButtonTest:OnInitialize(MainModuleConfig)
end

function SM_UT_SPButtonTest:OnUnInitialize()
end

function SM_UT_SPButtonTest:NeedAutoTickSystem()
  return false
end

function SM_UT_SPButtonTest:DoTest()
  self:OpenWidget("UMG_SPButtonTest_Main")
end

return SM_UT_SPButtonTest

local SM_UT_PageViewTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_PageViewTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_PageViewTest/SMC_UT_PageViewTest"):New()
SM_UT_PageViewTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_PageViewTest/SL_UT_PageViewTest"):New()

function SM_UT_PageViewTest:OnInitialize(MainModuleConfig)
end

function SM_UT_PageViewTest:OnUnInitialize()
end

function SM_UT_PageViewTest:DoTest()
  self:OpenWidget("UMG_PageViewTest_Main")
end

return SM_UT_PageViewTest

local SM_UT_FontLocalizationTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_FontLocalizationTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FontLocalizationTest/SMC_UT_FontLocalizationTest"):New()
SM_UT_FontLocalizationTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FontLocalizationTest/SL_UT_FontLocalizationTest"):New()

function SM_UT_FontLocalizationTest:OnInitialize(MainModuleConfig)
end

function SM_UT_FontLocalizationTest:OnUnInitialize()
end

function SM_UT_FontLocalizationTest:NeedAutoTickSystem()
  return false
end

function SM_UT_FontLocalizationTest:DoTest()
  self:OpenWidget("UMG_FontLocalizationTest_Main")
end

return SM_UT_FontLocalizationTest

local SM_UT_ProgressBarTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_ProgressBarTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_ProgressBarTest/SMC_UT_ProgressBarTest"):New()
SM_UT_ProgressBarTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_ProgressBarTest/SL_UT_ProgressBarTest"):New()

function SM_UT_ProgressBarTest:OnInitialize(MainModuleConfig)
end

function SM_UT_ProgressBarTest:OnUnInitialize()
end

function SM_UT_ProgressBarTest:NeedAutoTickSystem()
  return false
end

function SM_UT_ProgressBarTest:DoTest()
  self:OpenWidget("UMG_ProgressBarTest_Main")
end

return SM_UT_ProgressBarTest

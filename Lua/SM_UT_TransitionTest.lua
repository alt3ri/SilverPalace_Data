local SM_UT_TransitionTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_TransitionTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_TransitionTest/SMC_UT_TransitionTest"):New()
SM_UT_TransitionTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_TransitionTest/SL_UT_TransitionTest"):New()

function SM_UT_TransitionTest:OnInitialize(MainModuleConfig)
end

function SM_UT_TransitionTest:OnUnInitialize()
end

function SM_UT_TransitionTest:NeedAutoTickSystem()
  return false
end

function SM_UT_TransitionTest:DoTest()
  self:OpenWidget("UMG_TransitionTest_Main")
end

return SM_UT_TransitionTest

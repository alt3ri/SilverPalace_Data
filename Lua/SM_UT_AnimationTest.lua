local SM_UT_AnimationTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_AnimationTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_AnimationTest/SMC_UT_AnimationTest"):New()
SM_UT_AnimationTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_AnimationTest/SL_UT_AnimationTest"):New()

function SM_UT_AnimationTest:OnInitialize(MainModuleConfig)
end

function SM_UT_AnimationTest:OnUnInitialize()
end

function SM_UT_AnimationTest:NeedAutoTickSystem()
  return false
end

function SM_UT_AnimationTest:DoTest()
  self:OpenWidget("UMG_AnimationTest_Main")
end

return SM_UT_AnimationTest

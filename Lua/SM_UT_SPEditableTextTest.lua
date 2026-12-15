local SM_UT_SPEditableTextTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_SPEditableTextTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_SPEditableTextTest/SMC_UT_SPEditableTextTest"):New()
SM_UT_SPEditableTextTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_SPEditableTextTest/SL_UT_SPEditableTextTest"):New()

function SM_UT_SPEditableTextTest:OnInitialize(MainModuleConfig)
end

function SM_UT_SPEditableTextTest:OnUnInitialize()
end

function SM_UT_SPEditableTextTest:NeedAutoTickSystem()
  return false
end

function SM_UT_SPEditableTextTest:DoTest()
  self:OpenWidget("UMG_SPEditableTextTest_Main")
end

return SM_UT_SPEditableTextTest

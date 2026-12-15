local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local SM_UT_Match3GameTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_Match3GameTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_Match3GameTest/SMC_UT_Match3GameTest"):New()
SM_UT_Match3GameTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_Match3GameTest/SL_UT_Match3GameTest"):New()

function SM_UT_Match3GameTest:OnInitialize(MainModuleConfig)
end

function SM_UT_Match3GameTest:OnUnInitialize()
end

function SM_UT_Match3GameTest:NeedAutoTickSystem()
  return false
end

function SM_UT_Match3GameTest:DoTest()
  self:OpenWidget("UMG_Match3GameTest_Main")
end

return Match3Failure.Expose(SM_UT_Match3GameTest)

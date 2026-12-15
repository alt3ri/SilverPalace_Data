local SM_UT_MoviePlayerPanelTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_MoviePlayerPanelTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_MoviePlayerPanelTest/SMC_UT_MoviePlayerPanelTest"):New()
SM_UT_MoviePlayerPanelTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_MoviePlayerPanelTest/SL_UT_MoviePlayerPanelTest"):New()

function SM_UT_MoviePlayerPanelTest:OnInitialize(MainModuleConfig)
end

function SM_UT_MoviePlayerPanelTest:OnUnInitialize()
end

function SM_UT_MoviePlayerPanelTest:DoTest()
  self:OpenWidget("UMG_MoviePlayerPanelTest_Main")
end

function SM_UT_MoviePlayerPanelTest:NeedAutoTickSystem()
  return true
end

return SM_UT_MoviePlayerPanelTest

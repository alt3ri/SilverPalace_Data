local SM_UT_ViewTimeAnimPanelTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_ViewTimeAnimPanelTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_ViewTimeAnimPanelTest/SMC_UT_ViewTimeAnimPanelTest"):New()
SM_UT_ViewTimeAnimPanelTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_ViewTimeAnimPanelTest/SL_UT_ViewTimeAnimPanelTest"):New()

function SM_UT_ViewTimeAnimPanelTest:OnInitialize(MainModuleConfig)
end

function SM_UT_ViewTimeAnimPanelTest:OnUnInitialize()
end

function SM_UT_ViewTimeAnimPanelTest:NeedAutoTickSystem()
  return false
end

function SM_UT_ViewTimeAnimPanelTest:DoTest()
  self:OpenWidget("UMG_ViewTimeAnimPanelTest_Main")
end

return SM_UT_ViewTimeAnimPanelTest

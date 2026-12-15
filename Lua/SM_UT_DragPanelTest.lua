local SM_UT_DragPanelTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_DragPanelTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_DragPanelTest/SMC_UT_DragPanelTest"):New()
SM_UT_DragPanelTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_DragPanelTest/SL_UT_DragPanelTest"):New()

function SM_UT_DragPanelTest:OnInitialize(MainModuleConfig)
end

function SM_UT_DragPanelTest:OnUnInitialize()
end

function SM_UT_DragPanelTest:DoTest()
  self:OpenWidget("UMG_DragPanelTest_Main")
end

return SM_UT_DragPanelTest

local SM_UT_FixedSectorTouchWidgetTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_FixedSectorTouchWidgetTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FixedSectorTouchWidgetTest/SMC_UT_FixedSectorTouchWidgetTest"):New()
SM_UT_FixedSectorTouchWidgetTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FixedSectorTouchWidgetTest/SL_UT_FixedSectorTouchWidgetTest"):New()

function SM_UT_FixedSectorTouchWidgetTest:OnInitialize(MainModuleConfig)
end

function SM_UT_FixedSectorTouchWidgetTest:OnUnInitialize()
end

function SM_UT_FixedSectorTouchWidgetTest:NeedAutoTickSystem()
  return false
end

function SM_UT_FixedSectorTouchWidgetTest:DoTest()
  self:OpenWidget("UMG_FixedSectorTouchWidgetTest_Main")
end

return SM_UT_FixedSectorTouchWidgetTest

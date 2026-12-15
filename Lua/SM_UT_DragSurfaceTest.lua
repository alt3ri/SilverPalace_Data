local SM_UT_DragSurfaceTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_DragSurfaceTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_DragSurfaceTest/SMC_UT_DragSurfaceTest"):New()
SM_UT_DragSurfaceTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_DragSurfaceTest/SL_UT_DragSurfaceTest"):New()

function SM_UT_DragSurfaceTest:OnInitialize(MainModuleConfig)
end

function SM_UT_DragSurfaceTest:OnUnInitialize()
end

function SM_UT_DragSurfaceTest:DoTest()
  self:OpenWidget("UMG_DragSurfaceTest_Main")
end

return SM_UT_DragSurfaceTest

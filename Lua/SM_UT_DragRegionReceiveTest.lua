local SM_UT_DragRegionReceiveTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_DragRegionReceiveTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_DragRegionReceiveTest/SMC_UT_DragRegionReceiveTest"):New()
SM_UT_DragRegionReceiveTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_DragRegionReceiveTest/SL_UT_DragRegionReceiveTest"):New()

function SM_UT_DragRegionReceiveTest:OnInitialize(MainModuleConfig)
end

function SM_UT_DragRegionReceiveTest:OnUnInitialize()
end

function SM_UT_DragRegionReceiveTest:NeedAutoTickSystem()
  return false
end

function SM_UT_DragRegionReceiveTest:DoTest()
  self:OpenWidget("UMG_DragRegionReceiveTest_Main")
end

return SM_UT_DragRegionReceiveTest

local SM_UT_FireWorksViewTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_FireWorksViewTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FireWorksViewTest/SMC_UT_FireWorksViewTest"):New()
SM_UT_FireWorksViewTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_FireWorksViewTest/SL_UT_FireWorksViewTest"):New()

function SM_UT_FireWorksViewTest:OnInitialize(MainModuleConfig)
end

function SM_UT_FireWorksViewTest:OnUnInitialize()
  self.ActivePuzzleController = nil
end

function SM_UT_FireWorksViewTest:NeedAutoTickSystem()
  return true
end

function SM_UT_FireWorksViewTest:NeedAutoTickSubModule()
  return true
end

function SM_UT_FireWorksViewTest:OnCoreTick(DeltaTime)
  local Controller = self.ActivePuzzleController
  if nil ~= Controller then
    Controller:_OnSessionTick(DeltaTime)
  end
end

function SM_UT_FireWorksViewTest:DoTest()
  self:OpenWidget("UMG_FireWorksViewTest_Main")
end

return SM_UT_FireWorksViewTest

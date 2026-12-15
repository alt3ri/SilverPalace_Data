local SM_UT_BattleNumericTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_BattleNumericTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_BattleNumericTest/SMC_UT_BattleNumericTest"):New()
SM_UT_BattleNumericTest.SystemListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_BattleNumericTest/SL_UT_BattleNumericTest"):New()

function SM_UT_BattleNumericTest:OnInitialize(MainModuleConfig)
end

function SM_UT_BattleNumericTest:OnUnInitialize()
end

function SM_UT_BattleNumericTest:NeedAutoTickSystem()
  return false
end

function SM_UT_BattleNumericTest:DoTest()
  self:OpenWidget("UMG_BattleNumericTest_Main")
end

return SM_UT_BattleNumericTest

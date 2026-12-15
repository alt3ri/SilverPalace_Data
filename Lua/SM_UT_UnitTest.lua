local SM_UT_UnitTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_UT_UnitTest.SubModuleConfig = require("Module/MainModule_UnitTest/SM_UT_UnitTest/SMC_UT_UnitTest")
SM_UT_UnitTest.SystemListConfig = require("Module/MainModule_UnitTest/SM_UT_UnitTest/SL_UT_UnitTest")

function SM_UT_UnitTest:OnInitialize(MainModuleConfig)
end

function SM_UT_UnitTest:OnSubModuleActive()
  _SP.Logger.LogWithGFrameNumber("123 : " .. UE.USPGameLuaFunctionLibrary.ELogicKeyToString(8))
  self:GetViewModel():OpenWidget("UMG_UnitTest_Main")
end

function SM_UT_UnitTest:NeedAutoTickSubModule()
  return true
end

function SM_UT_UnitTest:NeedAutoTickSystem()
  return true
end

return SM_UT_UnitTest

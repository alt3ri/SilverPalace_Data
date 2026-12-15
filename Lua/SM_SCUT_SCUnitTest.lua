local SM_SCUT_SCUnitTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_SCUT_SCUnitTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_MonsterTraining/SM_SCUT_SCUnitTest/SMC_SCUT_SCUnitTest"):New()
SM_SCUT_SCUnitTest.SystemListConfig = _SP.MakeClass("Module/MainModule_MonsterTraining/SM_SCUT_SCUnitTest/SL_SCUT_SCUnitTest"):New()

function SM_SCUT_SCUnitTest:OnInitialize(MainModuleConfig)
end

function SM_SCUT_SCUnitTest:OnUnInitialize()
end

return SM_SCUT_SCUnitTest

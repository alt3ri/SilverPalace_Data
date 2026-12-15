local SM_PTT_CombatUnitTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_PTT_CombatUnitTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_PlayerTutorialTest/SM_PTT_CombatUnitTest/SMC_PTT_CombatUnitTest"):New()
SM_PTT_CombatUnitTest.SystemListConfig = _SP.MakeClass("Module/MainModule_PlayerTutorialTest/SM_PTT_CombatUnitTest/SL_PTT_CombatUnitTest"):New()

function SM_PTT_CombatUnitTest:OnInitialize(MainModuleConfig)
end

function SM_PTT_CombatUnitTest:OnUnInitialize()
end

return SM_PTT_CombatUnitTest

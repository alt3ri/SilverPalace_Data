local SM_BT_BattleTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BT_BattleTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_BattleTest/SM_BT_BattleTest/SMC_BT_BattleTest"):New()
SM_BT_BattleTest.SystemListConfig = _SP.MakeClass("Module/MainModule_BattleTest/SM_BT_BattleTest/SL_BT_BattleTest"):New()

function SM_BT_BattleTest:OnInitialize(MainModuleConfig)
end

function SM_BT_BattleTest:OnUnInitialize()
end

return SM_BT_BattleTest

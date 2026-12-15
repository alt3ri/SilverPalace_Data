local MainModule_CommonBattleTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_CommonBattleTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_CommonBattleTest/MainModuleConfig_CommonBattleTest"):New()
MainModule_CommonBattleTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_CommonBattleTest/SubModuleList_CommonBattleTest"):New()

function MainModule_CommonBattleTest:OnConstruct()
end

function MainModule_CommonBattleTest:OnInitialize()
end

function MainModule_CommonBattleTest:OnUnInitialize(FromModule, ToModule)
end

return MainModule_CommonBattleTest

local MainModule_BattleArea = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_BattleArea.MainModuleConfig = _SP.MakeClass("Module/MainModule_BattleArea/MainModuleConfig_BattleArea"):New()
MainModule_BattleArea.SubModuleListConfig = _SP.MakeClass("Module/MainModule_BattleArea/SubModuleList_BattleArea"):New()

function MainModule_BattleArea:OnConstruct()
end

function MainModule_BattleArea:OnInitialize()
end

function MainModule_BattleArea:OnUnInitialize(FromModule, ToModule)
end

return MainModule_BattleArea

local MonsterTrainingModule = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MonsterTrainingModule.MainModuleConfig = _SP.MakeClass("Module/MainModule_MonsterTraining/MainModuleConfig_MonsterTraining"):New()
MonsterTrainingModule.SubModuleListConfig = _SP.MakeClass("Module/MainModule_MonsterTraining/SubModuleList_MonsterTraining"):New()

function MonsterTrainingModule:OnConstruct()
end

function MonsterTrainingModule:OnInitialize()
end

function MonsterTrainingModule:OnUnInitialize(FromModule, ToModule)
end

return MonsterTrainingModule

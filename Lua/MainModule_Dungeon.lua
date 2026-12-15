local MainModule_Dungeon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_Dungeon.MainModuleConfig = _SP.MakeClass("Module/MainModule_Dungeon/MainModuleConfig_Dungeon"):New()
MainModule_Dungeon.SubModuleListConfig = _SP.MakeClass("Module/MainModule_Dungeon/SubModuleList_Dungeon"):New()

function MainModule_Dungeon:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_Dungeon:OnConstruct(...)
end

function MainModule_Dungeon:OnInitialize(FromModule, ToModule)
end

function MainModule_Dungeon:OnUnInitialize()
end

function MainModule_Dungeon:GetDefaultInitializeSubModuleGroup(...)
  return {"CommonUI"}
end

return MainModule_Dungeon

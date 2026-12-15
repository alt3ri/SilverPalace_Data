local MainModule_HorseRace = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_HorseRace.MainModuleConfig = _SP.MakeClass("Module/MainModule_HorseRace/MainModuleConfig_HorseRace"):New()
MainModule_HorseRace.SubModuleListConfig = _SP.MakeClass("Module/MainModule_HorseRace/SubModuleList_HorseRace"):New()

function MainModule_HorseRace:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_HorseRace:OnInitialize(FromModule, ToModule)
end

function MainModule_HorseRace:GetDefaultInitializeSubModuleGroup(...)
  return {"CommonUI"}
end

return MainModule_HorseRace

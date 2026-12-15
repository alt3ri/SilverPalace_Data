local MainModule_DungeonsEnvTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_DungeonsEnvTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_DungeonsEnvTest/MainModuleConfig_DungeonsEnvTest"):New()
MainModule_DungeonsEnvTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_DungeonsEnvTest/SubModuleList_DungeonsEnvTest"):New()

function MainModule_DungeonsEnvTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_DungeonsEnvTest:OnInitialize(FromModule, ToModule)
end

function MainModule_DungeonsEnvTest:GetDefaultInitializeSubModuleGroup(...)
  return {"CommonUI"}
end

return MainModule_DungeonsEnvTest

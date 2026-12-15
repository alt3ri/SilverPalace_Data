local MainModule_SnowballTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_SnowballTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_SnowballTest/MainModuleConfig_SnowballTest"):New()
MainModule_SnowballTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_SnowballTest/SubModuleList_SnowballTest"):New()

function MainModule_SnowballTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_SnowballTest:OnConstruct()
end

function MainModule_SnowballTest:OnInitialize(FromModule, ToModule)
end

function MainModule_SnowballTest:OnUnInitialize()
end

return MainModule_SnowballTest

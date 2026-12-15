local MainModule_VATTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_VATTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_VATTest/MainModuleConfig_VATTest"):New()
MainModule_VATTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_VATTest/SubModuleList_VATTest"):New()

function MainModule_VATTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_VATTest:OnConstruct()
end

function MainModule_VATTest:OnInitialize(FromModule, ToModule)
end

return MainModule_VATTest

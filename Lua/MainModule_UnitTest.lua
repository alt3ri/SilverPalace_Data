local MainModule_UnitTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_UnitTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_UnitTest/MainModuleConfig_UnitTest"):New()
MainModule_UnitTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_UnitTest/SubModuleList_UnitTest"):New()

function MainModule_UnitTest:OnConstruct()
end

function MainModule_UnitTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_UnitTest:OnInitialize(FromModule, ToModule)
  self:DoTest()
end

function MainModule_UnitTest:DoTest()
end

return MainModule_UnitTest

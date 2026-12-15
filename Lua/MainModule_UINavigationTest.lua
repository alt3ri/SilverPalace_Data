local MainModule_UINavigationTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_UINavigationTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_UINavigationTest/MainModuleConfig_UINavigationTest"):New()
MainModule_UINavigationTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_UINavigationTest/SubModuleList_UINavigationTest"):New()

function MainModule_UINavigationTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_UINavigationTest:OnConstruct()
  local fakeNetWorkManager = require("Module/MainModule_UINavigationTest/GlobalSystem/g_UINavigationFakeNetWorkManager"):New()
  fakeNetWorkManager:OnInitialize(_SP.NetWork)
  _SP.NetWork = fakeNetWorkManager
end

function MainModule_UINavigationTest:OnInitialize(FromModule, ToModule)
end

function MainModule_UINavigationTest:GetDefaultInitializeSubModuleGroup(...)
  return {"CommonUI"}
end

return MainModule_UINavigationTest

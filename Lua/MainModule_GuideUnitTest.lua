local MainModule_GuideUnitTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_GuideUnitTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_GuideUnitTest/MainModuleConfig_GuideUnitTest"):New()
MainModule_GuideUnitTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_GuideUnitTest/SubModuleList_GuideUnitTest"):New()

function MainModule_GuideUnitTest:OnConstruct(MainModuleConfig)
  _SP.Logger.Log("MainModule_GuideUnitTest: OnConstruct called")
end

function MainModule_GuideUnitTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_GuideUnitTest:OnInitialize(FromModule, ToModule)
  _SP.Logger.Log("MainModule_GuideUnitTest: OnInitialize called")
  _SP.NetWork:NewConnectObj()
end

return MainModule_GuideUnitTest

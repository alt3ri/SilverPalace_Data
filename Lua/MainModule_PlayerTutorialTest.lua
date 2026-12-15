local MainModule_PlayerTutorialTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_PlayerTutorialTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_PlayerTutorialTest/MainModuleConfig_PlayerTutorialTest"):New()
MainModule_PlayerTutorialTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_PlayerTutorialTest/SubModuleList_PlayerTutorialTest"):New()

function MainModule_PlayerTutorialTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_PlayerTutorialTest:OnInitialize(FromModule, ToModule)
  _SP.WorldStateSystem:OnBattleStartDirectly()
end

return MainModule_PlayerTutorialTest

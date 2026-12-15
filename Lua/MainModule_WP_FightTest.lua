local MainModule_WP_FightTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_WP_FightTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_WP_FightTest/SubModuleList_WP_FightTest"):New()

function MainModule_WP_FightTest:OnConstruct()
end

function MainModule_WP_FightTest:OnInitialize()
  local NoonTimePeriod = 2
  local SunyWeather = 1
  self:GetSubModule("TODModule"):SetTOD(NoonTimePeriod, SunyWeather)
  _SP.WorldStateSystem:OnBattleStartDirectly()
end

function MainModule_WP_FightTest:OnUnInitialize(FromModule, ToModule)
end

return MainModule_WP_FightTest

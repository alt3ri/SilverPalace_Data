local SM_S_StoryScenario = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_S_StoryScenario.SubModuleConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_StoryScenario/SMC_S_StoryScenario"):New()
SM_S_StoryScenario.SystemListConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_StoryScenario/SL_S_StoryScenario"):New()

function SM_S_StoryScenario:OnConstruct(MainModuleConfig)
  local SystemParameters = self.MainModule:GetCurrentSwitcherParamTable()
  self.OwnerSystem = SystemParameters.OwnerSystem
  self.OwnerSystem.GameplayImpl = self.SubSystems.StoryScenarioSystem
  self.SubSystems.StoryScenarioSystem.GameplayID = SystemParameters.GameplayID
end

function SM_S_StoryScenario:OnInitialize(MainModuleConfig)
end

function SM_S_StoryScenario:OnUnInitialize()
end

return SM_S_StoryScenario

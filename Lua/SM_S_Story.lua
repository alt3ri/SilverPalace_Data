local SM_S_Story = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_S_Story.SubModuleConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_Story/SMC_S_Story"):New()
SM_S_Story.SystemListConfig = _SP.MakeClass("Module/MainModule_Story/SM_S_Story/SL_S_Story"):New()

function SM_S_Story:OnConstruct(MainModuleConfig)
end

function SM_S_Story:OnInitialize(MainModuleConfig)
end

function SM_S_Story:OnUnInitialize()
end

function SM_S_Story:Rechallenge()
  self.SubSystems.StorySystem:Rechallenge()
end

function SM_S_Story:QuitGameplay()
  self.SubSystems.StorySystem:QuitGameplay()
end

function SM_S_Story:StartBattle()
  self.SubSystems.StorySystem:StartBattle()
end

return SM_S_Story

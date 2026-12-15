local MainModule_StoryTest = _SP.MakeClass("Module/MainModule_Story/MainModule_Story")
MainModule_StoryTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_StoryTest/MainModuleConfig_StoryTest"):New()
MainModule_StoryTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_StoryTest/SubModuleList_StoryTest"):New()

function MainModule_StoryTest:GetMainModuleConfig()
  return self.MainModuleConfig
end

function MainModule_StoryTest:OnInitialize(FromModule, ToModule)
  MainModule_StoryTest.Super.OnInitialize(self, FromModule, ToModule)
end

return MainModule_StoryTest

local SM_ST_StoryTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_ST_StoryTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_StoryTest/SM_ST_StoryTest/SMC_ST_StoryTest"):New()
SM_ST_StoryTest.SystemListConfig = _SP.MakeClass("Module/MainModule_StoryTest/SM_ST_StoryTest/SL_ST_StoryTest"):New()

function SM_ST_StoryTest:OnConstruct(MainModuleConfig)
end

function SM_ST_StoryTest:OnInitialize(MainModuleConfig)
end

function SM_ST_StoryTest:OnUnInitialize()
end

return SM_ST_StoryTest

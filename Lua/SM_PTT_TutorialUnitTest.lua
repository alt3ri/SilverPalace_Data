local SM_PTT_TutorialUnitTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_PTT_TutorialUnitTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_PlayerTutorialTest/SM_PTT_TutorialUnitTest/SMC_PTT_TutorialUnitTest"):New()
SM_PTT_TutorialUnitTest.SystemListConfig = _SP.MakeClass("Module/MainModule_PlayerTutorialTest/SM_PTT_TutorialUnitTest/SL_PTT_TutorialUnitTest"):New()

function SM_PTT_TutorialUnitTest:OnConstruct(MainModuleConfig)
end

function SM_PTT_TutorialUnitTest:OnInitialize(MainModuleConfig)
end

function SM_PTT_TutorialUnitTest:OnUnInitialize()
end

return SM_PTT_TutorialUnitTest

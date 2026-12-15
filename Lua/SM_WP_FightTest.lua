local SM_WP_FightTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_FightTest.SystemListConfig = _SP.MakeClass("Module/MainModule_WP_FightTest/SM_WP_FightTest/SL_WP_FightTest"):New()
SM_WP_FightTest.SubModuleConfig = _SP.MakeClass("Module/MainModule_WP_FightTest/SM_WP_FightTest/SMC_WP_FightTest"):New()

function SM_WP_FightTest:OnInitialize(MainModuleConfig)
end

function SM_WP_FightTest:OnUnInitialize()
end

return SM_WP_FightTest

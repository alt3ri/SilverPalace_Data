local SM_GUT_GUTUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_GUT_GUTUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_GuideUnitTest/SM_GUT_GUTUI/SMC_GUT_GUTUI"):New()
SM_GUT_GUTUI.SystemListConfig = _SP.MakeClass("Module/MainModule_GuideUnitTest/SM_GUT_GUTUI/SL_GUT_GUTUI"):New()

function SM_GUT_GUTUI:OnInitialize(MainModuleConfig)
end

return SM_GUT_GUTUI

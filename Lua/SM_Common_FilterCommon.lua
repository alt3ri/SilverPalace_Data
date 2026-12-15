local SM_Common_FilterCommon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_FilterCommon.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FilterCommon/SMC_Common_FilterCommon"):New()
SM_Common_FilterCommon.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FilterCommon/SL_Common_FilterCommon"):New()

function SM_Common_FilterCommon:OnInitialize(MainModuleConfig)
end

function SM_Common_FilterCommon:OnUnInitialize()
end

return SM_Common_FilterCommon

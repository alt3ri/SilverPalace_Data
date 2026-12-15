local SM_Common_NameReveal = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_NameReveal.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_NameReveal/SMC_Common_NameReveal"):New()
SM_Common_NameReveal.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_NameReveal/SL_Common_NameReveal"):New()

function SM_Common_NameReveal:OnInitialize(MainModuleConfig)
end

function SM_Common_NameReveal:OnUnInitialize()
end

return SM_Common_NameReveal

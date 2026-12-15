local SM_Common_GameEffect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GameEffect.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GameEffect/SMC_Common_GameEffect"):New()
SM_Common_GameEffect.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_GameEffect/SL_Common_GameEffect"):New()

function SM_Common_GameEffect:OnConstruct(MainModuleConfig)
end

function SM_Common_GameEffect:OnInitialize(MainModuleConfig)
end

function SM_Common_GameEffect:OnUnInitialize()
end

return SM_Common_GameEffect

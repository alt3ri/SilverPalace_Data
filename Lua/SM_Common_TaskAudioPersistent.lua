local SM_Common_TaskAudioPersistent = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TaskAudioPersistent.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskAudioPersistent/SMC_Common_TaskAudioPersistent"):New()
SM_Common_TaskAudioPersistent.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskAudioPersistent/SL_Common_TaskAudioPersistent"):New()

function SM_Common_TaskAudioPersistent:OnConstruct(MainModuleConfig)
end

function SM_Common_TaskAudioPersistent:OnInitialize(MainModuleConfig)
end

function SM_Common_TaskAudioPersistent:OnUnInitialize()
end

return SM_Common_TaskAudioPersistent

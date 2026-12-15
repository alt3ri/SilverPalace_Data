local SM_Common_TeamManagerDebug = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TeamManagerDebug.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TeamManagerDebug/SMC_Common_TeamManagerDebug"):New()
SM_Common_TeamManagerDebug.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TeamManagerDebug/SL_Common_TeamManagerDebug"):New()

function SM_Common_TeamManagerDebug:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("============>SM_Common_TeamManagerDebug:OnInitialize")
end

function SM_Common_TeamManagerDebug:OnUnInitialize()
end

return SM_Common_TeamManagerDebug

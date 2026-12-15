local SM_Common_Reconnect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Reconnect.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Reconnect/SMC_Common_Reconnect"):New()
SM_Common_Reconnect.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Reconnect/SL_Common_Reconnect"):New()

function SM_Common_Reconnect:OnConstruct(MainModuleConfig)
end

function SM_Common_Reconnect:OnInitialize(MainModuleConfig)
end

function SM_Common_Reconnect:NeedAutoTickSystem()
  return true
end

function SM_Common_Reconnect:OnUnInitialize()
end

return SM_Common_Reconnect

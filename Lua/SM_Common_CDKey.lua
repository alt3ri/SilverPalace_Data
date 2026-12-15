local SM_Common_CDKey = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CDKey.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CDKey/SMC_Common_CDKey"):New()
SM_Common_CDKey.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CDKey/SL_Common_CDKey"):New()

function SM_Common_CDKey:OnConstruct(MainModuleConfig)
end

function SM_Common_CDKey:OnInitialize(MainModuleConfig)
end

function SM_Common_CDKey:OnUnInitialize()
end

function SM_Common_CDKey:ReqCDKeyExchange(code)
  return self:GetCDKeySystem():ReqCDKeyExchange(code)
end

function SM_Common_CDKey:RegisterCDKeyExchangeResult(LuaObject, Callback)
  return self:GetCDKeySystem():RegisterCDKeyExchangeResult(LuaObject, Callback)
end

function SM_Common_CDKey:UnRegisterCDKeyExchangeResult(BindID)
  return self:GetCDKeySystem():UnRegisterCDKeyExchangeResult(BindID)
end

function SM_Common_CDKey:GetCDKeySystem()
  return self:GetSubModuleSystem("CDKey")
end

return SM_Common_CDKey

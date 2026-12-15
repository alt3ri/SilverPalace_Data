local SM_Common_PassiveObject = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PassiveObject.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_PassiveObject/SMC_Common_PassiveObject"):New()
SM_Common_PassiveObject.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_PassiveObject/SL_Common_PassiveObject"):New()

function SM_Common_PassiveObject:OnConstruct(MainModuleConfig)
end

function SM_Common_PassiveObject:OnInitialize(MainModuleConfig)
end

function SM_Common_PassiveObject:OnUnInitialize()
end

function SM_Common_PassiveObject:GetInstance(InstanceID)
  return self.SubSystems.PassiveObject:GetInstance(InstanceID)
end

return SM_Common_PassiveObject

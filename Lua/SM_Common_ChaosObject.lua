local SM_Common_ChaosObject = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ChaosObject.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ChaosObject/SMC_Common_ChaosObject"):New()
SM_Common_ChaosObject.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ChaosObject/SL_Common_ChaosObject"):New()

function SM_Common_ChaosObject:OnConstruct(MainModuleConfig)
end

function SM_Common_ChaosObject:OnInitialize(MainModuleConfig)
end

function SM_Common_ChaosObject:OnUnInitialize()
end

function SM_Common_ChaosObject:PrepareChaosObjectActor(InTemplateID)
  self.SubSystems.ChaosObjectManager:PrepareChaosObjectActor(InTemplateID)
end

function SM_Common_ChaosObject:CreateChaosObjectActor(InTransform, InTemplateID)
  self.SubSystems.ChaosObjectManager:CreateChaosObjectActor(InTransform, InTemplateID)
end

function SM_Common_ChaosObject:SetChaosEnable(bEnable)
  self.SubSystems.ChaosObjectManager:SetChaosEnable(bEnable)
end

return SM_Common_ChaosObject

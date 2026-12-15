local SM_Common_SpotLight = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SpotLight.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SpotLight/SMC_Common_SpotLight"):New()
SM_Common_SpotLight.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SpotLight/SL_Common_SpotLight"):New()

function SM_Common_SpotLight:OnConstruct(MainModuleConfig)
end

function SM_Common_SpotLight:OnInitialize(MainModuleConfig)
end

function SM_Common_SpotLight:GetSpotLightSystem()
  return self:GetSubModuleSystem("SpotLightSystem")
end

function SM_Common_SpotLight:AddSpotLight(Key, SpotLightID, CompleteObject, CompleteFunction)
  local SpotLightSystem = self:GetSpotLightSystem()
  if nil == SpotLightSystem then
    return false
  end
  return SpotLightSystem:AddSpotLight(Key, SpotLightID, CompleteObject, CompleteFunction)
end

function SM_Common_SpotLight:RemoveSpotLight(Key)
  local SpotLightSystem = self:GetSpotLightSystem()
  if nil == SpotLightSystem then
    return false
  end
  return SpotLightSystem:RemoveSpotLight(Key)
end

function SM_Common_SpotLight:CheckSpotLight(Key)
  local SpotLightSystem = self:GetSpotLightSystem()
  if nil == SpotLightSystem then
    return false
  end
  return SpotLightSystem:CheckSpotLight(Key)
end

function SM_Common_SpotLight:OnUnInitialize()
end

return SM_Common_SpotLight

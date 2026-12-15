local s_CSM_SL_SpotLight = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local lt_CSM_SL_SpotLightInstance = _SP.MakeClass("Module/CommonSubModule/SubModule_SpotLight/ModuleSystem/lt_CSM_SL_SpotLightInstance")

function s_CSM_SL_SpotLight:OnConstruct()
  self.SpotLightInstances = {}
  self.InteractingSystem = nil
end

function s_CSM_SL_SpotLight:OnInitialize()
end

function s_CSM_SL_SpotLight:AddSpotLight(Key, SpotLightID, CompleteObject, CompleteFunction)
  if not self:IsValidSpotLightKey(Key) then
    _SP.Logger.LogWarn("[SpotLight] s_CSM_SL_SpotLight:AddSpotLight, invalid Key=%s", tostring(Key))
    return false
  end
  if self.SpotLightInstances[Key] ~= nil then
    _SP.Logger.LogWarn("[SpotLight] s_CSM_SL_SpotLight:AddSpotLight, Key already exists, Key=%s", tostring(Key))
    return false
  end
  SpotLightID = tonumber(SpotLightID)
  if nil == SpotLightID or SpotLightID <= 0 then
    _SP.Logger.LogWarn("[SpotLight] s_CSM_SL_SpotLight:AddSpotLight, invalid SpotLightID, Key=%s, SpotLightID=%s", tostring(Key), tostring(SpotLightID))
    return false
  end
  local bHasCompleteObject = nil ~= CompleteObject
  local bHasCompleteFunction = nil ~= CompleteFunction
  if bHasCompleteObject ~= bHasCompleteFunction or bHasCompleteFunction and type(CompleteFunction) ~= "function" then
    _SP.Logger.LogWarn("[SpotLight] s_CSM_SL_SpotLight:AddSpotLight, invalid complete callback, Key=%s", tostring(Key))
    return false
  end
  local Instance = lt_CSM_SL_SpotLightInstance.New(Key, SpotLightID, CompleteObject, CompleteFunction, self)
  self.SpotLightInstances[Key] = Instance
  Instance:Start()
  return true
end

function s_CSM_SL_SpotLight:RemoveSpotLight(Key)
  local Instance = self.SpotLightInstances[Key]
  if nil == Instance then
    return false
  end
  self.SpotLightInstances[Key] = nil
  Instance:Destroy()
  return true
end

function s_CSM_SL_SpotLight:CheckSpotLight(Key)
  return self.SpotLightInstances[Key] ~= nil
end

function s_CSM_SL_SpotLight:GetSpotLightInstance(Key)
  return self.SpotLightInstances[Key]
end

function s_CSM_SL_SpotLight:RemoveFailedSpotLightInstance(Instance)
  local Key = Instance:GetKey()
  if self.SpotLightInstances[Key] == Instance then
    self.SpotLightInstances[Key] = nil
  end
end

function s_CSM_SL_SpotLight:IsValidSpotLightKey(Key)
  if type(Key) ~= "string" then
    return false
  end
  for _, DefinedKey in pairs(self.ParentSubModule.SubModuleConfig.SpotLightKey) do
    if Key == DefinedKey then
      return true
    end
  end
  return false
end

function s_CSM_SL_SpotLight:GetInteractingSystem()
  if self.InteractingSystem ~= nil then
    return self.InteractingSystem
  end
  local InteractingSubModule = self.ParentSubModule.MainModule:GetSubModule("InteractingObjectSubModule")
  if nil ~= InteractingSubModule then
    self.InteractingSystem = InteractingSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  end
  return self.InteractingSystem
end

function s_CSM_SL_SpotLight:OnUnInitialize()
  local Instances = self.SpotLightInstances
  self.SpotLightInstances = {}
  for _, Instance in pairs(Instances) do
    Instance:Destroy()
  end
  self.InteractingSystem = nil
end

return s_CSM_SL_SpotLight

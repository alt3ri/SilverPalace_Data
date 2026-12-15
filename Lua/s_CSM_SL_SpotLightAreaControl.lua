local s_CSM_SL_SpotLightAreaControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Source_AreaChecker = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker

function s_CSM_SL_SpotLightAreaControl:OnConstruct()
  self.SystemFunctionHandle = nil
  self.CurrentAreaInstanceID = nil
  self.CurrentSpotLightID = nil
end

function s_CSM_SL_SpotLightAreaControl:OnInitialize()
  local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SpotLight
  if nil == SystemFunctionType then
    _SP.Logger.LogError("[SpotLight] s_CSM_SL_SpotLightAreaControl:OnInitialize, SystemFunctionType.SpotLight is invalid")
    return
  end
  self.SystemFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(SystemFunctionType)
  if nil == self.SystemFunctionHandle then
    _SP.Logger.LogError("[SpotLight] s_CSM_SL_SpotLightAreaControl:OnInitialize, failed to request SystemFunctionHandle")
    return
  end
  self.SystemFunctionHandle:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnable)
  self.SystemFunctionHandle:RegisterOnSystemFunctionDisable(self, self.OnSystemFunctionDisable)
end

function s_CSM_SL_SpotLightAreaControl:OnUnInitialize()
  if self.SystemFunctionHandle ~= nil then
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionEnable()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionDisable()
    self.SystemFunctionHandle = nil
  end
  self:RemoveAreaControlSpotLight()
end

function s_CSM_SL_SpotLightAreaControl:OnSystemFunctionEnable(Params)
  local EnableParams = nil ~= Params and Params.EnableParams or nil
  local AreaParams = nil ~= EnableParams and EnableParams[Source_AreaChecker] or nil
  if nil == AreaParams then
    self:RemoveAreaControlSpotLight()
    return
  end
  local InstanceID = tonumber(AreaParams.InstanceID)
  local SystemParam = AreaParams.SystemParam
  local SpotLightID = nil ~= SystemParam and tonumber(SystemParam.SpotLightID) or nil
  if nil == InstanceID or nil == SpotLightID or SpotLightID <= 0 then
    _SP.Logger.LogWarn("[SpotLight] s_CSM_SL_SpotLightAreaControl:OnSystemFunctionEnable, invalid AreaControl params, InstanceID=%s, SpotLightID=%s", tostring(AreaParams.InstanceID), tostring(nil ~= SystemParam and SystemParam.SpotLightID or nil))
    self:RemoveAreaControlSpotLight()
    return
  end
  self:ApplyAreaControlSpotLight(InstanceID, SpotLightID)
end

function s_CSM_SL_SpotLightAreaControl:OnSystemFunctionDisable()
  self:RemoveAreaControlSpotLight()
end

function s_CSM_SL_SpotLightAreaControl:ApplyAreaControlSpotLight(InstanceID, SpotLightID)
  local SpotLightKey = self:GetAreaControlSpotLightKey()
  if self.CurrentSpotLightID == SpotLightID and self.ParentSubModule:CheckSpotLight(SpotLightKey) then
    self.CurrentAreaInstanceID = InstanceID
    return
  end
  self:RemoveAreaControlSpotLight()
  self.CurrentAreaInstanceID = InstanceID
  self.CurrentSpotLightID = SpotLightID
  local bAccepted = self.ParentSubModule:AddSpotLight(SpotLightKey, SpotLightID, self, self.OnSpotLightCreateFinished)
  if not bAccepted then
    self.CurrentAreaInstanceID = nil
    self.CurrentSpotLightID = nil
    _SP.Logger.LogWarn("[SpotLight] s_CSM_SL_SpotLightAreaControl:ApplyAreaControlSpotLight, request rejected, InstanceID=%s, SpotLightID=%s", tostring(InstanceID), tostring(SpotLightID))
  end
end

function s_CSM_SL_SpotLightAreaControl:OnSpotLightCreateFinished(Key, bSuccess)
  if bSuccess or self.CurrentSpotLightID == nil then
    return
  end
  self.CurrentAreaInstanceID = nil
  self.CurrentSpotLightID = nil
  _SP.Logger.LogWarn("[SpotLight] s_CSM_SL_SpotLightAreaControl:OnSpotLightCreateFinished, create failed, Key=%s", tostring(Key))
end

function s_CSM_SL_SpotLightAreaControl:RemoveAreaControlSpotLight()
  self.CurrentAreaInstanceID = nil
  self.CurrentSpotLightID = nil
  self.ParentSubModule:RemoveSpotLight(self:GetAreaControlSpotLightKey())
end

function s_CSM_SL_SpotLightAreaControl:GetAreaControlSpotLightKey()
  return self.ParentSubModule.SubModuleConfig.SpotLightKey.AreaControl
end

return s_CSM_SL_SpotLightAreaControl

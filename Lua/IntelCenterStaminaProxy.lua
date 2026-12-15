local IntelCenterStaminaProxy = _SP.MakeClass("Module/CommonSubModule/SubModule_StaminaExchange/Proxy/StaminaProxyBase")

function IntelCenterStaminaProxy:OnConstruct(data_system, stamina_type)
  self._intel_center = data_system:GetOtherSubModule("IntelCenter")
  if self._intel_center == nil then
    _SP.Logger.LogError("IntelCenterStaminaProxy:OnConstruct: SubModule IntelCenter is not loaded")
  end
  IntelCenterStaminaProxy.Super.OnConstruct(self, data_system, stamina_type)
end

function IntelCenterStaminaProxy:_OnIntelCenterStaminaChanged(stamina_current, stamina_before)
  self:_OnUnderlyingChanged(stamina_current, stamina_before)
end

function IntelCenterStaminaProxy:_SubscribeUnderlying()
  if self._intel_center == nil then
    return
  end
  self._stamina_changed_bind_id = self._intel_center:RegisterStaminaChangedDelegate(self, self._OnIntelCenterStaminaChanged)
end

function IntelCenterStaminaProxy:_UnsubscribeUnderlying()
  if self._intel_center == nil then
    return
  end
  self._intel_center:UnRegisterStaminaChangedDelegate(self._stamina_changed_bind_id)
end

function IntelCenterStaminaProxy:GetCurrentCount()
  return self._intel_center ~= nil and self._intel_center:GetCurrentStamina() or 0
end

function IntelCenterStaminaProxy:GetMaxCount()
  local value = self._intel_center ~= nil and self._intel_center:GetStaminaLimit() or nil
  if nil == value then
    _SP.Logger.LogWarn("IntelCenterStaminaProxy:GetMaxCount: GetStaminaLimit returned nil, config may not be ready")
  end
  return value or 0
end

function IntelCenterStaminaProxy:GetRecoverCapacity()
  local value = self._intel_center ~= nil and self._intel_center:GetStaminaCapacity() or nil
  if nil == value then
    _SP.Logger.LogWarn("IntelCenterStaminaProxy:GetRecoverCapacity: GetStaminaCapacity returned nil, config may not be ready")
  end
  return value or 0
end

function IntelCenterStaminaProxy:GetRecoverSeconds()
  local value = self._intel_center ~= nil and self._intel_center:GetStaminaRecoverSeconds() or nil
  if nil == value then
    _SP.Logger.LogWarn("IntelCenterStaminaProxy:GetRecoverSeconds: GetStaminaRecoverSeconds returned nil, config may not be ready")
  end
  return value or math.huge
end

function IntelCenterStaminaProxy:GetRecoverFullTimestamp()
  local value = self._intel_center ~= nil and self._intel_center:GetStaminaRecoverFullTimestamp() or nil
  if nil == value then
    _SP.Logger.LogWarn("IntelCenterStaminaProxy:GetRecoverFullTimestamp: GetStaminaRecoverFullTimestamp returned nil")
  end
  return value or 0
end

return IntelCenterStaminaProxy

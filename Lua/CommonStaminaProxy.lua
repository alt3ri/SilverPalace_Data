local CommonStaminaProxy = _SP.MakeClass("Module/CommonSubModule/SubModule_StaminaExchange/Proxy/StaminaProxyBase")

function CommonStaminaProxy:OnConstruct(data_system, stamina_type)
  CommonStaminaProxy.Super.OnConstruct(self, data_system, stamina_type)
end

function CommonStaminaProxy:_OnCommonStaminaChanged(stamina_current, stamina_before)
  self:_OnUnderlyingChanged(stamina_current, stamina_before)
end

function CommonStaminaProxy:_SubscribeUnderlying()
  self._stamina_cur_bind_id = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self._OnCommonStaminaChanged)
end

function CommonStaminaProxy:_UnsubscribeUnderlying()
  _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self._stamina_cur_bind_id)
end

function CommonStaminaProxy:GetCurrentCount()
  local stamina = _SP.NetWork:GetStaminaCur()
  if nil == stamina then
    _SP.Logger.LogWarn("CommonStaminaProxy:GetCurrentCount: _SP.NetWork:GetStaminaCur returns nil")
  end
  return stamina or 0
end

function CommonStaminaProxy:GetMaxCount()
  local config = _SP.NetWork.ServerGlobalConfig
  local value = config and config.max_stamina
  if nil == value then
    _SP.Logger.LogWarn("CommonStaminaProxy:GetMaxCount: ServerGlobalConfig.max_stamina is nil")
  end
  return value or 0
end

function CommonStaminaProxy:GetRecoverCapacity()
  local config = _SP.NetWork.ServerGlobalConfig
  local value = config and config.stamina_regen_max
  if nil == value then
    _SP.Logger.LogWarn("CommonStaminaProxy:GetRecoverCapacity: ServerGlobalConfig.stamina_regen_max is nil")
  end
  return value or 0
end

function CommonStaminaProxy:GetRecoverSeconds()
  local config = _SP.NetWork.ServerGlobalConfig
  local value = config and config.stamina_regen_interval
  if nil == value then
    _SP.Logger.LogWarn("CommonStaminaProxy:GetRecoverSeconds: ServerGlobalConfig.stamina_regen_interval is nil")
  end
  return value or math.huge
end

function CommonStaminaProxy:GetRecoverFullTimestamp()
  local value = _SP.NetWork:GetPlayerAttrValue(_SP.NetWork.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_FULLTIME)
  if nil == value then
    _SP.Logger.LogWarn("CommonStaminaProxy:GetRecoverFullTimestamp: _SP.NetWork:GetPlayerAttrValue(_SP.NetWork.PlayerAttrType.ENM_PLAYER_ATTR_STAMINA_FULLTIME) returns nil")
  end
  return value and value * 0.001 or 0
end

return CommonStaminaProxy

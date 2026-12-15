local StaminaExchangeMoneyEntry = _SP.MakeClass("Module/CommonSubModule/SubModule_StaminaExchangeUI/Entry/StaminaExchangeEntryBase")

function StaminaExchangeMoneyEntry:OnConstruct(data_system, exchange_id)
  self._exchange_id = exchange_id
  StaminaExchangeMoneyEntry.Super.OnConstruct(self, data_system)
end

function StaminaExchangeMoneyEntry:_GetStaminaExchange()
  local se = self._data_system:GetOtherSubModule("StaminaExchange")
  if nil == se then
    _SP.Logger.LogError("StaminaExchangeMoneyEntry:_GetStaminaExchange: SubModule StaminaExchange not found")
  end
  return se
end

function StaminaExchangeMoneyEntry:_SubscribeUnderlying()
  local se = self:_GetStaminaExchange()
  if nil == se then
    return
  end
  local exchange_config = se:GetExchangeConfig(self._exchange_id, true)
  if nil == exchange_config then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:_SubscribeUnderlying: exchange_config not found for exchange_id = %s", tostring(self._exchange_id))
    return
  end
  local money_type = exchange_config.MoneyType
  if nil == money_type then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:_SubscribeUnderlying: MoneyType is nil for exchange_id = %s", tostring(self._exchange_id))
    return
  end
  local delegate = _SP.NetWork:GetMoneyDelegate(money_type)
  if nil == delegate then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:_SubscribeUnderlying: _SP.NetWork:GetMoneyDelegate(%s) returns nil", tostring(money_type))
    return
  end
  self._bind_id = delegate:Register(self, self._OnUnderlyingChanged)
end

function StaminaExchangeMoneyEntry:_UnsubscribeUnderlying()
  if self._bind_id == nil then
    return
  end
  local se = self:_GetStaminaExchange()
  if nil == se then
    return
  end
  local exchange_config = se:GetExchangeConfig(self._exchange_id, true)
  if nil == exchange_config then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:_UnsubscribeUnderlying: exchange_config not found for exchange_id = %s", tostring(self._exchange_id))
    return
  end
  local money_type = exchange_config.MoneyType
  if nil == money_type then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:_UnsubscribeUnderlying: MoneyType is nil for exchange_id = %s", tostring(self._exchange_id))
    return
  end
  local delegate = _SP.NetWork:GetMoneyDelegate(money_type)
  if nil == delegate then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:_UnsubscribeUnderlying: _SP.NetWork:GetMoneyDelegate(%s) returns nil", tostring(money_type))
    return
  end
  delegate:UnRegister(self._bind_id)
  self._bind_id = nil
end

function StaminaExchangeMoneyEntry:GetItemID()
  local se = self:_GetStaminaExchange()
  if nil == se then
    return 0
  end
  local pdd = self:_GetPlayerDetailData()
  if nil == pdd then
    return 0
  end
  local exchange_config = se:GetExchangeConfig(self._exchange_id)
  if nil == exchange_config then
    return 0
  end
  local money_type = exchange_config.MoneyType
  if nil == money_type then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:GetItemID: MoneyType is nil for exchange_id = %s", tostring(self._exchange_id))
    return 0
  end
  return pdd:GetOtherSubModule("ItemTableReader"):GetMoneyItemID(money_type)
end

function StaminaExchangeMoneyEntry:GetCount()
  local se = self:_GetStaminaExchange()
  if nil == se then
    return 0
  end
  local exchange_config = se:GetExchangeConfig(self._exchange_id, true)
  if nil == exchange_config then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:GetCount: exchange_config not found for exchange_id = %s", tostring(self._exchange_id))
    return 0
  end
  local money_type = exchange_config.MoneyType
  if nil == money_type then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:GetCount: MoneyType is nil for exchange_id = %s", tostring(self._exchange_id))
    return 0
  end
  return _SP.NetWork:GetMoneyAmount(money_type)
end

function StaminaExchangeMoneyEntry:GetSingleCostCount()
  local se = self:_GetStaminaExchange()
  if nil == se then
    return 0
  end
  return se:GetCurrentCostCount(self._exchange_id) or 0
end

function StaminaExchangeMoneyEntry:GetSingleClaimCount()
  local se = self:_GetStaminaExchange()
  if nil == se then
    return 0
  end
  local exchange_config = se:GetExchangeConfig(self._exchange_id, true)
  if nil == exchange_config then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:GetSingleClaimCount: exchange_config not found for exchange_id = %s", tostring(self._exchange_id))
    return 0
  end
  return exchange_config.ExchangeCount or 0
end

function StaminaExchangeMoneyEntry:GetSingleExchangeMaxCount()
  return 1
end

function StaminaExchangeMoneyEntry:GetRemainExchangeCount()
  local se = self:_GetStaminaExchange()
  if nil == se then
    return 0
  end
  return se:GetRemainExchangeCount(self._exchange_id)
end

function StaminaExchangeMoneyEntry:ExecuteExchange(count)
  if count > 1 then
    _SP.Logger.LogWarn("StaminaExchangeMoneyEntry:ExecuteExchange: count = %s > 1, protocol does not support batch exchange yet, sending single request", tostring(count))
  end
  local se = self:_GetStaminaExchange()
  if nil == se then
    return false
  end
  se:Request_Exchange(self._exchange_id)
  return true
end

return StaminaExchangeMoneyEntry

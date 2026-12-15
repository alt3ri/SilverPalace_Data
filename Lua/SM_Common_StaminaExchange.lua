local SM_Common_StaminaExchange = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_StaminaExchange.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_StaminaExchange/SMC_Common_StaminaExchange"):New()
SM_Common_StaminaExchange.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_StaminaExchange/SL_Common_StaminaExchange"):New()

function SM_Common_StaminaExchange:OnConstruct(MainModuleConfig)
  self.DataSystem = self:GetSubModuleSystem("Data")
end

function SM_Common_StaminaExchange:OnInitialize(MainModuleConfig)
end

function SM_Common_StaminaExchange:OnUnInitialize()
end

function SM_Common_StaminaExchange:GetExchangeIDsByStaminaType(stamina_type, out_exchange_id_list, try)
  return self.DataSystem:GetExchangeIDsByStaminaType(stamina_type, out_exchange_id_list, try)
end

function SM_Common_StaminaExchange:GetExchangeConfig(exchange_id, try)
  return self.DataSystem:GetExchangeConfig(exchange_id, try)
end

function SM_Common_StaminaExchange:GetCurrentCostCount(exchange_id, try)
  return self.DataSystem:GetCurrentCostCount(exchange_id, try)
end

function SM_Common_StaminaExchange:GetStaminaProxy(stamina_type, try)
  return self.DataSystem:GetStaminaProxy(stamina_type, try)
end

function SM_Common_StaminaExchange:GetStaminaName(stamina_type)
  local proxy = self.DataSystem:GetStaminaProxy(stamina_type)
  return nil ~= proxy and proxy:GetName() or 0
end

function SM_Common_StaminaExchange:GetStaminaIcon(stamina_type)
  local proxy = self.DataSystem:GetStaminaProxy(stamina_type)
  return nil ~= proxy and proxy:GetIcon() or ""
end

function SM_Common_StaminaExchange:GetStaminaCurrentCount(stamina_type)
  local proxy = self.DataSystem:GetStaminaProxy(stamina_type)
  return nil ~= proxy and proxy:GetCurrentCount() or 0
end

function SM_Common_StaminaExchange:GetStaminaMaxCount(stamina_type)
  local proxy = self.DataSystem:GetStaminaProxy(stamina_type)
  return nil ~= proxy and proxy:GetMaxCount() or 0
end

function SM_Common_StaminaExchange:GetStaminaRecoverCapacity(stamina_type)
  local proxy = self.DataSystem:GetStaminaProxy(stamina_type)
  return nil ~= proxy and proxy:GetRecoverCapacity() or 0
end

function SM_Common_StaminaExchange:GetStaminaRecoverSeconds(stamina_type)
  local proxy = self.DataSystem:GetStaminaProxy(stamina_type)
  return nil ~= proxy and proxy:GetRecoverSeconds() or 0
end

function SM_Common_StaminaExchange:GetStaminaRecoverFullTimestamp(stamina_type)
  local proxy = self.DataSystem:GetStaminaProxy(stamina_type)
  return nil ~= proxy and proxy:GetRecoverFullTimestamp() or 0
end

function SM_Common_StaminaExchange:GetStaminaRestoreItemEffectType(stamina_type)
  local proxy = self.DataSystem:GetStaminaProxy(stamina_type)
  return nil ~= proxy and proxy:GetRestoreItemEffectType() or 0
end

function SM_Common_StaminaExchange:GetStaminaTypeByItemID(item_id, try)
  return self.DataSystem:GetStaminaTypeByItemID(item_id, try)
end

function SM_Common_StaminaExchange:GetExchangeMoneyItemID(exchange_id)
  return self.DataSystem:GetExchangeMoneyItemID(exchange_id)
end

function SM_Common_StaminaExchange:GetCurrentExchangeCount(exchange_id)
  return self.DataSystem:GetCurrentExchangeCount(exchange_id)
end

function SM_Common_StaminaExchange:GetMaxExchangeCount(exchange_id)
  return self.DataSystem:GetMaxExchangeCount(exchange_id)
end

function SM_Common_StaminaExchange:GetRemainExchangeCount(exchange_id)
  return self.DataSystem:GetRemainExchangeCount(exchange_id)
end

function SM_Common_StaminaExchange:CanExchange(exchange_id)
  return self.DataSystem:CanExchange(exchange_id)
end

function SM_Common_StaminaExchange:Request_Exchange(exchange_id, local_resp)
  return self.DataSystem:Request_Exchange(exchange_id, local_resp)
end

function SM_Common_StaminaExchange:RegisterExchangeResultDelegate(lua_object, callback, ...)
  return self.DataSystem:RegisterExchangeResultDelegate(lua_object, callback, ...)
end

function SM_Common_StaminaExchange:UnRegisterExchangeResultDelegate(bind_id)
  self.DataSystem:UnRegisterExchangeResultDelegate(bind_id)
end

function SM_Common_StaminaExchange:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    PopupModule:ShowErrorCodeToast(error_code)
  end
end

return SM_Common_StaminaExchange

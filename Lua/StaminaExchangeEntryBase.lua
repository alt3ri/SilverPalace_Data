local StaminaExchangeEntryBase = {}

function StaminaExchangeEntryBase:OnConstruct(data_system)
  self._data_system = data_system
  self._changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self:_SubscribeUnderlying()
end

function StaminaExchangeEntryBase:OnDestroy()
  self:_UnsubscribeUnderlying()
end

function StaminaExchangeEntryBase:_SubscribeUnderlying()
  _SP.Logger.LogError("StaminaExchangeEntryBase:_SubscribeUnderlying: not implemented by subclass")
end

function StaminaExchangeEntryBase:_UnsubscribeUnderlying()
  _SP.Logger.LogError("StaminaExchangeEntryBase:_UnsubscribeUnderlying: not implemented by subclass")
end

function StaminaExchangeEntryBase:_OnUnderlyingChanged()
  self._changed_delegate:Broadcast()
end

function StaminaExchangeEntryBase:_GetItemTableReader()
  local itr = self._data_system:GetOtherSubModule("ItemTableReader")
  if nil == itr then
    _SP.Logger.LogError("StaminaExchangeEntryBase:_GetItemTableReader: SubModule ItemTableReader not found")
  end
  return itr
end

function StaminaExchangeEntryBase:_GetPlayerDetailData()
  local pdd = self._data_system:GetOtherSubModule("PlayerDetailDataModule")
  if nil == pdd then
    _SP.Logger.LogError("StaminaExchangeEntryBase:_GetPlayerDetailData: SubModule PlayerDetailData not found")
  end
  return pdd
end

function StaminaExchangeEntryBase:_GetItemInfo(item_id)
  local itr = self:_GetItemTableReader()
  return nil ~= itr and itr:GetReadonlyItemInfoById(item_id) or nil
end

function StaminaExchangeEntryBase:GetItemID()
  _SP.Logger.LogError("StaminaExchangeEntryBase:GetItemID: not implemented by subclass")
  return 0
end

function StaminaExchangeEntryBase:GetName()
  local item_info = self:_GetItemInfo(self:GetItemID())
  return nil ~= item_info and _SP.MultiLanguageManager:GetLanguageTransData(item_info.Name) or ""
end

function StaminaExchangeEntryBase:GetIcon()
  local item_info = self:_GetItemInfo(self:GetItemID())
  return nil ~= item_info and item_info.Icon or ""
end

function StaminaExchangeEntryBase:GetCount()
  local pdd = self:_GetPlayerDetailData()
  return nil ~= pdd and pdd:GetItemCount(self:GetItemID()) or 0
end

function StaminaExchangeEntryBase:GetSingleCostCount()
  _SP.Logger.LogError("StaminaExchangeEntryBase:GetSingleCostCount: not implemented by subclass")
  return 0
end

function StaminaExchangeEntryBase:GetSingleClaimCount()
  _SP.Logger.LogError("StaminaExchangeEntryBase:GetSingleClaimCount: not implemented by subclass")
  return 0
end

function StaminaExchangeEntryBase:GetSingleExchangeMaxCount()
  return nil
end

function StaminaExchangeEntryBase:GetRemainExchangeCount()
  return nil
end

function StaminaExchangeEntryBase:ExecuteExchange(count)
  _SP.Logger.LogError("StaminaExchangeEntryBase:ExecuteExchange: not implemented by subclass")
  return false
end

function StaminaExchangeEntryBase:RegisterCountChangedDelegate(lua_object, callback, ...)
  return self._changed_delegate:Register(lua_object, callback, ...)
end

function StaminaExchangeEntryBase:UnRegisterCountChangedDelegate(bind_id)
  self._changed_delegate:UnRegister(bind_id)
end

return StaminaExchangeEntryBase

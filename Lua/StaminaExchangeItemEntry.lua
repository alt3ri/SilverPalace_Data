local StaminaExchangeItemEntry = _SP.MakeClass("Module/CommonSubModule/SubModule_StaminaExchangeUI/Entry/StaminaExchangeEntryBase")

function StaminaExchangeItemEntry:OnConstruct(data_system, item_id)
  self._item_id = item_id
  StaminaExchangeItemEntry.Super.OnConstruct(self, data_system)
end

function StaminaExchangeItemEntry:_SubscribeUnderlying()
  local pdd = self:_GetPlayerDetailData()
  if nil == pdd then
    return
  end
  self._bind_id = pdd:RegisterOnBagItemChanged(self, self._OnBagItemChanged)
end

function StaminaExchangeItemEntry:_OnBagItemChanged(item_data_list)
  if nil == item_data_list then
    return
  end
  local found = false
  for _, item_data in pairs(item_data_list) do
    if item_data.item_id == self._item_id then
      found = true
      break
    end
  end
  if found then
    self:_OnUnderlyingChanged()
  end
end

function StaminaExchangeItemEntry:_UnsubscribeUnderlying()
  if self._bind_id == nil then
    return
  end
  local pdd = self:_GetPlayerDetailData()
  if nil == pdd then
    return
  end
  pdd:UnRegisterOnBagItemChanged(self._bind_id)
  self._bind_id = nil
end

function StaminaExchangeItemEntry:GetItemID()
  return self._item_id
end

function StaminaExchangeItemEntry:GetSingleCostCount()
  return 1
end

function StaminaExchangeItemEntry:GetSingleClaimCount()
  local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, self._item_id)
  return nil ~= item_cfg and nil ~= item_cfg.Param and item_cfg.Param[1] or 0
end

function StaminaExchangeItemEntry:GetSingleExchangeMaxCount()
  local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, self._item_id)
  return nil ~= item_cfg and 0 ~= item_cfg.UseLimit and item_cfg.UseLimit or nil
end

function StaminaExchangeItemEntry:ExecuteExchange(count)
  local pdd = self:_GetPlayerDetailData()
  if nil == pdd then
    return false
  end
  if type(count) ~= "number" then
    _SP.Logger.LogWarn("StaminaExchangeItemEntry:ExecuteExchange: Invalid count = %s", tostring(count))
    return false
  end
  local max_count = self:GetSingleExchangeMaxCount()
  if nil ~= max_count and count > max_count then
    _SP.Logger.LogWarn("StaminaExchangeItemEntry:ExecuteExchange: Can't exchange %s at once", tostring(count))
    return false
  end
  pdd:UseItem(self._item_id, count)
  return true
end

return StaminaExchangeItemEntry

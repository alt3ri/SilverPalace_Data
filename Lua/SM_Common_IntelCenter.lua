local SM_Common_IntelCenter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_IntelCenter.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_IntelCenter/SMC_Common_IntelCenter"):New()
SM_Common_IntelCenter.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_IntelCenter/SL_Common_IntelCenter"):New()

function SM_Common_IntelCenter:OnConstruct(MainModuleConfig)
  self.StaminaSystem = self:GetSubModuleSystem("Stamina")
  self.GameplaySystem = self:GetSubModuleSystem("Gameplay")
  self.CollectSystem = self:GetSubModuleSystem("Collect")
end

function SM_Common_IntelCenter:OnInitialize(MainModuleConfig)
end

function SM_Common_IntelCenter:OnUnInitialize()
end

function SM_Common_IntelCenter:GetStaminaRecoverSeconds()
  return self.StaminaSystem:GetStaminaRecoverSeconds()
end

function SM_Common_IntelCenter:GetStaminaRecoverFullTimestamp()
  return self.StaminaSystem:GetStaminaRecoverFullTimestamp()
end

function SM_Common_IntelCenter:GetStaminaCapacity()
  return self.StaminaSystem:GetStaminaCapacity()
end

function SM_Common_IntelCenter:GetStaminaLimit()
  return self.StaminaSystem:GetStaminaLimit()
end

function SM_Common_IntelCenter:GetStaminaRestoreItemID()
  return self.StaminaSystem:GetStaminaRestoreItemID()
end

function SM_Common_IntelCenter:GetCurrentStamina()
  return self.StaminaSystem:GetCurrentStamina()
end

function SM_Common_IntelCenter:Request_Stamina(no_broadcast, local_resp)
  return self.StaminaSystem:Request_Stamina(no_broadcast, local_resp)
end

function SM_Common_IntelCenter:RegisterStaminaChangedDelegate(lua_object, callback, ...)
  return self.StaminaSystem:RegisterStaminaChangedDelegate(lua_object, callback, ...)
end

function SM_Common_IntelCenter:UnRegisterStaminaChangedDelegate(bind_id)
  self.StaminaSystem:UnRegisterStaminaChangedDelegate(bind_id)
end

function SM_Common_IntelCenter:GetGameplayEntryTable(try)
  return self.GameplaySystem:GetGameplayEntryTable(try)
end

function SM_Common_IntelCenter:GetGameplayEntryConfig(id, try)
  return self.GameplaySystem:GetGameplayEntryConfig(id, try)
end

function SM_Common_IntelCenter:GetGameplayNPCConfig(npc_id, try)
  return self.GameplaySystem:GetGameplayNPCConfig(npc_id, try)
end

function SM_Common_IntelCenter:GetGameplayNPCList(id, try)
  return self.GameplaySystem:GetGameplayNPCList(id, try)
end

function SM_Common_IntelCenter:GetGameplayEntryDataList(no_sort)
  return self.GameplaySystem:GetGameplayEntryDataList(no_sort)
end

function SM_Common_IntelCenter:GetGameplayEntryData(id, try)
  return self.GameplaySystem:GetGameplayEntryData(id, try)
end

function SM_Common_IntelCenter:GetGameplayEntryDataBySystemFunctionType(system_function_type, try)
  return self.GameplaySystem:GetGameplayEntryDataBySystemFunctionType(system_function_type, try)
end

function SM_Common_IntelCenter:GetGameplayEntryDataByNPCID(npc_id, try)
  return self.GameplaySystem:GetGameplayEntryDataByNPCID(npc_id, try)
end

function SM_Common_IntelCenter:IsGameplayFavorite(id, try)
  return self.GameplaySystem:IsGameplayFavorite(id, try)
end

function SM_Common_IntelCenter:IsGameplayFavoriteBySystemFunctionType(system_function_type, try)
  return self.GameplaySystem:IsGameplayFavoriteBySystemFunctionType(system_function_type, try)
end

function SM_Common_IntelCenter:SetGameplayStaminaCost(id, min, max)
  self.GameplaySystem:SetGameplayStaminaCost(id, min, max)
end

function SM_Common_IntelCenter:SetGameplayStaminaCostBySystemFunctionType(system_function_type, min, max)
  self.GameplaySystem:SetGameplayStaminaCostBySystemFunctionType(system_function_type, min, max)
end

function SM_Common_IntelCenter:GetGameplayStaminaCost(id, try)
  local stamina_cost_min, stamina_cost_max = self.GameplaySystem:GetGameplayStaminaCost(id, try)
  return stamina_cost_min, stamina_cost_max
end

function SM_Common_IntelCenter:GetGameplayStaminaCostBySystemFunctionType(system_function_type, try)
  local stamina_cost_min, stamina_cost_max = self.GameplaySystem:GetGameplayStaminaCostBySystemFunctionType(system_function_type, try)
  return stamina_cost_min, stamina_cost_max
end

function SM_Common_IntelCenter:Request_FavoriteChange(entry_id, is_add, local_resp)
  return self.GameplaySystem:Request_FavoriteChange(entry_id, is_add, local_resp)
end

function SM_Common_IntelCenter:RegisterFavoriteChangedDelegate(lua_object, callback, ...)
  return self.GameplaySystem:RegisterFavoriteChangedDelegate(lua_object, callback, ...)
end

function SM_Common_IntelCenter:UnRegisterFavoriteChangedDelegate(bind_id)
  self.GameplaySystem:UnRegisterFavoriteChangedDelegate(bind_id)
end

function SM_Common_IntelCenter:RegisterIntelCenterInfoDelegate(luaObject, callback)
  return self.CollectSystem:RegisterIntelCenterInfoDelegate(luaObject, callback)
end

function SM_Common_IntelCenter:UnRegisterIntelCenterInfoDelegate(bindID)
  self.CollectSystem:UnRegisterIntelCenterInfoDelegate(bindID)
end

function SM_Common_IntelCenter:RegisterIntelUpgradeDelegate(luaObject, callback)
  return self.CollectSystem:RegisterIntelUpgradeDelegate(luaObject, callback)
end

function SM_Common_IntelCenter:UnRegisterIntelUpgradeDelegate(bindID)
  self.CollectSystem:UnRegisterIntelUpgradeDelegate(bindID)
end

function SM_Common_IntelCenter:RegisterClaimIntelIncomeDelegate(luaObject, callback)
  return self.CollectSystem:RegisterClaimIntelIncomeDelegate(luaObject, callback)
end

function SM_Common_IntelCenter:UnRegisterClaimIntelIncomeDelegate(bindID)
  self.CollectSystem:UnRegisterClaimIntelIncomeDelegate(bindID)
end

function SM_Common_IntelCenter:Req_IntelCenterInfo()
  self.CollectSystem:Req_IntelCenterInfo()
  return true
end

function SM_Common_IntelCenter:Req_ClaimIntelIncome()
  local PopupModule = self:GetOtherSubModule("Popup")
  if self:GetTotalPendingIncome() <= 0 then
    _SP.Logger.LogWarn("SM_Common_IntelCenter:Req_ClaimIntelIncome \229\190\133\233\162\134\229\143\150\230\148\182\231\155\138\228\184\1860\239\188\140\230\151\160\233\156\128\233\162\134\229\143\150")
    if nil ~= PopupModule then
      PopupModule:ShowToastWidgetByID(self.SubModuleConfig.NotCollectTip)
    end
    return false
  end
  local HouseModule = self:GetOtherSubModule("House")
  if not HouseModule then
    _SP.Logger.LogError("SM_Common_IntelCenter:Req_ClaimIntelIncome HouseModule not found")
    return false
  end
  HouseModule:Req_ClaimIntelIncome()
  return true
end

function SM_Common_IntelCenter:GetIntelLevel()
  return self.CollectSystem:GetIntelLevel()
end

function SM_Common_IntelCenter:OnHouseInfoTimedDataUpdate(timedItemPendingList, timedOutputCharList)
  self.CollectSystem:OnHouseInfoTimedDataUpdate(timedItemPendingList, timedOutputCharList)
end

function SM_Common_IntelCenter:GetPendingIncomeBase()
  return self.CollectSystem:GetPendingIncomeBase()
end

function SM_Common_IntelCenter:GetPendingTimedItemTotal()
  return self.CollectSystem:GetPendingTimedItemTotal()
end

function SM_Common_IntelCenter:GetTotalPendingIncome()
  return self.CollectSystem:GetTotalPendingIncome()
end

function SM_Common_IntelCenter:GetCurrentExp()
  return self.CollectSystem:GetCurrentExp()
end

function SM_Common_IntelCenter:GetUpgradeRequiredExp()
  return self.CollectSystem:GetUpgradeRequiredExp()
end

function SM_Common_IntelCenter:IsMaxLevel()
  return self.CollectSystem:IsMaxLevel()
end

function SM_Common_IntelCenter:Req_IntelUpgrade()
  return self.CollectSystem:Req_IntelUpgrade()
end

function SM_Common_IntelCenter:RegisterIntelUpgradeRspDelegate(luaObject, callback)
  return self.CollectSystem:RegisterIntelUpgradeRspDelegate(luaObject, callback)
end

function SM_Common_IntelCenter:UnRegisterIntelUpgradeRspDelegate(bindID)
  self.CollectSystem:UnRegisterIntelUpgradeRspDelegate(bindID)
end

function SM_Common_IntelCenter:RegisterIntelCoinEarnedDelegate(luaObject, callback)
  return self.CollectSystem:RegisterIntelCoinEarnedDelegate(luaObject, callback)
end

function SM_Common_IntelCenter:UnRegisterIntelCoinEarnedDelegate(bindID)
  self.CollectSystem:UnRegisterIntelCoinEarnedDelegate(bindID)
end

function SM_Common_IntelCenter:RegisterIntelTimedItemOutputDelegate(luaObject, callback)
  return self.CollectSystem:RegisterIntelTimedItemOutputDelegate(luaObject, callback)
end

function SM_Common_IntelCenter:UnRegisterIntelTimedItemOutputDelegate(bindID)
  self.CollectSystem:UnRegisterIntelTimedItemOutputDelegate(bindID)
end

function SM_Common_IntelCenter:GetMoneyItemID(moneyType)
  if not moneyType then
    return 0
  end
  self._money_item_id_cache = self._money_item_id_cache or {}
  local cached = self._money_item_id_cache[moneyType]
  if nil ~= cached then
    return cached
  end
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MoneyTable, moneyType)
  local itemID = row and row.ItemID or 0
  self._money_item_id_cache[moneyType] = itemID
  return itemID
end

function SM_Common_IntelCenter:GetIntelCoinItemID()
  return self:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin)
end

function SM_Common_IntelCenter:GetMoneyIconTag(moneyType)
  local skip = self.SubModuleConfig.MoneysWithoutIcon
  if skip and skip[moneyType] then
    return ""
  end
  return string.format(self.SubModuleConfig.MoneyIconFormat, self:GetMoneyItemID(moneyType))
end

function SM_Common_IntelCenter:FormatMoneyLabelValue(label, value, moneyType)
  return string.format("%s:%s%s", tostring(label or ""), self:GetMoneyIconTag(moneyType), tostring(value or ""))
end

function SM_Common_IntelCenter:FormatMoneyValue(value, moneyType)
  return string.format("%s%s", tostring(value or ""), self:GetMoneyIconTag(moneyType))
end

function SM_Common_IntelCenter:FormatMoneyPricePerUnit(price, unit, moneyType)
  return string.format("%d%s/%s", tonumber(price) or 0, self:GetMoneyIconTag(moneyType), tostring(unit or ""))
end

function SM_Common_IntelCenter:FormatMoneyPerInterval(value, moneyType, intervalMin)
  local minutes = tonumber(intervalMin)
  if not minutes or minutes <= 0 then
    minutes = 1
  end
  local template = _SP.MultiLanguageManager:GetLanguageTransData(self.SubModuleConfig.TextID_PerNMinute)
  local unitText = string.gsub(template, "{0}", minutes > 1 and tostring(minutes) or "")
  return string.format("%s%s%s", tostring(value or ""), self:GetMoneyIconTag(moneyType), unitText)
end

function SM_Common_IntelCenter:FormatMoneyIconPerValue(value, moneyType)
  return string.format("%s%s", self:GetMoneyIconTag(moneyType), tostring(value or ""))
end

function SM_Common_IntelCenter:GetIntelTotalEffectRatePerHour()
  return self.CollectSystem:GetIntelTotalEffectRatePerHour()
end

function SM_Common_IntelCenter:GetCurrTotalPerTimeUnitIntelOutput()
  return self.CollectSystem:GetCurrTotalPerTimeUnitIntelOutput()
end

function SM_Common_IntelCenter:GetIntelEffectRatePerHourForHouse(houseID)
  return self.CollectSystem:GetIntelEffectRatePerHourForHouse(houseID)
end

function SM_Common_IntelCenter:GetHouseCoinsConsumeRatePerMinute()
  if not self.CollectSystem then
    return 0
  end
  return self.CollectSystem:GetHouseCoinsConsumeRatePerMinute()
end

function SM_Common_IntelCenter:BorrowTempTable(no_log)
  if self.TempTablePool == nil then
    self.TempTablePool = require("Util/BusinessUtil/TempTablePool").New("IntelCenter")
  end
  return self.TempTablePool:BorrowTempTable(not self:GetEnableDebug() or no_log)
end

function SM_Common_IntelCenter:ReturnTempTable(temp_table, no_log)
  if self.TempTablePool == nil then
    return
  end
  self.TempTablePool:ReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

function SM_Common_IntelCenter:RecursiveReturnTempTable(temp_table, no_log)
  if self.TempTablePool == nil then
    return
  end
  self.TempTablePool:RecursiveReturnTempTable(temp_table, not self:GetEnableDebug() or no_log)
end

function SM_Common_IntelCenter:OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogWarn("%s: %s", type(error_text) == "string" and error_text or "OnProtocolErrorCode", _SP.NetWork:GetErrorMessage(error_code))
  local PopupModule = self:GetOtherSubModule("Popup")
  if nil ~= PopupModule then
    local TID = self.SubModuleConfig.ServerErrorTextTable[error_code]
    local ErrorMessage
    if TID then
      if type(TID) == "number" then
        ErrorMessage = _SP.MultiLanguageManager:GetLanguageTransData(TID)
      else
        ErrorMessage = TID
      end
    else
      ErrorMessage = _SP.NetWork:GetErrorMessage(error_code)
    end
    PopupModule:ShowToastWidget(ErrorMessage)
  end
end

return SM_Common_IntelCenter

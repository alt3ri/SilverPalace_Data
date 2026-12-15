local IntelSettlementReplayAwardStep = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementCommonStep")

function IntelSettlementReplayAwardStep:OnConstruct(config, common_frame_widget_name, slot_bindings)
  IntelSettlementReplayAwardStep.Super.OnConstruct(self, config, common_frame_widget_name, slot_bindings)
  self._current_replay_award_count = 1
  self._is_requesting = false
  self._replay_award_state_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("SM_Common_PlayerDetailData")
  self.StaminaExchangeModule = _SP.ModuleManager:GetSubModule("StaminaExchange")
  self.StaminaChangedHandleMap = {}
  self.ItemDataChangedHandle = {}
end

function IntelSettlementReplayAwardStep:GetReplayAwardMinCount()
  return tonumber(self:TryProxyCall("GetReplayAwardMinCount")) or 1
end

function IntelSettlementReplayAwardStep:GetReplayAwardMaxCount()
  return tonumber(self:TryProxyCall("GetReplayAwardMaxCount")) or self:GetReplayAwardMinCount()
end

function IntelSettlementReplayAwardStep:GetReplayAwardCount()
  return self._current_replay_award_count
end

function IntelSettlementReplayAwardStep:SetReplayAwardCount(count)
  local min_count = self:GetReplayAwardMinCount()
  local max_count = self:GetReplayAwardMaxCount()
  local new_count = math.max(min_count, math.min(max_count, tonumber(count) or min_count))
  if self._current_replay_award_count ~= new_count then
    self._current_replay_award_count = new_count
    self:_BroadcastReplayAwardStateChanged()
  end
end

function IntelSettlementReplayAwardStep:IncreaseReplayAwardCount()
  self:SetReplayAwardCount(self._current_replay_award_count + 1)
end

function IntelSettlementReplayAwardStep:DecreaseReplayAwardCount()
  self:SetReplayAwardCount(self._current_replay_award_count - 1)
end

function IntelSettlementReplayAwardStep:GetReplayAwardCostItemID()
  if self._proxy ~= nil and type(self._proxy.GetReplayAwardCostItemID) == "function" then
    local item_id = self._proxy:GetReplayAwardCostItemID()
    if nil ~= item_id then
      return item_id
    end
  end
  local stamina_type_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StaminaTypeTable, _SP.DataManager.DataEnumTypeConfig.StaminaType.IntelCenter)
  return nil ~= stamina_type_cfg and stamina_type_cfg.ShowItemID or nil
end

function IntelSettlementReplayAwardStep:GetReplayAwardCostNum()
  return (tonumber(self:TryProxyCall("GetReplayAwardCostNum")) or 0) * self._current_replay_award_count
end

function IntelSettlementReplayAwardStep:GetCurrentReplayAwardCurrency()
  if self._proxy ~= nil and type(self._proxy.GetReplayAwardCostItemCurrentCount) == "function" then
    local count = self._proxy:GetReplayAwardCostItemCurrentCount()
    if nil ~= count then
      return count
    end
  end
  local intel_center = self:GetOtherSubModule("IntelCenter")
  return nil ~= intel_center and tonumber(intel_center:GetCurrentStamina()) or 0
end

function IntelSettlementReplayAwardStep:GetReplayAwardCountBgIndex()
  if self._proxy ~= nil and type(self._proxy.GetReplayAwardCountBgIndex) == "function" then
    local count_bg_index = self._proxy:GetReplayAwardCountBgIndex()
    if nil ~= count_bg_index then
      return count_bg_index
    end
  end
  return 0
end

function IntelSettlementReplayAwardStep:IsReplayAwardCurrencySufficient()
  return self:GetCurrentReplayAwardCurrency() >= self:GetReplayAwardCostNum()
end

function IntelSettlementReplayAwardStep:CanClaimReplayAward()
  return not self._is_requesting and self:IsReplayAwardCurrencySufficient()
end

function IntelSettlementReplayAwardStep:GetReplayAwardPreviewList()
  return self:TryProxyCall("GetReplayAwardPreviewList", self._current_replay_award_count) or {}
end

function IntelSettlementReplayAwardStep:GetCurrencyInfoList()
  local override_value = self:_GetProxyCurrencyInfoList()
  if nil ~= override_value then
    return override_value
  end
  local item_id = self:GetReplayAwardCostItemID()
  if nil == item_id then
    return {}
  end
  return {
    {ItemID = item_id, bShowAddButton = true}
  }
end

function IntelSettlementReplayAwardStep:IsRequesting()
  return self._is_requesting
end

function IntelSettlementReplayAwardStep:RegisterReplayAwardStateChangedDelegate(lua_object, callback, ...)
  return self._replay_award_state_delegate:Register(lua_object, callback, ...)
end

function IntelSettlementReplayAwardStep:UnRegisterReplayAwardStateChangedDelegate(bind_id)
  self._replay_award_state_delegate:UnRegister(bind_id)
end

function IntelSettlementReplayAwardStep:_BroadcastReplayAwardStateChanged()
  self._replay_award_state_delegate:Broadcast(self)
end

function IntelSettlementReplayAwardStep:ClaimReplayAward(callback)
  if type(callback) ~= "function" then
    _SP.Logger.LogError("[IntelSettlementReplayAwardStep] callback is not a function")
    return false
  end
  if self._is_requesting then
    return false
  end
  if not self:IsReplayAwardCurrencySufficient() then
    self:OpenItemExchangePopup()
    return false
  end
  self._is_requesting = true
  self:_BroadcastReplayAwardStateChanged()
  local completed = false
  
  local function on_complete(result_code)
    if completed then
      return
    end
    completed = true
    self._is_requesting = false
    self:_BroadcastReplayAwardStateChanged()
    callback(tonumber(result_code) or -1)
  end
  
  local proxy = self:GetProxy()
  if nil == proxy or "function" ~= type(proxy.ClaimReplayAward) then
    local flow = self:GetSettlementFlowSystem()
    if nil ~= flow then
      flow:ReportConfigurationError("Settlement Proxy function not found: ClaimReplayAward", false)
    else
      _SP.Logger.LogError("[IntelSettlementReplayAwardStep] Proxy ClaimReplayAward not found")
    end
    on_complete(-1)
    return false
  end
  local request_ok = proxy:ClaimReplayAward(self._current_replay_award_count, on_complete)
  if false == request_ok then
    on_complete(-1)
    return false
  end
  return true
end

function IntelSettlementReplayAwardStep:IsButtonVisible(button_name)
  if "Light_1" == button_name then
    return true
  end
  return IntelSettlementReplayAwardStep.Super.IsButtonVisible(self, button_name)
end

function IntelSettlementReplayAwardStep:OnButtonClicked(button_name)
  if "Light_1" ~= button_name then
    return IntelSettlementReplayAwardStep.Super.OnButtonClicked(self, button_name)
  end
  return self:ClaimReplayAward(function(result_code)
    if 0 == result_code then
      self:GetSettlementFlowSystem():GotoNextStep()
    end
  end)
end

function IntelSettlementReplayAwardStep:RegisterReplayAwardCostNumChangedDelegate(lua_object, callback, ...)
  self:UnRegisterReplayAwardCostNumChangedDelegate()
  local currency_info_list = self:GetCurrencyInfoList()
  for _, currency_info in ipairs(currency_info_list) do
    local item_id = currency_info.ItemID
    local stamina_type = self.StaminaExchangeModule:GetStaminaTypeByItemID(item_id, true)
    if stamina_type then
      local StaminaProxy = self.StaminaExchangeModule:GetStaminaProxy(stamina_type, true)
      if StaminaProxy then
        local StaminaChangedHandle = StaminaProxy:RegisterChangedDelegate(lua_object, callback, ...)
        self.StaminaChangedHandleMap[StaminaChangedHandle] = StaminaProxy
      end
    else
      local ItemDataChangedHandle = self.PlayerDetailDataModule:RegisterOnBagItemChanged(lua_object, callback, ...)
      table.insert(self.ItemDataChangedHandle, ItemDataChangedHandle)
    end
  end
end

function IntelSettlementReplayAwardStep:UnRegisterReplayAwardCostNumChangedDelegate()
  for handle, stamina_proxy in pairs(self.StaminaChangedHandleMap) do
    stamina_proxy:UnRegisterChangedDelegate(handle)
  end
  self.StaminaChangedHandleMap = {}
  for _, handle in ipairs(self.ItemDataChangedHandle) do
    self.PlayerDetailDataModule:UnRegisterOnBagItemChanged(handle)
  end
  self.ItemDataChangedHandle = {}
end

function IntelSettlementReplayAwardStep:OpenItemExchangePopup()
  local item_id = self:GetReplayAwardCostItemID()
  if not item_id then
    return
  end
  local stamina_type = self.StaminaExchangeModule:GetStaminaTypeByItemID(item_id, true)
  if stamina_type then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {StaminaType = stamina_type}, "StaminaExchangeUI")
  end
end

return IntelSettlementReplayAwardStep

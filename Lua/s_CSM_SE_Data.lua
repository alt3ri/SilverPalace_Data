local s_CSM_SE_Data = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SE_Data:OnConstruct()
  self._net_handler_rsp = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MINI_DIAMOND_POWER_EXCHANGE_RSP.cmd, self, self._Response_Exchange)
  self._exchange_result_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._proxy_map = {}
  self._system_function_type = _SP.SystemFunctionController.Config.SystemFunctionType.CommonStamina
end

function s_CSM_SE_Data:OnInitialize()
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(self._system_function_type, self, self._CheckSystemFunctionParams)
end

function s_CSM_SE_Data:OnUnInitialize()
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(self._system_function_type)
  _SP.NetWork:UnRegisterNetHandler(self._net_handler_rsp)
  for _, proxy in pairs(self._proxy_map) do
    proxy:OnDestroy()
  end
  _SP.SPUtil.ResetTable(self._proxy_map)
end

function s_CSM_SE_Data:Request_Exchange(exchange_id, local_resp)
  if type(exchange_id) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_SE_Data:Request_Exchange: invalid exchange_id = %s", tostring(exchange_id))
    return false
  end
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_SE_Data:Request_Exchange exchange_id=%s", tostring(exchange_id))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MINI_DIAMOND_POWER_EXCHANGE_REQ, {exchange_id = exchange_id}, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_SE_Data:_Response_Exchange(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_SE_Data:_Response_Exchange exchange_id=%s result=%s", tostring(msg.exchange_id), tostring(msg.result))
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_SE_Data:_Response_Exchange", msg.result)
  end
  self._exchange_result_delegate:Broadcast(msg)
end

function s_CSM_SE_Data:_CheckSystemFunctionParams(params)
  params = params.ActiveParams.StaminaExchangeUI
  if nil == params then
    return false, "ActiveParams.StaminaExchangeUI is nil !"
  end
  local stamina_type = params.StaminaType
  if nil == stamina_type and type(params.IntArgs) == "table" then
    stamina_type = params.IntArgs[1]
  end
  if nil == stamina_type then
    return false, "StaminaType not found !"
  end
  local proxy = self:GetStaminaProxy(stamina_type, true)
  if nil == proxy then
    return false, string.format("StaminaProxy not found by StaminaType = %s", tostring(stamina_type))
  end
  if nil ~= params.ItemIDList and #params.ItemIDList < 1 and nil ~= params.ExchangeIDList and #params.ExchangeIDList < 1 then
    return false, "No exchange entry specified"
  end
  if params.BagEntry then
    local item_id = params.ItemId
    if type(item_id) ~= "number" then
      return false, "ItemId not found when BagEntry = true"
    end
    local restore_stamina_type = self:GetStaminaTypeByItemID(item_id)
    if restore_stamina_type ~= stamina_type then
      return false, string.format("Restore stamina type = %s found by item %d not match StaminaType = %s", tostring(restore_stamina_type), tostring(item_id), tostring(stamina_type))
    end
  end
  return true
end

function s_CSM_SE_Data:_GetPCL()
  local pcl = self.ParentSubModule:GetOtherSubModule("PeriodicCountLimit")
  if nil == pcl then
    _SP.Logger.LogError("s_CSM_SE_Data:_GetPCL: SubModule PeriodicCountLimit not found")
  end
  return pcl
end

function s_CSM_SE_Data:_GetCurrentOrder(exchange_id)
  return self:GetCurrentExchangeCount(exchange_id) + 1
end

function s_CSM_SE_Data:GetExchangeIDsByStaminaType(stamina_type, out_exchange_id_list, try)
  local all_rows = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_StaminaExchangeTable)
  if nil == all_rows then
    if not try then
      _SP.Logger.LogCfgError("P_StaminaExchangeTable", nil, nil, "s_CSM_SE_Data:GetExchangeIDsByStaminaType: P_StaminaExchangeTable not found")
    end
    return nil
  end
  for id, row in pairs(all_rows) do
    if row.StaminaType == stamina_type then
      if nil == out_exchange_id_list then
        out_exchange_id_list = {}
      end
      out_exchange_id_list[#out_exchange_id_list + 1] = id
    end
  end
  if nil ~= out_exchange_id_list then
    table.sort(out_exchange_id_list)
  elseif not try then
    _SP.Logger.LogWarn("s_CSM_SE_Data:GetExchangeIDsByStaminaType: no row found for StaminaType = %s", tostring(stamina_type))
  end
  return out_exchange_id_list
end

function s_CSM_SE_Data:GetExchangeConfig(exchange_id, try)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_StaminaExchangeTable, exchange_id)
  if nil == row and not try then
    _SP.Logger.LogCfgError("P_StaminaExchangeTable", exchange_id, nil, "s_CSM_SE_Data:GetExchangeConfig: row not found for exchange_id = %s", tostring(exchange_id))
  end
  return row
end

function s_CSM_SE_Data:GetCurrentCostCount(exchange_id, try)
  local row = self:GetExchangeConfig(exchange_id, try)
  if nil == row then
    return nil
  end
  local cost_group_id = row.CostGroupID
  local current_order = self:_GetCurrentOrder(exchange_id)
  local all_cost_rows = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_StaminaExchangeCostTable)
  if nil == all_cost_rows then
    if not try then
      _SP.Logger.LogCfgError("P_StaminaExchangeCostTable", nil, nil, "s_CSM_SE_Data:GetCurrentCostCount: P_StaminaExchangeCostTable not found")
    end
    return nil
  end
  local best_cost
  local best_exchange_count = -1
  for _, cost_row in pairs(all_cost_rows) do
    if cost_row.GroupID == cost_group_id and current_order >= cost_row.ExchangeCount and best_exchange_count < cost_row.ExchangeCount then
      best_exchange_count = cost_row.ExchangeCount
      best_cost = cost_row.CostCount
    end
  end
  if nil == best_cost and not try then
    _SP.Logger.LogWarn("s_CSM_SE_Data:GetCurrentCostCount: no matching cost row for exchange_id=%s CostGroupID=%s current_order=%s", tostring(exchange_id), tostring(cost_group_id), tostring(current_order))
  end
  return best_cost
end

function s_CSM_SE_Data:GetExchangeMoneyItemID(exchange_id)
  local exchange_cfg = self:GetExchangeConfig(exchange_id, true)
  if nil == exchange_cfg or nil == exchange_cfg.MoneyType then
    return nil
  end
  local P_MoneyTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MoneyTable)
  if nil == P_MoneyTable then
    _SP.Logger.LogCfgError("P_MoneyTable", nil, nil, "s_CSM_SE_Data:GetExchangeMoneyItemID: P_MoneyTable not found")
    return nil
  end
  for _, row in pairs(P_MoneyTable) do
    if row.MoneyType == exchange_cfg.MoneyType then
      return row.ItemID
    end
  end
  return nil
end

function s_CSM_SE_Data:GetCurrentExchangeCount(exchange_id)
  local row = self:GetExchangeConfig(exchange_id, true)
  if nil == row then
    return 0
  end
  if nil == row.LimitGroupID or 0 == row.LimitGroupID then
    return 0
  end
  local pcl = self:_GetPCL()
  if nil == pcl then
    return 0
  end
  return pcl:GetCurrentCount(row.LimitGroupID)
end

function s_CSM_SE_Data:GetMaxExchangeCount(exchange_id)
  local row = self:GetExchangeConfig(exchange_id, true)
  if nil == row then
    return nil
  end
  if nil == row.LimitGroupID or 0 == row.LimitGroupID then
    return nil
  end
  local pcl = self:_GetPCL()
  if nil == pcl then
    return nil
  end
  return pcl:GetMaxCount(row.LimitGroupID)
end

function s_CSM_SE_Data:GetRemainExchangeCount(exchange_id)
  local row = self:GetExchangeConfig(exchange_id, true)
  if nil == row then
    return nil
  end
  if nil == row.LimitGroupID or 0 == row.LimitGroupID then
    return nil
  end
  local pcl = self:_GetPCL()
  if nil == pcl then
    return nil
  end
  return pcl:GetRemainCount(row.LimitGroupID)
end

function s_CSM_SE_Data:CanExchange(exchange_id)
  local row = self:GetExchangeConfig(exchange_id, true)
  if nil == row then
    return false
  end
  if nil == row.LimitGroupID or 0 == row.LimitGroupID then
    return true
  end
  local remain = self:GetRemainExchangeCount(exchange_id)
  return nil ~= remain and remain > 0
end

function s_CSM_SE_Data:GetStaminaProxy(stamina_type, try)
  local cached = self._proxy_map[stamina_type]
  if nil ~= cached then
    return cached
  end
  local smc = self.ParentSubModule.SubModuleConfig
  local proxy_path = smc.StaminaProxyConfig and smc.StaminaProxyConfig[stamina_type]
  if nil == proxy_path then
    if not try then
      _SP.Logger.LogWarn("s_CSM_SE_Data:GetStaminaProxy: no proxy config for StaminaType=%s", tostring(stamina_type))
    end
    return nil
  end
  local proxy = require(proxy_path).New(self, stamina_type)
  if nil == proxy then
    return nil
  end
  self._proxy_map[stamina_type] = proxy
  return proxy
end

function s_CSM_SE_Data:GetStaminaTypeByItemID(item_id, try)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, item_id)
  if nil == row then
    if not try then
      _SP.Logger.LogWarn("s_CSM_SE_Data:GetStaminaTypeByItemID: P_ItemTable row not found, item_id=%s", tostring(item_id))
    end
    return nil
  end
  local use_type = row.UseType
  if nil == use_type then
    return nil
  end
  for _, stamina_type in pairs(_SP.DataManager.DataEnumTypeConfig.StaminaType) do
    local proxy = self:GetStaminaProxy(stamina_type)
    if nil ~= proxy and proxy:GetRestoreItemEffectType() == use_type then
      return proxy:GetType()
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_SE_Data:GetStaminaTypeByItemID: no proxy matched UseType=%s for item_id=%s", tostring(use_type), tostring(item_id))
  end
  return nil
end

function s_CSM_SE_Data:RegisterExchangeResultDelegate(lua_object, callback, ...)
  return self._exchange_result_delegate:Register(lua_object, callback, ...)
end

function s_CSM_SE_Data:UnRegisterExchangeResultDelegate(bind_id)
  self._exchange_result_delegate:UnRegister(bind_id)
end

return s_CSM_SE_Data

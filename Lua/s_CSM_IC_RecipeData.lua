local s_CSM_IC_RecipeData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_IC_RecipeData:OnConstruct()
  self._recipe_unlock_map = {}
  self._const_recipe_unlock_map = _SP.SPUtil.MakeConst(self._recipe_unlock_map)
  self._recipe_data_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COMPOSE_GET_RECIPES.cmd, self, self._Response_RecipeData)
  self._recipe_unlock_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COMPOSE_RECIPE_UNLOCK_NTF.cmd, self, self._Notify_RecipeUnlock)
  self._compose_result_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_COMPOSE_EXECUTE.cmd, self, self._Response_ComposeResult)
  self._recipe_unlock_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._compose_result_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_IC_RecipeData:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:Request_RecipeData()
  self._recipe_data_waiting_handle = waiting_list:RegisterWaitingList("s_CSM_IC_RecipeData")
end

function s_CSM_IC_RecipeData:OnInitialize()
end

function s_CSM_IC_RecipeData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._recipe_data_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._recipe_unlock_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._compose_result_event_id)
  _SP.SPUtil.ResetTable(self._recipe_unlock_map)
  if self._recipe_data_waiting_handle ~= nil then
    self._recipe_data_waiting_handle:OnWaitingOver()
    self._recipe_data_waiting_handle = nil
  end
end

function s_CSM_IC_RecipeData:Request_RecipeData(local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_IC_RecipeData:Request_RecipeData")
  local body = self.ParentSubModule:BorrowTempTable()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_COMPOSE_GET_RECIPES, body, false, nil ~= local_resp, local_resp)
  self.ParentSubModule:ReturnTempTable(body)
  return true
end

function s_CSM_IC_RecipeData:_Response_RecipeData(msg)
  if self._recipe_data_waiting_handle ~= nil then
    self._recipe_data_waiting_handle:OnWaitingOver()
    self._recipe_data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_IC_RecipeData:_Response_RecipeData", msg.result)
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_IC_RecipeData:_Response_RecipeData")
  _SP.SPUtil.ResetTable(self._recipe_unlock_map)
  for _, recipe_id in ipairs(msg.recipe_ids) do
    self._recipe_unlock_map[recipe_id] = true
  end
end

function s_CSM_IC_RecipeData:_Notify_RecipeUnlock(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_IC_RecipeData:_Notify_RecipeUnlock: %s", msg.recipe_id)
  self._recipe_unlock_map[msg.recipe_id] = true
  self._recipe_unlock_delegate:Broadcast(msg.recipe_id)
end

function s_CSM_IC_RecipeData:Request_Compose(recipe_id, compose_count, cost_list, local_resp)
  _SP.Logger.LogWithGFrameNumber([[
s_CSM_IC_RecipeData:Request_Compose: recipe: %s, count: %s
single cost: %s]], tostring(recipe_id), tostring(compose_count), _SP.TableToString(cost_list, 3))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_COMPOSE_EXECUTE, {
    recipe_id = recipe_id,
    compose_times = compose_count,
    consume_groups = cost_list
  }, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_IC_RecipeData:_Response_ComposeResult(msg)
  if 0 == msg.result then
    _SP.Logger.LogWithGFrameNumber([[
s_CSM_IC_RecipeData:_Response_ComposeResult: recipe: %s, count: %s
single cost: %s
result: %s]], msg.recipe_id, tostring(msg.compose_times), _SP.TableToString(msg.consume_groups, 3), _SP.TableToString(msg.produced_items, 3))
  else
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_IC_RecipeData:_Response_ComposeResult", msg.result)
  end
  self._compose_result_delegate:Broadcast(msg.result, msg.recipe_id, msg.produced_items)
end

function s_CSM_IC_RecipeData:GetRecipeTable(try)
  local table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemComposeRecipeTable)
  if nil == table and not try then
    _SP.Logger.LogCfgError("P_ItemComposeRecipeTable", nil, nil, "s_CSM_IC_RecipeData:GetRecipeTable: P_ItemComposeRecipeTable not found")
  end
  return table
end

function s_CSM_IC_RecipeData:GetRecipeConfig(recipe_id, try)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemComposeRecipeTable, recipe_id)
  if nil == row and not try then
    _SP.Logger.LogCfgError("P_ItemComposeRecipeTable", recipe_id, nil, "s_CSM_IC_RecipeData:GetRecipeConfig: P_ItemComposeRecipeTable row not found by ID = %s", tostring(recipe_id))
  end
  return row
end

function s_CSM_IC_RecipeData:GetCostTable(try)
  local table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemComposeCostTable)
  if nil == table and not try then
    _SP.Logger.LogCfgError("P_ItemComposeCostTable", nil, nil, "s_CSM_IC_RecipeData:GetCostTable: P_ItemComposeCostTable not found")
  end
  return table
end

function s_CSM_IC_RecipeData:GetCostConfig(cost_id, try)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemComposeCostTable, cost_id)
  if nil == row and not try then
    _SP.Logger.LogCfgError("P_ItemComposeCostTable", cost_id, nil, "s_CSM_IC_RecipeData:GetCostConfig: P_ItemComposeCostTable row not found by ID = %s", tostring(cost_id))
  end
  return row
end

function s_CSM_IC_RecipeData:GetRecipeUnlockMap()
  return self._const_recipe_unlock_map
end

function s_CSM_IC_RecipeData:IsRecipeUnlock(recipe_id)
  if self._recipe_unlock_map[recipe_id] then
    return true
  end
  local recipe_cfg = self:GetRecipeConfig(recipe_id)
  if nil == recipe_cfg then
    return false
  end
  return not not recipe_cfg.IsDefaultUnlock
end

function s_CSM_IC_RecipeData:RegisterRecipeUnlockDelegate(lua_object, callback, ...)
  return self._recipe_unlock_delegate:Register(lua_object, callback, ...)
end

function s_CSM_IC_RecipeData:UnRegisterRecipeUnlockDelegate(bind_id)
  self._recipe_unlock_delegate:UnRegister(bind_id)
end

function s_CSM_IC_RecipeData:RegisterComposeResultDelegate(lua_object, callback, ...)
  return self._compose_result_delegate:Register(lua_object, callback, ...)
end

function s_CSM_IC_RecipeData:UnRegisterComposeResultDelegate(bind_id)
  self._compose_result_delegate:UnRegister(bind_id)
end

return s_CSM_IC_RecipeData

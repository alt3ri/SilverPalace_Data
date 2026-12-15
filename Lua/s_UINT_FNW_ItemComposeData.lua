local s_UINT_FNW_ItemComposeData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_ItemComposeData:OnConstruct()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPOSE_GET_RECIPES.cmd, self, self.FakeResponse_RecipeData)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPOSE_EXECUTE.cmd, self, self.FakeResponse_ComposeResult)
end

function s_UINT_FNW_ItemComposeData:OnInitialize()
  self.BagTestSystem = self:GetSubModuleOtherSystem("BagData")
end

function s_UINT_FNW_ItemComposeData:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPOSE_GET_RECIPES.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_COMPOSE_EXECUTE.cmd)
end

function s_UINT_FNW_ItemComposeData:FakeResponse_RecipeData(lua_obj, callback, body)
  local P_ItemComposeRecipeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemComposeRecipeTable)
  if nil == P_ItemComposeRecipeTable then
    _SP.Logger.LogCfgError("P_ItemComposeRecipeTable", nil, nil, "s_UINT_FNW_ItemComposeData:FakeResponse_RecipeData: P_ItemComposeRecipeTable not found")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local recipe_ids = {}
  for _, row in pairs(P_ItemComposeRecipeTable) do
    recipe_ids[#recipe_ids + 1] = row.ID
  end
  self.ParentSubModule:Call(lua_obj, callback, {result = 0, recipe_ids = recipe_ids})
end

function s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult(lua_obj, callback, body)
  local P_ItemComposeCostTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemComposeCostTable)
  if nil == P_ItemComposeCostTable then
    _SP.Logger.LogCfgError("P_ItemComposeCostTable", nil, nil, "s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult: P_ItemComposeCostTable not found")
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local recipe_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemComposeRecipeTable, body.recipe_id)
  if nil == recipe_cfg then
    _SP.Logger.LogCfgError("P_ItemComposeRecipeTable", body.recipe_id, nil, "s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult: P_ItemComposeRecipeTable row not found by ID = %s", tostring(body.recipe_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if nil == recipe_cfg.ResultItemID or nil == _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, recipe_cfg.ResultItemID) then
    _SP.Logger.LogCfgError("P_ItemTable", recipe_cfg.ResultItemID, nil, "s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult: P_ItemComposeRecipeTable's column ResultItemID should be a valid item id in row with ID = %s", tostring(body.recipe_id))
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  local compose_count
  for _, cost_id in ipairs(recipe_cfg.ComposeCostID or {}) do
    local cost_cfg = P_ItemComposeCostTable[cost_id]
    if nil == cost_cfg then
      _SP.Logger.LogWarn("s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult: P_ItemComposeCostTable row not found by ID = %s", tostring(cost_id))
      self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
      return
    end
    if type(cost_cfg.CostItemCount) ~= "number" or cost_cfg.CostItemCount < 1 then
      _SP.Logger.LogWarn("s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult: P_ItemComposeCostTable's column CostItemCount should be bigger than 1 in row with ID = %s", tostring(cost_id))
      self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
      return
    end
    local cost_item_list
    for _, consume_group in ipairs(body.consume_groups or {}) do
      if consume_group.consume_id == cost_id then
        cost_item_list = consume_group.items
        break
      end
    end
    if nil == cost_item_list then
      _SP.Logger.LogWarn("s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult: Missing cost data for ID = %s", tostring(cost_id))
      self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
      return
    end
    local cost_item_count = 0
    for _, cost_item_id in ipairs(cost_cfg.CostItemID or {}) do
      for index, cost_item_data in ipairs(cost_item_list) do
        if cost_item_id == cost_item_data.item_id then
          cost_item_count = cost_item_count + cost_item_data.count
          table.remove(cost_item_list, index)
          break
        end
      end
    end
    local current_compose_count = math.floor(cost_item_count / cost_cfg.CostItemCount)
    if current_compose_count < 1 then
      _SP.Logger.LogWarn("s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult: Insufficient cost item with ID = %s", tostring(cost_id))
      self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
      return
    end
    if nil == compose_count then
      compose_count = current_compose_count
    elseif compose_count ~= current_compose_count then
      _SP.Logger.LogWarn("s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult: Unequal cost item with ID = %s", tostring(cost_id))
      compose_count = math.min(compose_count, current_compose_count)
    end
  end
  if nil == compose_count or compose_count < 1 then
    _SP.Logger.LogWarn("s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult: Insufficient cost for recipe id = %s !", body.recipe_id)
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  if compose_count ~= body.compose_times then
    _SP.Logger.LogWarn("s_UINT_FNW_ItemComposeData:FakeResponse_ComposeResult: Calculated compose count = %s not equal to body.compose_times = %s !", compose_count, body.compose_times)
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
    return
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    recipe_id = body.recipe_id,
    consume_groups = body.consume_groups,
    produced_items = {
      [1] = self.BagTestSystem:BuildItemIdCount(recipe_cfg.ResultItemID, compose_count)
    }
  })
end

return s_UINT_FNW_ItemComposeData

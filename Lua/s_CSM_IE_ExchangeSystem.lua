local s_CSM_IE_ExchangeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MAX_EXACT_SEARCH_NODES = 20000

function s_CSM_IE_ExchangeSystem:OnConstruct()
  self.ItemExchangeMap = {}
  self.NetHandlerItemExchange = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MINI_ITEM_EXCHANGE_RSP.cmd, self, self._OnRecvExchangeItem)
  self.NetHandlerMultiItemExchange = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_MINI_MULTI_ITEM_EXCHANGE_RSP.cmd, self, self._OnRecvMultiExchangeItem)
  self.PendingMultiExchangeEntries = nil
  self.OnItemExchangeCompleteDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMultiItemExchangeCompleteDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_IE_ExchangeSystem:OnInitialize()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogError("s_CSM_IE_ExchangeSystem:OnInitialize: PlayerDetailDataModule is nil")
    return
  end
  self:_InitExchangeConfigs()
end

function s_CSM_IE_ExchangeSystem:OnUnInitialize()
  if self.NetHandlerMultiItemExchange ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerMultiItemExchange)
    self.NetHandlerMultiItemExchange = nil
  end
  if nil ~= self.NetHandlerItemExchange then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerItemExchange)
    self.NetHandlerItemExchange = nil
  end
  if nil ~= self.OnMultiItemExchangeCompleteDelegate then
    self.OnMultiItemExchangeCompleteDelegate:RemoveAll()
    self.OnMultiItemExchangeCompleteDelegate = nil
  end
  if nil ~= self.OnItemExchangeCompleteDelegate then
    self.OnItemExchangeCompleteDelegate:RemoveAll()
    self.OnItemExchangeCompleteDelegate = nil
  end
  self.PlayerDetailDataModule = nil
  self.PendingMultiExchangeEntries = nil
end

function s_CSM_IE_ExchangeSystem.ExchangeConfigRowSorter(left, right)
  return (tonumber(left.ID) or 0) < (tonumber(right.ID) or 0)
end

function s_CSM_IE_ExchangeSystem.ExchangeRecipeSorter(left, right)
  if left.Priority ~= right.Priority then
    return left.Priority > right.Priority
  end
  return left._ConfigOrder < right._ConfigOrder
end

function s_CSM_IE_ExchangeSystem:_OnProtocolErrorCode(error_text, error_code)
  _SP.Logger.LogError("s_CSM_IE_ExchangeSystem:_OnProtocolErrorCode: %d, %s: %s", error_code, error_text, _SP.NetWork:GetErrorMessage(error_code))
end

function s_CSM_IE_ExchangeSystem:_ParseExchangeTable(exchange_table, table_order, table_name)
  local row_list = {}
  for _, config_row in pairs(exchange_table) do
    if nil ~= config_row then
      row_list[#row_list + 1] = config_row
    end
  end
  table.sort(row_list, s_CSM_IE_ExchangeSystem.ExchangeConfigRowSorter)
  for row_index, config_row in ipairs(row_list) do
    local target_item_id = tonumber(config_row.DestItemID) or 0
    local target_item_count = tonumber(config_row.DestItemCount) or 0
    local cost_item_id = tonumber(config_row.NeedItemID) or 0
    local cost_item_count = tonumber(config_row.NeedItemCount) or 0
    if target_item_id > 0 and target_item_count > 0 and cost_item_id > 0 and cost_item_count > 0 then
      local recipe_list = self.ItemExchangeMap[target_item_id]
      if nil == recipe_list then
        recipe_list = {}
        self.ItemExchangeMap[target_item_id] = recipe_list
      end
      recipe_list[#recipe_list + 1] = {
        TargetItemID = target_item_id,
        TargetItemCount = target_item_count,
        CostItemID = cost_item_id,
        CostItemCount = cost_item_count,
        Priority = tonumber(config_row.Priority) or 0,
        _ConfigOrder = table_order * 1000000000 + row_index
      }
    else
      _SP.Logger.LogCfgError(table_name, tonumber(config_row.ID), nil, "s_CSM_IE_ExchangeSystem:_ParseExchangeTable: invalid exchange row")
    end
  end
end

function s_CSM_IE_ExchangeSystem:_SortExchangeRecipes()
  for _, recipe_list in pairs(self.ItemExchangeMap) do
    table.sort(recipe_list, s_CSM_IE_ExchangeSystem.ExchangeRecipeSorter)
  end
end

function s_CSM_IE_ExchangeSystem:_InitExchangeConfigs()
  _SP.SPUtil.ResetTable(self.ItemExchangeMap)
  local P_ExchangeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ExchangeTable)
  if nil ~= P_ExchangeTable then
    self:_ParseExchangeTable(P_ExchangeTable, 1, "P_ExchangeTable")
  else
    _SP.Logger.LogCfgError("P_ExchangeTable", nil, nil, "s_CSM_IE_ExchangeSystem:_InitExchangeConfigs: P_ExchangeTable is nil")
  end
  local P_ExchangeChargeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ExchangeChargeTable)
  if nil ~= P_ExchangeChargeTable then
    self:_ParseExchangeTable(P_ExchangeChargeTable, 2, "P_ExchangeChargeTable")
  else
    _SP.Logger.LogCfgError("P_ExchangeChargeTable", nil, nil, "s_CSM_IE_ExchangeSystem:_InitExchangeConfigs: P_ExchangeChargeTable is nil")
  end
  self:_SortExchangeRecipes()
end

function s_CSM_IE_ExchangeSystem:_GetRecipeList(target_item_id)
  return self.ItemExchangeMap[target_item_id]
end

function s_CSM_IE_ExchangeSystem:_GetHighestRecipe(target_item_id)
  local recipe_list = self:_GetRecipeList(target_item_id)
  return nil ~= recipe_list and recipe_list[1] or nil
end

function s_CSM_IE_ExchangeSystem:_GetInventoryCount(inventory, item_id, source_inventory)
  if nil == inventory[item_id] then
    if nil ~= source_inventory then
      inventory[item_id] = self:_GetInventoryCount(source_inventory, item_id)
    elseif nil == self.PlayerDetailDataModule then
      inventory[item_id] = 0
    else
      inventory[item_id] = self.PlayerDetailDataModule:GetItemCount(item_id) or 0
    end
  end
  return inventory[item_id]
end

function s_CSM_IE_ExchangeSystem:_AppendRecipePlan(inventory, recipe, times, entries)
  if times <= 0 then
    return
  end
  local source_count = times * recipe.CostItemCount
  local target_count = times * recipe.TargetItemCount
  inventory[recipe.CostItemID] = self:_GetInventoryCount(inventory, recipe.CostItemID) - source_count
  self:_AppendExchangeEntry(entries, recipe.CostItemID, recipe.TargetItemID, source_count, target_count)
end

function s_CSM_IE_ExchangeSystem:_AppendExchangeEntry(entries, source_item_id, target_item_id, source_item_count, target_item_count)
  for _, entry in ipairs(entries) do
    if entry.SourceItemID == source_item_id and entry.TargetItemID == target_item_id then
      entry.SourceItemCount = entry.SourceItemCount + source_item_count
      entry.TargetItemCount = entry.TargetItemCount + target_item_count
      return
    end
  end
  entries[#entries + 1] = {
    SourceItemID = source_item_id,
    TargetItemID = target_item_id,
    SourceItemCount = source_item_count,
    TargetItemCount = target_item_count
  }
end

function s_CSM_IE_ExchangeSystem:_CommitTargetPlan(inventory, target_inventory, entries, target_entries)
  for item_id, count in pairs(target_inventory) do
    inventory[item_id] = count
  end
  for _, entry in ipairs(target_entries) do
    self:_AppendExchangeEntry(entries, entry.SourceItemID, entry.TargetItemID, entry.SourceItemCount, entry.TargetItemCount)
  end
end

function s_CSM_IE_ExchangeSystem:_AppendPreviewPlan(recipes, requested_count, exactly, entries)
  local preview_recipe
  local times = 0
  if exactly then
    for _, recipe in ipairs(recipes) do
      if 0 == requested_count % recipe.TargetItemCount then
        preview_recipe = recipe
        times = math.floor(requested_count / recipe.TargetItemCount)
        break
      end
    end
  else
    preview_recipe = recipes[1]
    times = math.ceil(requested_count / preview_recipe.TargetItemCount)
  end
  if nil == preview_recipe or times <= 0 then
    return
  end
  local source_count = times * preview_recipe.CostItemCount
  local target_count = times * preview_recipe.TargetItemCount
  self:_AppendExchangeEntry(entries, preview_recipe.CostItemID, preview_recipe.TargetItemID, source_count, target_count)
end

function s_CSM_IE_ExchangeSystem:_SearchExactRecipeCombination(recipes, recipe_index, remaining, inventory, times_list, state, source_inventory)
  state.NodeCount = state.NodeCount + 1
  if state.NodeCount > state.MaxNodes then
    state.Exhausted = true
    return false
  end
  if 0 == remaining then
    return true
  end
  if recipe_index > #recipes then
    return false
  end
  local recipe = recipes[recipe_index]
  local available_source = self:_GetInventoryCount(inventory, recipe.CostItemID, source_inventory)
  local max_times = math.min(math.floor(remaining / recipe.TargetItemCount), math.floor(available_source / recipe.CostItemCount))
  for times = max_times, 0, -1 do
    times_list[recipe_index] = times
    inventory[recipe.CostItemID] = available_source - times * recipe.CostItemCount
    if self:_SearchExactRecipeCombination(recipes, recipe_index + 1, remaining - times * recipe.TargetItemCount, inventory, times_list, state, source_inventory) then
      return true
    end
    inventory[recipe.CostItemID] = available_source
    if state.Exhausted then
      return false
    end
  end
  times_list[recipe_index] = nil
  return false
end

function s_CSM_IE_ExchangeSystem:_BuildTargetPlan(target_item_id, requested_count, exactly, inventory, entries, preview)
  local result_enum = self.ParentSubModule.SubModuleConfig.ExchangePlanResult
  local recipes = self:_GetRecipeList(target_item_id)
  if nil == recipes or 0 == #recipes then
    return result_enum.NoRecipe
  end
  local target_inventory = {}
  local target_entries = {}
  if exactly then
    local search_inventory = {}
    local times_list = {}
    local state = {
      NodeCount = 0,
      MaxNodes = MAX_EXACT_SEARCH_NODES,
      Exhausted = false
    }
    if not self:_SearchExactRecipeCombination(recipes, 1, requested_count, search_inventory, times_list, state, inventory) then
      if preview then
        self:_AppendPreviewPlan(recipes, requested_count, true, entries)
      end
      return result_enum.InsufficientMaterial
    end
    for recipe_index, recipe in ipairs(recipes) do
      local times = times_list[recipe_index] or 0
      self:_AppendRecipePlan(target_inventory, recipe, times, target_entries)
    end
    self:_CommitTargetPlan(inventory, target_inventory, entries, target_entries)
    return result_enum.CanExchange
  end
  local remaining = requested_count
  for _, recipe in ipairs(recipes) do
    local available_source = self:_GetInventoryCount(target_inventory, recipe.CostItemID, inventory)
    local available_times = math.floor(available_source / recipe.CostItemCount)
    local needed_times = math.ceil(remaining / recipe.TargetItemCount)
    local times = math.min(available_times, needed_times)
    self:_AppendRecipePlan(target_inventory, recipe, times, target_entries)
    remaining = remaining - times * recipe.TargetItemCount
    if remaining <= 0 then
      self:_CommitTargetPlan(inventory, target_inventory, entries, target_entries)
      return result_enum.CanExchange
    end
  end
  if preview then
    self:_AppendPreviewPlan(recipes, requested_count, false, entries)
  end
  return result_enum.InsufficientMaterial
end

function s_CSM_IE_ExchangeSystem:_ReqExchangeItem(source_item_id, target_item_id, target_item_count)
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  local msg_body = {
    src_item_id = source_item_id,
    des_item_id = target_item_id,
    des_item_count = target_item_count
  }
  _SP.Logger.LogWithGFrameNumber("s_CSM_IE_ExchangeSystem:_ReqExchangeItem: source=%d, target=%d, count=%d", source_item_id, target_item_id, target_item_count)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MINI_ITEM_EXCHANGE_REQ, msg_body, true, nil, nil)
  return true
end

function s_CSM_IE_ExchangeSystem:_OnRecvExchangeItem(msg)
  if 0 ~= msg.result then
    self:_OnProtocolErrorCode("s_CSM_IE_ExchangeSystem:_OnRecvExchangeItem", msg.result)
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_IE_ExchangeSystem:_OnRecvExchangeItem: result=%d, source=%d, source_count=%d, target=%d, target_count=%d", msg.result, msg.src_item_id, msg.src_item_count, msg.des_item_id, msg.des_item_count)
  self.OnItemExchangeCompleteDelegate:Broadcast(msg.result, msg.src_item_id, msg.src_item_count, msg.des_item_id, msg.des_item_count)
end

function s_CSM_IE_ExchangeSystem:_ReqMultiExchange(entries)
  if not _SP.NetWork:IsNetMode() or type(entries) ~= "table" or 0 == #entries then
    return false
  end
  local request_entries = {}
  for _, entry in ipairs(entries) do
    request_entries[#request_entries + 1] = {
      src_item_id = entry.SourceItemID,
      des_item_id = entry.TargetItemID,
      des_item_count = entry.TargetItemCount
    }
  end
  self.PendingMultiExchangeEntries = request_entries
  _SP.Logger.LogWithGFrameNumber("s_CSM_IE_ExchangeSystem:_ReqMultiExchange: %s", _SP.TableToString(request_entries, 2))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_MINI_MULTI_ITEM_EXCHANGE_REQ, {entries = request_entries}, true, nil, nil)
  return true
end

function s_CSM_IE_ExchangeSystem:_OnRecvMultiExchangeItem(msg)
  local results = {}
  for _, result_entry in ipairs(msg.results or {}) do
    results[#results + 1] = {
      SourceItemID = result_entry.src_item_id,
      SourceItemCount = result_entry.src_item_count,
      TargetItemID = result_entry.des_item_id,
      TargetItemCount = result_entry.des_item_count
    }
  end
  if 0 ~= msg.result then
    self:_OnProtocolErrorCode("s_CSM_IE_ExchangeSystem:_OnRecvMultiExchangeItem", msg.result)
  end
  local request_entries = self.PendingMultiExchangeEntries
  self.PendingMultiExchangeEntries = nil
  self.OnMultiItemExchangeCompleteDelegate:Broadcast(msg.result, msg.fail_index, results, msg, request_entries)
end

function s_CSM_IE_ExchangeSystem:RegisterOnItemExchangeCompleteDelegate(LuaObject, Callback, ...)
  return self.OnItemExchangeCompleteDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_IE_ExchangeSystem:UnRegisterOnItemExchangeCompleteDelegate(BindID)
  self.OnItemExchangeCompleteDelegate:UnRegister(BindID)
end

function s_CSM_IE_ExchangeSystem:RegisterOnMultiItemExchangeCompleteDelegate(LuaObject, Callback, ...)
  return self.OnMultiItemExchangeCompleteDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_IE_ExchangeSystem:UnRegisterOnMultiItemExchangeCompleteDelegate(BindID)
  self.OnMultiItemExchangeCompleteDelegate:UnRegister(BindID)
end

function s_CSM_IE_ExchangeSystem:GetExchangeItemCost(TargetItemID)
  local target_item_id = tonumber(TargetItemID) or 0
  if target_item_id <= 0 then
    _SP.Logger.LogWarn("s_CSM_IE_ExchangeSystem:GetExchangeItemCost: invalid TargetItemID=%s", tostring(TargetItemID))
    return false, nil
  end
  local recipe = self:_GetHighestRecipe(target_item_id)
  if nil == recipe then
    _SP.Logger.LogWarn("s_CSM_IE_ExchangeSystem:GetExchangeItemCost: no recipe TargetItemID=%d", target_item_id)
    return false, nil
  end
  return true, recipe
end

function s_CSM_IE_ExchangeSystem:HasRecipe(Requirements)
  if type(Requirements) ~= "table" or 0 == #Requirements then
    return false
  end
  for _, requirement in ipairs(Requirements) do
    if type(requirement) ~= "table" then
      return false
    end
    local target_item_id = tonumber(requirement.item_id) or 0
    local target_count = tonumber(requirement.count) or 0
    if target_item_id <= 0 or target_count <= 0 then
      return false
    end
    local recipe_list = self:_GetRecipeList(target_item_id)
    if nil == recipe_list or 0 == #recipe_list then
      return false
    end
  end
  return true
end

function s_CSM_IE_ExchangeSystem:GetExchangeItemCandidates(TargetItemID)
  local target_item_id = tonumber(TargetItemID) or 0
  if target_item_id <= 0 then
    _SP.Logger.LogWarn("s_CSM_IE_ExchangeSystem:GetExchangeItemCandidates: invalid TargetItemID=%s", tostring(TargetItemID))
    return false, nil
  end
  local recipe_list = self:_GetRecipeList(target_item_id)
  if nil == recipe_list then
    _SP.Logger.LogWarn("s_CSM_IE_ExchangeSystem:GetExchangeItemCandidates: no recipe TargetItemID=%d", target_item_id)
    return false, nil
  end
  return true, _SP.SPUtil.MakeConst(recipe_list)
end

function s_CSM_IE_ExchangeSystem:GetNeedItemID(TargetItemID)
  local ok, recipe = self:GetExchangeItemCost(TargetItemID)
  if not ok then
    return false, 0
  end
  return true, recipe.CostItemID
end

function s_CSM_IE_ExchangeSystem:GetMaxExchangeInfo(TargetItemID)
  local ok, recipe = self:GetExchangeItemCost(TargetItemID)
  if not ok then
    return false, nil
  end
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogError("s_CSM_IE_ExchangeSystem:GetMaxExchangeInfo: PlayerDetailDataModule is nil")
    return false, nil
  end
  local source_count = self.PlayerDetailDataModule:GetItemCount(recipe.CostItemID) or 0
  local max_times = math.floor(source_count / recipe.CostItemCount)
  return true, {
    NeedItemID = recipe.CostItemID,
    MaxTimes = max_times,
    MaxNeedCost = max_times * recipe.CostItemCount,
    MaxDestOut = max_times * recipe.TargetItemCount
  }
end

function s_CSM_IE_ExchangeSystem:CanExchangeItem(TargetItemID, TargetItemCount, SourceItemID, Exactly)
  local target_item_id = tonumber(TargetItemID) or 0
  local target_item_count = tonumber(TargetItemCount) or 0
  local source_item_id = tonumber(SourceItemID) or 0
  if target_item_id <= 0 or target_item_count <= 0 or source_item_id < 0 then
    _SP.Logger.LogWarn("s_CSM_IE_ExchangeSystem:CanExchangeItem: invalid target=%d, count=%d, source=%d", target_item_id, target_item_count, source_item_id)
    return false
  end
  local recipe = self:_GetHighestRecipe(target_item_id)
  if nil == recipe then
    _SP.Logger.LogWarn("s_CSM_IE_ExchangeSystem:CanExchangeItem: no recipe target=%d", target_item_id)
    return false
  end
  if true == Exactly and 0 ~= target_item_count % recipe.TargetItemCount then
    return false
  end
  return source_item_id <= 0 or source_item_id == recipe.CostItemID
end

function s_CSM_IE_ExchangeSystem:TryExchangeItem(TargetItemID, TargetItemCount, SourceItemID, Exactly)
  if not self:CanExchangeItem(TargetItemID, TargetItemCount, SourceItemID, Exactly) then
    return false
  end
  local target_item_id = tonumber(TargetItemID)
  local target_item_count = tonumber(TargetItemCount)
  local recipe = self:_GetHighestRecipe(target_item_id)
  local exchange_times = true == Exactly and target_item_count / recipe.TargetItemCount or math.ceil(target_item_count / recipe.TargetItemCount)
  local actual_target_count = exchange_times * recipe.TargetItemCount
  local required_source_count = exchange_times * recipe.CostItemCount
  local actual_source_item_id = recipe.CostItemID
  local source_count = self.PlayerDetailDataModule ~= nil and (self.PlayerDetailDataModule:GetItemCount(actual_source_item_id) or 0) or 0
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogError("s_CSM_IE_ExchangeSystem:TryExchangeItem: PlayerDetailDataModule is nil")
    return false
  end
  if required_source_count > source_count then
    _SP.Logger.LogWarn("s_CSM_IE_ExchangeSystem:TryExchangeItem: source not enough, have=%d, need=%d", source_count, required_source_count)
    return false
  end
  return self:_ReqExchangeItem(actual_source_item_id, target_item_id, actual_target_count)
end

function s_CSM_IE_ExchangeSystem:TryMultiExchangeItem(Requirements, Exactly)
  local can_exchange, _, entries = self:GetItemExchangePlan(Requirements, Exactly)
  if not can_exchange then
    return false
  end
  return self:ExecuteItemExchangePlan(entries)
end

function s_CSM_IE_ExchangeSystem:GetItemExchangePlan(Requirements, Exactly, Preview)
  local result_enum = self.ParentSubModule.SubModuleConfig.ExchangePlanResult
  if type(Requirements) ~= "table" or 0 == #Requirements then
    return false, {}, {}
  end
  local inventory = {}
  local entries = {}
  local requirement_results = {}
  local can_exchange = true
  for index, requirement in ipairs(Requirements) do
    local target_item_id = tonumber(requirement and requirement.item_id) or 0
    local target_count = tonumber(requirement and requirement.count) or 0
    if target_item_id <= 0 or target_count <= 0 then
      requirement_results[index] = result_enum.NoRecipe
      can_exchange = false
    else
      local target_result_code = self:_BuildTargetPlan(target_item_id, target_count, true == Exactly, inventory, entries, true == Preview)
      requirement_results[index] = target_result_code
      if target_result_code ~= result_enum.CanExchange then
        can_exchange = false
      end
    end
  end
  return can_exchange, requirement_results, entries
end

function s_CSM_IE_ExchangeSystem:ExecuteItemExchangePlan(ItemExchangeEntries)
  return self:_ReqMultiExchange(ItemExchangeEntries)
end

return s_CSM_IE_ExchangeSystem

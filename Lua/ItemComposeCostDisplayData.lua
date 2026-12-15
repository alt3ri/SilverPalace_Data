local ItemComposeCostDisplayData = {}
ItemComposeCostDisplayData.__metatable = false
ItemComposeCostDisplayData.__index = ItemComposeCostDisplayData

function ItemComposeCostDisplayData:__newindex(key, value)
  _SP.Logger.LogWarn("[ItemComposeCostDisplayData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function ItemComposeCostDisplayData:__tostring()
  return self:ToString()
end

function ItemComposeCostDisplayData.New(cost_id)
  local cost_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemComposeCostTable, cost_id)
  if nil == cost_cfg then
    _SP.Logger.LogCfgError("P_ItemComposeCostTable", cost_id, nil, "ItemComposeCostDisplayData.New: P_ItemComposeCostTable row not found by ID = %s", tostring(cost_id))
    return nil
  end
  if type(cost_cfg.CostItemID) ~= "table" or #cost_cfg.CostItemID < 1 then
    _SP.Logger.LogWarn("ItemComposeCostDisplayData.New: P_ItemComposeCostTable's column CostItemID should have at least one C_ItemUITable id in row with ID = %s", tostring(cost_id))
    return nil
  end
  local cost_item_data_list = {}
  for _, item_id in ipairs(cost_cfg.CostItemID) do
    local item_ui_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, item_id)
    if nil == item_ui_cfg then
      _SP.Logger.LogCfgError("C_ItemUITable", item_id, nil, "ItemComposeCostDisplayData.New: C_ItemUITable row not found by ID = %s", tostring(item_id))
      return nil
    end
    cost_item_data_list[#cost_item_data_list + 1] = {
      ID = item_id,
      Icon = item_ui_cfg.Icon,
      Rare = item_ui_cfg.Rare
    }
  end
  local instance = setmetatable({
    ID = cost_id,
    CostItemData = cost_item_data_list,
    CostTotalCount = cost_cfg.CostItemCount
  }, ItemComposeCostDisplayData)
  return instance
end

function ItemComposeCostDisplayData:SetOwner(owner)
  if nil == owner then
    _SP.Logger.LogWarn("ItemComposeCostDisplayData:SetOwner: Parameter owner is nil")
    return
  end
  rawset(self, "Owner", owner)
end

function ItemComposeCostDisplayData:IsFixedCost()
  return 1 == #self.CostItemData
end

function ItemComposeCostDisplayData:GetFixedItemIdCount()
  return {
    item_id = self.CostItemData[1].ID,
    count = self.CostTotalCount
  }
end

function ItemComposeCostDisplayData:HasItem(item_id)
  for _, cost_item_data in ipairs(self.CostItemData) do
    if item_id == cost_item_data.ID then
      return true
    end
  end
  return false
end

function ItemComposeCostDisplayData:FillItemIDList(out_item_id_list)
  for _, cost_item_data in ipairs(self.CostItemData) do
    out_item_id_list[#out_item_id_list + 1] = cost_item_data.ID
  end
end

return ItemComposeCostDisplayData

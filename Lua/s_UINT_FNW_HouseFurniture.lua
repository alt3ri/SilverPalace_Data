local s_UINT_FNW_HouseFurniture = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function is_valid_attached_list(attached_list)
  if type(attached_list) ~= "table" then
    return false
  end
  for _, attached in ipairs(attached_list) do
    if type(attached) ~= "table" or tonumber(attached.attached_id) == nil or nil == tonumber(attached.furniture_id) or not is_valid_attached_list(attached.sub_attached_list or {}) then
      return false
    end
  end
  return true
end

function s_UINT_FNW_HouseFurniture:OnConstruct()
  self._FurnitureByHouse = {}
  self._PendingInventory = {}
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_DATA_RSP.cmd, self, self.FakeResponse_HouseInteriorData)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FURNITURE_SAVE_HOUSE_PLACEMENT_RSP.cmd, self, self.FakeResponse_FurnitureSave)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_HOUSE_INTERIOR_DATA_REQ.cmd, _SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_DATA_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FURNITURE_SAVE_HOUSE_PLACEMENT_REQ.cmd, _SP.MsgInfo.MsgType.SC_FURNITURE_SAVE_HOUSE_PLACEMENT_RSP.cmd)
end

function s_UINT_FNW_HouseFurniture:OnInitializeNetworkData()
end

function s_UINT_FNW_HouseFurniture:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_DATA_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_FURNITURE_SAVE_HOUSE_PLACEMENT_RSP.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_HOUSE_INTERIOR_DATA_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_FURNITURE_SAVE_HOUSE_PLACEMENT_REQ.cmd)
  self._FurnitureByHouse = nil
  self._PendingInventory = nil
end

local function get_table(table_name)
  local data_manager = _SP.DataManager
  local table_type = nil ~= data_manager and nil ~= data_manager.DBConfig and data_manager.DBConfig.TableType[table_name]
  return nil ~= table_type and data_manager:GetTable(table_type) or nil
end

local function has_mount_type(mount_types, target_mount_type)
  if type(mount_types) ~= "table" then
    return tonumber(mount_types) == tonumber(target_mount_type)
  end
  for _, mount_type in pairs(mount_types) do
    if tonumber(mount_type) == tonumber(target_mount_type) then
      return true
    end
  end
  return false
end

local function build_default_house_data(house_id)
  local house_table = get_table("P_HouseInteriorTable")
  local map_table = get_table("P_HomeDecorationMapTable")
  local slot_table = get_table("P_HomeDecorationSlotTable")
  local item_table = get_table("P_HomeDecorationItemTable")
  if nil == house_table or nil == map_table or nil == slot_table or nil == item_table then
    return nil, "HomeDecoration tables are unavailable"
  end
  local interior_id
  for table_key, house_row in pairs(house_table) do
    if tonumber(house_row.HouseID) == house_id then
      interior_id = tonumber(house_row.ID or table_key)
      break
    end
  end
  if nil == interior_id then
    return nil, "Interior house configuration is unavailable"
  end
  local map_row
  for table_key, candidate in pairs(map_table) do
    if tonumber(candidate.ID or table_key) == interior_id then
      map_row = candidate
      break
    end
  end
  if nil == map_row then
    return nil, "Interior decoration map configuration is unavailable"
  end
  local ai_butler_type = _SP.DataManager.DataEnumTypeConfig.HomeDecorationMountType.AIButler
  local slot_by_id = {}
  for table_key, slot_row in pairs(slot_table) do
    local slot_id = tonumber(slot_row.ID or table_key)
    if nil ~= slot_id then
      slot_by_id[slot_id] = slot_row
    end
  end
  local item_by_id = {}
  for table_key, item_row in pairs(item_table) do
    local item_id = tonumber(item_row.ID or table_key)
    if nil ~= item_id then
      item_by_id[item_id] = item_row
    end
  end
  local placements = {}
  local inventory_by_id = {}
  local seen_slot_ids = {}
  for _, slot_value in ipairs(map_row.SlotIDs or {}) do
    local slot_id = tonumber(slot_value)
    if nil ~= slot_id and not seen_slot_ids[slot_id] then
      seen_slot_ids[slot_id] = true
      local slot_row = slot_by_id[slot_id]
      if nil == slot_row then
        return nil, string.format("Decoration slot configuration is unavailable: %s", tostring(slot_id))
      end
      if not has_mount_type(slot_row.MountType, ai_butler_type) then
        local furniture_id = tonumber(slot_row.DefaultDecorationItemID)
        if nil == furniture_id or furniture_id <= 0 or nil == item_by_id[furniture_id] then
          return nil, string.format("Default decoration item is unavailable: slot=%s item=%s", tostring(slot_id), tostring(furniture_id))
        end
        placements[#placements + 1] = {
          position_id = slot_id,
          furniture_id = furniture_id,
          attached_list = {}
        }
        inventory_by_id[furniture_id] = (inventory_by_id[furniture_id] or 0) + 1
      end
    end
  end
  if 0 == #placements then
    return nil, "Interior decoration map has no ordinary slots"
  end
  table.sort(placements, function(left, right)
    return left.position_id < right.position_id
  end)
  local inventory = {}
  for furniture_id, used_count in pairs(inventory_by_id) do
    inventory[#inventory + 1] = {
      furniture_id = furniture_id,
      count = used_count,
      used_count = used_count
    }
  end
  table.sort(inventory, function(left, right)
    return left.furniture_id < right.furniture_id
  end)
  return {placements = placements, inventory = inventory}
end

local function merge_inventory_delta(data, inventory_delta)
  for furniture_id, count in pairs(inventory_delta or {}) do
    local found = false
    for _, inventory in ipairs(data.inventory) do
      if inventory.furniture_id == furniture_id then
        inventory.count = inventory.count + count
        found = true
        break
      end
    end
    if not found then
      data.inventory[#data.inventory + 1] = {
        furniture_id = furniture_id,
        count = count,
        used_count = 0
      }
    end
  end
end

local function apply_pending_inventory(self, house_id, data)
  local pending = self._PendingInventory[house_id]
  local pending_before_house = self._PendingInventory[0]
  if nil == pending and nil == pending_before_house then
    return
  end
  merge_inventory_delta(data, pending_before_house)
  merge_inventory_delta(data, pending)
  if nil ~= pending then
    self._PendingInventory[house_id] = nil
  end
  table.sort(data.inventory, function(left, right)
    return left.furniture_id < right.furniture_id
  end)
end

local function get_house_data(self, house_id)
  house_id = tonumber(house_id)
  if nil == house_id or house_id <= 0 then
    return nil, "Invalid house_id"
  end
  local data = self._FurnitureByHouse[house_id]
  if nil ~= data then
    return data
  end
  local build_error
  data, build_error = build_default_house_data(house_id)
  if nil == data then
    return nil, build_error
  end
  apply_pending_inventory(self, house_id, data)
  self._FurnitureByHouse[house_id] = data
  return data
end

function s_UINT_FNW_HouseFurniture:AddLocalFurniture(furniture_id, count)
  furniture_id = tonumber(furniture_id)
  count = tonumber(count)
  if nil == furniture_id or furniture_id <= 0 then
    return false
  end
  if nil == count or count <= 0 then
    return false
  end
  local has_initialized_house = false
  for _, data in pairs(self._FurnitureByHouse) do
    has_initialized_house = true
    data.inventory = data.inventory or {}
    local found = false
    for _, inventory in ipairs(data.inventory) do
      if tonumber(inventory.furniture_id) == furniture_id then
        inventory.count = tonumber(inventory.count or 0) + count
        found = true
        break
      end
    end
    if not found then
      data.inventory[#data.inventory + 1] = {
        furniture_id = furniture_id,
        count = count,
        used_count = 0
      }
    end
  end
  self._PendingInventory[0] = self._PendingInventory[0] or {}
  self._PendingInventory[0][furniture_id] = (self._PendingInventory[0][furniture_id] or 0) + count
  if not has_initialized_house then
    return true
  end
  return true
end

function s_UINT_FNW_HouseFurniture:FakeResponse_HouseInteriorData(lua_obj, callback, body)
  local house_id = tonumber(body and body.house_id)
  local data = get_house_data(self, house_id)
  if nil == data then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, -1)
    return
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    house_id = house_id,
    furniture = _SP.DeepCopyTable(data, {})
  })
end

function s_UINT_FNW_HouseFurniture:FakeResponse_FurnitureSave(lua_obj, callback, body)
  local house_id = tonumber(body and body.house_id)
  local data = get_house_data(self, house_id)
  if nil ~= data and type(body and body.placements) == "table" then
    for _, placement in ipairs(body.placements) do
      local position_id = type(placement) == "table" and tonumber(placement.position_id) or nil
      if nil ~= position_id and position_id > 0 and nil ~= tonumber(placement.furniture_id) and is_valid_attached_list(placement.attached_list or {}) then
        local replaced = false
        for index, existing in ipairs(data.placements) do
          if tonumber(existing.position_id) == position_id then
            data.placements[index] = _SP.DeepCopyTable(placement, {})
            replaced = true
            break
          end
        end
        if not replaced then
          data.placements[#data.placements + 1] = _SP.DeepCopyTable(placement, {})
        end
      end
    end
    table.sort(data.placements, function(left, right)
      return tonumber(left.position_id) < tonumber(right.position_id)
    end)
  end
  self.ParentSubModule:Call(lua_obj, callback, {result = 0})
end

return s_UINT_FNW_HouseFurniture

local ItemComposeRecipeDisplayData = require("Module/CommonSubModule/SubModule_ItemComposeUI/ModuleSystem/Data/ItemComposeRecipeDisplayData")
local ItemComposeTypeDisplayData = {}
ItemComposeTypeDisplayData.__metatable = false
ItemComposeTypeDisplayData.__index = ItemComposeTypeDisplayData

function ItemComposeTypeDisplayData:__newindex(key, value)
  _SP.Logger.LogWarn("[ItemComposeTypeDisplayData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function ItemComposeTypeDisplayData:__tostring()
  return self.Name
end

function ItemComposeTypeDisplayData.RecipeSorter(left, right)
  return left.Rare >= right.Rare
end

function ItemComposeTypeDisplayData.EquipmentRecipeSorter(left, right)
  local slot_cfg_left = left.ResultEquipmentSlot ~= nil and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSlotTable, left.ResultEquipmentSlot) or nil
  local slot_cfg_right = right.ResultEquipmentSlot ~= nil and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EquipmentSlotTable, right.ResultEquipmentSlot) or nil
  if nil ~= slot_cfg_left and nil ~= slot_cfg_right then
    return slot_cfg_left.Order < slot_cfg_right.Order
  else
    return nil ~= slot_cfg_left
  end
end

function ItemComposeTypeDisplayData.New(item_compose_type)
  local ItemComposeType = _SP.DataManager.DataEnumTypeConfig.ItemComposeType
  if _SP.FindValueKeyInTbl(ItemComposeType, item_compose_type) == nil then
    _SP.Logger.LogWarn("ItemComposeTypeDisplayData.New: Parameter item_compose_type = %s should be a valid ItemComposeType enum value", tostring(item_compose_type))
    return nil
  end
  local P_ItemComposeRecipeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemComposeRecipeTable)
  if nil == P_ItemComposeRecipeTable then
    _SP.Logger.LogCfgError("P_ItemComposeRecipeTable", nil, nil, "ItemComposeTypeDisplayData.New: P_ItemComposeRecipeTable not found")
    return nil
  end
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemComposeTypeTable, item_compose_type)
  if nil == config then
    _SP.Logger.LogCfgError("C_ItemComposeTypeTable", item_compose_type, nil, "ItemComposeTypeDisplayData.New: C_ItemComposeTypeTable row not found by ID = %s", tostring(item_compose_type))
    return nil
  end
  local recipe_group = {}
  if item_compose_type ~= ItemComposeType.Equipment then
    local recipe_list = {}
    recipe_group[1] = recipe_list
    local shortcut_group_map = {}
    for _, row in pairs(P_ItemComposeRecipeTable) do
      if row.ItemComposeType == item_compose_type then
        local recipe_data = ItemComposeRecipeDisplayData.New(row)
        if nil ~= recipe_data then
          recipe_list[#recipe_list + 1] = recipe_data
          if nil ~= row.ShortcutGroup then
            local shortcut_group = shortcut_group_map[row.ShortcutGroup]
            if nil == shortcut_group then
              shortcut_group = {}
              shortcut_group_map[row.ShortcutGroup] = shortcut_group
            end
            shortcut_group[#shortcut_group + 1] = recipe_data
          end
        end
      end
    end
    for _, shortcut_group in pairs(shortcut_group_map) do
      table.sort(shortcut_group, ItemComposeTypeDisplayData.RecipeSorter)
      for _, recipe_data in pairs(shortcut_group) do
        recipe_data:SetRecipeGroup(shortcut_group)
      end
    end
  else
    local P_EquipmentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_EquipmentTable)
    if nil == P_EquipmentTable then
      _SP.Logger.LogCfgError("P_EquipmentTable", nil, nil, "ItemComposeTypeDisplayData.New: P_EquipmentTable not found")
      return nil
    end
    local C_EquipmentSuitTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentSuitTable)
    if nil == C_EquipmentSuitTable then
      _SP.Logger.LogCfgError("C_EquipmentSuitTable", nil, nil, "ItemComposeTypeDisplayData.New: C_EquipmentSuitTable not found")
      return nil
    end
    local equipment_group_map = {}
    for _, row in pairs(P_ItemComposeRecipeTable) do
      if row.ItemComposeType == item_compose_type then
        local recipe_data = ItemComposeRecipeDisplayData.New(row)
        if nil ~= recipe_data and nil ~= recipe_data.ResultEquipmentID then
          local suit_cfg
          local equipment_cfg = P_EquipmentTable[recipe_data.ResultEquipmentID]
          if nil ~= equipment_cfg then
            suit_cfg = nil ~= equipment_cfg.SuitID and C_EquipmentSuitTable[equipment_cfg.SuitID] or nil
            if nil ~= suit_cfg then
              if nil == suit_cfg.DisplayGroup then
                _SP.Logger.LogWarn("ItemComposeRecipeDisplayData.New: C_EquipmentSuitTable's column DisplayGroup should be a valid EquipmentDisplayGroup enum value in row with ID = %s", tostring(suit_cfg.ID))
              end
            else
              _SP.Logger.LogWarn("ItemComposeTypeDisplayData.New: C_EquipmentSuitTable row not found by ID = %s", tostring(equipment_cfg.SuitID))
            end
          else
            _SP.Logger.LogWarn("ItemComposeTypeDisplayData.New: P_EquipmentTable row not found by ID = %s", tostring(recipe_data.ResultEquipmentID))
          end
          if nil ~= suit_cfg and nil ~= suit_cfg.DisplayGroup then
            local equipment_group = equipment_group_map[suit_cfg.ID]
            if nil == equipment_group then
              equipment_group = ItemComposeRecipeDisplayData.NewEquipmentGroup(suit_cfg, {recipe_data})
              if nil ~= equipment_group then
                equipment_group_map[suit_cfg.ID] = equipment_group
                local recipe_list = recipe_group[suit_cfg.DisplayGroup]
                if nil == recipe_list then
                  recipe_list = {}
                  recipe_group[suit_cfg.DisplayGroup] = recipe_list
                end
                recipe_list[#recipe_list + 1] = equipment_group
              end
            elseif nil ~= equipment_group.RecipeGroup then
              equipment_group.RecipeGroup[#equipment_group.RecipeGroup + 1] = recipe_data
            else
              _SP.Logger.LogError("ItemComposeTypeDisplayData.New: RecipeGroup can't be nil in EquipmentGroup by ID = %s !", tostring(suit_cfg.ID))
            end
          end
        end
      end
    end
    for _, equipment_group in pairs(equipment_group_map) do
      if nil ~= equipment_group.RecipeGroup then
        table.sort(equipment_group.RecipeGroup, ItemComposeTypeDisplayData.EquipmentRecipeSorter)
      end
    end
  end
  local item_to_recipe_list = {}
  local instance = setmetatable({
    ID = item_compose_type,
    Name = _SP.MultiLanguageManager:GetLanguageTransData(config.Name),
    Icon = config.Icon,
    Order = config.Order or item_compose_type,
    RecipeGroup = recipe_group,
    ItemToRecipeList = item_to_recipe_list
  }, ItemComposeTypeDisplayData)
  local temp_item_id_list = {}
  for _, recipe_list in pairs(recipe_group) do
    for _, recipe_data in ipairs(recipe_list) do
      _SP.SPUtil.ResetTable(temp_item_id_list)
      recipe_data:SetOwner(instance)
      recipe_data:FillCostItemIDList(temp_item_id_list)
      for _, item_id in ipairs(temp_item_id_list) do
        local list = item_to_recipe_list[item_id]
        if nil == list then
          list = {}
          item_to_recipe_list[item_id] = list
        end
        list[#list + 1] = recipe_data
      end
    end
  end
  return instance
end

function ItemComposeTypeDisplayData:GetRecipeData(recipe_id, try)
  for group, recipe_data_list in pairs(self.RecipeGroup) do
    for _, recipe_data in ipairs(recipe_data_list) do
      if recipe_data:IsEquipmentGroup() then
        local equipment_recipe_data = recipe_data:GetRecipeDataInGroup(recipe_id)
        if nil ~= equipment_recipe_data then
          return equipment_recipe_data, group
        end
      elseif recipe_data.ID == recipe_id then
        return recipe_data, group
      end
    end
  end
  if not try then
    _SP.Logger.LogWarn("ItemComposeTypeDisplayData:GetRecipeData: Recipe data not found in type = %s by ID = %s", tostring(self.ID), tostring(recipe_id))
  end
  return nil, nil
end

return ItemComposeTypeDisplayData

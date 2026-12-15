local ItemComposeCostDisplayData = require("Module/CommonSubModule/SubModule_ItemComposeUI/ModuleSystem/Data/ItemComposeCostDisplayData")
local ItemComposeRecipeDisplayData = {}

local function FormatItemEffectDescriptions(desc_ids, desc_params)
  if type(desc_ids) == "number" then
    desc_ids = {desc_ids}
  end
  if type(desc_ids) ~= "table" then
    return nil
  end
  local text_list = {}
  local params_list = nil ~= desc_params and _SP.SPUtil.split(desc_params, "#", true) or {}
  for index, desc_id in ipairs(desc_ids) do
    local desc = _SP.MultiLanguageManager:GetLanguageTransData(desc_id)
    local params = params_list[index]
    if type(params) == "string" and "" ~= params then
      params = _SP.SPUtil.split(params, "$", true)
    end
    if type(params) == "table" and #params > 0 then
      desc = _SP.LocalizeUtil.FormatText(desc, table.unpack(params))
    end
    text_list[#text_list + 1] = desc or ""
  end
  return table.concat(text_list)
end

ItemComposeRecipeDisplayData.__metatable = false
ItemComposeRecipeDisplayData.__index = ItemComposeRecipeDisplayData

function ItemComposeRecipeDisplayData:__newindex(key, value)
  _SP.Logger.LogWarn("[ItemComposeRecipeDisplayData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function ItemComposeRecipeDisplayData:__tostring()
  return self.Name
end

function ItemComposeRecipeDisplayData.New(recipe_cfg)
  if nil == recipe_cfg then
    _SP.Logger.LogWarn("ItemComposeRecipeDisplayData.New: Parameter recipe_cfg is nil")
    return nil
  end
  local ItemComposeType = _SP.DataManager.DataEnumTypeConfig.ItemComposeType
  if nil == _SP.FindValueKeyInTbl(ItemComposeType, recipe_cfg.ItemComposeType) then
    _SP.Logger.LogWarn("ItemComposeRecipeDisplayData.New: P_ItemComposeRecipeTable's column ItemComposeType = %s should be a valid ItemComposeType enum value in row with ID = %s", tostring(recipe_cfg.ItemComposeType), tostring(recipe_cfg.ID))
    return nil
  end
  if type(recipe_cfg.ComposeCostID) ~= "table" or #recipe_cfg.ComposeCostID < 1 then
    _SP.Logger.LogWarn("ItemComposeRecipeDisplayData.New: P_ItemComposeRecipeTable's column ComposeCostID should have at least one P_ItemComposeCostTable id in row with ID = %s", tostring(recipe_cfg.ID))
    return nil
  end
  local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, recipe_cfg.ResultItemID)
  if nil == item_cfg then
    _SP.Logger.LogCfgError("P_ItemTable", recipe_cfg.ResultItemID, nil, "ItemComposeRecipeDisplayData.New: P_ItemComposeRecipeTable's column ResultItemID = %s should be a valid P_ItemTable id in row with ID = %s", tostring(recipe_cfg.ResultItemID), tostring(recipe_cfg.ID))
    return nil
  end
  local item_ui_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, recipe_cfg.ResultItemID)
  if nil == item_ui_cfg then
    _SP.Logger.LogCfgError("C_ItemUITable", recipe_cfg.ResultItemID, nil, "ItemComposeRecipeDisplayData.New: P_ItemComposeRecipeTable's column ResultItemID = %s should be a valid C_ItemUITable id in row with ID = %s", tostring(recipe_cfg.ResultItemID), tostring(recipe_cfg.ID))
    return nil
  end
  if nil ~= recipe_cfg.LimitGroupID and nil == _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_LimitGroupTable, recipe_cfg.LimitGroupID) then
    _SP.Logger.LogCfgError("P_LimitGroupTable", recipe_cfg.LimitGroupID, nil, "ItemComposeRecipeDisplayData.New: P_ItemComposeRecipeTable's column LimitGroupID = %s should be a valid P_LimitGroupTable id in row with ID = %s", tostring(recipe_cfg.LimitGroupID), tostring(recipe_cfg.ID))
    return nil
  end
  local item_effect_cfg, item_effect_type_cfg
  if recipe_cfg.ItemComposeType == ItemComposeType.Consumables then
    item_effect_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable, item_cfg.Param)
    if nil == item_effect_cfg then
      _SP.Logger.LogCfgError("P_ItemEffectTable", item_cfg.Param, nil, "ItemComposeRecipeDisplayData.New: P_ItemTable's column Param = %s should be a valid P_ItemEffectTable id in row with ID = %s", tostring(item_cfg.Param), tostring(item_cfg.ID))
      return nil
    end
    item_effect_type_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable, item_effect_cfg.TypeID)
    if nil == item_effect_type_cfg then
      _SP.Logger.LogCfgError("P_ItemEffectTable", item_effect_cfg.TypeID, nil, "ItemComposeRecipeDisplayData.New: P_ItemEffectTable's column TypeID = %s should be a valid P_ItemEffectTypeTable id in row with ID = %s", tostring(item_effect_cfg.TypeID), tostring(item_effect_cfg.ID))
      return nil
    end
  end
  local equipment_cfg
  if recipe_cfg.ItemComposeType == ItemComposeType.Equipment then
    equipment_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_EquipmentTable, item_cfg.Param)
    if nil == equipment_cfg then
      _SP.Logger.LogCfgError("P_EquipmentTable", item_cfg.Param, nil, "ItemComposeRecipeDisplayData.New: P_ItemTable's column Param = %s should be a valid P_EquipmentTable id in row with ID = %s", tostring(item_cfg.Param), tostring(item_cfg.ID))
      return nil
    end
  end
  local cost_list = {}
  for _, cost_id in ipairs(recipe_cfg.ComposeCostID) do
    local cost_data = ItemComposeCostDisplayData.New(cost_id)
    if nil ~= cost_data then
      cost_list[#cost_list + 1] = cost_data
    end
  end
  if #cost_list < 1 then
    return nil
  end
  local instance = setmetatable({
    ID = recipe_cfg.ID,
    Type = recipe_cfg.ItemComposeType,
    Name = _SP.MultiLanguageManager:GetLanguageTransData(item_ui_cfg.Name),
    Desc = {
      (function()
        local desc = _SP.MultiLanguageManager:GetLanguageTransData(item_ui_cfg.Desc)
        local params = item_ui_cfg.DescParams
        if type(params) == "string" and "" ~= params then
          params = _SP.SPUtil.split(params, "#", true)
        end
        if type(params) == "table" and #params > 0 then
          return _SP.LocalizeUtil.FormatText(desc, table.unpack(params))
        end
        return desc
      end)()
    },
    Icon = item_ui_cfg.Icon,
    Rare = item_cfg.Rare,
    CostList = cost_list,
    MoneyCount = math.max(recipe_cfg.MoneyCostCount or 0, 0),
    ResultItemID = recipe_cfg.ResultItemID,
    ResultItemEffectType = nil ~= item_effect_type_cfg and item_effect_type_cfg.EffectType or nil,
    ResultItemEffectIcon = nil ~= item_effect_type_cfg and item_effect_type_cfg.BuffIcon or nil,
    ResultItemEffectDesc = nil ~= item_effect_cfg and FormatItemEffectDescriptions(item_effect_cfg.Desc, item_effect_cfg.DescParams) or nil,
    ResultEquipmentID = nil ~= equipment_cfg and equipment_cfg.ID or nil,
    ResultEquipmentSlot = nil ~= equipment_cfg and equipment_cfg.Slot or nil,
    LimitGroupID = recipe_cfg.LimitGroupID,
    LockHidden = not not recipe_cfg.LockHidden
  }, ItemComposeRecipeDisplayData)
  for _, cost_data in ipairs(cost_list) do
    cost_data:SetOwner(instance)
  end
  return instance
end

function ItemComposeRecipeDisplayData.NewEquipmentGroup(equipment_suit_cfg, equipment_recipe_group)
  local desc_list = {}
  for _, trans_index in ipairs(equipment_suit_cfg.Desc) do
    desc_list[#desc_list + 1] = _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
  end
  local limit_group
  local lock_hidden = true
  for index, equipment_recipe in ipairs(equipment_recipe_group) do
    if 1 == index then
      limit_group = equipment_recipe.LimitGroupID
    elseif limit_group ~= equipment_recipe.LimitGroupID then
      limit_group = nil
    end
    if not equipment_recipe.LockHidden then
      lock_hidden = false
    end
  end
  local instance = setmetatable({
    ID = equipment_suit_cfg.ID,
    Type = _SP.DataManager.DataEnumTypeConfig.ItemComposeType.Equipment,
    Name = _SP.MultiLanguageManager:GetLanguageTransData(equipment_suit_cfg.Name),
    Desc = desc_list,
    Icon = equipment_suit_cfg.Icon,
    Rare = _SP.DataManager.DataEnumTypeConfig.ItemRare.Gold,
    LimitGroupID = limit_group,
    LockHidden = lock_hidden,
    RecipeGroup = equipment_recipe_group
  }, ItemComposeRecipeDisplayData)
  for _, equipment_recipe in ipairs(equipment_recipe_group) do
    equipment_recipe:SetOwnerSuit(instance)
  end
  return instance
end

function ItemComposeRecipeDisplayData:SetOwner(owner)
  if nil == owner then
    _SP.Logger.LogWarn("ItemComposeRecipeDisplayData:SetOwner: Parameter owner is nil")
    return
  end
  rawset(self, "Owner", owner)
  if self:IsEquipmentGroup() then
    if nil == self.RecipeGroup then
      return
    end
    for _, recipe_data in ipairs(self.RecipeGroup) do
      recipe_data:SetOwner(owner)
    end
  end
end

function ItemComposeRecipeDisplayData:SetOwnerSuit(owner_suit)
  if self.ResultEquipmentID == nil then
    _SP.Logger.LogWarn("ItemComposeRecipeDisplayData:SetOwnerSuit: Can only set owner suit to equipment recipe")
    return
  end
  if nil == owner_suit then
    _SP.Logger.LogWarn("ItemComposeRecipeDisplayData:SetOwnerSuit: Parameter owner_suit is nil")
    return
  end
  if not owner_suit:IsEquipmentGroup() then
    _SP.Logger.LogWarn("ItemComposeRecipeDisplayData:SetOwnerSuit: Owner suit should be equipment group")
    return
  end
  rawset(self, "OwnerSuit", owner_suit)
end

function ItemComposeRecipeDisplayData:IsEquipmentGroup()
  return self.ResultItemID == nil
end

function ItemComposeRecipeDisplayData:IsCountLimited()
  return self.LimitGroupID ~= nil
end

function ItemComposeRecipeDisplayData:SetRecipeGroup(recipe_group)
  if type(recipe_group) ~= "table" then
    _SP.Logger.LogWarn("ItemComposeRecipeDisplayData.New: Parameter recipe_group should be table")
    return
  end
  rawset(self, "RecipeGroup", recipe_group)
end

function ItemComposeRecipeDisplayData:GetRecipeDataInGroup(recipe_id)
  if self.RecipeGroup == nil then
    return nil
  end
  for _, recipe_data in ipairs(self.RecipeGroup) do
    if recipe_data.ID == recipe_id then
      return recipe_data
    end
  end
  return nil
end

function ItemComposeRecipeDisplayData:HasCostItem(item_id)
  if self:IsEquipmentGroup() then
    if self.RecipeGroup == nil then
      return false
    end
    for _, recipe_data in ipairs(self.RecipeGroup) do
      if recipe_data:HasCostItem(item_id) then
        return true
      end
    end
  else
    for _, cost_data in ipairs(self.CostList) do
      if cost_data:HasItem(item_id) then
        return true
      end
    end
  end
  return false
end

function ItemComposeRecipeDisplayData:FillCostItemIDList(out_item_id_list)
  if self:IsEquipmentGroup() then
    if self.RecipeGroup == nil then
      return false
    end
    for _, recipe_data in ipairs(self.RecipeGroup) do
      recipe_data:FillCostItemIDList(out_item_id_list)
    end
  else
    for _, cost_data in ipairs(self.CostList) do
      cost_data:FillItemIDList(out_item_id_list)
    end
  end
end

function ItemComposeRecipeDisplayData:IsFixedCost()
  if self:IsEquipmentGroup() then
    return false
  end
  for _, cost_data in ipairs(self.CostList) do
    if not cost_data:IsFixedCost() then
      return false
    end
  end
  return true
end

function ItemComposeRecipeDisplayData:FillFixedCostItemMap(out_cost_item_map)
  if not self:IsFixedCost() then
    return out_cost_item_map
  end
  if type(out_cost_item_map) ~= "table" then
    out_cost_item_map = {}
  else
    _SP.SPUtil.ResetTable(out_cost_item_map)
  end
  for _, cost_data in ipairs(self.CostList) do
    if cost_data:IsFixedCost() then
      out_cost_item_map[cost_data.ID] = {
        cost_data:GetFixedItemIdCount()
      }
    end
  end
  return out_cost_item_map
end

return ItemComposeRecipeDisplayData

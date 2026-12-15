local OutsideAttributeData = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeData")
local OutsideAttributeBriefData = require("Module/CommonSubModule/SubModule_OutsideAttribute/Utility/OutsideAttributeBriefData")
local item_id_to_equipment_id, equipment_id_to_item_id
local EquipmentData = {}
EquipmentData.__metatable = false
EquipmentData.__index = EquipmentData

function EquipmentData:__newindex(key, value)
  _SP.Logger.LogWarn("[EquipmentData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function EquipmentData:__tostring()
  return string.format("TID: %s, UID: %s, ItemID: %s, Rare: %s, Slot: %s, Name: %s, Level: %s, Owner: %s, Lock: %s%s", tostring(self.TID), tostring(self.UID), tostring(self.ItemTID), tostring(self.Rare), tostring(self.Slot), self:GetName() or "Unknown", tostring(self.Level), tostring(self.OwnerUID), tostring(self.LockState), self.SuitTID ~= nil and string.format(", Suit: %s", tostring(self.SuitTID)) or "")
end

local function BuildTableIDSet(table_type)
  local target_table = _SP.DataManager:GetTable(table_type)
  if nil == target_table then
    return nil
  end
  local id_set = {}
  for id in pairs(target_table) do
    id_set[id] = true
  end
  return id_set
end

function EquipmentData.BuildEquipmentItemCache()
  if nil ~= item_id_to_equipment_id then
    return
  end
  local P_ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  if nil == P_ItemTable then
    _SP.Logger.LogCfgError("P_ItemTable", nil, nil, "EquipmentData.BuildEquipmentItemCache: P_ItemTable not found !")
    return
  end
  local main_equipment_id_set = BuildTableIDSet(_SP.DataManager.DBConfig.TableType.P_MainEquipmentTable)
  local sub_equipment_id_set = BuildTableIDSet(_SP.DataManager.DBConfig.TableType.P_SubEquipmentTable)
  if nil == main_equipment_id_set or nil == sub_equipment_id_set then
    _SP.Logger.LogCfgError("P_MainEquipmentTable", nil, nil, "EquipmentData.BuildEquipmentItemCache: equipment table not loaded !")
    return
  end
  local item_id_to_equipment = {}
  local equipment_id_to_item = {}
  local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  for _, row in pairs(P_ItemTable) do
    if row.UseType == UseEffectType.AddEquipment and nil ~= row.Param and nil ~= row.Param[1] then
      local equipment_tid = row.Param[1]
      if main_equipment_id_set[equipment_tid] or sub_equipment_id_set[equipment_tid] then
        if nil == equipment_id_to_item[equipment_tid] then
          item_id_to_equipment[row.ID] = equipment_tid
          equipment_id_to_item[equipment_tid] = row.ID
        else
          _SP.Logger.LogWarn("EquipmentData.BuildEquipmentItemCache: Equipment %s has repeatedly matched item %s and item %s", tostring(equipment_tid), tostring(equipment_id_to_item[equipment_tid]), tostring(row.ID))
        end
      end
    end
  end
  item_id_to_equipment_id = item_id_to_equipment
  equipment_id_to_item_id = equipment_id_to_item
end

EquipmentData.BuildEquipmentItemCache()

function EquipmentData.GetEquipmentIDByItemID(item_id, try)
  EquipmentData.BuildEquipmentItemCache()
  local equipment_tid = item_id_to_equipment_id[item_id]
  if nil == equipment_tid and not try then
    _SP.Logger.LogWarn("EquipmentData.GetEquipmentIDByItemID: Equipment id not found by item id = %s", tostring(item_id))
  end
  return equipment_tid
end

function EquipmentData.GetItemIDByEquipmentID(equipment_tid, try)
  EquipmentData.BuildEquipmentItemCache()
  local item_id = equipment_id_to_item_id[equipment_tid]
  if nil == item_id and not try then
    _SP.Logger.LogWarn("EquipmentData.GetItemIDByEquipmentID: Item id not found by equipment id = %s", tostring(equipment_tid))
  end
  return item_id
end

function EquipmentData.BuildMainEquipmentRefineCache()
  local refine_cache = {}
  EquipmentData.MainEquipmentRefineCache = _SP.SPUtil.MakeConst(refine_cache)
  local P_MainEquipmentRefineTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MainEquipmentRefineTable)
  if nil == P_MainEquipmentRefineTable then
    _SP.Logger.LogCfgError("P_MainEquipmentRefineTable", nil, nil, "EquipmentData.BuildMainEquipmentRefineCache: P_MainEquipmentRefineTable not found !")
    return
  end
  for _, row in pairs(P_MainEquipmentRefineTable) do
    local level_to_attr_scale_map = refine_cache[row.RefineID]
    if nil == level_to_attr_scale_map then
      level_to_attr_scale_map = {}
      refine_cache[row.RefineID] = level_to_attr_scale_map
    end
    level_to_attr_scale_map[row.SubAttributeLevel] = row.SubAttributeScale
  end
end

EquipmentData.BuildMainEquipmentRefineCache()

function EquipmentData.BuildSubEquipmentAttrScaleCache()
  local attr_scale_cache = {}
  EquipmentData.SubEquipmentAttrScaleCache = _SP.SPUtil.MakeConst(attr_scale_cache)
  local P_SubEquipmentAttrScaleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubEquipmentAttrScaleTable)
  if nil == P_SubEquipmentAttrScaleTable then
    _SP.Logger.LogCfgError("P_SubEquipmentAttrScaleTable", nil, nil, "EquipmentData.BuildSubEquipmentAttrScaleCache: P_SubEquipmentAttrScaleTable not found !")
    return
  end
  for _, row in pairs(P_SubEquipmentAttrScaleTable) do
    local rare_to_level_map = attr_scale_cache[row.ScaleID]
    if nil == rare_to_level_map then
      rare_to_level_map = {}
      attr_scale_cache[row.ScaleID] = rare_to_level_map
    end
    local level_to_attr_scale_map = rare_to_level_map[row.Rare]
    if nil == level_to_attr_scale_map then
      level_to_attr_scale_map = {}
      rare_to_level_map[row.Rare] = level_to_attr_scale_map
    end
    level_to_attr_scale_map[row.EquipmentLevel] = row.AttributeScale
  end
end

EquipmentData.BuildSubEquipmentAttrScaleCache()

function EquipmentData.BuildMainEquipmentEnchantLevelCache()
  if EquipmentData.MainEquipmentEnchantLevelFactorCache ~= nil then
    return
  end
  local factor_cache = {}
  local max_level_cache = {}
  local table_data = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MainEquipmentEnchantLvTable)
  for _, row in pairs(table_data or {}) do
    local level_factor_cache = factor_cache[row.UpgradeID]
    if nil == level_factor_cache then
      level_factor_cache = {}
      factor_cache[row.UpgradeID] = level_factor_cache
    end
    level_factor_cache[row.Level] = row.Factor or 10000
    max_level_cache[row.UpgradeID] = math.max(max_level_cache[row.UpgradeID] or 0, row.Level or 0)
  end
  EquipmentData.MainEquipmentEnchantLevelFactorCache = _SP.SPUtil.MakeDeepConst(factor_cache)
  EquipmentData.MainEquipmentEnchantLevelMaxCache = _SP.SPUtil.MakeDeepConst(max_level_cache)
end

function EquipmentData.GetMainEquipmentEnchantLevelFactor(upgrade_id, level)
  EquipmentData.BuildMainEquipmentEnchantLevelCache()
  local level_factor_cache = EquipmentData.MainEquipmentEnchantLevelFactorCache[upgrade_id]
  return nil ~= level_factor_cache and level_factor_cache[level] or 10000
end

function EquipmentData.GetMainEquipmentEnchantLevelMax(upgrade_id)
  EquipmentData.BuildMainEquipmentEnchantLevelCache()
  return EquipmentData.MainEquipmentEnchantLevelMaxCache[upgrade_id] or 0
end

function EquipmentData.New(equip_tid, item_tid, opts)
  local is_main_equip = false
  local equip_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SubEquipmentTable, equip_tid)
  if nil == equip_cfg then
    equip_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MainEquipmentTable, equip_tid)
    is_main_equip = nil ~= equip_cfg
  end
  if nil == equip_cfg then
    _SP.Logger.LogCfgError("P_MainEquipmentTable", equip_tid, nil, "EquipmentData.New: Equipment config not found by ID = %s", tostring(equip_tid))
    return nil
  end
  item_tid = nil ~= item_tid and 0 ~= item_tid and item_tid or EquipmentData.GetItemIDByEquipmentID(equip_tid, true)
  local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, item_tid)
  local uid = nil ~= opts and opts.uid or 0
  local owner_uid = nil ~= opts and opts.owner_uid or 0
  local is_lock = nil ~= opts and opts.is_lock or false
  local refine_level_array = nil ~= opts and _SP.CopyTable(opts.refine_level_array, {}) or nil
  local enchant_ids = nil ~= opts and opts.enchant_ids or nil
  local enchant_levels = nil ~= opts and opts.enchant_levels or nil
  local enchant_id_candidate = nil ~= opts and opts.enchant_id_candidate or nil
  local total_enchant_count = nil ~= opts and opts.total_enchant_count or 0
  local instance = setmetatable({
    TID = equip_tid,
    UID = uid,
    ItemTID = item_tid or 0,
    Rare = nil ~= item_cfg and item_cfg.Rare or nil,
    Slot = is_main_equip and tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_EquipmentConstConfig, "MainEquipmentSlot")) or equip_cfg.Slot,
    Level = equip_cfg.EquipmentLevel,
    OwnerUID = owner_uid,
    MainAttributes = {},
    SubAttributes = {},
    LockState = is_lock,
    IsMainEquipment = is_main_equip,
    AffixID = equip_cfg.AffixID,
    RefineLevels = nil ~= refine_level_array and _SP.CopyTable(refine_level_array, {}) or nil,
    EnchantIDs = is_main_equip and _SP.CopyTable(enchant_ids or {}, {}) or {},
    EnchantLevels = is_main_equip and _SP.CopyTable(enchant_levels or {}, {}) or {},
    EnchantIDCandidate = is_main_equip and enchant_id_candidate or 0,
    TotalEnchantCount = is_main_equip and total_enchant_count or 0,
    SuitTID = equip_cfg.SuitID
  }, EquipmentData)
  if is_main_equip then
    for index = 1, 4 do
      instance.EnchantIDs[index] = instance.EnchantIDs[index] or 0
      instance.EnchantLevels[index] = instance.EnchantLevels[index] or 0
    end
  end
  instance:_InitAttributeValue(equip_cfg)
  return instance
end

function EquipmentData.NewFromProtocol(protocol_data)
  if nil == protocol_data then
    return nil
  end
  local enchant_data = protocol_data.enchant_data or {}
  local enchant_ids, enchant_levels = {}, {}
  for index = 1, 4 do
    local slot = nil ~= enchant_data.slots and enchant_data.slots[index] or nil
    enchant_ids[index] = nil ~= slot and slot.id or 0
    enchant_levels[index] = nil ~= slot and slot.level or 0
  end
  return EquipmentData.New(protocol_data.tid, nil, {
    uid = protocol_data.uid,
    owner_uid = protocol_data.owner_uid,
    is_lock = protocol_data.is_lock,
    refine_level_array = protocol_data.refine_level_array,
    enchant_ids = enchant_ids,
    enchant_levels = enchant_levels,
    enchant_id_candidate = enchant_data.id_candidate,
    total_enchant_count = enchant_data.total_count
  })
end

function EquipmentData.NewFromInstance(instance)
  if nil == instance then
    return nil
  end
  return EquipmentData.New(instance.TID, instance.ItemTID, {
    uid = instance.UID,
    owner_uid = instance.OwnerUID,
    is_lock = instance.LockState,
    refine_level_array = instance.RefineLevels,
    enchant_ids = instance.EnchantIDs,
    enchant_levels = instance.EnchantLevels,
    enchant_id_candidate = instance.EnchantIDCandidate,
    total_enchant_count = instance.TotalEnchantCount
  })
end

function EquipmentData:_AppendAttribute(target, attr_name, attr_value, table_name, row_id, index)
  local invalid_name = nil == attr_name or "" == attr_name
  local invalid_value = nil == attr_value or 0 == attr_value
  if invalid_name and invalid_value then
    return false
  end
  if invalid_name or invalid_value then
    _SP.Logger.LogCfgError(table_name, row_id, nil, "EquipmentData:_InitAttributeValue: attribute type/value mismatch at index = %s", tostring(index))
    return false
  end
  local attribute_data = OutsideAttributeBriefData.NewFromName(attr_name, attr_value)
  if nil ~= attribute_data then
    target[#target + 1] = attribute_data
    return true
  end
  return false
end

function EquipmentData:_GetSubEquipmentMainAttributeScale(attr_scale_id)
  local rare_to_level_map = EquipmentData.SubEquipmentAttrScaleCache[attr_scale_id]
  local level_to_attr_scale_map = nil ~= rare_to_level_map and rare_to_level_map[self.Rare or -1] or nil
  return nil ~= level_to_attr_scale_map and level_to_attr_scale_map[self.Level] or 10000
end

function EquipmentData:_InitAttributeValue(equip_cfg)
  if nil == equip_cfg then
    return
  end
  local main_attr_count = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_EquipmentConstConfig, "MainAttributeCountMax")) or 0
  local sub_attr_count = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_EquipmentConstConfig, "SubAttributeCountMax")) or 0
  if self.IsMainEquipment then
    for main_attr_index = 1, main_attr_count do
      local column_type = "MainAttributeType" .. tostring(main_attr_index)
      local column_value = "MainAttributeValue" .. tostring(main_attr_index)
      local attr_name = equip_cfg[column_type]
      local attr_value = equip_cfg[column_value]
      self:_AppendAttribute(self.MainAttributes, attr_name, attr_value, "P_MainEquipmentTable", equip_cfg.ID, main_attr_index)
    end
    for sub_attr_index = 1, sub_attr_count do
      local column_type = "SubAttributeType" .. tostring(sub_attr_index)
      local column_value = "SubAttributeBaseValue" .. tostring(sub_attr_index)
      local attr_name = equip_cfg[column_type]
      local attr_value = equip_cfg[column_value]
      self:_AppendAttribute(self.SubAttributes, attr_name, attr_value, "P_MainEquipmentTable", equip_cfg.ID, sub_attr_index)
    end
  else
    local attr_group_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SubEquipmentAttrGroupTable, equip_cfg.AttributeGroupID)
    if nil == attr_group_cfg then
      _SP.Logger.LogCfgError("P_SubEquipmentAttrGroupTable", equip_cfg.AttributeGroupID, nil, "EquipmentData:_InitAttributeValue: P_SubEquipmentAttrGroupTable row not found by ID = %s and equipment ID = %s", tostring(equip_cfg.AttributeGroupID), tostring(equip_cfg.ID))
      return
    end
    for main_attr_index = 1, main_attr_count do
      local column_type = "MainAttributeType" .. tostring(main_attr_index)
      local column_value = "MainAttributeValue" .. tostring(main_attr_index)
      local attr_name = attr_group_cfg[column_type]
      local attr_value = attr_group_cfg[column_value]
      local attr_scale_id = nil ~= attr_group_cfg.MainAttributeScaleID and attr_group_cfg.MainAttributeScaleID[main_attr_index] or nil
      if nil ~= attr_name and "" ~= attr_name and nil ~= attr_value and 0 ~= attr_value and nil ~= attr_scale_id then
        local attr_scale = self:_GetSubEquipmentMainAttributeScale(attr_scale_id)
        self:_AppendAttribute(self.MainAttributes, attr_name, attr_value * attr_scale * 1.0E-4, "P_SubEquipmentAttrGroupTable", attr_group_cfg.ID, main_attr_index)
      elseif (nil ~= attr_name and "" ~= attr_name or nil ~= attr_value and 0 ~= attr_value) and (nil == attr_name or "" == attr_name or nil == attr_value or 0 == attr_value) then
        _SP.Logger.LogCfgError("P_SubEquipmentAttrGroupTable", attr_group_cfg.ID, nil, "EquipmentData:_InitAttributeValue: attribute type/value mismatch at index = %s", tostring(main_attr_index))
      end
    end
    for sub_attr_index = 1, sub_attr_count do
      local column_type = "SubAttributeType" .. tostring(sub_attr_index)
      local column_value = "SubAttributeBaseValue" .. tostring(sub_attr_index)
      local attr_name = attr_group_cfg[column_type]
      local attr_value = attr_group_cfg[column_value]
      self:_AppendAttribute(self.SubAttributes, attr_name, attr_value, "P_SubEquipmentAttrGroupTable", attr_group_cfg.ID, sub_attr_index)
    end
  end
  self:_UpdateSubAttributeValue(equip_cfg)
end

function EquipmentData:_UpdateSubAttributeValue(equip_cfg)
  if nil == equip_cfg then
    equip_cfg = self:GetPublicConfig()
  end
  if nil == equip_cfg then
    return
  end
  local sub_equipment_attr_group_cfg
  if not self.IsMainEquipment then
    sub_equipment_attr_group_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SubEquipmentAttrGroupTable, equip_cfg.AttributeGroupID)
    if nil == sub_equipment_attr_group_cfg then
      _SP.Logger.LogCfgError("P_SubEquipmentAttrGroupTable", equip_cfg.AttributeGroupID, nil, "EquipmentData:_UpdateSubAttributeValue: P_SubEquipmentAttrGroupTable row not found by ID = %s and equipment ID = %s", tostring(equip_cfg.AttributeGroupID), tostring(equip_cfg.ID))
      return
    end
  end
  for index, attribute_data in ipairs(self.SubAttributes) do
    local refine_id
    if self.IsMainEquipment then
      refine_id = nil ~= equip_cfg.SubAttributeRefineID and equip_cfg.SubAttributeRefineID[index] or nil
    elseif nil ~= sub_equipment_attr_group_cfg then
      refine_id = nil ~= sub_equipment_attr_group_cfg.SubAttributeRefineID and sub_equipment_attr_group_cfg.SubAttributeRefineID[index] or nil
    end
    local level_to_attr_scale_map = nil ~= refine_id and EquipmentData.MainEquipmentRefineCache[refine_id] or nil
    if nil ~= level_to_attr_scale_map then
      local level = nil ~= self.RefineLevels and self.RefineLevels[index] or nil
      if nil ~= level then
        local attr_scale = level_to_attr_scale_map[level]
        if nil == attr_scale then
          _SP.Logger.LogWarn("P_MainEquipmentRefineTable row not found by RefineID = %s and SubAttributeLevel = %s", tostring(refine_id), tostring(level))
          attr_scale = 10000
        end
        local base_value
        if self.IsMainEquipment then
          base_value = equip_cfg["SubAttributeBaseValue" .. tostring(index)] or 0
        else
          base_value = sub_equipment_attr_group_cfg["SubAttributeBaseValue" .. tostring(index)] or 0
        end
        attribute_data:SetValue(base_value * attr_scale * 1.0E-4)
      else
        _SP.Logger.LogWarn("EquipmentData:_UpdateSubAttributeValue: Refine level not found by equipment tid = %s and uid = %s and index = %s", tostring(self.TID), tostring(self.UID), tostring(index))
      end
    else
      _SP.Logger.LogWarn("EquipmentData:_UpdateSubAttributeValue: P_MainEquipmentRefineTable row not found by RefineID = %s", tostring(refine_id))
    end
  end
end

function EquipmentData:GetPublicItemConfig(try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, self.ItemTID)
  if nil == config and not try then
    _SP.Logger.LogCfgError("P_ItemTable", self.ItemTID, nil, "EquipmentData:GetPublicItemConfig: P_ItemTable row not found by ID = %s", tostring(self.ItemTID))
  end
  return config
end

function EquipmentData:GetClientItemConfig(try)
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, self.ItemTID)
  if nil == config and not try then
    _SP.Logger.LogCfgError("C_ItemUITable", self.ItemTID, nil, "EquipmentData:GetClientItemConfig: C_ItemUITable row not found by ID = %s", tostring(self.ItemTID))
  end
  return config
end

function EquipmentData:GetPublicConfig(try)
  local table_name
  if self.IsMainEquipment then
    table_name = "P_MainEquipmentTable"
  else
    table_name = "P_SubEquipmentTable"
  end
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType[table_name], self.TID)
  if nil == config and not try then
    _SP.Logger.LogCfgError(table_name, self.TID, nil, "EquipmentData:GetPublicConfig: %s row not found by ID = %s", table_name, tostring(self.TID))
  end
  return config
end

function EquipmentData:GetClientConfig(try)
  if not self.IsMainEquipment then
    _SP.Logger.LogWarn("EquipmentData:GetClientConfig: %s has no client config", self:GetNameForLog())
    return nil
  end
  local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MainEquipmentTable, self.TID)
  if nil == config and not try then
    _SP.Logger.LogCfgError("C_MainEquipmentTable", self.TID, nil, "EquipmentData:GetClientConfig: C_MainEquipmentTable row not found by ID = %s", tostring(self.TID))
    return nil
  end
  return config
end

function EquipmentData:RawGetName()
  local config = self:GetClientItemConfig()
  if nil == config then
    return nil
  end
  local trans_index = config.Name
  if type(trans_index) == "number" then
    return trans_index
  else
    _SP.Logger.LogWarn("EquipmentData:RawGetName: Invalid C_ItemUITable column Name = %s by ID = %s", tostring(trans_index), tostring(self.ItemTID))
    return nil
  end
end

function EquipmentData:GetName()
  local trans_index = self:RawGetName()
  if nil == trans_index then
    return nil
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
end

function EquipmentData:GetIconPath()
  local config = self:GetClientItemConfig()
  if nil == config then
    return nil
  end
  local icon_path = config.Icon
  if type(icon_path) == "string" then
    return icon_path
  else
    _SP.Logger.LogWarn("EquipmentData:GetIconPath: Invalid C_ItemUITable column Icon = %s by ID = %s", tostring(icon_path), tostring(self.ItemTID))
    return nil
  end
end

function EquipmentData:RawGetDescription()
  local config = self:GetClientItemConfig()
  if nil == config then
    return nil
  end
  local trans_index = config.Desc
  if type(trans_index) == "number" then
    return trans_index
  else
    _SP.Logger.LogWarn("EquipmentData:RawGetDescription: Invalid C_ItemUITable column Desc = %s by ID = %s", tostring(trans_index), tostring(self.ItemTID))
    return nil
  end
end

function EquipmentData:GetDescription()
  local trans_index = self:RawGetDescription()
  if nil == trans_index then
    return nil
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(trans_index)
end

function EquipmentData:_ClearConstSelf()
  rawset(self, "_const_self", nil)
end

function EquipmentData:Const()
  if self._const_self == nil then
    rawset(self, "_const_self", _SP.SPUtil.MakeDeepConst(self))
  end
  return self._const_self
end

function EquipmentData:HasMainAttribute(attr_name)
  for _, attribute_data in ipairs(self.MainAttributes) do
    if attribute_data.Type == attr_name then
      return true
    end
  end
  return false
end

function EquipmentData:HasSubAttribute(attr_name)
  for _, attribute_data in ipairs(self.SubAttributes) do
    if attribute_data.Type == attr_name then
      return true
    end
  end
  return false
end

function EquipmentData:HasAttribute(attr_name)
  return self:HasMainAttribute(attr_name) or self:HasSubAttribute(attr_name)
end

function EquipmentData:FillAttributeValueToMap(out_enum_value_map, use_config_value, specify_base_attribute_map)
  for _, main_attribute_data in ipairs(self.MainAttributes) do
    local attr_enum = main_attribute_data:GetEnum()
    if nil == specify_base_attribute_map or specify_base_attribute_map[main_attribute_data:GetBaseEnum()] then
      out_enum_value_map[attr_enum] = (out_enum_value_map[attr_enum] or 0) + (use_config_value and main_attribute_data:GetConfigValue() or main_attribute_data:RawGetValue())
    end
  end
  for _, sub_attribute_data in ipairs(self.SubAttributes) do
    local attr_enum = sub_attribute_data:GetEnum()
    if nil == specify_base_attribute_map or specify_base_attribute_map[sub_attribute_data:GetBaseEnum()] then
      out_enum_value_map[attr_enum] = (out_enum_value_map[attr_enum] or 0) + (use_config_value and sub_attribute_data:GetConfigValue() or sub_attribute_data:RawGetValue())
    end
  end
  for enchant_index = 1, 4 do
    local enchant_id = self.EnchantIDs[enchant_index]
    if nil ~= enchant_id and enchant_id > 0 then
      local enchant_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MainEquipmentEnchantTable, enchant_id)
      local factor = 10000
      local level = self.EnchantLevels[enchant_index] or 0
      if nil ~= enchant_cfg and nil ~= enchant_cfg.UpgradeID then
        factor = EquipmentData.GetMainEquipmentEnchantLevelFactor(enchant_cfg.UpgradeID, level)
      end
      if nil ~= enchant_cfg and nil ~= enchant_cfg.AttributeType and nil ~= enchant_cfg.AttributeValue then
        for index, attr_name in ipairs(enchant_cfg.AttributeType) do
          local attr_enum = OutsideAttributeData.GetAttrEnum(attr_name)
          local attr_value = enchant_cfg.AttributeValue[index]
          if nil ~= attr_enum and nil ~= attr_value and (nil == specify_base_attribute_map or specify_base_attribute_map[OutsideAttributeData.GetAttrBaseEnum(attr_enum)]) then
            attr_value = math.floor(attr_value * factor * 1.0E-4)
            if not use_config_value and not OutsideAttributeData.IsPercentageAttribute(attr_enum) then
              attr_value = attr_value * 10000
            end
            out_enum_value_map[attr_enum] = (out_enum_value_map[attr_enum] or 0) + attr_value
          end
        end
      end
    end
  end
  if self.IsMainEquipment then
    local main_equip_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MainEquipmentTable, self.TID)
    if nil ~= main_equip_cfg and nil ~= main_equip_cfg.AffixAttributeType and nil ~= main_equip_cfg.AffixAttributeValue then
      local attr_enum = OutsideAttributeData.GetAttrEnum(main_equip_cfg.AffixAttributeType)
      local attr_value = main_equip_cfg.AffixAttributeValue
      if nil ~= attr_enum and (nil == specify_base_attribute_map or specify_base_attribute_map[OutsideAttributeData.GetAttrBaseEnum(attr_enum)]) then
        if not use_config_value and not OutsideAttributeData.IsPercentageAttribute(attr_enum) then
          attr_value = attr_value * 10000
        end
        out_enum_value_map[attr_enum] = (out_enum_value_map[attr_enum] or 0) + attr_value
      end
    end
  end
  return out_enum_value_map
end

function EquipmentData:GetRefineLevel(index)
  return self.RefineLevels ~= nil and self.RefineLevels[index] or 0
end

function EquipmentData:GetTotalRefineLevel()
  if self.RefineLevels == nil then
    return 0
  end
  local total = 0
  for _, lv in ipairs(self.RefineLevels) do
    total = total + lv
  end
  return total
end

function EquipmentData:HasRefineEquip()
  local index = self.SubAttributes and #self.SubAttributes or 0
  for i = 1, index do
    local refine_level = self:GetRefineLevel(i)
    if refine_level > 0 then
      return true
    end
  end
  return false
end

function EquipmentData:SetRefineLevels(refine_levels)
  if nil == refine_levels then
    _SP.Logger.LogWarn("EquipmentData:SetRefineLevels: Invalid parameter refine_levels = %s", tostring(refine_levels))
    return false
  end
  if nil == self.RefineLevels then
    rawset(self, "RefineLevels", _SP.CopyTable(refine_levels, {}))
    self:_ClearConstSelf()
  else
    _SP.SPUtil.ResetTable(self.RefineLevels)
    _SP.CopyTable(refine_levels, self.RefineLevels)
  end
  self:_UpdateSubAttributeValue()
  return true
end

function EquipmentData:IsRefineLevelMax(index)
  if self.RefineLevels == nil then
    return false
  end
  if 0 == #self.SubAttributes then
    return false
  end
  local level_max = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_EquipmentConstConfig, "MainEquipmentRefineLevelMax"))
  if nil == level_max then
    return true
  end
  if type(index) == "number" then
    return level_max <= (self.RefineLevels[index] or 0)
  else
    for _, level in ipairs(self.RefineLevels) do
      if level < level_max then
        return false
      end
    end
    return true
  end
  return false
end

function EquipmentData:CanBeRefineMaterial(equipment_data, auto_match_only)
  if nil == equipment_data then
    return false
  end
  if self.UID == equipment_data.UID then
    return false
  end
  if self.IsMainEquipment ~= equipment_data.IsMainEquipment then
    return false
  end
  if self.IsMainEquipment and self.TID ~= equipment_data.TID then
    return false
  end
  if not self.IsMainEquipment and (self.Level ~= equipment_data.Level or self.Rare ~= equipment_data.Rare or self.SuitTID ~= equipment_data.SuitTID) then
    return false
  end
  if 0 ~= self.OwnerUID then
    return false
  end
  if self.LockState then
    return false
  end
  if not auto_match_only then
    return true
  end
  if self:HasAnyEnchant() then
    return false
  end
  if nil ~= self.RefineLevels then
    for _, level in ipairs(self.RefineLevels) do
      if level > 0 then
        return false
      end
    end
  end
  return true
end

function EquipmentData:SetCandidateEnchantID(enchant_id_candidate)
  if type(enchant_id_candidate) ~= "number" or enchant_id_candidate < 0 then
    _SP.Logger.LogWarn("EquipmentData:SetCandidateEnchantID: Invalid parameter enchant_id_candidate = %s", tostring(enchant_id_candidate))
    return false
  end
  if not self.IsMainEquipment then
    _SP.Logger.LogWarn("EquipmentData:SetCandidateEnchantID: Only main equipment has candidate enchant affix id !")
    return false
  end
  rawset(self, "EnchantIDCandidate", enchant_id_candidate)
  return true
end

function EquipmentData:HasCandidateEnchantID()
  return self.IsMainEquipment and type(self.EnchantIDCandidate) == "number" and self.EnchantIDCandidate > 0
end

function EquipmentData:SetEnchantSlot(index, enchant_id, level)
  if not self.IsMainEquipment or type(index) ~= "number" or index < 1 or index > 4 or type(enchant_id) ~= "number" then
    return false
  end
  for other_index = 1, 4 do
    if other_index ~= index and enchant_id > 0 and self.EnchantIDs[other_index] == enchant_id then
      return false
    end
  end
  self.EnchantIDs[index] = enchant_id
  self.EnchantLevels[index] = level or 0
  return true
end

function EquipmentData:GetEnchantID(index)
  return self.IsMainEquipment and (self.EnchantIDs[index] or 0) or 0
end

function EquipmentData:GetEnchantLevel(index)
  return self.IsMainEquipment and (self.EnchantLevels[index] or 0) or 0
end

function EquipmentData:HasAnyEnchant()
  if not self.IsMainEquipment then
    return false
  end
  for index = 1, 4 do
    if (self.EnchantIDs[index] or 0) > 0 then
      return true
    end
  end
  return false
end

function EquipmentData:GetEnchantSlotIndex(enchant_id)
  if not self.IsMainEquipment then
    return nil
  end
  for index = 1, 4 do
    if self.EnchantIDs[index] == enchant_id then
      return index
    end
  end
  return nil
end

function EquipmentData:GetEnchantOccupiedCount()
  local count = 0
  if self.IsMainEquipment then
    for index = 1, 4 do
      if (self.EnchantIDs[index] or 0) > 0 then
        count = count + 1
      end
    end
  end
  return count
end

function EquipmentData:IsEnchantFull()
  return self:GetEnchantOccupiedCount() >= 4
end

function EquipmentData:CanDecompose()
  return 0 == self.OwnerUID and not self.LockState
end

function EquipmentData:IsTemp()
  return self.UID < 0
end

function EquipmentData:GetNameForLog()
  return string.format("%s(%s)", self:GetName() or string.format("Equipment_%s", self.TID), tostring(self.UID))
end

return EquipmentData

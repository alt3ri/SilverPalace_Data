local s_CSM_ITR_ItemTableReader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ITEM_UI_FIELD_MAP = {
  Name = "Item_Name",
  Desc = "Item_Desc",
  BackgroundDesc = "Item_BackgroundDesc",
  Icon = "Item_Icon",
  HudIcon = "Item_HudIcon"
}
local MOTIVE_UI_FIELD_MAP = {
  Surface = "Motive_Surface",
  Artwork = "Motive_Artwork",
  AcquireMovie = "Motive_AcquireMovie",
  Portrait = "Motive_Portrait"
}
local MOTIVE_SKIN_FIELD_MAP = {
  BackgroundDesc = "MotiveSkin_BackgroundDesc",
  Icon = "MotiveSkin_Icon",
  Surface = "MotiveSkin_Surface",
  Artwork = "MotiveSkin_Artwork"
}
s_CSM_ITR_ItemTableReader.ITEM_UI_FIELD_MAP = ITEM_UI_FIELD_MAP
s_CSM_ITR_ItemTableReader.MOTIVE_UI_FIELD_MAP = MOTIVE_UI_FIELD_MAP
s_CSM_ITR_ItemTableReader.MOTIVE_SKIN_FIELD_MAP = MOTIVE_SKIN_FIELD_MAP

function s_CSM_ITR_ItemTableReader.ApplyGenderOverride(rawRow, transRow, fieldMap)
  if nil == rawRow or nil == transRow or nil == fieldMap then
    return rawRow
  end
  local merged
  for raw_field, trans_field in pairs(fieldMap) do
    local value = transRow[trans_field]
    local value_type = type(value)
    if "number" == value_type and value > 0 or "string" == value_type and "" ~= value then
      if nil == merged then
        merged = {}
        for k, v in pairs(rawRow) do
          merged[k] = v
        end
      end
      merged[raw_field] = value
    end
  end
  return merged or rawRow
end

function s_CSM_ITR_ItemTableReader:_GetItemInfoCacheEntry(itemID)
  local cache_entry = self._item_info_cache[itemID]
  if nil ~= cache_entry then
    return cache_entry
  end
  local item_table_row = self.itemTable[itemID]
  if nil == item_table_row then
    _SP.Logger.LogWarn("GetItemInfoById: item not found in itemTable : " .. tostring(itemID))
    return nil
  end
  local item_data = self:CreateItemData(itemID, item_table_row, self.itemUITable[itemID])
  if nil ~= item_table_row.Param then
    self:IncludeAttrData(item_data, item_table_row.Param[1])
    self:IncludeCDData(item_data, item_table_row.Param[1])
    self:IncludeEffectType(item_data, item_table_row.Param[1])
  end
  cache_entry = {
    RawItemInfo = item_data,
    ReadonlyItemInfo = _SP.SPUtil.MakeDeepConst(item_data)
  }
  if nil ~= self:_GetCurrentGender() then
    self._item_info_cache[itemID] = cache_entry
  end
  return cache_entry
end

function s_CSM_ITR_ItemTableReader:_GetCurrentGender()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if nil == PlayerInfo then
    return nil
  end
  local gender = PlayerInfo.gender
  if gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE or gender == _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE then
    return gender
  end
  return nil
end

function s_CSM_ITR_ItemTableReader:_GetGenderTransitionRow(itemID, gender)
  if nil == itemID then
    return nil
  end
  local gender_map = self._gender_transition_map[itemID]
  return nil ~= gender_map and gender_map[gender] or nil
end

function s_CSM_ITR_ItemTableReader:GetItemUIConfig(itemID)
  local raw_row = self.itemUITable[itemID]
  if nil == raw_row then
    return nil
  end
  local gender = self:_GetCurrentGender()
  if nil == gender then
    return raw_row
  end
  local cached = self._item_ui_override_cache[itemID]
  if nil ~= cached then
    return cached
  end
  local result = s_CSM_ITR_ItemTableReader.ApplyGenderOverride(raw_row, self:_GetGenderTransitionRow(itemID, gender), ITEM_UI_FIELD_MAP)
  self._item_ui_override_cache[itemID] = result
  return result
end

function s_CSM_ITR_ItemTableReader:GetMotiveUIConfig(motiveID)
  local raw_row = self.motiveUITable ~= nil and self.motiveUITable[motiveID] or nil
  if nil == raw_row then
    return raw_row
  end
  local gender = self:_GetCurrentGender()
  if nil == gender then
    return raw_row
  end
  local cached = self._motive_ui_override_cache[motiveID]
  if nil ~= cached then
    return cached
  end
  local trans_row = self:_GetGenderTransitionRow(self._motive_id_to_item_id[motiveID], gender)
  local result = s_CSM_ITR_ItemTableReader.ApplyGenderOverride(raw_row, trans_row, MOTIVE_UI_FIELD_MAP)
  self._motive_ui_override_cache[motiveID] = result
  return result
end

function s_CSM_ITR_ItemTableReader:GetMotiveSkinConfig(skinID)
  local raw_row = self.motiveSkinTable ~= nil and self.motiveSkinTable[skinID] or nil
  if nil == raw_row then
    return raw_row
  end
  local gender = self:_GetCurrentGender()
  if nil == gender then
    return raw_row
  end
  local cached = self._skin_override_cache[skinID]
  if nil ~= cached then
    return cached
  end
  local trans_row = self:_GetGenderTransitionRow(self._motive_id_to_item_id[raw_row.MotiveID], gender)
  local result = s_CSM_ITR_ItemTableReader.ApplyGenderOverride(raw_row, trans_row, MOTIVE_SKIN_FIELD_MAP)
  self._skin_override_cache[skinID] = result
  return result
end

function s_CSM_ITR_ItemTableReader:GetReadonlyItemInfoById(itemID)
  local cache_entry = self:_GetItemInfoCacheEntry(itemID)
  return nil ~= cache_entry and cache_entry.ReadonlyItemInfo or nil
end

function s_CSM_ITR_ItemTableReader:GetItemInfoById(itemID)
  local cache_entry = self:_GetItemInfoCacheEntry(itemID)
  return nil ~= cache_entry and _SP.DeepCopyTable(cache_entry.RawItemInfo, {}) or nil
end

function s_CSM_ITR_ItemTableReader:FormatItemDescription(desc_id, desc_params)
  if type(desc_id) ~= "number" then
    return nil
  end
  local desc = _SP.MultiLanguageManager:GetLanguageTransData(desc_id)
  if type(desc_params) == "string" and "" ~= desc_params then
    desc_params = _SP.SPUtil.split(desc_params, "#", true)
  end
  if type(desc_params) == "table" and #desc_params > 0 then
    return _SP.LocalizeUtil.FormatText(desc, table.unpack(desc_params))
  end
  return desc
end

function s_CSM_ITR_ItemTableReader:FormatItemEffectDescription(desc_id, desc_params)
  if type(desc_id) ~= "number" then
    return nil
  end
  local desc = _SP.MultiLanguageManager:GetLanguageTransData(desc_id)
  if type(desc_params) == "string" and "" ~= desc_params then
    desc_params = _SP.SPUtil.split(desc_params, "$", true)
  end
  if type(desc_params) == "table" and #desc_params > 0 then
    return _SP.LocalizeUtil.FormatText(desc, table.unpack(desc_params))
  end
  return desc
end

function s_CSM_ITR_ItemTableReader:GetItemUseType(itemID)
  if type(itemID) ~= "number" then
    _SP.Logger.LogWarn("GetItemUseType: itemID must be a number")
    return nil
  end
  local retVal = {}
  local itemInfo = self:GetItemInfoById(itemID)
  if not itemInfo then
    return retVal
  end
  if itemInfo.AttrData then
    local itemType = itemInfo.EffectType
    local AttrData = itemInfo.AttrData
    retVal.bSelectCharacter = not AttrData.IsTeam
    retVal.bShowHP = false
    retVal.bShowPermanentLiquid = false
    retVal.bShowReactor = false
    if itemType == _SP.DataManager.DataEnumTypeConfig.ItemEffectType.Blood then
      retVal.bShowHP = true
    elseif itemType == _SP.DataManager.DataEnumTypeConfig.ItemEffectType.PermanentLiquid then
      retVal.bShowPermanentLiquid = true
    elseif itemType == _SP.DataManager.DataEnumTypeConfig.ItemEffectType.LiquidSilver then
      retVal.bShowReactor = true
    end
    retVal.bShowSatiety = AttrData.Satiety > 0 and true or false
  end
  return retVal
end

function s_CSM_ITR_ItemTableReader:OnConstruct()
  self.itemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  self.itemAttrTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemAttrTable)
  self.itemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  self.ItemFilterSortRuleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemSortRuleTable)
  self.ItemFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable)
  self.FilterRuleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterRuleTable)
  self.ItemEffectTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable)
  self.ItemEffectTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemEffectTypeTable)
  self.itemBuffTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_OutsideBuffTable)
  self.outsideBuffConfTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_OutsideBuffTable)
  self.moneyTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MoneyTable)
  self._item_info_cache = {}
  self.moneyItemIDMap = {}
  if self.moneyTable then
    for _, v in pairs(self.moneyTable) do
      if v.ItemID then
        self.moneyItemIDMap[v.ItemID] = v
      end
    end
  end
  self.ItemTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTypeTable)
  self.itemTypeDescMap = {}
  self.ItemRuleMap = {}
  self:_BuildGenderTransitionIndex()
end

function s_CSM_ITR_ItemTableReader:_BuildGenderTransitionIndex()
  self._gender_transition_map = {}
  self._motive_id_to_item_id = {}
  self._item_ui_override_cache = {}
  self._motive_ui_override_cache = {}
  self._skin_override_cache = {}
  local table_type = _SP.DataManager.DBConfig.TableType
  self.motiveUITable = table_type.C_MotiveTable ~= nil and _SP.DataManager:GetTable(table_type.C_MotiveTable) or nil
  self.motiveSkinTable = nil ~= table_type.P_MotiveSkinTable and _SP.DataManager:GetTable(table_type.P_MotiveSkinTable) or nil
  local gender_table = nil ~= table_type.C_Item_GenderTransition and _SP.DataManager:GetTable(table_type.C_Item_GenderTransition) or nil
  if nil ~= gender_table then
    local cfg_gender_type = _SP.DataManager.DataEnumTypeConfig.GenderType
    local enm_gender = _SP.MsgEnum.EnmGender
    for _, row in pairs(gender_table) do
      local gender
      if row.GenderType == cfg_gender_type.Female then
        gender = enm_gender.ENM_GENDER_FEMALE
      elseif row.GenderType == cfg_gender_type.Male then
        gender = enm_gender.ENM_GENDER_MALE
      end
      if nil ~= gender and nil ~= row.ItemID then
        local gender_map = self._gender_transition_map[row.ItemID]
        if nil == gender_map then
          gender_map = {}
          self._gender_transition_map[row.ItemID] = gender_map
        end
        if nil ~= gender_map[gender] then
          _SP.Logger.LogCfgError("C_Item_GenderTransition", row.ID, nil, "ItemTableReader: duplicate gender row, ItemID = %s, GenderType = %s", tostring(row.ItemID), tostring(row.GenderType))
        else
          gender_map[gender] = row
        end
      end
    end
  end
  local add_motive = _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddMotive
  if nil ~= self.itemTable then
    for item_id, row in pairs(self.itemTable) do
      if row.UseType == add_motive and nil ~= row.Param and nil ~= row.Param[1] then
        local motive_id = math.tointeger(row.Param[1])
        if nil ~= motive_id then
          self._motive_id_to_item_id[motive_id] = item_id
        end
      end
    end
  end
end

function s_CSM_ITR_ItemTableReader:GetItemShowTypeMap()
  return self.ItemTypeTable or {}
end

function s_CSM_ITR_ItemTableReader:OnInitialize()
end

function s_CSM_ITR_ItemTableReader:OnUnInitialize()
end

function s_CSM_ITR_ItemTableReader:CreateItemData(itemID, itemTableData, itemUITableData)
  local rawUITableData = itemUITableData
  itemUITableData = nil ~= itemUITableData and self:GetItemUIConfig(itemID) or itemUITableData
  local itemData = {
    item_id = itemID,
    ItemID = itemID,
    ItemType = self:GetItemTypeByID(itemTableData.ShowType),
    Param = itemTableData.Param,
    HoldLimit = itemTableData.HoldLimit,
    UseLimit = itemTableData.UseLimit,
    Rare = itemTableData.Rare,
    ShowType = itemTableData.ShowType,
    UseType = itemTableData.UseType,
    AutoUse = itemTableData.AutoUse,
    IsPrecious = self:GetIsPrecious(itemTableData.ShowType),
    TypeDesc = self:GetItemTypeDesc(itemTableData.ShowType),
    RedPointType = itemTableData.RedPointType,
    Revive = 0
  }
  if itemUITableData then
    itemData.BackgroundDesc = itemUITableData.BackgroundDesc
    itemData.Icon = itemUITableData.Icon
    itemData.HudIcon = itemUITableData.HudIcon
    itemData.Priority = itemUITableData.Priority
    itemData.AccessPathIDs = itemUITableData.AccessPathIDs
    itemData.Name = itemUITableData.Name
    itemData.Desc = itemUITableData.Desc
    itemData.DescParams = type(rawUITableData.DescParams) == "table" and _SP.DeepCopyTable(rawUITableData.DescParams, {}) or rawUITableData.DescParams
    itemData.HoldNum = itemUITableData.HoldNum
  else
    itemData.BackgroundDesc = ""
    itemData.TypeDesc = ""
    itemData.Icon = ""
    itemData.HudIcon = ""
    itemData.Priority = 0
    itemData.AccessPathIDs = {}
    itemData.Name = ""
    itemData.Desc = ""
    itemData.DescParams = {}
  end
  return itemData
end

function s_CSM_ITR_ItemTableReader:IncludeAttrData(itemData, param)
  if not param then
    return
  end
  local attrTableID = math.floor(param)
  local itemEffectTable = self.ItemEffectTable[attrTableID]
  if not itemEffectTable then
    return
  end
  local itemEffectTypeTable = self.ItemEffectTypeTable[itemEffectTable.TypeID]
  if #itemEffectTable.BuffList <= 0 then
    return
  end
  local buffTableData = self.itemBuffTable[itemEffectTable.BuffList[1]]
  if not buffTableData or not itemEffectTypeTable then
    return
  end
  itemData.Revive = itemEffectTypeTable.Revive
  local isTeam = false
  if buffTableData.TargetType == _SP.DataManager.DataEnumTypeConfig.BuffTargetType.Team then
    isTeam = true
  end
  if buffTableData then
    itemData.AttrData = {
      IsTeam = isTeam,
      Satiety = itemEffectTable.Satiety,
      BuffList = type(itemEffectTable.BuffList) == "table" and _SP.DeepCopyTable(itemEffectTable.BuffList, {}) or itemEffectTable.BuffList,
      BuffIcon = itemEffectTypeTable.BuffIcon
    }
  end
end

function s_CSM_ITR_ItemTableReader:GetAllStaminaRestoreItemData()
  local itemExpData = {}
  for _, itemData in pairs(self.itemTable) do
    local itemUIData = self.itemUITable[itemData.ID]
    local ItemType = self:GetItemTypeByID(itemData.ShowType)
    if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.StaminaRestore then
      local copy = self:CreateItemData(itemData.ID, itemData, itemUIData)
      table.insert(itemExpData, copy)
    end
  end
  table.sort(itemExpData, function(a, b)
    if a.Rare == b.Rare then
      return a.ItemID < b.ItemID
    else
      return a.Rare > b.Rare
    end
  end)
  return itemExpData
end

function s_CSM_ITR_ItemTableReader:GetItemTypeDesc(ShowType)
  local Config = self:GetItemTypeTableDataByID(ShowType)
  if not Config then
    return ""
  end
  return Config.Desc
end

function s_CSM_ITR_ItemTableReader:GetItemFilterTable()
  return self.ItemFilterTable
end

function s_CSM_ITR_ItemTableReader:GetItemFilterSortRuleTable()
  return self.ItemFilterSortRuleTable
end

function s_CSM_ITR_ItemTableReader:GetItemFilterSortRuleDataById(ID)
  return self.ItemFilterSortRuleTable[ID].ItemFilterSortType or nil
end

function s_CSM_ITR_ItemTableReader:GetItemFilterDataById(FilterID)
  return self.ItemFilterTable[FilterID] or nil
end

function s_CSM_ITR_ItemTableReader:GetItemFilterRuleDataById(FilterID)
  return self.FilterRuleTable[FilterID] or nil
end

function s_CSM_ITR_ItemTableReader:GetAllItemRuleData()
  return self.FilterRuleTable or nil
end

function s_CSM_ITR_ItemTableReader:GetItemEffectTableDataByID(ID)
  for index, value in pairs(self.ItemEffectTable) do
    if ID == value.ID then
      return value
    end
  end
  return nil
end

function s_CSM_ITR_ItemTableReader:GetItemEffectTypeTableDataByID(ID)
  for index, value in pairs(self.ItemEffectTypeTable) do
    if ID == value.ID then
      return value
    end
  end
  return nil
end

function s_CSM_ITR_ItemTableReader:IncludeCDData(itemData, Param)
  itemData.CDData = nil
  if nil ~= Param then
    local EffData = self:GetItemEffectTableDataByID(Param)
    if nil ~= EffData then
      itemData.CDData = {
        CDType = EffData.TypeID,
        CDTime = 0
      }
    end
  end
end

function s_CSM_ITR_ItemTableReader:GetItemCDTime(itemID)
  local itemData = self:GetItemInfoById(itemID)
  if itemData.CDData and itemData.CDData.CDType then
    return self.ItemEffectTypeTable[itemData.CDData.CDType].CD or 0
  else
    return 0
  end
end

function s_CSM_ITR_ItemTableReader:GetShowEffectIconByID(ID)
  local itemData = self:GetItemInfoById(ID)
  if not itemData then
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow:GetShowEffectValueByID GetItemInfoById  ItemData. is nil ID:  " .. ID)
    return 0
  end
  local buffID = self:GetItemEffectTableDataByID(itemData.Param[1])
  if not buffID then
    return nil
  end
  local iconList = {}
  if buffID.BuffList and _SP.SPUtil.CountTableNum(buffID.BuffList) > 0 then
    for _, v in pairs(buffID.BuffList) do
      local OutsideBuffUIInfo = self.outsideBuffConfTable and self.outsideBuffConfTable[v]
      local BuffEffectID = OutsideBuffUIInfo and tonumber(OutsideBuffUIInfo.BuffEffectID)
      if not BuffEffectID then
        return nil
      end
      local t = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffUITable, BuffEffectID)
      if not t then
        return nil
      end
      iconList[#iconList + 1] = t.IconPath
    end
    return iconList
  else
    return nil
  end
end

function s_CSM_ITR_ItemTableReader:IncludeEffectType(itemData, Param)
  local EffData = self:GetItemEffectTableDataByID(Param)
  if EffData then
    local data = self:GetItemEffectTypeTableDataByID(EffData.TypeID)
    if nil ~= data then
      itemData.EffectType = data.EffectType
    end
  else
    itemData.EffectType = nil
  end
end

function s_CSM_ITR_ItemTableReader:GetItemEffectType(ID)
  local EffData = self:GetItemInfoById(ID)
  return EffData.EffectType or 0
end

function s_CSM_ITR_ItemTableReader:GetItemTypeTableDataByID(ID)
  local itemData = self.ItemTypeTable[ID]
  if not itemData then
    return nil
  end
  return itemData
end

function s_CSM_ITR_ItemTableReader:GetAllItemTypeTableData()
  return self.ItemFilterTable or nil
end

function s_CSM_ITR_ItemTableReader:GetBagFilterTypeByID(FilterID)
  return self.ItemFilterTable[FilterID].FilterType or 0
end

function s_CSM_ITR_ItemTableReader:GetItemTypeByID(ID)
  local itemData = self:GetItemTypeTableDataByID(ID)
  if itemData then
    return itemData.ItemType
  end
  return 0
end

function s_CSM_ITR_ItemTableReader:GetItemTypeByItemID(ID)
  local Item = self.itemTable[ID]
  if not Item then
    return 0
  end
  local itemType = self:GetItemTypeByID(Item.ShowType)
  return itemType
end

function s_CSM_ITR_ItemTableReader:IsDropItem(ItemID)
  return self:GetItemTypeByItemID(ItemID) == _SP.DataManager.DataEnumTypeConfig.ItemType.FixedDropAuto
end

function s_CSM_ITR_ItemTableReader:GetIsPrecious(ID)
  local itemData = self:GetItemTypeTableDataByID(ID)
  if itemData then
    return itemData.IsPrecious
  end
  return false
end

function s_CSM_ITR_ItemTableReader:GetBagMaxCell(type)
  local BagTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BagTable)
  if not BagTable then
    return nil
  end
  for _, v in pairs(BagTable) do
    if v.BagFilterType == type then
      return v.MaxCell
    end
  end
  return 0
end

function s_CSM_ITR_ItemTableReader:GetItemBagFilterInfo(itemID)
  local itemData = self.itemTable[itemID]
  if not itemData then
    return 0, 0
  end
  local itemType = self:GetItemTypeTableDataByID(itemData.ShowType)
  if not itemType then
    return 0, 0
  end
  local BagTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BagTable, itemType.BagID)
  if not BagTable then
    return 0, 0
  end
  return BagTable.BagFilterType or 0, BagTable.MaxCell or 0
end

function s_CSM_ITR_ItemTableReader:GetItemBagDesc(ID)
  local itemData = self.itemTable[ID]
  if itemData then
    local itemType = self:GetItemTypeTableDataByID(itemData.ShowType)
    if itemType then
      local BagID = itemType.BagID
      local BagTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BagTable, BagID)
      if BagTable then
        return BagTable.Desc
      end
    end
  end
  return 0
end

function s_CSM_ITR_ItemTableReader:GetItemBagDescByBagType(BagFilterType)
  local BagTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BagTable)
  if not BagTable then
    return nil
  end
  for _, v in pairs(BagTable) do
    if v.BagType == BagFilterType then
      return v.Desc
    end
  end
  return nil
end

function s_CSM_ITR_ItemTableReader:GetItemIDByMoneyType(MoneyType)
  local moneyData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MoneyTable, MoneyType)
  if moneyData then
    return moneyData.ItemID
  else
    return 0
  end
end

function s_CSM_ITR_ItemTableReader:GetMoneyTypeByItemID(ItemID)
  local moneyData = self.moneyItemIDMap[ItemID]
  if moneyData then
    return moneyData.MoneyType
  end
  return 0
end

function s_CSM_ITR_ItemTableReader:GetMoneyTableDataByType(MoneyType)
  return self.moneyTable[MoneyType] or nil
end

function s_CSM_ITR_ItemTableReader:IsPremiumCurrency(ItemID)
  if not ItemID then
    return false
  end
  local moneyData = self.moneyItemIDMap[ItemID]
  if not moneyData then
    return false
  end
  return moneyData.PremiumCurrency == true or 1 == moneyData.PremiumCurrency
end

function s_CSM_ITR_ItemTableReader:GetMoneyTableData()
  return self.moneyTable or {}
end

function s_CSM_ITR_ItemTableReader:GetMoneyItemID(MoneyType)
  if not MoneyType then
    return 0
  end
  local moneyData = self.moneyTable[MoneyType]
  if not moneyData then
    return 0
  end
  return moneyData.ItemID or 0
end

function s_CSM_ITR_ItemTableReader:GetItemMoneyType(ItemID)
  if not ItemID then
    return 0
  end
  local moneyData = self.moneyItemIDMap[ItemID]
  if moneyData then
    return moneyData.MoneyType
  end
  return 0
end

function s_CSM_ITR_ItemTableReader:GetItemTableDataByID(ItemID)
  local itemData = self.itemTable[ItemID]
  if itemData then
    return itemData
  else
    return nil
  end
end

function s_CSM_ITR_ItemTableReader:GetItemUseEffectTypeByID(ItemID)
  local itemData = self:GetItemTableDataByID(ItemID)
  if itemData then
    return itemData.UseType
  end
  return 0
end

function s_CSM_ITR_ItemTableReader:GetItemFilterTypeByItemType(ItemType)
  for _, v in pairs(self.ItemFilterTable) do
    for _, v2 in pairs(v.ShowTypeList) do
      if v2 == ItemType then
        return v.FilterType
      end
    end
  end
  return 0
end

function s_CSM_ITR_ItemTableReader:GetEquipFilterTable()
  local EquipmentFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentFilterRuleTable)
  return EquipmentFilterTable or {}
end

function s_CSM_ITR_ItemTableReader:GetEquipFilterTableData(ID)
  local FilterRuleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentFilterRuleTable)
  local itemData = FilterRuleTable[ID]
  if itemData then
    return itemData
  else
    return nil
  end
end

function s_CSM_ITR_ItemTableReader:GetEquipSubFilterTableData(ID)
  local EquipmentSubFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentSubFilterRuleTable)
  local itemData = EquipmentSubFilterTable[ID]
  if itemData then
    return itemData
  else
    return nil
  end
end

function s_CSM_ITR_ItemTableReader:GetItemStackType(itemID)
  if not itemID then
    return false
  end
  local itemData = self.itemTable[itemID]
  if not itemData or not itemData.ShowType then
    return false
  end
  local itemType = self.ItemTypeTable and self.ItemTypeTable[itemData.ShowType]
  if itemType and itemType.StackType then
    return itemType.StackType
  end
  return false
end

return s_CSM_ITR_ItemTableReader

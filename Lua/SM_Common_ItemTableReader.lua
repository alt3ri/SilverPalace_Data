local SM_Common_ItemTableReader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ItemTableReader.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ItemTableReader/SMC_Common_ItemTableReader"):New()
SM_Common_ItemTableReader.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ItemTableReader/SL_Common_ItemTableReader"):New()

function SM_Common_ItemTableReader:OnConstruct(MainModuleConfig)
end

function SM_Common_ItemTableReader:OnInitialize(MainModuleConfig)
end

function SM_Common_ItemTableReader:OnUnInitialize()
end

function SM_Common_ItemTableReader:GetItemInfoById(itemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemInfoById(itemID) or nil
end

function SM_Common_ItemTableReader:GetReadonlyItemInfoById(itemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetReadonlyItemInfoById(itemID) or nil
end

function SM_Common_ItemTableReader:GetItemUIConfig(itemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(itemID) or nil
end

function SM_Common_ItemTableReader:GetMotiveUIConfig(motiveID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetMotiveUIConfig(motiveID) or nil
end

function SM_Common_ItemTableReader:GetMotiveSkinConfig(skinID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetMotiveSkinConfig(skinID) or nil
end

function SM_Common_ItemTableReader:FormatItemDescription(desc_id, desc_params)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:FormatItemDescription(desc_id, desc_params) or nil
end

function SM_Common_ItemTableReader:FormatItemEffectDescription(desc_id, desc_params)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:FormatItemEffectDescription(desc_id, desc_params) or nil
end

function SM_Common_ItemTableReader:GetItemTypeByID(itemID)
  local itemDataReader = self:GetSubModuleSystem("ItemTableReader")
  if itemDataReader then
    local itemData = itemDataReader:GetItemTypeByItemID(itemID)
    return itemData
  end
  return 0
end

function SM_Common_ItemTableReader:GetItemCDTime(item_id)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemCDTime(item_id) or 0
end

function SM_Common_ItemTableReader:GetShowEffectIconByID(item_id)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetShowEffectIconByID(item_id) or nil
end

function SM_Common_ItemTableReader:GetMoneyTableDataByType(MoneyType)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetMoneyTableDataByType(MoneyType) or nil
end

function SM_Common_ItemTableReader:GetMoneyTableData()
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetMoneyTableData() or {}
end

function SM_Common_ItemTableReader:GetMoneyItemID(MoneyType)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetMoneyItemID(MoneyType) or 0
end

function SM_Common_ItemTableReader:GetItemMoneyType(ItemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemMoneyType(ItemID) or 0
end

function SM_Common_ItemTableReader:GetItemStack(itemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemStackType(itemID) or false
end

function SM_Common_ItemTableReader:GetItemTableDataByID(ItemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemTableDataByID(ItemID) or nil
end

function SM_Common_ItemTableReader:GetItemUseEffectTypeByID(ItemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemUseEffectTypeByID(ItemID) or 0
end

function SM_Common_ItemTableReader:GetItemTypeByItemID(ID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemTypeByItemID(ID) or 0
end

function SM_Common_ItemTableReader:GetItemTypeDesc(ShowType)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemTypeDesc(ShowType) or ""
end

function SM_Common_ItemTableReader:GetItemBagDescByBagType(BagFilterType)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemBagDescByBagType(BagFilterType) or ""
end

function SM_Common_ItemTableReader:GetItemUseType(itemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemUseType(itemID) or nil
end

function SM_Common_ItemTableReader:GetItemStackType(itemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemStackType(itemID) or false
end

function SM_Common_ItemTableReader:GetItemFilterTypeByItemType(ItemType)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemFilterTypeByItemType(ItemType) or 0
end

function SM_Common_ItemTableReader:GetItemIDByMoneyType(MoneyType)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemIDByMoneyType(MoneyType) or 0
end

function SM_Common_ItemTableReader:GetMoneyTypeByItemID(ItemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetMoneyTypeByItemID(ItemID) or 0
end

function SM_Common_ItemTableReader:GetItemFilterRuleDataById(FilterID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemFilterRuleDataById(FilterID) or nil
end

function SM_Common_ItemTableReader:GetItemFilterDataById(FilterID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemFilterDataById(FilterID) or nil
end

function SM_Common_ItemTableReader:GetItemEffectType(ID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemEffectType(ID) or 0
end

function SM_Common_ItemTableReader:GetItemEffectTableDataByID(ID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetItemEffectTableDataByID(ID) or nil
end

function SM_Common_ItemTableReader:GetAllStaminaRestoreItemData()
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:GetAllStaminaRestoreItemData() or {}
end

function SM_Common_ItemTableReader:IsPremiumCurrency(ItemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:IsPremiumCurrency(ItemID) or false
end

function SM_Common_ItemTableReader:IsDropItem(ItemID)
  local ItemTableReader = self:GetSubModuleSystem("ItemTableReader")
  return nil ~= ItemTableReader and ItemTableReader:IsDropItem(ItemID) or false
end

return SM_Common_ItemTableReader

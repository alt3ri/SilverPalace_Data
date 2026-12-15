local ItemContainer = {}

function ItemContainer:new()
  local instance = {
    itemList = {},
    itemFilterMap = {}
  }
  setmetatable(instance, {
    __index = ItemContainer,
    __newindex = ItemContainer.__newindex
  })
  return instance
end

function ItemContainer:__newindex(key, value)
  _SP.Logger.Log("This is a protected meta table function, use Initialize(itemDataList) or Push(itemData) instead.")
end

function ItemContainer:__index(key)
  if type(key) == "number" then
    return self.itemList[key]
  end
  return ItemContainer[key]
end

function ItemContainer:Update(newItemData)
  local changedItemInfo = {}
  local bindID = newItemData.item_id
  local currentItem = self.itemList[bindID]
  local deltaNum = 0
  if currentItem then
    if currentItem.item_id ~= newItemData.item_id then
      table.insert(changedItemInfo, {
        item_id = currentItem.item_id,
        num = -currentItem.item_num
      })
    end
    deltaNum = newItemData.item_num - currentItem.item_num
    if 0 == newItemData.item_num then
      self.itemList[bindID] = nil
      if self.itemFilterMap[newItemData.ShowType] then
        self.itemFilterMap[newItemData.ShowType][bindID] = nil
      end
    else
      _SP.CopyTable(newItemData, currentItem)
    end
  else
    deltaNum = newItemData.item_num
    if 0 ~= newItemData.item_num then
      self:Push(newItemData)
    end
  end
  if 0 ~= deltaNum or currentItem and currentItem.item_id ~= newItemData.item_id then
    table.insert(changedItemInfo, {
      item_id = newItemData.item_id,
      num = deltaNum
    })
  end
  for _, change in ipairs(changedItemInfo) do
    local item = self.itemList[bindID]
    local curNum = item and item.item_num or 0
    _SP.Logger.LogFormat("ItemChanged, ItemID=%q, deltaNum=%q, currentNum=%q", change.item_id, change.num, curNum)
  end
  return changedItemInfo
end

function ItemContainer:Push(itemData)
  if not itemData then
    _SP.Logger.LogWarn("ItemData is nil")
    return
  end
  if self.itemList[itemData.item_id] then
    _SP.Logger.LogWarn("ItemData already exist, itemID=%q", itemData.item_id)
  end
  local bindID = itemData.item_id
  self.itemList[bindID] = {}
  _SP.CopyTable(itemData, self.itemList[bindID])
  local showType = itemData.ShowType
  if not self.itemFilterMap[showType] then
    self.itemFilterMap[showType] = {}
  end
  self.itemFilterMap[showType][bindID] = {bindID}
end

function ItemContainer:CountByID(bindID)
  local itemData = self.itemList[bindID]
  return itemData and itemData.item_num or 0
end

function ItemContainer:GetItemDataByID(bindID)
  return self.itemList[bindID]
end

function ItemContainer:GetItemList()
  return self.itemList
end

function ItemContainer:GetItemListCopy()
  local ItemList = {}
  for _, itemData in pairs(self.itemList) do
    ItemList[#ItemList + 1] = itemData
  end
  return ItemList
end

function ItemContainer:GetitemFilterMap()
  return _SP.DeepCopyTable(self.itemFilterMap, {})
end

function ItemContainer:GetFilterItemListByType(showType)
  if not self.itemFilterMap[showType] then
    return {}
  end
  local ItemList = {}
  if self.itemFilterMap[showType] then
    for bindID, bindIDList in pairs(self.itemFilterMap[showType]) do
      ItemList[#ItemList + 1] = self.itemList[bindID]
    end
  end
  return _SP.DeepCopyTable(ItemList, {})
end

function ItemContainer:GetAllFilterItemList()
  local ItemList = {}
  for _, filterList in pairs(self.itemFilterMap) do
    for bindID, bindIDList in pairs(filterList) do
      ItemList[#ItemList + 1] = self.itemList[bindID]
    end
  end
  return _SP.DeepCopyTable(ItemList, {})
end

function ItemContainer:GetFilterItemListByTypes(showTypeList)
  local ItemList = {}
  for _, showType in pairs(showTypeList) do
    if self.itemFilterMap[showType] then
      for bindID, bindIDList in pairs(self.itemFilterMap[showType]) do
        ItemList[#ItemList + 1] = self.itemList[bindID]
      end
    end
  end
  return _SP.DeepCopyTable(ItemList, {})
end

function ItemContainer:GM_GetItemDataByID(itemID)
  local itemData = self.itemList[itemID]
  if not itemData then
    for bindID, Data in pairs(self.itemList) do
      if Data.item_id == itemID then
        itemData = Data
        break
      end
    end
  end
  return itemData or nil
end

return ItemContainer

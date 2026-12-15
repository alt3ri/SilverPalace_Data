local s_CSM_S_StoreTableReader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function _SortTabByWeightAsc(a, b)
  if a.SortWeight == b.SortWeight then
    return a.Id < b.Id
  end
  return a.SortWeight < b.SortWeight
end

local function _SortAndExtractIDs(items, logTag)
  table.sort(items, _SortTabByWeightAsc)
  local ids = {}
  for i = 1, #items do
    ids[i] = items[i].Id
  end
  _SP.Logger.LogFormat("%s count[%s]", logTag, tostring(#ids))
  return ids
end

function s_CSM_S_StoreTableReader:OnConstruct(_waitingList)
  _SP.Logger.Log("s_CSM_S_StoreTableReader:OnConstruct done")
end

function s_CSM_S_StoreTableReader:OnInitialize()
  _SP.Logger.Log("s_CSM_S_StoreTableReader:OnInitialize done")
  self.P_StoreTable_Gift = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_StoreTable_Gift)
  self.P_StoreTable_Item = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_StoreTable_Item)
end

function s_CSM_S_StoreTableReader:GetSortedStoreIDs()
  local tableMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NewStoreTable)
  if nil == tableMap then
    _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetSortedStoreIDs C_NewStoreTable is nil, return empty")
    return {}
  end
  local items = {}
  for id, row in pairs(tableMap) do
    items[#items + 1] = {
      Id = id,
      SortWeight = row.SortWeight or 0
    }
  end
  return _SortAndExtractIDs(items, "s_CSM_S_StoreTableReader:GetSortedStoreIDs")
end

function s_CSM_S_StoreTableReader:GetSortedSubIDs(storeID)
  if type(storeID) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetSortedSubIDs invalid storeID[%s], return empty", tostring(storeID))
    return {}
  end
  local storeRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NewStoreTable, storeID)
  if nil == storeRow then
    _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetSortedSubIDs C_NewStoreTable is nil, return empty")
    return {}
  end
  local items = {}
  if nil ~= storeRow.SubStoreIds then
    for _, id in pairs(storeRow.SubStoreIds or {}) do
      local subRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NewSubStoreTable, id)
      if nil ~= subRow then
        items[#items + 1] = {
          Id = id,
          SortWeight = subRow.SortWeight or 0
        }
      end
    end
  else
    local tableMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NewSubStoreTable)
    if nil == tableMap then
      _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetSortedSubIDs C_NewSubStoreTable is nil, return empty")
      return {}
    end
    for id, row in pairs(tableMap) do
      if row.StoreID == storeID then
        items[#items + 1] = {
          Id = id,
          SortWeight = row.SortWeight or 0
        }
      end
    end
  end
  return _SortAndExtractIDs(items, string.format("s_CSM_S_StoreTableReader:GetSortedSubIDs storeID[%s]", tostring(storeID)))
end

function s_CSM_S_StoreTableReader:GetSubStoreIdsByChargeType(chargeType)
  if type(chargeType) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetSubStoreIdsByChargeType invalid chargeType, return empty")
    return {}
  end
  local tableMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NewStoreTable)
  if nil == tableMap then
    _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetSubStoreIdsByChargeType C_NewStoreTable is nil, return empty")
    return {}
  end
  for _, row in pairs(tableMap) do
    if row.ChargeType == chargeType and type(row.SubStoreIds) == "table" then
      local ids = {}
      for i = 1, #row.SubStoreIds do
        ids[i] = row.SubStoreIds[i]
      end
      _SP.Logger.LogFormat("s_CSM_S_StoreTableReader:GetSubStoreIdsByChargeType chargeType[%s] count[%s]", tostring(chargeType), tostring(#ids))
      return ids
    end
  end
  _SP.Logger.LogFormat("s_CSM_S_StoreTableReader:GetSubStoreIdsByChargeType chargeType[%s] no row, return empty", tostring(chargeType))
  return {}
end

function s_CSM_S_StoreTableReader:GetChargeTypesBySubIds(subIds)
  if type(subIds) ~= "table" or 0 == #subIds then
    _SP.Logger.LogFormat("s_CSM_S_StoreTableReader:GetChargeTypesBySubIds empty subIds, return empty")
    return {}
  end
  local tableMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_NewSubStoreTable)
  if nil == tableMap then
    _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetChargeTypesBySubIds C_NewSubStoreTable is nil, return empty")
    return {}
  end
  local seen = {}
  local chargeTypes = {}
  for i = 1, #subIds do
    local row = tableMap[subIds[i]]
    if nil == row then
      _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetChargeTypesBySubIds no row for subId[%s]", tostring(subIds[i]))
    elseif nil ~= row.ChargeType and not seen[row.ChargeType] then
      seen[row.ChargeType] = true
      chargeTypes[#chargeTypes + 1] = row.ChargeType
    end
  end
  _SP.Logger.LogFormat("s_CSM_S_StoreTableReader:GetChargeTypesBySubIds subCount[%s] chargeTypeCount[%s]", tostring(#subIds), tostring(#chargeTypes))
  return chargeTypes
end

function s_CSM_S_StoreTableReader:GetGiftGoodsByID(id)
  if self.P_StoreTable_Gift == nil then
    _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetGiftGoodsByID P_StoreTable_Gift is nil, return nil")
    return nil
  end
  local row = self.P_StoreTable_Gift[id]
  if nil == row then
    _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetGiftGoodsByID no row for id[%s]", tostring(id))
    return nil
  end
  return row
end

function s_CSM_S_StoreTableReader:GetItemGoodsByID(id)
  if self.P_StoreTable_Item == nil then
    _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetItemGoodsByID P_StoreTable_Item is nil, return nil")
    return nil
  end
  local row = self.P_StoreTable_Item[id]
  if nil == row then
    _SP.Logger.LogWarn("s_CSM_S_StoreTableReader:GetItemGoodsByID no row for id[%s]", tostring(id))
    return nil
  end
  return row
end

return s_CSM_S_StoreTableReader

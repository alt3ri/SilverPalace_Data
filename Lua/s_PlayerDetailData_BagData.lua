local s_PlayerDetailData_BagData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local EContainerType = {
  Common = 1,
  Motive = 2,
  Equipment = 3
}
local EBagItemChangeOperation = {
  Delta = "Delta",
  Absolute = "Absolute",
  Add = "Add",
  Remove = "Remove"
}
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local EFilterSortType = _SP.DataManager.DataEnumTypeConfig.ItemFilterSortType
local ESortType = _SP.DataManager.DataEnumTypeConfig.BagItemSortOrder
local EFilterType = _SP.DataManager.DataEnumTypeConfig.FilterType
local ETimeLimitType = _SP.DataManager.DataEnumTypeConfig.TimeLimitType
local TimedItemTypeSet = {
  [ETimeLimitType.Absolute] = true,
  [ETimeLimitType.CD] = true,
  [ETimeLimitType.Cycle] = true,
  [ETimeLimitType.NextWeek] = true
}
local FirstTimedItemGroupID = 1
local MinValidServerTimestamp = 1000000000
local TimedItemTickInterval = 1
local ItemContainerClass = require("Module/CommonSubModule/SubModule_PlayerDetailData/ModuleSystem/Utils/ItemContainer")

function s_PlayerDetailData_BagData:RegisterItemUseFailedEvt(luaobject, callback, ...)
  return self.OnBagItemUseFailedEvent:Register(luaobject, callback, ...)
end

function s_PlayerDetailData_BagData:UnRegisterItemUseFailedEvt(bindId)
  self.OnBagItemUseFailedEvent:UnRegister(bindId)
end

function s_PlayerDetailData_BagData:RegisterOnBagItemUsed(luaobject, callback, ...)
  return self.OnBagItemUsedEvent:Register(luaobject, callback, ...)
end

function s_PlayerDetailData_BagData:UnRegisterOnBagItemUsed(bindId)
  self.OnBagItemUsedEvent:UnRegister(bindId)
end

function s_PlayerDetailData_BagData:OnConstruct()
  _SP.Logger.Log("============>s_PlayerDetailData_BagData:OnConstruct")
  self.ModuleConfig = self.ParentSubModule.SubModuleConfig
  self.itemListResponseEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ITEM_BAG_GET_LIST.cmd, self, self.OnItemListResponse)
  self.itemUseResponseEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ITEM_USE_COUNT.cmd, self, self.OnItemUseResponse)
  self.itemChangeResponseEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ITEM_BAG_CHANGE_NTF.cmd, self, self.OnItemChangeResponse)
  self.itemBagFullResponseEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ITEM_BAG_FULL_NTF.cmd, self, self.OnItemBagFullResponse)
  self.itemCDChangeResponseEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_ITEM_CD_NTF.cmd, self, self.OnItemCDChangeResponse)
  self:_RegisterMoneyDelegates()
  self.OnBagItemChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBagItemUsedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBagItemUseFailedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnBagItemCDChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TimedItemStateChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._EffectiveCountByItemID = {}
  self._TimedItemGroupByKey = {}
  self._TimedItemTypeByItemID = {}
  self._TimedItemGroupIDByKey = {}
  self._NextTimedItemGroupID = FirstTimedItemGroupID
  self._NextTimedItemExpireTime = nil
  self._TimedItemTickElapsed = 0
  local ServerTime = self:_GetValidServerTime()
  self.bLastServerTimeValid = nil ~= ServerTime
  self:_RefreshNextTimedItemDayRefreshTime(ServerTime)
  self:InitBagContainer()
  self.CDlist = {}
  self.NewCharacterData = {}
  self:InitFilterData()
end

function s_PlayerDetailData_BagData:InitBagContainer()
  self._itemContainerList, self._itemContainerMap = self:_CreateBagContainers()
end

function s_PlayerDetailData_BagData:_CreateBagContainers()
  local ItemContainerList = {}
  for _, ContainerType in pairs(EContainerType) do
    ItemContainerList[ContainerType] = ItemContainerClass:new()
  end
  local ItemContainerMap = {}
  for _, v in pairs(_SP.DataManager.DataEnumTypeConfig.ItemType) do
    if v == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
      ItemContainerMap[v] = ItemContainerList[EContainerType.Motive]
    elseif v == _SP.DataManager.DataEnumTypeConfig.ItemType.Equipment then
      ItemContainerMap[v] = ItemContainerList[EContainerType.Equipment]
    else
      ItemContainerMap[v] = ItemContainerList[EContainerType.Common]
    end
  end
  return ItemContainerList, ItemContainerMap
end

function s_PlayerDetailData_BagData:_IsTimedItem(itemData)
  if nil == itemData then
    return false
  end
  local ItemID = itemData.item_id or itemData.ItemID
  if type(ItemID) ~= "number" then
    return false
  end
  if nil == self._TimedItemTypeByItemID then
    self._TimedItemTypeByItemID = {}
  end
  local CachedResult = rawget(self._TimedItemTypeByItemID, ItemID)
  if nil ~= CachedResult then
    return CachedResult
  end
  local ItemTableReader = self:GetItemTableReader()
  local ItemConfig = ItemTableReader and ItemTableReader:GetItemTableDataByID(ItemID) or nil
  local bIsTimedItem = nil ~= ItemConfig and TimedItemTypeSet[ItemConfig.TimeLimitType] == true
  self._TimedItemTypeByItemID[ItemID] = bIsTimedItem
  return bIsTimedItem
end

function s_PlayerDetailData_BagData:_GetValidServerTime()
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return nil
  end
  local ServerTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if type(ServerTime) ~= "number" or ServerTime < MinValidServerTimestamp then
    return nil
  end
  return ServerTime
end

function s_PlayerDetailData_BagData:_IsItemEffective(itemData, serverTime)
  if not itemData or type(itemData.item_num) == "number" and itemData.item_num <= 0 then
    return false
  end
  if not self:_IsTimedItem(itemData) then
    return true
  end
  if "number" ~= type(itemData.expire_time) or itemData.expire_time <= 0 then
    return false
  end
  local CurrentServerTime = serverTime
  if nil == CurrentServerTime then
    CurrentServerTime = self:_GetValidServerTime()
  end
  return nil ~= CurrentServerTime and CurrentServerTime < itemData.expire_time
end

function s_PlayerDetailData_BagData:_MakeTimedItemGroupKey(itemID, expireTime)
  if type(itemID) ~= "number" or type(expireTime) ~= "number" then
    return nil
  end
  return tostring(itemID) .. ":" .. tostring(expireTime)
end

function s_PlayerDetailData_BagData:_GetRawTimedItemGroup(itemID, expireTime)
  local GroupKey = self:_MakeTimedItemGroupKey(itemID, expireTime)
  return GroupKey and self._TimedItemGroupByKey[GroupKey] or nil
end

function s_PlayerDetailData_BagData:_MergeTimedItemGroup(timedItemGroupByKey, itemData)
  local GroupKey = self:_MakeTimedItemGroupKey(itemData.item_id, itemData.expire_time)
  if not GroupKey then
    return
  end
  local CurrentItemData = timedItemGroupByKey[GroupKey]
  if CurrentItemData then
    CurrentItemData.item_num = (tonumber(CurrentItemData.item_num) or 0) + (tonumber(itemData.item_num) or 0)
    return
  end
  timedItemGroupByKey[GroupKey] = {}
  _SP.CopyTable(itemData, timedItemGroupByKey[GroupKey])
end

function s_PlayerDetailData_BagData:_GetItemRemainingTime(itemData, serverTime)
  if not self:_IsTimedItem(itemData) or type(itemData.expire_time) ~= "number" or itemData.expire_time <= 0 then
    return nil
  end
  local RawItemData = self:_GetRawTimedItemGroup(itemData.item_id, itemData.expire_time)
  if not RawItemData then
    return nil
  end
  local CurrentServerTime = serverTime
  if nil == CurrentServerTime then
    CurrentServerTime = self:_GetValidServerTime()
  end
  if nil == CurrentServerTime then
    return nil
  end
  return math.max(0, RawItemData.expire_time - CurrentServerTime)
end

function s_PlayerDetailData_BagData:_FilterEffectiveItemList(itemList, bPreserveKeys)
  local Result = {}
  if type(itemList) ~= "table" then
    return Result
  end
  local ServerTime = self:_GetValidServerTime()
  for Key, ItemData in pairs(itemList) do
    if self:_IsItemEffective(ItemData, ServerTime) then
      if bPreserveKeys then
        Result[Key] = ItemData
      else
        Result[#Result + 1] = ItemData
      end
    end
  end
  return Result
end

function s_PlayerDetailData_BagData:_AddEffectiveItemCount(itemData)
  local ItemID = itemData.item_id
  local ItemNum = tonumber(itemData.item_num) or 0
  if ItemID and ItemNum > 0 then
    self._EffectiveCountByItemID[ItemID] = (self._EffectiveCountByItemID[ItemID] or 0) + ItemNum
  end
end

function s_PlayerDetailData_BagData:_RemoveEffectiveItemCount(itemData)
  local ItemID = itemData.item_id
  local ItemNum = tonumber(itemData.item_num) or 0
  if not ItemID or ItemNum <= 0 then
    return
  end
  local NewCount = math.max(0, (self._EffectiveCountByItemID[ItemID] or 0) - ItemNum)
  self._EffectiveCountByItemID[ItemID] = NewCount > 0 and NewCount or nil
end

function s_PlayerDetailData_BagData:_RefreshNextTimedItemExpireTime(serverTime)
  self._NextTimedItemExpireTime = nil
  local CurrentServerTime = serverTime
  if nil == CurrentServerTime then
    CurrentServerTime = self:_GetValidServerTime()
  end
  if nil == CurrentServerTime then
    return
  end
  local NextExpireTime
  for _, ItemData in pairs(self._TimedItemGroupByKey) do
    if (tonumber(ItemData.item_num) or 0) > 0 and type(ItemData.expire_time) == "number" and CurrentServerTime < ItemData.expire_time and (nil == NextExpireTime or NextExpireTime > ItemData.expire_time) then
      NextExpireTime = ItemData.expire_time
    end
  end
  self._NextTimedItemExpireTime = NextExpireTime
end

function s_PlayerDetailData_BagData:_RefreshNextTimedItemDayRefreshTime(serverTime)
  if nil == serverTime or nil == next(self._TimedItemGroupByKey) then
    self._NextTimedItemDayRefreshTime = nil
    return
  end
  self._NextTimedItemDayRefreshTime = _SP.GameTimeClockSystem:GetDayRefreshTimestamp()
end

function s_PlayerDetailData_BagData:_GetActiveTimedItemExpireTime(itemData)
  if not self:_IsTimedItem(itemData) or (tonumber(itemData.item_num) or 0) <= 0 or type(itemData.expire_time) ~= "number" or itemData.expire_time <= 0 then
    return nil
  end
  return itemData.expire_time
end

function s_PlayerDetailData_BagData:_CollectTimedItemGroupKeySet(timedItemGroupByKey, outputSet)
  local Result = outputSet or {}
  for GroupKey in pairs(timedItemGroupByKey or {}) do
    Result[GroupKey] = true
  end
  return Result
end

function s_PlayerDetailData_BagData:_AppendTimedItemGroups(outputList, itemType, showTypeSet, bPreserveKeys)
  for GroupKey, ItemData in pairs(self._TimedItemGroupByKey or {}) do
    if (nil == itemType or ItemData.ItemType == itemType) and (nil == showTypeSet or showTypeSet[ItemData.ShowType]) then
      if bPreserveKeys then
        outputList[GroupKey] = ItemData
      else
        outputList[#outputList + 1] = ItemData
      end
    end
  end
end

function s_PlayerDetailData_BagData:_BroadcastTimedItemStateChanged(itemGroupKeySet, reason)
  if not self.TimedItemStateChangedDelegate then
    return
  end
  local ItemGroupKeyList = {}
  for GroupKey in pairs(itemGroupKeySet or {}) do
    ItemGroupKeyList[#ItemGroupKeyList + 1] = GroupKey
  end
  if 0 == #ItemGroupKeyList and ("DataChanged" == reason or "Expired" == reason) then
    return
  end
  table.sort(ItemGroupKeyList)
  self.TimedItemStateChangedDelegate:Broadcast({item_group_key_list = ItemGroupKeyList, reason = reason})
end

function s_PlayerDetailData_BagData:_RebuildEffectiveIndexes(serverTime, expiredFrom, bServerTimeChecked)
  self._EffectiveCountByItemID = {}
  self._NextTimedItemExpireTime = nil
  local ServerTime = serverTime
  if nil == ServerTime and not bServerTimeChecked then
    ServerTime = self:_GetValidServerTime()
  end
  self.bLastServerTimeValid = nil ~= ServerTime
  local ExpiredItemKeySet = nil ~= expiredFrom and {} or nil
  for _, ItemContainer in pairs(self._itemContainerList) do
    for _, ItemData in pairs(ItemContainer:GetItemList()) do
      if self:_IsItemEffective(ItemData, ServerTime) then
        self:_AddEffectiveItemCount(ItemData)
      end
    end
  end
  for GroupKey, ItemData in pairs(self._TimedItemGroupByKey) do
    if ExpiredItemKeySet and type(ItemData.expire_time) == "number" and expiredFrom <= ItemData.expire_time and ServerTime >= ItemData.expire_time then
      ExpiredItemKeySet[GroupKey] = true
    end
    if self:_IsItemEffective(ItemData, ServerTime) then
      self:_AddEffectiveItemCount(ItemData)
      if self._NextTimedItemExpireTime == nil or ItemData.expire_time < self._NextTimedItemExpireTime then
        self._NextTimedItemExpireTime = ItemData.expire_time
      end
    end
  end
  return ExpiredItemKeySet
end

function s_PlayerDetailData_BagData:_ReplaceItemSnapshot(itemContainerList, itemContainerMap, timedItemGroupByKey)
  local ChangedItemGroupKeySet = self:_CollectTimedItemGroupKeySet(self._TimedItemGroupByKey)
  self:_CollectTimedItemGroupKeySet(timedItemGroupByKey, ChangedItemGroupKeySet)
  self._itemContainerList = itemContainerList
  self._itemContainerMap = itemContainerMap
  self._TimedItemGroupByKey = timedItemGroupByKey
  self:_RebuildEffectiveIndexes()
  self:_BroadcastTimedItemStateChanged(ChangedItemGroupKeySet, "DataChanged")
end

function s_PlayerDetailData_BagData:OnInitialize()
  self.MotiveItemDataAddBindID = self.ParentSubModule:RegisterMotiveItemDataAddDelegate(self, self.OnMotiveItemDataAdded)
  self.MotiveItemDataRemoveBindID = self.ParentSubModule:RegisterMotiveItemDataRemoveDelegate(self, self.OnMotiveItemDataRemoved)
  self.EquipmentItemDataAddBindID = self.ParentSubModule:RegisterEquipmentItemDataAddDelegate(self, self.OnEquipmentItemDataAdded)
  self.EquipmentItemDataRemoveBindID = self.ParentSubModule:RegisterEquipmentItemDataRemoveDelegate(self, self.OnEquipmentItemDataRemoved)
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    return
  end
  self.EquipmentSystem = self:GetSubModuleOtherSystem("EquipmentData")
  self:InitEquipFilterContext()
  self:InitMainEquipFilterContext()
end

function s_PlayerDetailData_BagData:GetEquipmentSystem()
  if not self.EquipmentSystem then
    self.EquipmentSystem = self:GetSubModuleOtherSystem("EquipmentData")
  end
  return self.EquipmentSystem
end

function s_PlayerDetailData_BagData:GetItemTableReader()
  if not self.ItemTableReader then
    local ItemTableReaderModule = self:GetOtherSubModule("ItemTableReader")
    self.ItemTableReader = nil ~= ItemTableReaderModule and ItemTableReaderModule:GetSubModuleSystem("ItemTableReader") or nil
  end
  return self.ItemTableReader
end

function s_PlayerDetailData_BagData:OnInitializeNetworkData(waitingList)
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ITEM_BAG_GET_LIST, {}, false)
  self.netDataWaitingHandle = waitingList:RegisterWaitingList("BagData_NetWorkData")
end

function s_PlayerDetailData_BagData:_OnEstablish()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ITEM_BAG_GET_LIST, {}, false)
end

function s_PlayerDetailData_BagData:OnItemListResponse(msgInfo)
  if 0 ~= msgInfo.result then
    _SP.Logger.LogFormat("s_PlayerDetailData_BagData:OnItemListResponse: ret is not Success, ret: %s", tostring(msgInfo.result))
    if self.netDataWaitingHandle then
      self.netDataWaitingHandle:OnWaitingOver()
    end
    return
  end
  local CDList = msgInfo.item_cds
  self.CDlist = {}
  if nil ~= CDList and #CDList > 0 then
    for _, netCDData in ipairs(CDList) do
      local cdData = {}
      cdData.type = netCDData.type
      cdData.cd_time = netCDData.cd_time
      self.CDlist[cdData.type] = cdData
    end
  else
    _SP.Logger.LogFormat("s_PlayerDetailData_BagData:OnItemListResponse: CDList is nil")
  end
  local NewItemContainerList, NewItemContainerMap = self:_CreateBagContainers()
  local NewTimedItemGroupByKey = {}
  local itemList = msgInfo.items
  if itemList then
    for _, netItemData in ipairs(itemList) do
      local ItemData = self:ItemProto2ItemData(netItemData)
      if ItemData then
        if self:_IsTimedItem(ItemData) then
          self:_MergeTimedItemGroup(NewTimedItemGroupByKey, ItemData)
        else
          local ItemContainer = NewItemContainerMap[ItemData.ItemType]
          if not ItemContainer then
            _SP.Logger.LogError("s_PlayerDetailData_BagData:OnItemListResponse: ItemContainer not found for itemID: %s", tostring(ItemData.ItemID))
          else
            ItemContainer:Push(ItemData)
          end
        end
      end
    end
  else
    _SP.Logger.LogFormat("s_PlayerDetailData_BagData:OnItemListResponse: itemList is nil")
  end
  self:_ReplaceItemSnapshot(NewItemContainerList, NewItemContainerMap, NewTimedItemGroupByKey)
  if self.netDataWaitingHandle then
    self.netDataWaitingHandle:OnWaitingOver()
  end
end

function s_PlayerDetailData_BagData:IncludeCD(Data)
  if Data.CDData then
    local data = self.CDlist[Data.CDData.CDType]
    if nil ~= data then
      Data.CDData.CDTime = data.cd_time
    end
  end
end

function s_PlayerDetailData_BagData:GetAllItemList()
  local AllItemList = {}
  for _, ItemContainer in pairs(self._itemContainerList) do
    for _, ItemData in pairs(ItemContainer.itemList) do
      AllItemList[#AllItemList + 1] = ItemData
    end
  end
  self:_AppendTimedItemGroups(AllItemList)
  return self:_FilterEffectiveItemList(AllItemList)
end

function s_PlayerDetailData_BagData:GetItemListByType(ItemType)
  local ItemContainer = self._itemContainerMap[ItemType]
  if not ItemContainer then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:GetAvailableMotiveList: ItemContainer not found for Type: %s", tostring(ItemType))
    return {}
  end
  local RetItemList = {}
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Equipment then
    RetItemList = self:GetEquipItemList()
    return RetItemList
  end
  local ItemList = ItemContainer:GetItemList()
  for ItemKey, ItemData in pairs(ItemList) do
    if ItemData.ItemType == ItemType then
      RetItemList[ItemKey] = ItemData
    end
  end
  self:_AppendTimedItemGroups(RetItemList, ItemType, nil, true)
  return self:_FilterEffectiveItemList(RetItemList, true)
end

function s_PlayerDetailData_BagData:GetEquipItemList()
  return self.ParentSubModule:GetAllEquipmentItemDataList({})
end

function s_PlayerDetailData_BagData:IsEquipment(itemID)
  local itemInfo = self:GetItemTableReader():GetReadonlyItemInfoById(itemID)
  if itemInfo then
    return itemInfo.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddEquipment
  end
  return false
end

function s_PlayerDetailData_BagData:GetAllFilterItemList(ItemType)
  local ItemContainer = self._itemContainerMap[ItemType]
  if not ItemContainer then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:GetAvailableMotiveList: ItemContainer not found for Type: %s", tostring(ItemType))
    return {}
  end
  local ItemList = ItemContainer:GetAllFilterItemList()
  self:_AppendTimedItemGroups(ItemList, ItemType)
  return self:_FilterEffectiveItemList(ItemList)
end

function s_PlayerDetailData_BagData:GetAllFilterItemListByTypes(BagFilter, ItemTypeList, filterType, param)
  if BagFilter == EContainerType.Motive then
    return self.ParentSubModule:GetAllMotiveItemDataList({}) or {}
  end
  local ItemContainer = self._itemContainerList[BagFilter]
  if not ItemContainer then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:GetAvailableMotiveList: ItemContainer not found for Type: %s", tostring(BagFilter))
    return {}
  end
  if BagFilter == EContainerType.Equipment then
    local equipment_item_data_list = self.ParentSubModule:GetAllEquipmentItemDataList({})
    local filtered_list = {}
    local want_main = filterType == _SP.DataManager.DataEnumTypeConfig.FilterType.MainEquip
    local want_sub = filterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Equip
    if not want_main and not want_sub then
      return filtered_list
    end
    local no_slot_filter = nil == param or 0 == param
    for _, equipment_item_data in pairs(equipment_item_data_list) do
      if (want_main and equipment_item_data.IsMainEquipment or want_sub and not equipment_item_data.IsMainEquipment) and (no_slot_filter or equipment_item_data.Slot == param) then
        filtered_list[#filtered_list + 1] = equipment_item_data
      end
    end
    return filtered_list
  end
  local ItemList = ItemContainer:GetFilterItemListByTypes(ItemTypeList)
  local ShowTypeSet = {}
  for _, ShowType in pairs(ItemTypeList) do
    ShowTypeSet[ShowType] = true
  end
  self:_AppendTimedItemGroups(ItemList, nil, ShowTypeSet)
  return self:_FilterEffectiveItemList(ItemList)
end

function s_PlayerDetailData_BagData:UseItemWithCharacterID(itemData, characterID)
  if self:_IsTimedItem(itemData) then
    local Params
    if nil ~= characterID then
      Params = {characterID}
    end
    return self:UseTimedItem(itemData, math.floor(itemData.item_num), Params)
  end
  local itemBody = self:_toUseItemReqBody(itemData, characterID)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ITEM_USE_COUNT, itemBody, true)
  _SP.Logger.LogFormat("s_PlayerDetailData_BagData:UseItemWithCharacterID: itemID=%q, characterID=%q", itemData.item_id, characterID)
  return true
end

function s_PlayerDetailData_BagData:UseSelectAwardItem(GiftItemID, Count, SelectedItemIDList)
  if type(GiftItemID) ~= "number" or GiftItemID <= 0 or 0 ~= GiftItemID % 1 then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem invalid GiftItemID=%s", tostring(GiftItemID))
    return false
  end
  if type(Count) ~= "number" or Count <= 0 or 0 ~= Count % 1 then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem invalid Count=%s, GiftItemID=%s", tostring(Count), tostring(GiftItemID))
    return false
  end
  if type(SelectedItemIDList) ~= "table" then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem invalid SelectedItemIDList type=%s, GiftItemID=%s", type(SelectedItemIDList), tostring(GiftItemID))
    return false
  end
  local SelectedItemCount = 0
  for Index, SelectedItemID in next, SelectedItemIDList, nil, nil do
    if type(Index) ~= "number" or Index <= 0 or 0 ~= Index % 1 or type(SelectedItemID) ~= "number" or SelectedItemID <= 0 or 0 ~= SelectedItemID % 1 then
      _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem invalid selected item, GiftItemID=%s, Index=%s, SelectedItemID=%s", tostring(GiftItemID), tostring(Index), tostring(SelectedItemID))
      return false
    end
    SelectedItemCount = SelectedItemCount + 1
  end
  if 0 == SelectedItemCount then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem empty SelectedItemIDList, GiftItemID=%s", tostring(GiftItemID))
    return false
  end
  for Index = 1, SelectedItemCount do
    if rawget(SelectedItemIDList, Index) == nil then
      _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem sparse SelectedItemIDList, GiftItemID=%s, MissingIndex=%s", tostring(GiftItemID), tostring(Index))
      return false
    end
  end
  local ItemTableReader = self:GetItemTableReader()
  if not ItemTableReader then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem ItemTableReader is nil")
    return false
  end
  local GiftItemConfig = ItemTableReader:GetItemTableDataByID(GiftItemID)
  if not GiftItemConfig or GiftItemConfig.UseType ~= _SP.DataManager.DataEnumTypeConfig.UseEffectType.SelectAward then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem invalid SelectAward config, GiftItemID=%s", tostring(GiftItemID))
    return false
  end
  local Param = GiftItemConfig.Param
  local ParamCount = type(Param) == "table" and #Param or 0
  if ParamCount < 3 or 0 ~= (ParamCount - 1) % 2 then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem invalid Param, GiftItemID=%s, ParamType=%s, ParamCount=%s", tostring(GiftItemID), type(Param), tostring(ParamCount))
    return false
  end
  local SelectCount = Param[1]
  if type(SelectCount) ~= "number" or SelectCount <= 0 or 0 ~= SelectCount % 1 then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem invalid SelectCount, GiftItemID=%s, SelectCount=%s", tostring(GiftItemID), tostring(SelectCount))
    return false
  end
  if SelectedItemCount ~= SelectCount then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem selected item count mismatch, GiftItemID=%s, SelectedItemCount=%s, SelectCount=%s", tostring(GiftItemID), tostring(SelectedItemCount), tostring(SelectCount))
    return false
  end
  local CandidateItemIDSet = {}
  for Index = 2, ParamCount, 2 do
    local CandidateItemID = Param[Index]
    local CandidateCount = Param[Index + 1]
    if type(CandidateItemID) ~= "number" or CandidateItemID <= 0 or 0 ~= CandidateItemID % 1 or type(CandidateCount) ~= "number" or CandidateCount <= 0 or 0 ~= CandidateCount % 1 then
      _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem invalid candidate pair, GiftItemID=%s, PairIndex=%s", tostring(GiftItemID), tostring(Index / 2))
      return false
    end
    CandidateItemIDSet[CandidateItemID] = true
  end
  for Index = 1, SelectedItemCount do
    local SelectedItemID = SelectedItemIDList[Index]
    if not CandidateItemIDSet[SelectedItemID] or not ItemTableReader:GetItemTableDataByID(SelectedItemID) then
      _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem selected item is not allowed, GiftItemID=%s, Index=%s, SelectedItemID=%s", tostring(GiftItemID), tostring(Index), tostring(SelectedItemID))
      return false
    end
  end
  local GiftItemData = self:GetItemDataByID(GiftItemID)
  if not GiftItemData or "number" ~= type(GiftItemData.item_num) or Count > GiftItemData.item_num then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseSelectAwardItem insufficient item count, GiftItemID=%s, Count=%s", tostring(GiftItemID), tostring(Count))
    return false
  end
  if self:_IsTimedItem(GiftItemData) then
    return self:UseTimedItem(GiftItemData, Count, SelectedItemIDList)
  end
  local ItemBody = {
    item_id = GiftItemID,
    item_num = Count,
    params = SelectedItemIDList
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ITEM_USE_COUNT, ItemBody, true)
  _SP.Logger.LogFormat("s_PlayerDetailData_BagData:UseSelectAwardItem GiftItemID=%q, Count=%q, SelectedItemCount=%q", GiftItemID, Count, SelectedItemCount)
  return true
end

function s_PlayerDetailData_BagData:UseOneItem(itemData)
  if self:_IsTimedItem(itemData) then
    return self:UseTimedItem(itemData, math.floor(itemData.item_num))
  end
  local itemBody = self:_toUseItemReqBody(itemData)
  if itemBody then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ITEM_USE_COUNT, itemBody, true)
    _SP.Logger.LogFormat("s_PlayerDetailData_BagData:UseOneItem: itemID=%q", itemData.item_id)
    return true
  end
  _SP.Logger.LogFormat("s_PlayerDetailData_BagData:UseOneItem: itemBody is nil, means no item ID=%q exist in the bag.", itemData.item_id)
  return false
end

function s_PlayerDetailData_BagData:OnItemUseResponse(msgInfo)
  if 0 == msgInfo.result then
    self.OnBagItemUsedEvent:Broadcast(msgInfo)
  else
    local ret = {
      result = msgInfo.result or 0,
      item_id = msgInfo.item_id or 0
    }
    self.OnBagItemUseFailedEvent:Broadcast(ret)
  end
  _SP.Logger.LogFormat("s_PlayerDetailData_BagData:OnItemUseResponse: result=%q", msgInfo.result)
end

function s_PlayerDetailData_BagData:_RegisterMoneyDelegates()
  self._money_item_id_map = {}
  self._money_delegate_bind_id_map = {}
  local item_table_reader = self:GetItemTableReader()
  local money_table = nil ~= item_table_reader and item_table_reader:GetMoneyTableData() or nil
  if nil == money_table then
    return
  end
  for table_key, money_data in pairs(money_table) do
    local money_type = money_data.MoneyType or table_key
    local item_id = money_data.ItemID
    if type(money_type) == "number" and type(item_id) == "number" and item_id > 0 then
      local money_delegate = _SP.NetWork:GetMoneyDelegate(money_type)
      if nil ~= money_delegate then
        self._money_item_id_map[money_type] = item_id
        self._money_delegate_bind_id_map[money_type] = money_delegate:Register(self, self.OnMoneyAmountChanged, money_type)
      end
    end
  end
end

function s_PlayerDetailData_BagData:OnMoneyAmountChanged(current_amount, old_amount, broadcast_money_type, registered_money_type)
  local money_type = registered_money_type or broadcast_money_type
  local item_id = self._money_item_id_map[money_type]
  local item_data = nil ~= item_id and self:GetItemTableReader():GetItemInfoById(item_id) or nil
  if nil == item_data then
    return
  end
  item_data.item_num = current_amount
  self.OnBagItemChangedEvent:Broadcast({item_data}, nil, EBagItemChangeOperation.Absolute)
end

function s_PlayerDetailData_BagData:OnMotiveItemDataAdded(motive_item_data_list, reason)
  self.OnBagItemChangedEvent:Broadcast(motive_item_data_list, reason, EBagItemChangeOperation.Add)
end

function s_PlayerDetailData_BagData:OnMotiveItemDataRemoved(motive_item_data_list, reason)
  self.OnBagItemChangedEvent:Broadcast(motive_item_data_list, reason, EBagItemChangeOperation.Remove)
end

function s_PlayerDetailData_BagData:OnEquipmentItemDataAdded(equipment_item_data_list, reason)
  self.OnBagItemChangedEvent:Broadcast(equipment_item_data_list, reason, EBagItemChangeOperation.Add)
end

function s_PlayerDetailData_BagData:OnEquipmentItemDataRemoved(equipment_item_data_list, reason)
  self.OnBagItemChangedEvent:Broadcast(equipment_item_data_list, reason, EBagItemChangeOperation.Remove)
end

function s_PlayerDetailData_BagData:_ApplyItemDelta(oldItem, newItem, serverTime)
  local ChangedItemInfo = {}
  local bTimedItemChanged = self:_IsTimedItem(oldItem) or self:_IsTimedItem(newItem)
  if bTimedItemChanged then
    _SP.Logger.LogFormat("s_PlayerDetailData_BagData:_ApplyItemDelta timed item ItemID:%s Num:%s ExpireTime:%s ServerTime:%s", tostring(newItem.item_id), tostring(newItem.item_num), tostring(newItem.expire_time), tostring(serverTime))
    local GroupKey = self:_MakeTimedItemGroupKey(newItem.item_id, newItem.expire_time)
    if not GroupKey then
      return ChangedItemInfo, true, false
    end
    local OldItemData = oldItem or self._TimedItemGroupByKey[GroupKey]
    if OldItemData and self:_IsItemEffective(OldItemData, serverTime) then
      self:_RemoveEffectiveItemCount(OldItemData)
    end
    local bTimedDeadlineChanged = self:_GetActiveTimedItemExpireTime(OldItemData) ~= self:_GetActiveTimedItemExpireTime(newItem)
    local OldItemNum = OldItemData and (tonumber(OldItemData.item_num) or 0) or 0
    local NewItemNum = tonumber(newItem.item_num) or 0
    if NewItemNum > 0 then
      self._TimedItemGroupByKey[GroupKey] = {}
      _SP.CopyTable(newItem, self._TimedItemGroupByKey[GroupKey])
      if self:_IsItemEffective(self._TimedItemGroupByKey[GroupKey], serverTime) then
        self:_AddEffectiveItemCount(self._TimedItemGroupByKey[GroupKey])
      end
    else
      self._TimedItemGroupByKey[GroupKey] = nil
    end
    local DeltaNum = NewItemNum - OldItemNum
    if 0 ~= DeltaNum then
      ChangedItemInfo[#ChangedItemInfo + 1] = {
        item_id = newItem.item_id,
        num = DeltaNum
      }
    end
    return ChangedItemInfo, true, bTimedDeadlineChanged
  end
  local ItemContainer = self:_getItemContainerByItemID(newItem.item_id)
  if not ItemContainer then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:_ApplyItemDelta ItemContainer not found for itemID: %s", tostring(newItem.item_id))
    return ChangedItemInfo, false, false
  end
  if oldItem and self:_IsItemEffective(oldItem, serverTime) then
    self:_RemoveEffectiveItemCount(oldItem)
  end
  local NewChanges = ItemContainer:Update(newItem)
  for _, ChangeInfo in ipairs(NewChanges) do
    ChangedItemInfo[#ChangedItemInfo + 1] = ChangeInfo
  end
  local CurrentItem = ItemContainer:GetItemDataByID(newItem.item_id)
  if CurrentItem and self:_IsItemEffective(CurrentItem, serverTime) then
    self:_AddEffectiveItemCount(CurrentItem)
  end
  return ChangedItemInfo, false, false
end

function s_PlayerDetailData_BagData:OnItemChangeResponse(msgInfo)
  _SP.Logger.Log(string.format("---------------------s_PlayerDetailData_BagData:OnItemChangeResponse"))
  local changeList = {}
  local TimedChangedItemGroupKeySet = {}
  local bTimedDeadlineChanged = false
  local ServerTime = self:_GetValidServerTime()
  if nil ~= ServerTime and nil ~= self._NextTimedItemExpireTime and ServerTime >= self._NextTimedItemExpireTime then
    self:_HandleTimedItemsExpired(ServerTime)
  end
  for _, netItemData in ipairs(msgInfo.items) do
    local ItemData = self:ItemProto2ItemData(netItemData)
    if not ItemData then
      _SP.Logger.LogError("s_PlayerDetailData_BagData:OnItemChangeResponse: ItemData not found for itemID: %s", tostring(netItemData.item_id))
      return
    end
    local bTimedItem = self:_IsTimedItem(ItemData)
    local OldItemData
    if bTimedItem then
      OldItemData = self:_GetRawTimedItemGroup(ItemData.item_id, ItemData.expire_time)
    else
      local ItemContainer = self:_getItemContainerByItemID(ItemData.item_id)
      OldItemData = ItemContainer and ItemContainer:GetItemDataByID(ItemData.item_id) or nil
    end
    local OldItemSnapshot
    if OldItemData then
      OldItemSnapshot = {}
      _SP.CopyTable(OldItemData, OldItemSnapshot)
    end
    local tempChangeList, bTimedItemChanged, bItemDeadlineChanged = self:_ApplyItemDelta(OldItemSnapshot, ItemData, ServerTime)
    if bTimedItemChanged then
      do
        local GroupKey = self:_MakeTimedItemGroupKey(ItemData.item_id, ItemData.expire_time)
        if GroupKey then
          TimedChangedItemGroupKeySet[GroupKey] = true
        end
      end
    end
    bTimedDeadlineChanged = bTimedDeadlineChanged or bItemDeadlineChanged
    for _, changeInfo in ipairs(tempChangeList) do
      _SP.Logger.Log(string.format("----------------------------s_PlayerDetailData_BagData:OnItemChangeResponse -- ItemId[%d] num[%d]", changeInfo.item_id, changeInfo.num))
      changeList[#changeList + 1] = changeInfo
    end
  end
  if next(TimedChangedItemGroupKeySet) then
    if bTimedDeadlineChanged then
      self:_RefreshNextTimedItemExpireTime(ServerTime)
    end
    self:_BroadcastTimedItemStateChanged(TimedChangedItemGroupKeySet, "DataChanged")
  end
  if msgInfo.reason == _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_MOTIVE_LOCK_OR_UNLOCK then
    return
  end
  self:ProcessChangedItems(changeList, msgInfo.reason)
end

function s_PlayerDetailData_BagData:ProcessChangedItems(changeList, reason)
  local sortedChangedItemData = {}
  for _, changeInfo in ipairs(changeList) do
    local itemData = self:GetItemTableReader():GetItemInfoById(changeInfo.item_id)
    if itemData then
      itemData.item_num = changeInfo.num
      _SP.Logger.LogFormat("s_PlayerDetailData_BagData:OnItemChangeResponse: ItemID=%q, Num=%q", itemData.ItemID, itemData.item_num)
      sortedChangedItemData[#sortedChangedItemData + 1] = itemData
    else
      _SP.Logger.LogWarn("s_PlayerDetailData_BagData:OnItemChangeResponse: Item not exist in itemTable itemID: " .. changeInfo.item_id)
    end
  end
  self.OnBagItemChangedEvent:Broadcast(sortedChangedItemData, reason, EBagItemChangeOperation.Delta)
end

function s_PlayerDetailData_BagData:RegisterOnBagItemChanged(luaobject, callback, ...)
  return self.OnBagItemChangedEvent:Register(luaobject, callback, ...)
end

function s_PlayerDetailData_BagData:UnRegisterOnBagItemChanged(bindId)
  self.OnBagItemChangedEvent:UnRegister(bindId)
end

function s_PlayerDetailData_BagData:GetTimedItemGroupKey(itemData)
  if not itemData then
    return nil
  end
  return self:_MakeTimedItemGroupKey(itemData.item_id, itemData.expire_time)
end

function s_PlayerDetailData_BagData:GetTimedItemGroupID(itemData)
  if not self:_IsTimedItem(itemData) then
    return nil
  end
  local GroupKey = self:GetTimedItemGroupKey(itemData)
  if not GroupKey then
    return nil
  end
  local GroupID = self._TimedItemGroupIDByKey[GroupKey]
  if not GroupID then
    GroupID = self._NextTimedItemGroupID
    self._NextTimedItemGroupID = self._NextTimedItemGroupID + FirstTimedItemGroupID
    self._TimedItemGroupIDByKey[GroupKey] = GroupID
  end
  return GroupID
end

function s_PlayerDetailData_BagData:GetTimedItemGroup(itemID, expireTime)
  local ItemData = self:_GetRawTimedItemGroup(itemID, expireTime)
  if not self:_IsItemEffective(ItemData) then
    return nil
  end
  local RetData = {}
  _SP.CopyTable(ItemData, RetData)
  return RetData
end

function s_PlayerDetailData_BagData:IsTimedItem(itemData)
  return self:_IsTimedItem(itemData)
end

function s_PlayerDetailData_BagData:GetItemRemainingTime(itemData)
  return self:_GetItemRemainingTime(itemData)
end

function s_PlayerDetailData_BagData:UseTimedItem(itemData, count, params)
  if type(itemData) ~= "table" or type(itemData.item_id) ~= "number" or "number" ~= type(itemData.expire_time) then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseTimedItem invalid itemData")
    return false
  end
  if type(count) ~= "number" or count <= 0 or 0 ~= count % 1 then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseTimedItem invalid count=%s", tostring(count))
    return false
  end
  if nil ~= params and type(params) ~= "table" then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:UseTimedItem invalid params type=%s", type(params))
    return false
  end
  if not _SP.GameTimeClockSystem:IsServerTimeValid() then
    return false
  end
  local CurrentItemData = self:GetTimedItemGroup(itemData.item_id, itemData.expire_time)
  if not (CurrentItemData and self:_IsTimedItem(CurrentItemData)) or CurrentItemData.item_id ~= itemData.item_id or CurrentItemData.expire_time ~= itemData.expire_time or "number" ~= type(CurrentItemData.item_num) or count > CurrentItemData.item_num then
    return false
  end
  local ItemBody = {
    item_id = CurrentItemData.item_id,
    item_num = count,
    params = params,
    expire_time = CurrentItemData.expire_time
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_ITEM_USE_COUNT, ItemBody, true)
  return true
end

function s_PlayerDetailData_BagData:RegisterOnTimedItemStateChanged(luaObject, callback, ...)
  if not self.TimedItemStateChangedDelegate then
    return nil
  end
  return self.TimedItemStateChangedDelegate:Register(luaObject, callback, ...)
end

function s_PlayerDetailData_BagData:UnRegisterOnTimedItemStateChanged(registerID)
  if self.TimedItemStateChangedDelegate and registerID then
    self.TimedItemStateChangedDelegate:UnRegister(registerID)
  end
end

function s_PlayerDetailData_BagData:RegisterOnBagItemCDChanged(luaobject, callback, ...)
  return self.OnBagItemCDChangedEvent:Register(luaobject, callback, ...)
end

function s_PlayerDetailData_BagData:UnRegisterOnBagItemCDChanged(bindId)
  self.OnBagItemCDChangedEvent:UnRegister(bindId)
end

function s_PlayerDetailData_BagData:ItemProto2ItemData(netItemData)
  if nil == netItemData then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:ItemProto2ItemData netItemData is nil")
    return
  end
  local itemData = self:GetItemTableReader():GetItemInfoById(netItemData.item_id)
  if nil == itemData then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:ItemProto2ItemData itemData is nil")
    return nil
  end
  for k, v in pairs(netItemData) do
    itemData[k] = v
  end
  itemData.expire_time = tonumber(netItemData.expire_time) or 0
  self:IncludeCD(itemData)
  return itemData
end

function s_PlayerDetailData_BagData:_HandleTimedItemsExpired(serverTime)
  local TriggerExpireTime = self._NextTimedItemExpireTime
  if nil == TriggerExpireTime or serverTime < TriggerExpireTime then
    return
  end
  local ExpiredItemKeySet = self:_RebuildEffectiveIndexes(serverTime, TriggerExpireTime)
  if next(ExpiredItemKeySet) then
    self:_BroadcastTimedItemStateChanged(ExpiredItemKeySet, "Expired")
  end
end

function s_PlayerDetailData_BagData:OnCoreTick(DeltaTime)
  self._TimedItemTickElapsed = self._TimedItemTickElapsed + (DeltaTime or 0)
  if self._TimedItemTickElapsed < TimedItemTickInterval then
    return
  end
  self._TimedItemTickElapsed = 0
  local ServerTime = self:_GetValidServerTime()
  local bServerTimeValid = nil ~= ServerTime
  if bServerTimeValid ~= self.bLastServerTimeValid then
    local ChangedItemKeySet = self:_CollectTimedItemGroupKeySet(self._TimedItemGroupByKey)
    self:_RebuildEffectiveIndexes(ServerTime, nil, true)
    self:_RefreshNextTimedItemDayRefreshTime(ServerTime)
    self:_BroadcastTimedItemStateChanged(ChangedItemKeySet, bServerTimeValid and "TimeRecovered" or "TimeInvalid")
    return
  end
  if not bServerTimeValid then
    return
  end
  if nil == next(self._TimedItemGroupByKey) then
    self._NextTimedItemExpireTime = nil
    self._NextTimedItemDayRefreshTime = nil
    return
  end
  if nil ~= self._NextTimedItemExpireTime and ServerTime >= self._NextTimedItemExpireTime then
    self:_HandleTimedItemsExpired(ServerTime)
  end
  if nil == self._NextTimedItemDayRefreshTime then
    self:_RefreshNextTimedItemDayRefreshTime(ServerTime)
  elseif ServerTime >= self._NextTimedItemDayRefreshTime then
    self:_RefreshNextTimedItemDayRefreshTime(ServerTime)
    local ChangedItemKeySet = self:_CollectTimedItemGroupKeySet(self._TimedItemGroupByKey)
    if next(ChangedItemKeySet) then
      self:_BroadcastTimedItemStateChanged(ChangedItemKeySet, "DayChanged")
    end
  end
end

function s_PlayerDetailData_BagData:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self.itemListResponseEventID)
  _SP.NetWork:UnRegisterNetHandler(self.itemUseResponseEventID)
  _SP.NetWork:UnRegisterNetHandler(self.itemChangeResponseEventID)
  _SP.NetWork:UnRegisterNetHandler(self.itemCDChangeResponseEventID)
  _SP.NetWork:UnRegisterNetHandler(self.itemBagFullResponseEventID)
  for money_type, bind_id in pairs(self._money_delegate_bind_id_map or {}) do
    local money_delegate = _SP.NetWork:GetMoneyDelegate(money_type)
    if nil ~= money_delegate then
      money_delegate:UnRegister(bind_id)
    end
  end
  self._money_delegate_bind_id_map = nil
  self._money_item_id_map = nil
  if nil ~= self.MotiveItemDataAddBindID and self.MotiveItemDataAddBindID > 0 then
    self.ParentSubModule:UnRegisterMotiveItemDataAddDelegate(self.MotiveItemDataAddBindID)
  end
  if nil ~= self.MotiveItemDataRemoveBindID and self.MotiveItemDataRemoveBindID > 0 then
    self.ParentSubModule:UnRegisterMotiveItemDataRemoveDelegate(self.MotiveItemDataRemoveBindID)
  end
  if nil ~= self.EquipmentItemDataAddBindID and self.EquipmentItemDataAddBindID > 0 then
    self.ParentSubModule:UnRegisterEquipmentItemDataAddDelegate(self.EquipmentItemDataAddBindID)
  end
  if nil ~= self.EquipmentItemDataRemoveBindID and self.EquipmentItemDataRemoveBindID > 0 then
    self.ParentSubModule:UnRegisterEquipmentItemDataRemoveDelegate(self.EquipmentItemDataRemoveBindID)
  end
  self.MotiveItemDataAddBindID = nil
  self.MotiveItemDataRemoveBindID = nil
  self.EquipmentItemDataAddBindID = nil
  self.EquipmentItemDataRemoveBindID = nil
  if self.TimedItemStateChangedDelegate then
    self.TimedItemStateChangedDelegate:RemoveAll()
  end
  self._EffectiveCountByItemID = nil
  self._TimedItemGroupByKey = nil
  self._TimedItemTypeByItemID = nil
  self._TimedItemGroupIDByKey = nil
  self._NextTimedItemGroupID = nil
  self._NextTimedItemExpireTime = nil
  self._NextTimedItemDayRefreshTime = nil
  self.TimedItemStateChangedDelegate = nil
end

function s_PlayerDetailData_BagData:GetItemDataByID(itemID, bindID)
  if self:_IsTimedItem({item_id = itemID}) then
    local ItemData
    local ServerTime = self:_GetValidServerTime()
    for _, CandidateItemData in pairs(self._TimedItemGroupByKey) do
      if CandidateItemData.item_id == itemID and self:_IsItemEffective(CandidateItemData, ServerTime) and (not ItemData or CandidateItemData.expire_time < ItemData.expire_time) then
        ItemData = CandidateItemData
      end
    end
    if not ItemData then
      _SP.Logger.LogError("s_PlayerDetailData_BagData:GetItemDataByID: ItemData not found for itemID: %s", tostring(itemID))
      return nil
    end
    local RetData = {}
    _SP.CopyTable(ItemData, RetData)
    return RetData
  end
  bindID = bindID or itemID
  local ItemContainer = self:_getItemContainerByItemID(itemID)
  if not ItemContainer then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:GetItemDataByID: ItemContainer not found for itemID: %s", tostring(itemID))
    return nil
  end
  local ItemData = ItemContainer:GetItemDataByID(bindID)
  if not ItemData then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:GetItemDataByID: ItemData not found for itemID: %s, bindID: %s", tostring(itemID), tostring(bindID))
    return nil
  end
  local RetData = {}
  _SP.CopyTable(ItemData, RetData)
  return RetData
end

function s_PlayerDetailData_BagData:_getItemContainerByItemID(ItemID)
  local ItemData = self:GetItemTableReader():GetReadonlyItemInfoById(ItemID)
  local ItemContainer = self._itemContainerMap[ItemData.ItemType]
  return ItemContainer
end

function s_PlayerDetailData_BagData:GetItemDataByBindID(ItemType, BindID)
  local ItemList = self:GetItemListByType(ItemType)
  local RetData = {}
  if not ItemList then
    _SP.Logger.Log("s_PlayerDetailData_BagData:GetItemDataByBindID: ItemList not found for ItemType: %s", tostring(ItemType))
    return RetData
  end
  if not ItemList[BindID] then
    _SP.Logger.Logr("s_PlayerDetailData_BagData:GetItemDataByBindID: ItemData not found for ItemType: %s, BindID: %s", tostring(ItemType), tostring(BindID))
    return RetData
  end
  local ItemData = ItemList[BindID]
  _SP.CopyTable(ItemData, RetData)
  return RetData
end

function s_PlayerDetailData_BagData:GetItemNumByID(itemID, bindID)
  if self:_IsTimedItem({item_id = itemID}) then
    return self._EffectiveCountByItemID[itemID] or 0
  end
  bindID = bindID or itemID
  local const = 0
  local itemData = self:GetItemTableReader():GetReadonlyItemInfoById(itemID)
  if not itemData then
    return 0
  end
  if itemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddCoin then
    local moneyType = self:GetItemTableReader():GetMoneyTypeByItemID(itemID)
    const = _SP.NetWork:GetMoneyAmount(moneyType) or 0
  elseif itemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddEquipment then
    const = 1
  elseif itemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.PlayerData then
    local StaminaExchangeModule = self:GetOtherSubModule("StaminaExchange")
    if StaminaExchangeModule then
      local StaminaType = StaminaExchangeModule:GetStaminaTypeByItemID(itemID, true)
      const = math.floor(StaminaExchangeModule:GetStaminaCurrentCount(StaminaType))
    end
  else
    local ItemContainer = self:_getItemContainerByItemID(itemID)
    if not ItemContainer then
      _SP.Logger.LogError("s_PlayerDetailData_BagData:GetItemNumByID: ItemContainer not found for itemID: %s", tostring(itemID))
      return 0
    end
    const = ItemContainer:CountByID(itemID) or 0
  end
  return const
end

function s_PlayerDetailData_BagData:_toUseItemReqBody(itemData, characterID)
  local Params
  if nil ~= characterID then
    Params = {characterID}
  end
  local itemnum = math.floor(itemData.item_num)
  local retBody = {
    item_id = itemData.item_id,
    item_num = itemnum,
    params = Params
  }
  return retBody
end

function s_PlayerDetailData_BagData:GM_GetItemCountString(item_id, need_count)
  local item_data = self:GetItemTableReader():GetReadonlyItemInfoById(item_id)
  local item_name
  if nil ~= item_data then
    item_name = _SP.MultiLanguageManager:GetLanguageTransData(item_data.Name)
  end
  if _SP.SPUtil.IsNullOrEmpty(item_name) then
    item_name = "Unknown"
  end
  if type(need_count) == "number" and need_count > 0 then
    return string.format("%s(%d): %q/%q", item_name, item_id, self:GetItemNumByID(item_id), need_count)
  else
    return string.format("%s(%d): %q", item_name, item_id, self:GetItemNumByID(item_id))
  end
end

function s_PlayerDetailData_BagData:InitFilterData()
  self.FilterSortTable = {}
  self.FilterRulelist = {}
  self.SubFilterRulelist = {}
  local itemData = self:GetItemTableReader():GetItemFilterTable()
  self:InitFilterRuleTableData()
  for k, v in pairs(itemData) do
    self:InitSortData(v)
    self:InitFilterRule(v)
  end
end

function s_PlayerDetailData_BagData:InitSortData(Data)
  local sortRule = Data.SortRule or {}
  self.FilterSortTable[Data.ID] = {
    RuleID = sortRule[1] or 1,
    SortOrder = ESortType.Descending
  }
end

function s_PlayerDetailData_BagData:InitFilterRule(Data)
  if not self.FilterRulelist[Data.ID] then
    self.FilterRulelist[Data.ID] = {}
    self.SubFilterRulelist[Data.ID] = nil
  end
  self:InitEquipFilterContext()
  self:InitMainEquipFilterContext()
end

function s_PlayerDetailData_BagData:InitMainEquipFilterContext()
  self.MainEquipFilterContext = {}
end

function s_PlayerDetailData_BagData:InitEquipFilterContext()
  self.EquipFilterContext = {
    is_lock = nil,
    is_max_level = nil,
    has_owner = nil,
    suit_id_list = nil,
    rare_list = nil,
    main_attribute_list = nil,
    sub_attribute_list = nil,
    sub_attribute_exclude = nil,
    sub_attribute_include_count = 0
  }
end

function s_PlayerDetailData_BagData:ResetFilterData()
  local equipFilterTable = self:GetItemTableReader():GetEquipFilterTable()
  for _, v in pairs(equipFilterTable) do
    local config = self.filterConfig[v.EquipFilterType]
    if config then
      if v.Default then
        local default = self:GetItemTableReader():GetEquipSubFilterTableData(v.Default)
        self.EquipFilterContext[config.field] = default and default.Default and 1 == default.Default or false
      else
        self.EquipFilterContext[config.field] = {}
      end
    end
  end
end

function s_PlayerDetailData_BagData:InitFilterRuleTableData()
  self.ItemRuleMap = {}
  local ItemRuleMap = self:GetItemTableReader():GetAllItemRuleData()
  for _, v in pairs(ItemRuleMap) do
    if self.ItemRuleMap[v.FilterID] == nil then
      self.ItemRuleMap[v.FilterID] = {}
    end
    if nil == self.ItemRuleMap[v.FilterID][v.ID] then
      self.ItemRuleMap[v.FilterID][v.ID] = {}
    end
    self.ItemRuleMap[v.FilterID][v.ID] = v
  end
end

function s_PlayerDetailData_BagData:GetFilterData(Filter)
  local Data = self.FilterSortTable[Filter]
  if _SP.SPUtil.CountTableNum(Data) > 0 then
    return Data.RuleID, Data.SortOrder
  else
    return 1, ESortType.Descending
  end
end

function s_PlayerDetailData_BagData:UpdateFilterSortRule(FilterID, Rule)
  self.FilterSortTable[FilterID].RuleID = Rule
end

function s_PlayerDetailData_BagData:UpdateFilterSortOrderType(FilterID, SortOrder)
  self.FilterSortTable[FilterID].SortOrder = SortOrder
end

function s_PlayerDetailData_BagData:SetFilterRule(FilterType, FilterTable, SubFilterType)
  if nil ~= SubFilterType and 0 ~= SubFilterType then
    self.SubFilterRulelist[FilterType] = SubFilterType
  end
  self.FilterRulelist[FilterType] = FilterTable
end

function s_PlayerDetailData_BagData:GetFilterRule(FilterType)
  return self.FilterRulelist[FilterType] or nil
end

function s_PlayerDetailData_BagData:GetEquipFilterContext()
  return self.EquipFilterContext or {}
end

function s_PlayerDetailData_BagData:SetEquipFilterContext(context)
  self.EquipFilterContext = context
end

function s_PlayerDetailData_BagData:GetMainEquipFilterContext()
  return self.MainEquipFilterContext or {}
end

function s_PlayerDetailData_BagData:SetMainEquipFilterContext(context)
  self.MainEquipFilterContext = context
end

function s_PlayerDetailData_BagData:MakeEquipContext(FilterTypeList)
  for ID, Data in pairs(FilterTypeList) do
    local FilterData = self:GetItemTableReader():GetEquipFilterTableData(ID)
    if nil ~= FilterData then
      self:MakeSubFilterData(Data, FilterData.EquipFilterType)
    end
  end
end

function s_PlayerDetailData_BagData:MakeSubFilterData(DataList, Type)
  local valueTable = {}
  for _, Value in ipairs(DataList) do
    local data = self:GetItemTableReader():GetEquipSubFilterTableData(Value)
    if nil ~= data then
      table.insert(valueTable, data.SubFilterValue)
    end
  end
  local config = self.filterConfig[Type]
  if config then
    if config.raw then
      self.EquipFilterContext[config.field] = valueTable
    else
      self.EquipFilterContext[config.field] = self:ConvertToNumbers(valueTable, config.single)
    end
  end
end

function s_PlayerDetailData_BagData:ConvertToNumbers(valueTable, single)
  if single then
    if #valueTable > 0 and valueTable[1] and 1 == tonumber(valueTable[1]) then
      return true
    end
    return false
  end
  local NumberTable = {}
  for _, Data in pairs(valueTable) do
    table.insert(NumberTable, tonumber(Data))
  end
  return NumberTable
end

function s_PlayerDetailData_BagData:ClearFilterRule(FilterType)
  self.FilterRulelist[FilterType] = {}
  if self.SubFilterRulelist[FilterType] ~= nil then
    self.SubFilterRulelist[FilterType] = nil
  end
end

function s_PlayerDetailData_BagData:GetSubFilterRule(FilterType)
  return self.SubFilterRulelist[FilterType] or nil
end

function s_PlayerDetailData_BagData:SortList(ItemList, Filter)
  local sorter = self:MakeItemDataSorter(Filter)
  table.sort(ItemList, sorter)
end

function s_PlayerDetailData_BagData:Sort_Default(a, b, SortOrder)
  local RareA = a.Rare or 0
  local RareB = b.Rare or 0
  local PriorityA = a.Priority or 0
  local PriorityB = b.Priority or 0
  local ItemIDA = a.item_id or 0
  local ItemIDB = b.item_id or 0
  if PriorityA == PriorityB then
    if RareA == RareB then
      if SortOrder == ESortType.Descending then
        return ItemIDA < ItemIDB
      else
        return ItemIDA > ItemIDB
      end
    elseif SortOrder == ESortType.Descending then
      return RareA > RareB
    else
      return RareA < RareB
    end
  elseif SortOrder == ESortType.Descending then
    return PriorityA < PriorityB
  else
    return PriorityA > PriorityB
  end
end

function s_PlayerDetailData_BagData:mapPriority(p)
  if 0 == p then
    return 0
  elseif 1 == p then
    return math.huge
  else
    return p
  end
end

function s_PlayerDetailData_BagData:MakeItemDataSorter(Filter)
  local FilterType = self:GetItemTableReader():GetItemFilterDataById(Filter)
  local RuleID, SortOrder = self:GetFilterData(Filter)
  local RuleType = self:GetItemTableReader():GetItemFilterSortRuleDataById(RuleID)
  if nil ~= FilterType then
    if FilterType.FilterType == EFilterType.Equip or FilterType.FilterType == EFilterType.MainEquip then
      return self:MakeEquipItemDataSorter(RuleType, SortOrder)
    else
      return self:MakeItemSorter(RuleType, SortOrder)
    end
  end
end

function s_PlayerDetailData_BagData:GetEquipItemDataSorterContext(Filter)
  local RuleID, SortOrder = self:GetFilterData(Filter)
  local RuleType = self:GetItemTableReader():GetItemFilterSortRuleDataById(RuleID)
  local SortType = _SP.DataManager.DataEnumTypeConfig.ItemFilterSortType
  local EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.Rare
  if RuleType == SortType.Rare then
    EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.Rare
  elseif RuleType == SortType.Level then
    EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.Level
  elseif RuleType == SortType.GainTimestamp then
    EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.GainTimestamp
  end
  local EquipContext = {}
  EquipContext.sort_type = EquipEntry_Type
  EquipContext.sort_order = SortOrder
  EquipContext.character_inst_id = nil
  return EquipContext
end

function s_PlayerDetailData_BagData:GetEquipItemDataSorterContexByRule(RuleType, SortOrder)
  local SortType = _SP.DataManager.DataEnumTypeConfig.ItemFilterSortType
  local EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.Rare
  if RuleType == SortType.Rare then
    EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.Rare
  elseif RuleType == SortType.Level then
    EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.Level
  elseif RuleType == SortType.GainTimestamp then
    EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.GainTimestamp
  else
    EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.Default
  end
  local EquipContext = {}
  EquipContext.sort_type = EquipEntry_Type
  EquipContext.sort_order = SortOrder
  EquipContext.character_inst_id = nil
  return EquipContext
end

function s_PlayerDetailData_BagData:MakeEquipItemDataSorter(entry_type, SortOrder)
  local SortType = _SP.DataManager.DataEnumTypeConfig.ItemFilterSortType
  local EquipEntry_Type = 0
  if entry_type == SortType.Rare then
    EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.Rare
  elseif entry_type == SortType.Level then
    EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.Level
  elseif entry_type == SortType.GainTimestamp then
    EquipEntry_Type = _SP.DataManager.DataEnumTypeConfig.EquipmentSortType.GainTimestamp
  end
  local EquipContext = {}
  EquipContext.sort_type = EquipEntry_Type
  EquipContext.sort_order = SortOrder
  EquipContext.character_inst_id = {}
  self.ParentSubModule:SetEquipmentSorterContext(EquipContext)
  return self.ParentSubModule:GetEquipmentSorterFunction()
end

function s_PlayerDetailData_BagData:MakeItemSorter(entry_type, Order)
  local SortOrder = _SP.DataManager.DataEnumTypeConfig.BagItemSortOrder
  return function(left, right)
    local field_left = self:_GetFieldBySortType_Item(left, entry_type)
    local field_right = self:_GetFieldBySortType_Item(right, entry_type)
    if field_left ~= field_right then
      if nil == field_left or nil == field_right then
        if SortOrder.Ascending == Order then
          return nil == field_left
        else
          return nil == field_right
        end
      elseif entry_type == _SP.DataManager.DataEnumTypeConfig.ItemFilterSortType.Priority then
        if SortOrder.Ascending == Order then
          return field_left > field_right
        else
          return field_left < field_right
        end
      elseif SortOrder.Ascending == Order then
        return field_left < field_right
      else
        return field_left > field_right
      end
    else
      return self:Sort_Default(left, right, Order)
    end
  end
end

function s_PlayerDetailData_BagData:_GetFieldBySortType_Item(Item_data, sort_type)
  local SortType = _SP.DataManager.DataEnumTypeConfig.ItemFilterSortType
  if SortType.Rare == sort_type then
    return Item_data.Rare
  elseif SortType.Level == sort_type then
    return Item_data.Level
  elseif SortType.Priority == sort_type then
    return Item_data.Priority
  end
end

function s_PlayerDetailData_BagData:OnItemCDChangeResponse(msgInfo)
  local changeData = msgInfo.cd
  local cdData = self.CDlist[changeData.type]
  if nil ~= cdData and _SP.SPUtil.CountTableNum(cdData) > 0 then
    cdData.cd_time = changeData.cd_time
  else
    local cdData = {}
    cdData.type = changeData.type
    cdData.cd_time = changeData.cd_time
    self.CDlist[cdData.type] = cdData
  end
  self:UpdateAllItemCDs()
end

function s_PlayerDetailData_BagData:UpdateAllItemCDs()
  local itenList = self:GetAllItemList()
  local changedItem = {}
  for ID, Value in pairs(itenList) do
    if Value.CDData and Value.CDData.CDType > 0 then
      local changed = self:UpdateItemCD(Value)
      if changed then
        changedItem[#changedItem + 1] = Value
      end
    end
  end
end

function s_PlayerDetailData_BagData:UpdateItemCD(ItemData)
  local cd_Time = 0
  local bChanged = false
  for index, value in pairs(self.CDlist) do
    if ItemData.CDData.CDType == value.type then
      ItemData.CDData.CDTime = value.cd_time
      bChanged = true
      break
    end
  end
  return bChanged
end

function s_PlayerDetailData_BagData:GetReviveItemList()
  local retTable = {}
  local itenList = self:GetAllItemList()
  for ID, Value in pairs(itenList) do
    if Value.Revive > 0 then
      retTable[#retTable + 1] = Value
    end
  end
  if #retTable > 0 then
    self:SortReviveItem(retTable)
    return retTable
  else
    return nil
  end
end

function s_PlayerDetailData_BagData:SortReviveItem(retTable)
  table.sort(retTable, function(a, b)
    return a.Rare < b.Rare
  end)
end

function s_PlayerDetailData_BagData:GetBagMaxCell(type)
  local MaxCell = self:GetItemTableReader():GetBagMaxCell(type)
  if 0 == MaxCell then
    return nil
  end
  return MaxCell
end

function s_PlayerDetailData_BagData:GetMotiveBagRemainSlot()
  local maxCell = self:GetItemTableReader():GetBagMaxCell(_SP.DataManager.DataEnumTypeConfig.FilterType.Motivation)
  if not maxCell or 0 == maxCell then
    _SP.Logger.LogWarn("[BagData] GetMotiveBagRemainSlot: maxCell is 0 or nil")
    return 0
  end
  return maxCell - self.ParentSubModule:GetMotiveCount()
end

function s_PlayerDetailData_BagData:_CalcEquipUsedSlots()
  local mainUsed, normalUsed = 0, 0
  local equipList = self.ParentSubModule:GetEquipmentDataList({})
  for _, equipData in pairs(equipList) do
    if equipData.IsMainEquipment then
      mainUsed = mainUsed + 1
    else
      normalUsed = normalUsed + 1
    end
  end
  return mainUsed, normalUsed
end

function s_PlayerDetailData_BagData:_CalcNormalBagUsedSlots()
  local used = {}
  local reader = self:GetItemTableReader()
  local serverTime = self:_GetValidServerTime()
  local containers = {
    self._itemContainerList[EContainerType.Common],
    self._itemContainerList[EContainerType.Motive]
  }
  for _, container in ipairs(containers) do
    if container then
      for _, itemData in pairs(container:GetItemList()) do
        if self:_IsItemEffective(itemData, serverTime) then
          local filterType = reader:GetItemBagFilterInfo(itemData.item_id)
          if filterType > 0 then
            used[filterType] = (used[filterType] or 0) + 1
          end
        end
      end
    end
  end
  for _, itemData in pairs(self._TimedItemGroupByKey or {}) do
    if self:_IsItemEffective(itemData, serverTime) then
      local filterType = reader:GetItemBagFilterInfo(itemData.item_id)
      if filterType > 0 then
        used[filterType] = (used[filterType] or 0) + 1
      end
    end
  end
  return used
end

function s_PlayerDetailData_BagData:CheckBagFull(itemNumTable, trackSource)
  if not itemNumTable then
    return false
  end
  local FilterType = _SP.DataManager.DataEnumTypeConfig.FilterType
  local reader = self:GetItemTableReader()
  local equipNeed = {}
  local normalNeed = {}
  local bNeedEquip = false
  local bNeedNormal = false
  for itemID, count in pairs(itemNumTable) do
    local addNum = math.floor(count or 0)
    local ID = tonumber(itemID)
    if addNum > 0 then
      if self:IsEquipment(ID) then
        local pool = self.ParentSubModule:IsMainEquipment(ID) and FilterType.MainEquip or FilterType.Equip
        equipNeed[pool] = (equipNeed[pool] or 0) + addNum
        bNeedEquip = true
      else
        local filterType = reader:GetItemBagFilterInfo(ID)
        if filterType > 0 then
          normalNeed[filterType] = normalNeed[filterType] or {}
          local list = normalNeed[filterType]
          list[#list + 1] = {itemID = ID, addNum = addNum}
          bNeedNormal = true
        else
          _SP.Logger.LogWarn("[BagData] CheckBagFull: itemID=%s \230\151\160\230\179\149\229\174\154\228\189\141\232\131\140\229\140\133\230\177\160, \232\183\179\232\191\135", tostring(itemID))
        end
      end
    end
  end
  local bIsFull = false
  local firstHit
  if bNeedEquip then
    local mainEquipUsed, equipUsed = self:_CalcEquipUsedSlots()
    for pool, need in pairs(equipNeed) do
      local used = pool == FilterType.MainEquip and mainEquipUsed or equipUsed
      local maxCell = self:GetBagMaxCell(pool) or 0
      if maxCell < used + need then
        bIsFull = true
        firstHit = firstHit or {
          intercept_type = "1",
          tab_id = pool,
          resource_change_info = "1",
          item_id = 0
        }
      end
    end
  end
  if bNeedNormal then
    local normalUsed = self:_CalcNormalBagUsedSlots()
    for filterType, list in pairs(normalNeed) do
      local usedSlot = normalUsed[filterType] or 0
      local maxCell = self:GetBagMaxCell(filterType) or 0
      for _, info in ipairs(list) do
        local itemID = info.itemID
        local itemRow = reader:GetItemTableDataByID(itemID)
        local holdLimit = itemRow and itemRow.HoldLimit or 0
        local limitDiscard = itemRow and itemRow.LimitDiscard or 0
        local current = self:GetItemNumByID(itemID)
        if current > 0 then
          if holdLimit > 0 and holdLimit <= current and 0 == limitDiscard then
            bIsFull = true
            if not firstHit then
              firstHit = {
                intercept_type = "2",
                tab_id = filterType,
                item_id = itemID
              }
            end
          end
        elseif usedSlot >= maxCell then
          bIsFull = true
          if not firstHit then
            firstHit = {
              intercept_type = "1",
              tab_id = filterType,
              resource_change_info = "1",
              item_id = 0
            }
          end
        else
          usedSlot = usedSlot + 1
        end
      end
    end
  end
  if bIsFull and trackSource and firstHit then
    self:TrackDataReport_Bag_BagLimitIntercept(firstHit)
  end
  return bIsFull
end

function s_PlayerDetailData_BagData:TrackDataReport_Bag_BagLimitIntercept(Params)
  Params = Params or {}
  if not Params.intercept_type then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Bag")
  event_data.intercept_type = tostring(Params.intercept_type)
  event_data.tab_id = math.floor(tonumber(Params.tab_id) or 0)
  event_data.item_id = tonumber(Params.item_id) or 0
  event_data.resource_change_info = Params.resource_change_info or "1"
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Bag_Limit_Intercept, event_data)
end

function s_PlayerDetailData_BagData:OnItemBagFullResponse(msg)
  if not msg then
    return
  end
  if not msg.result then
    return
  end
  if 0 == msg.result then
    _SP.Logger.Log("s_PlayerDetailData_BagData:OnItemBagFullResponse:  Result=0")
    return
  end
  _SP.Logger.Log("s_PlayerDetailData_BagData:OnItemBagFullResponse: ItemID=%q, Result=%q", msg.item_id, msg.result)
  local ret = msg.result
  local message = ""
  local result = tonumber(msg.result)
  local itemID = tonumber(msg.item_id or 0)
  local bagType = tonumber(msg.bag_type or 0)
  if ret == ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_ITEM_HOLD_MAX then
    if itemID > 0 then
      local itemData = self:GetItemTableReader():GetReadonlyItemInfoById(itemID)
      if not itemData then
        return
      end
      local ItemName = _SP.MultiLanguageManager:GetLanguageTransData(itemData.Name)
      local error = _SP.MultiLanguageManager:GetLanguageTransData(self.ModuleConfig.ErrorMsg_ItemFull)
      message = _SP.LocalizeUtil.FormatText(error, ItemName)
    else
      message = _SP.MultiLanguageManager:GetLanguageTransData(result)
    end
  elseif ret == ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_ITEM_ADD_FAIL_TO_MAIL then
    message = _SP.MultiLanguageManager:GetLanguageTransData(self.ModuleConfig.ErrorMsg_FullToMail)
  elseif ret == ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_PACKAGE_FULL then
    local error = ""
    local ItemName = ""
    if bagType > 0 then
      local bagID = self:GetItemTableReader():GetItemBagDescByBagType(bagType)
      ItemName = _SP.MultiLanguageManager:GetLanguageTransData(bagID)
      error = _SP.MultiLanguageManager:GetLanguageTransData(self.ModuleConfig.ErrorMsg_BagFull)
    elseif itemID > 0 then
      local bagID = self:GetItemTableReader():GetItemBagDesc(itemID)
      ItemName = _SP.MultiLanguageManager:GetLanguageTransData(bagID)
      error = _SP.MultiLanguageManager:GetLanguageTransData(self.ModuleConfig.ErrorMsg_BagFull)
    end
    if "" ~= error and "" ~= ItemName then
      message = _SP.LocalizeUtil.FormatText(error, ItemName)
    end
  end
  if "" == message then
    return
  end
  if self:GetOtherSubModule("Popup") then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
  end
end

function s_PlayerDetailData_BagData:GetMoneyCount(ConstType, ConstID)
  local const = 0
  if ConstType == _SP.DataManager.DataEnumTypeConfig.CostType.Item then
    const = self:GetItemNumByID(ConstID)
    if not const then
      const = 0
    end
  elseif ConstType == _SP.DataManager.DataEnumTypeConfig.CostType.Currency then
    const = _SP.NetWork:GetMoneyAmount(ConstID) or 0
    const = const or 0
  end
  return const
end

function s_PlayerDetailData_BagData:GetMoneyCountByType(MoneyType)
  local itemID = self:GetItemTableReader():GetMoneyItemID(MoneyType)
  if 0 == itemID then
    return 0
  end
  return self:GetItemNumByID(itemID)
end

function s_PlayerDetailData_BagData:SortItemList(filterType, Slot)
  self.itemShowList = {}
  local ItemList = {}
  ItemList = self:GetAllItemListByFilterType(filterType, Slot)
  self.itemShowList = self:CheckFilter(ItemList, filterType)
  local num = _SP.SPUtil.CountTableNum(self.itemShowList)
  if num > 0 then
    local BagFilterType = self:GetItemTableReader():GetBagFilterTypeByID(filterType)
    if BagFilterType == EFilterType.Equip or BagFilterType == EFilterType.MainEquip then
      local context = self:GetEquipItemDataSorterContext(filterType)
      self.ParentSubModule:SortEquipmentData(context, self.itemShowList)
    elseif BagFilterType == EFilterType.Motivation then
      local rule_id, sort_order = self:GetFilterData(filterType)
      local sort_type = self:GetItemTableReader():GetItemFilterSortRuleDataById(rule_id)
      self.ParentSubModule:SetBagMotiveSortInfo(sort_type, sort_order)
      table.sort(self.itemShowList, self.ParentSubModule:MakeBagMotiveDataSorter())
    else
      self:SortList(self.itemShowList, filterType)
    end
  end
  return self.itemShowList
end

function s_PlayerDetailData_BagData:GetAllItemListByFilterType(BagFilter, param)
  local ItemList = {}
  local FilterConfig = self:GetItemTableReader():GetItemFilterDataById(BagFilter)
  if not FilterConfig then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:SortItemList FilterConfig not find. self.filterType: %s", tostring(self.filterType))
    return ItemList
  end
  local ShowTypeList = FilterConfig.ShowTypeList
  local BagFilter = EContainerType.Common
  if FilterConfig.FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation then
    BagFilter = EContainerType.Motive
  elseif FilterConfig.FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Equip or FilterConfig.FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.MainEquip then
    BagFilter = EContainerType.Equipment
  end
  ItemList = self:GetAllFilterItemListByTypes(BagFilter, ShowTypeList, FilterConfig.FilterType, param)
  return ItemList
end

function s_PlayerDetailData_BagData:CheckFilter(ItemList, filterType)
  if not filterType or not ItemList then
    return ItemList
  end
  local OutData = {}
  local BagFilterType = self:GetItemTableReader():GetBagFilterTypeByID(filterType)
  if BagFilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.ConsumMaterial then
    OutData = self:CheckConsumMaterialFilter(ItemList, filterType)
  elseif BagFilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation then
    OutData = self:CheckMotivationFilter(ItemList, filterType)
  elseif BagFilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Equip then
    OutData = self:CheckEquipFilter(ItemList, filterType)
  else
    OutData = ItemList
  end
  return OutData
end

function s_PlayerDetailData_BagData:CheckConsumMaterialFilter(ItemList, filterType)
  local data = {}
  local FilterTypeList = self:GetFilterRule(filterType)
  if _SP.SPUtil.CountTableNum(FilterTypeList) <= 0 then
    for _, Data in pairs(ItemList) do
      data[#data + 1] = Data
    end
    return data
  end
  for _, Data in pairs(ItemList) do
    local Type = self:GetItemTableReader():GetItemEffectType(Data.item_id)
    if _SP.SPUtil.CountTableNum(FilterTypeList) > 0 then
      for ID, Value in pairs(FilterTypeList) do
        local RuleData = self:GetItemTableReader():GetItemFilterRuleDataById(Value)
        if Type == RuleData.FilterTypeValue then
          data[#data + 1] = Data
        end
      end
    end
  end
  return data
end

function s_PlayerDetailData_BagData:CheckMotivationFilter(ItemList, filterType)
  local FilterTypeList = self:GetFilterRule(filterType)
  if _SP.SPUtil.CountTableNum(FilterTypeList) <= 0 then
    return ItemList
  end
  local identity_type_map = self.ParentSubModule:BorrowTempTable()
  for _, identity_type in ipairs(FilterTypeList) do
    identity_type_map[identity_type] = true
  end
  self.ParentSubModule:SetBagMotiveFilterMap(identity_type_map)
  self.ParentSubModule:ReturnTempTable(identity_type_map)
  local result = {}
  local filter = self.ParentSubModule:MakeBagMotiveDataFilter()
  for _, motive_data in pairs(ItemList) do
    if nil == filter or filter(motive_data) then
      result[#result + 1] = motive_data
    end
  end
  return result
end

function s_PlayerDetailData_BagData:CheckEquipFilter(ItemList, filterType)
  local copy = {}
  local equipContext = self:GetEquipFilterContext()
  local SubFilterType = self:GetSubFilterRule(filterType)
  if not self:GetEquipmentSystem() then
    return ItemList
  end
  self.ParentSubModule:FilterEquipmentData(equipContext, ItemList, copy)
  if _SP.SPUtil.CountTableNum(copy) <= 0 then
    return ItemList
  end
  if nil == SubFilterType or SubFilterType <= 0 then
    return copy
  end
  local data = {}
  for _, Data in pairs(copy) do
    if Data.Slot == SubFilterType then
      data[#data + 1] = Data
    end
  end
  return data
end

function s_PlayerDetailData_BagData:CheckEquipMainFilter(ItemList, filterType)
  local copy = {}
  local equipContext = self:GetMainEquipFilterContext()
  if not self:GetEquipmentSystem() then
    return ItemList
  end
  self.ParentSubModule:FilterEquipmentData(equipContext, ItemList, copy)
  if _SP.SPUtil.CountTableNum(copy) <= 0 then
    return ItemList
  end
  return copy
end

function s_PlayerDetailData_BagData:GetItemListByShowType(showTypeList)
  local data = {}
  local ShowTypeSet = {}
  for _, ShowType in pairs(showTypeList) do
    ShowTypeSet[ShowType] = true
  end
  for _, ItemContainer in pairs(self._itemContainerList) do
    local itemList = ItemContainer:GetitemFilterMap()
    for _, showType in pairs(showTypeList) do
      if itemList[showType] then
        for bindID, _ in pairs(itemList[showType]) do
          data[#data + 1] = ItemContainer:GetItemDataByID(bindID)
        end
      end
    end
  end
  self:_AppendTimedItemGroups(data, nil, ShowTypeSet)
  return _SP.DeepCopyTable(self:_FilterEffectiveItemList(data), {})
end

function s_PlayerDetailData_BagData:GM_GetItemDataByID(itemID)
  local ItemContainer = self:_getItemContainerByItemID(itemID)
  if not ItemContainer then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:GetItemDataByID: ItemContainer not found for itemID: %s", tostring(itemID))
    return nil
  end
  local ItemData = ItemContainer:GM_GetItemDataByID(itemID)
  if not ItemData then
    _SP.Logger.LogError("s_PlayerDetailData_BagData:GetItemDataByID: ItemData not found for itemID: %s", tostring(itemID))
    return nil
  end
  local RetData = {}
  _SP.CopyTable(ItemData, RetData)
  return RetData
end

return s_PlayerDetailData_BagData

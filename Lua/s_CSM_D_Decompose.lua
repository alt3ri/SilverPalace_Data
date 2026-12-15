local s_CSM_D_Decompose = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_D_Decompose:OnConstruct()
  self.NetHandlerDecomposeMotive = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DECOMPOSE_MOTIVE.cmd, self, self._OnRecvDecomposeMotive)
  self.NetHandlerDecomposeItem = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_DECOMPOSE_ITEM.cmd, self, self._OnRecvDecomposeItem)
  self.NetHandlerDecomposeEquip = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_EQUIPMENT_DECOMPOSE_RSP.cmd, self, self._OnRecvDecomposeEquip)
  self.OnDecomposeResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.CanDecomposeItemIDs = {}
  self.ItemDecomposeResultsCfg = {}
  self.MaxDecomposeCount = 0
  self.MaxDecomposeMotiveRare = 0
  self.MotiveDecomposeResultsCfg = {}
  self.EquipDecomposeExpItemIDs = {}
  self.EquipDecomposeExpItemID2Values = {}
  self.EquipDecomposeCurrencyID = 0
end

function s_CSM_D_Decompose:OnInitialize()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:OnInitialize PlayerDetailDataModule is nil")
  end
  self.BagDataSystem = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not self.BagDataSystem then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:OnInitialize BagDataSystem is nil")
    return
  end
  self:InitDecomposeConfigs()
end

function s_CSM_D_Decompose:OnUnInitialize()
  if self.NetHandlerDecomposeMotive then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerDecomposeMotive)
    self.NetHandlerDecomposeMotive = nil
  end
  if self.NetHandlerDecomposeItem then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerDecomposeItem)
    self.NetHandlerDecomposeItem = nil
  end
  if self.NetHandlerDecomposeEquip then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandlerDecomposeEquip)
    self.NetHandlerDecomposeEquip = nil
  end
  if self.OnDecomposeResultDelegate then
    self.OnDecomposeResultDelegate:RemoveAll()
    self.OnDecomposeResultDelegate = nil
  end
end

function s_CSM_D_Decompose:RegisterOnDecomposeResult(LuaObject, Callback, ...)
  return self.OnDecomposeResultDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_D_Decompose:UnRegisterOnDecomposeResult(BindID)
  self.OnDecomposeResultDelegate:UnRegister(BindID)
end

function s_CSM_D_Decompose:_ReqDecomposeMotive(UniqueIDList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local MsgBody = {motive_uniq_ids = UniqueIDList}
  local LocalResponse
  local bLocalMode = false
  local StrUniqueIDList = table.concat(UniqueIDList, ",")
  _SP.Logger.LogFormat("s_CSM_D_Decompose:_ReqDecomposeMotive: bLocalMode: %s, UniqueIDList: %s", tostring(bLocalMode), StrUniqueIDList)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DECOMPOSE_MOTIVE, MsgBody, true, bLocalMode, LocalResponse)
end

function s_CSM_D_Decompose:_OnRecvDecomposeMotive(Msg)
  _SP.Logger.LogFormat("s_CSM_D_Decompose:_OnRecvDecomposeMotive: result:%d", Msg.result)
  if 0 ~= Msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_D_Decompose:_OnRecvDecomposeMotive", Msg.result)
    return
  end
  self:_HandleDecomposeResult(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive, Msg.reward_items)
end

function s_CSM_D_Decompose:_ReqDecomposeItem(ItemIdCountList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local MsgBody = {items = ItemIdCountList}
  local LocalResponse
  local bLocalMode = false
  local StrItemIdCountList = ""
  for _, ItemIdCount in ipairs(ItemIdCountList) do
    StrItemIdCountList = StrItemIdCountList .. ItemIdCount.item_id .. ":" .. ItemIdCount.count .. ","
  end
  _SP.Logger.LogFormat("s_CSM_D_Decompose:_ReqDecomposeItem: bLocalMode: %s, ItemIdCountList: %s", tostring(bLocalMode), StrItemIdCountList)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DECOMPOSE_ITEM, MsgBody, true, bLocalMode, LocalResponse)
end

function s_CSM_D_Decompose:_OnRecvDecomposeItem(Msg)
  _SP.Logger.LogFormat("s_CSM_D_Decompose:_OnRecvDecomposeItem: result:%d", Msg.result)
  if 0 ~= Msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_D_Decompose:_OnRecvDecomposeItem", Msg.result)
    return
  end
  self:_HandleDecomposeResult(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item, Msg.reward_items)
end

function s_CSM_D_Decompose:_ReqDecomposeEquip(UniqueIDList)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local MsgBody = {uids = UniqueIDList}
  local LocalResponse
  local bLocalMode = false
  local StrUniqueIDList = table.concat(UniqueIDList, ",")
  _SP.Logger.LogFormat("s_CSM_D_Decompose:_ReqDecomposeEquip: uids: %s", StrUniqueIDList)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_EQUIPMENT_DECOMPOSE_REQ, MsgBody, true, bLocalMode, LocalResponse)
end

function s_CSM_D_Decompose:_OnRecvDecomposeEquip(Msg)
  _SP.Logger.LogFormat("s_CSM_D_Decompose:_OnRecvDecomposeEquip: result:%d", Msg.result)
  if 0 ~= Msg.result then
    self.ParentSubModule:OnProtocolErrorCode("s_CSM_D_Decompose:OnRecvDecomposeEquip", Msg.result)
    return
  end
  self:_HandleDecomposeResult(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip, Msg.recycle_items)
end

function s_CSM_D_Decompose.SortDecomposeResultItems(ItemDataA, ItemDataB)
  if not ItemDataA or not ItemDataB then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:SortDecomposeResultItems: ItemDataA or ItemDataB is nil")
    return false
  end
  if ItemDataA.Rare ~= ItemDataB.Rare then
    return ItemDataA.Rare > ItemDataB.Rare
  else
    return ItemDataA.item_id < ItemDataB.item_id
  end
end

function s_CSM_D_Decompose:ParseStringTableConfig(ConfigStringTable)
  if not ConfigStringTable or #ConfigStringTable < 1 then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:ParseStringTableConfig: ConfigStringTable is nil or empty")
    return {}
  end
  local Result = {}
  for _, ConfigString in ipairs(ConfigStringTable) do
    local SplitStrings = _SP.SPUtil.split(ConfigString, "=")
    if #SplitStrings >= 2 then
      local ItemID = tonumber(SplitStrings[1])
      local ItemCount = tonumber(SplitStrings[2])
      if ItemID > 0 and ItemCount > 0 then
        Result[#Result + 1] = {
          UniqueID = 0,
          ItemID = ItemID,
          ItemCount = ItemCount
        }
      end
    end
  end
  return Result
end

function s_CSM_D_Decompose:InitDecomposeConfigs()
  local P_DecomposeConstTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DecomposeConstTable)
  if not P_DecomposeConstTable then
    _SP.Logger.LogCfgError("P_DecomposeConstTable", nil, nil, "s_CSM_D_Decompose:InitDecomposeConfigs: P_DecomposeConstTable is nil")
  else
    for ItemID, ConfigRow in pairs(P_DecomposeConstTable) do
      if ConfigRow.Key == "MaxDecomposeCount" then
        self.MaxDecomposeCount = math.floor(tonumber(ConfigRow.Value) or 0)
      elseif ConfigRow.Key == "EquipCoinItem" then
        self.EquipDecomposeCurrencyID = math.floor(tonumber(ConfigRow.Value) or 0)
      end
    end
  end
  local P_DecomposeItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DecomposeItemTable)
  if not P_DecomposeItemTable then
    _SP.Logger.LogCfgError("P_DecomposeItemTable", nil, nil, "s_CSM_D_Decompose:InitDecomposeConfigs: P_DecomposeItemTable is nil")
  else
    for ItemID, ConfigRow in pairs(P_DecomposeItemTable) do
      self.CanDecomposeItemIDs[ItemID] = true
      self.ItemDecomposeResultsCfg[ItemID] = self:ParseStringTableConfig(ConfigRow.Items)
    end
  end
  local P_DecomposeMotiveTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DecomposeMotiveTable)
  if not P_DecomposeMotiveTable then
    _SP.Logger.LogCfgError("P_DecomposeMotiveTable", nil, nil, "s_CSM_D_Decompose:InitDecomposeConfigs: P_DecomposeMotiveTable is nil")
  else
    for MotiveRare, ConfigRow in pairs(P_DecomposeMotiveTable) do
      if MotiveRare > self.MaxDecomposeMotiveRare then
        self.MaxDecomposeMotiveRare = MotiveRare
      end
      self.MotiveDecomposeResultsCfg[MotiveRare] = self:ParseStringTableConfig(ConfigRow.Items)
    end
  end
end

function s_CSM_D_Decompose:_HandleDecomposeResult(EDecomposeType, ItemIdCountList)
  if not ItemIdCountList then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:_HandleDecomposeResult: ItemIdCountList is nil")
    return
  end
  local StrResult = ""
  local DecomposeResultItems = {}
  for _, ItemIdCount in pairs(ItemIdCountList) do
    local DecomposeItem = {
      UniqueID = 0,
      ItemID = ItemIdCount.item_id,
      ItemCount = ItemIdCount.count
    }
    StrResult = StrResult .. ItemIdCount.item_id .. "," .. ItemIdCount.count .. ";"
    DecomposeResultItems[#DecomposeResultItems + 1] = DecomposeItem
  end
  _SP.Logger.LogFormat("s_CSM_D_Decompose:_HandleDecomposeResult:EDecomposeType:%d, DecomposeResultItems:%s", EDecomposeType, StrResult)
  if EDecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
    self.OnDecomposeResultDelegate:Broadcast(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive, DecomposeResultItems)
  elseif EDecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
    self.OnDecomposeResultDelegate:Broadcast(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item, DecomposeResultItems)
  elseif EDecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
    self.OnDecomposeResultDelegate:Broadcast(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip, DecomposeResultItems)
  end
end

function s_CSM_D_Decompose:_SetLastDecomposeType(DecomposeType)
  if not DecomposeType then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:_SetLastDecomposeType: DecomposeType is nil")
    return
  end
  self.LastDecomposeType = DecomposeType
end

function s_CSM_D_Decompose:_CalculateDecomposeMotivesResult(MotiveDataList)
  if not MotiveDataList then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:_CalculateDecomposeMotivesResult: MotiveDataList is nil")
    return {}
  end
  local DecomposeResultItems = {}
  for _, MotiveData in pairs(MotiveDataList) do
    if not self:CanDecomposeMotive(MotiveData, false, true) then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:_CalculateDecomposeMotivesResult: MotiveData is locked or owned by character, UniqueID:%d, ItemID:%d, LockState:%d, OwnerInstID:%d", MotiveData.UniqueID, MotiveData.ItemID, MotiveData.LockState, MotiveData.OwnerInstID)
    else
      local SingleDecomposeResult = self.MotiveDecomposeResultsCfg[MotiveData.Rare]
      if SingleDecomposeResult then
        for _, DecomposeItem in pairs(SingleDecomposeResult) do
          DecomposeResultItems[DecomposeItem.ItemID] = (DecomposeResultItems[DecomposeItem.ItemID] or 0) + DecomposeItem.ItemCount
        end
      else
        _SP.Logger.LogWarn("s_CSM_D_Decompose:_CalculateDecomposeMotivesResult: CfgDecomposeResults is nil MotiveRare:%d, UniqueID:%d, ItemID:%d", MotiveData.Rare, MotiveData.UniqueID, MotiveData.ItemID)
      end
    end
  end
  local ItemDataList = {}
  for ItemID, ItemCount in pairs(DecomposeResultItems) do
    local ItemData = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(ItemID)
    if ItemData then
      ItemData.item_num = ItemCount
      ItemDataList[#ItemDataList + 1] = ItemData
    end
  end
  table.sort(ItemDataList, self.SortDecomposeResultItems)
  return ItemDataList
end

function s_CSM_D_Decompose:_CalculateDecomposeItemsResult(ItemDataList)
  if not ItemDataList then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:_CalculateDecomposeItemsResult: ItemDataList is nil")
    return {}
  end
  local DecomposeResultItems = {}
  for _, ItemData in pairs(ItemDataList) do
    local ItemID = ItemData.ItemID
    local ItemCount = ItemData.item_num
    if ItemID <= 0 or ItemCount <= 0 then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:_CalculateDecomposeItemsResult: Invalid ItemID: %d, ItemCount: %d", ItemID, ItemCount)
    elseif not self:CanDecomposeItem(ItemData, false, true) then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:_CalculateDecomposeItemsResult: Item cant not decompose UniqueID:%d, ItemID:%d, ItemCount:%d", ItemData.UniqueID, ItemData.ItemID, ItemData.item_num)
    else
      local CfgDecomposeResults = self.ItemDecomposeResultsCfg[ItemID]
      if CfgDecomposeResults then
        for _, CfgResultItem in pairs(CfgDecomposeResults) do
          DecomposeResultItems[CfgResultItem.ItemID] = (DecomposeResultItems[CfgResultItem.ItemID] or 0) + CfgResultItem.ItemCount * ItemCount
        end
      else
        _SP.Logger.LogWarn("s_CSM_D_Decompose:_CalculateDecomposeItemsResult: CfgDecomposeResults is nil ItemID: %d", ItemID)
      end
    end
  end
  local ResultItemDataList = {}
  for ItemID, ItemCount in pairs(DecomposeResultItems) do
    local ItemData = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(ItemID)
    if ItemData then
      ItemData.item_num = ItemCount
      ResultItemDataList[#ResultItemDataList + 1] = ItemData
    end
  end
  table.sort(ResultItemDataList, self.SortDecomposeResultItems)
  return ResultItemDataList
end

function s_CSM_D_Decompose:_CalculateDecomposeEquipsResult(EquipmentDataList)
  if not EquipmentDataList then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:_CalculateDecomposeEquipsResult: EquipmentDataList is nil")
    return {}
  end
  local ValidEquipmentDataList = {}
  for _, EquipmentData in pairs(EquipmentDataList) do
    if self:CanDecomposeEquip(EquipmentData, false, true) then
      ValidEquipmentDataList[#ValidEquipmentDataList + 1] = EquipmentData
    end
  end
  local DecomposeResultItems, CurrencyCount = self.PlayerDetailDataModule:GetEquipmentDecomposePreview(ValidEquipmentDataList)
  local ResultItemDataList = {}
  if CurrencyCount > 0 then
    local CurrencyItemData = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(self.EquipDecomposeCurrencyID)
    if CurrencyItemData then
      CurrencyItemData.item_num = CurrencyCount
      ResultItemDataList[#ResultItemDataList + 1] = CurrencyItemData
    else
      _SP.Logger.LogWarn("s_CSM_D_Decompose:_CalculateDecomposeEquipsResult: CurrencyItemData is nil item_id: %d", self.EquipDecomposeCurrencyID)
    end
  end
  if DecomposeResultItems then
    for _, DecomposeResultItem in ipairs(DecomposeResultItems) do
      local ItemData = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(DecomposeResultItem.item_id)
      if ItemData then
        ItemData.item_num = DecomposeResultItem.count
        ResultItemDataList[#ResultItemDataList + 1] = ItemData
      else
        _SP.Logger.LogWarn("s_CSM_D_Decompose:_CalculateDecomposeEquipsResult: ItemData is nil item_id: %d", DecomposeResultItem.item_id)
      end
    end
  end
  table.sort(ResultItemDataList, self.SortDecomposeResultItems)
  return ResultItemDataList
end

function s_CSM_D_Decompose:GetDecomposeItemsByFilterID(DecomposeType, BagFilterID)
  if DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
    return self:GetDecomposeMotivesFromBag()
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
    return self:GetDecomposeItemsFromBag(BagFilterID)
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
    return self:GetDecomposeEquipsFromBag()
  else
    _SP.Logger.LogWarn("s_CSM_D_Decompose:GetDecomposeItemsByFilterID: Invalid DecomposeType: %d", DecomposeType)
    return {}
  end
end

function s_CSM_D_Decompose:GetDecomposeMotivesFromBag()
  local AllMotiveDataList = self.PlayerDetailDataModule:GetAllMotiveDataMap()
  if not AllMotiveDataList then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:GetDecomposeMotivesFromBag: AllMotiveDataList is nil")
    return {}
  end
  local MotiveDataList = {}
  for _, MotiveData in pairs(AllMotiveDataList) do
    if self:CanDisplayInDecomposeUI(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive, MotiveData, false) then
      MotiveDataList[#MotiveDataList + 1] = MotiveData
    end
  end
  return MotiveDataList
end

function s_CSM_D_Decompose:GetDecomposeItemsFromBag(BagFilterID)
  local AllItemDataList = self.BagDataSystem:GetAllItemListByFilterType(BagFilterID)
  local ItemDataList = {}
  if not AllItemDataList then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:GetDecomposeItemsFromBag: AllItemDataList is nil BagFilterID: %d", BagFilterID)
    return {}
  end
  for _, ItemData in pairs(AllItemDataList) do
    if self:CanDisplayInDecomposeUI(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item, ItemData, false) then
      ItemDataList[#ItemDataList + 1] = _SP.CopyTable(ItemData, {})
    end
  end
  return ItemDataList
end

function s_CSM_D_Decompose:GetDecomposeEquipsFromBag()
  local EquipmentDataList = {}
  local BagEquipList = self.PlayerDetailDataModule:GetEquipmentDataList()
  for _, EquipData in pairs(BagEquipList) do
    if self:CanDecomposeEquip(EquipData, true, false) then
      EquipmentDataList[#EquipmentDataList + 1] = EquipData
    end
  end
  return EquipmentDataList
end

function s_CSM_D_Decompose:CanDisplayInDecomposeUI(DecomposeType, DecomposeItem, bShowLog)
  if not DecomposeItem then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDisplayInDecomposeUI: DecomposeItem is nil")
    return false
  end
  if DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
    return self:CanDecomposeMotive(DecomposeItem, true, bShowLog)
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
    return self:CanDecomposeItem(DecomposeItem, true, bShowLog)
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
    return self:CanDecomposeEquip(DecomposeItem, true, bShowLog)
  end
  return false
end

function s_CSM_D_Decompose:CanDecompose(DecomposeType, DecomposeItem, bIgnoreLockState, bShowLog)
  if not DecomposeItem then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecompose: DecomposeItem is nil")
    return false
  end
  if DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
    return self:CanDecomposeMotive(DecomposeItem, bIgnoreLockState, bShowLog)
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
    return self:CanDecomposeItem(DecomposeItem, bIgnoreLockState, bShowLog)
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
    return self:CanDecomposeEquip(DecomposeItem, bIgnoreLockState, bShowLog)
  else
    _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecompose: Invalid DecomposeType: %d", DecomposeType)
    return false
  end
end

function s_CSM_D_Decompose:CanDecomposeMotive(MotiveData, bIgnoreLockState, bShowLog)
  if not MotiveData then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeMotive: MotiveData is nil")
    return false
  end
  if MotiveData:IsSouvenir() then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeMotive: Motive is souvenir UniqueID: %d", MotiveData.UniqueID)
    end
    return false
  end
  if MotiveData.OwnerInstID > 0 then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeMotive: Motive is equipped by character UniqueID: %d, OwnerInstID: %d", MotiveData.UniqueID, MotiveData.OwnerInstID)
    end
    return false
  end
  bIgnoreLockState = bIgnoreLockState or false
  if 0 ~= MotiveData.LockState and not bIgnoreLockState then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeMotive: Motive is locked UniqueID: %d", MotiveData.UniqueID)
    end
    return false
  end
  if MotiveData.Rare > self.MaxDecomposeMotiveRare then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeMotive: Motive.Rare:%d > MaxDecomposeMotiveRare:%d, UniqueID: %d", MotiveData.Rare, self.MaxDecomposeMotiveRare, MotiveData.UniqueID)
    end
    return false
  end
  local Refine = MotiveData.Refine
  local MinRefine = self.PlayerDetailDataModule:GetMotiveMinRefine()
  if Refine > MinRefine then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeMotive: Motive.Refine:%d > MinRefine:%d, UniqueID: %d", Refine, MinRefine, MotiveData.UniqueID)
    end
    return false
  end
  local Break = MotiveData.Break
  local MinBreakLevel = self.PlayerDetailDataModule:GetMotiveMinBreakLevel()
  if Break > MinBreakLevel then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeMotive: Motive.Break:%d > MinBreakLevel:%d, UniqueID: %d", Break, MinBreakLevel, MotiveData.UniqueID)
    end
    return false
  end
  if MotiveData.Level > 1 then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeMotive: Motive.Level:%d > 1, UniqueID: %d", MotiveData.Level, MotiveData.UniqueID)
    end
    return false
  end
  if MotiveData.Exp > 0 then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeMotive: Motive.Exp:%d > 0, UniqueID: %d", MotiveData.Exp, MotiveData.UniqueID)
    end
    return false
  end
  return true
end

function s_CSM_D_Decompose:CanDecomposeItem(ItemData, bIgnoreLockState, bShowLog)
  if not ItemData then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeItem: ItemData is nil")
    return false
  end
  if not self.CanDecomposeItemIDs[ItemData.ItemID] then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeItem: ItemID: %d is not in CanDecomposeItemIDs", ItemData.ItemID)
    end
    return false
  end
  local BagItemNum = self.BagDataSystem:GetItemNumByID(ItemData.ItemID)
  if BagItemNum < ItemData.item_num then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeItem: ItemCount is not enough ItemID: %d, ItemCount: %d, ItemInfo.item_num: %d", ItemData.ItemID, ItemData.item_num, BagItemNum)
    end
    return false
  end
  return true
end

function s_CSM_D_Decompose:CanDecomposeEquip(EquipmentData, bIgnoreLockState, bShowLog)
  if not EquipmentData then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeEquip: EquipmentData is nil")
    return false
  end
  if 0 ~= EquipmentData.OwnerUID then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeEquip: EquipmentData is equipped by character UID:%d, TID:%d, ItemTID:%d, OwnerUID:%d", EquipmentData.UID, EquipmentData.TID, EquipmentData.ItemTID, EquipmentData.OwnerUID)
    end
    return false
  end
  if not bIgnoreLockState and EquipmentData.LockState then
    if bShowLog then
      _SP.Logger.LogWarn("s_CSM_D_Decompose:CanDecomposeEquip: EquipmentData is locked UID:%d, TID:%d, ItemTID:%d, OwnerUID:%d, LockState:%s", EquipmentData.UID, EquipmentData.TID, EquipmentData.ItemTID, EquipmentData.OwnerUID, tostring(EquipmentData.LockState))
    end
    return false
  end
  return true
end

function s_CSM_D_Decompose:CalculateDecomposeResult(DecomposeType, DecomposeItemList)
  if not DecomposeItemList then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:CalculateDecomposeResult: DecomposeItems is nil")
    return {}
  end
  if DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
    return self:_CalculateDecomposeMotivesResult(DecomposeItemList)
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
    return self:_CalculateDecomposeItemsResult(DecomposeItemList)
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
    return self:_CalculateDecomposeEquipsResult(DecomposeItemList)
  else
    _SP.Logger.LogWarn("s_CSM_D_Decompose:CalculateDecomposeResult: Invalid DecomposeType: %d", DecomposeType)
    return {}
  end
end

function s_CSM_D_Decompose:ReqDecompose(DecomposeType, DecomposeItems)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  local SystemFunctionType
  if DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterMotive
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.CharacterEquipment
  end
  if SystemFunctionType and not _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType) then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.SystemLockedToastID)
    end
    return
  end
  if not DecomposeItems or _SP.SPUtil.CountTableNum(DecomposeItems) < 1 then
    _SP.Logger.LogWarn("s_CSM_D_Decompose:ReqDecompose: DecomposeItems is nil or empty")
    return
  end
  local ItemIdCountList = {}
  local UniqueIDList = {}
  local DecomposeCount = 0
  for _, DecomposeItem in ipairs(DecomposeItems) do
    if not self:CanDecompose(DecomposeType, DecomposeItem, false, true) then
      if DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
        _SP.Logger.LogWarn("s_CSM_D_Decompose:ReqDecompose: Can't decompose this motive: UniqueID:%d, ItemID:%d, OwnerInstID:%d, LockState:%d", DecomposeItem.UniqueID, DecomposeItem.ItemID, DecomposeItem.OwnerInstID, DecomposeItem.LockState)
      elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
        _SP.Logger.LogWarn("s_CSM_D_Decompose:ReqDecompose: Can't decompose this item: ItemID:%d, item_num:%d", DecomposeItem.ItemID, DecomposeItem.item_num)
      elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
        _SP.Logger.LogWarn("s_CSM_D_Decompose:ReqDecompose: Can't decompose this equip: UID:%d, TID:%d, ItemTID:%d, OwnerUID:%d, LockState:%s", DecomposeItem.UID, DecomposeItem.TID, DecomposeItem.ItemTID, DecomposeItem.OwnerUID, tostring(DecomposeItem.LockState))
      end
      return
    end
    if DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
      DecomposeCount = DecomposeCount + 1
      UniqueIDList[#UniqueIDList + 1] = DecomposeItem.UniqueID
    elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
      DecomposeCount = DecomposeCount + 1
      ItemIdCountList[#ItemIdCountList + 1] = {
        item_id = DecomposeItem.ItemID,
        count = DecomposeItem.item_num
      }
    elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
      DecomposeCount = DecomposeCount + 1
      UniqueIDList[#UniqueIDList + 1] = DecomposeItem.UID
    else
      _SP.Logger.LogWarn("s_CSM_D_Decompose:ReqDecompose: Invalid DecomposeType: %d, UniqueID: %d, ItemID: %d, ItemCount: %d", DecomposeType, DecomposeItem.UniqueID, DecomposeItem.ItemID, DecomposeItem.ItemCount)
      return
    end
  end
  if DecomposeCount > self.MaxDecomposeCount then
    _SP.Logger.LogError("s_CSM_D_Decompose:ReqDecompose: DecomposeCount is greater than MaxDecomposeCount: %d, DecomposeCount: %d", self.MaxDecomposeCount, DecomposeCount)
    return
  end
  if DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
    self:_ReqDecomposeMotive(UniqueIDList)
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
    self:_ReqDecomposeItem(ItemIdCountList)
  elseif DecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
    self:_ReqDecomposeEquip(UniqueIDList)
  else
    _SP.Logger.LogWarn("s_CSM_D_Decompose:ReqDecompose: Invalid DecomposeType: %d", DecomposeType)
  end
end

function s_CSM_D_Decompose:GetMaxDecomposeCount()
  return self.MaxDecomposeCount
end

function s_CSM_D_Decompose:_GetDecomposeMotiveLocalResponse(UniqueIDList)
  local MotiveDataList = {}
  for _, UniqueID in ipairs(UniqueIDList) do
    local MotiveData = self.PlayerDetailDataModule:GetMotiveData(UniqueID)
    if MotiveData then
      MotiveDataList[#MotiveDataList + 1] = MotiveData
    end
  end
  local LocalRewardItems = self:CalculateDecomposeResult(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive, MotiveDataList)
  local RespRewardItems = {}
  for _, DecomposeResultItem in ipairs(LocalRewardItems) do
    RespRewardItems[#RespRewardItems + 1] = {
      item_id = DecomposeResultItem.ItemID,
      count = DecomposeResultItem.item_num
    }
  end
  local LocalResponse = {
    id = _SP.MsgInfo.MsgType.SC_DECOMPOSE_MOTIVE.cmd,
    msg = {result = 0, reward_items = RespRewardItems}
  }
  return LocalResponse
end

function s_CSM_D_Decompose:_GetDecomposeItemLocalResponse(ItemIdCountList)
  local ItemDataList = {}
  for _, ItemIdCount in ipairs(ItemIdCountList) do
    local ItemData = self.BagDataSystem:GetItemDataByID(ItemIdCount.item_id)
    if ItemData then
      ItemDataList[#ItemDataList + 1] = ItemData
    end
  end
  local LocalRewardItems = self:CalculateDecomposeResult(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item, ItemDataList)
  local RespRewardItems = {}
  for _, DecomposeResultItem in ipairs(LocalRewardItems) do
    RespRewardItems[#RespRewardItems + 1] = {
      item_id = DecomposeResultItem.ItemID,
      count = DecomposeResultItem.item_num
    }
  end
  local LocalResponse = {
    id = _SP.MsgInfo.MsgType.SC_DECOMPOSE_ITEM.cmd,
    msg = {result = 0, reward_items = RespRewardItems}
  }
  return LocalResponse
end

function s_CSM_D_Decompose:_GetDecomposeEquipLocalResponse(UniqueIDList)
  local EquipmentDataList = {}
  for _, UniqueID in ipairs(UniqueIDList) do
    local EquipmentData = self.PlayerDetailDataModule:GetEquipmentData(UniqueID)
    if EquipmentData and self:CanDecomposeEquip(EquipmentData, false, true) then
      EquipmentDataList[#EquipmentDataList + 1] = EquipmentData
    end
  end
  local LocalRewardItems = self:CalculateDecomposeResult(_SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip, EquipmentDataList)
  local RespRewardItems = {}
  for _, DecomposeResultItem in ipairs(LocalRewardItems) do
    RespRewardItems[#RespRewardItems + 1] = {
      item_id = DecomposeResultItem.ItemID,
      count = DecomposeResultItem.item_num
    }
  end
  local LocalResponse = {
    id = _SP.MsgInfo.MsgType.CS_EQUIPMENT_DECOMPOSE_REQ.cmd,
    msg = {result = 0, reward_items = RespRewardItems}
  }
  return LocalResponse
end

return s_CSM_D_Decompose

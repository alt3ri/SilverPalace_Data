local s_CSM_DUI_DecomposeUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_DUI_DecomposeUI:OnConstruct()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.DecomposeUI,
    AudioID = 0
  })
  self.OnItemListUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSelectItemUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSelectItemLockUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SwitcherHandle = nil
  self.DefaultCurrBagFilterID = 4
  self.DefaultDecomposeType = _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive
  self.CurrBagFilterID = nil
  self.CurrDecomposeType = nil
  self.CurrFilterType = nil
  self.CurrDecomposeItemIDs = {}
  self.CurrDecomposeItemList = {}
  self.SelectedDecomposeItemMap = {}
  self.MotiveFilterState = {}
end

function s_CSM_DUI_DecomposeUI:OnInitialize()
  self:SetCurrBagFilterID(self.DefaultCurrBagFilterID)
  self:SetCurrDecomposeType(self.DefaultDecomposeType)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:OnInitialize PlayerDetailDataModule is nil")
  end
  self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:OnInitialize ItemTableReader is nil")
  end
  self.DecomposeModule = self:GetOtherSubModule("Decompose")
  if not self.DecomposeModule then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:OnInitialize DecomposeModule is nil")
  end
  self.BindID_DecomposeResult = self.DecomposeModule:RegisterOnDecomposeResult(self, self._OnRecvDecomposeResult)
  self.BindID_OnBagItemChanged = self.PlayerDetailDataModule:RegisterOnBagItemChanged(self, self._OnBagItemChanged)
  self.BindID_MotiveLockChanged = self.PlayerDetailDataModule:RegisterMotiveLockDelegate(self, self._OnMotiveLockChanged)
  self.BindID_EquipmentLockChanged = self.PlayerDetailDataModule:RegisterEquipmentLockDelegate(self, self._OnEquipmentLockChanged)
end

function s_CSM_DUI_DecomposeUI:OnUnInitialize()
  if self.DecomposeModule ~= nil and nil ~= self.BindID_DecomposeResult then
    self.DecomposeModule:UnRegisterOnDecomposeResult(self.BindID_DecomposeResult)
    self.BindID_DecomposeResult = nil
  end
  if nil ~= self.PlayerDetailDataModule then
    if nil ~= self.BindID_OnBagItemChanged then
      self.PlayerDetailDataModule:UnRegisterOnBagItemChanged(self.BindID_OnBagItemChanged)
      self.BindID_OnBagItemChanged = nil
    end
    if nil ~= self.BindID_MotiveLockChanged then
      self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.BindID_MotiveLockChanged)
      self.BindID_MotiveLockChanged = nil
    end
    if nil ~= self.BindID_EquipmentLockChanged then
      self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.BindID_EquipmentLockChanged)
      self.BindID_EquipmentLockChanged = nil
    end
  end
  if nil ~= self.OnSelectItemUpdate then
    self.OnSelectItemUpdate:RemoveAll()
    self.OnSelectItemUpdate = nil
  end
  if nil ~= self.OnItemListUpdate then
    self.OnItemListUpdate:RemoveAll()
    self.OnItemListUpdate = nil
  end
end

function s_CSM_DUI_DecomposeUI:OnSystemFunctionActive(Params)
  local TargetBagFilterID = self.DefaultCurrBagFilterID
  local TargetDecomposeType = self.DefaultDecomposeType
  local TargetFilterType
  if Params.ActiveParams.DecomposeUI ~= nil then
    if nil ~= Params.ActiveParams.DecomposeUI.BagFilterID then
      TargetBagFilterID = tonumber(Params.ActiveParams.DecomposeUI.BagFilterID) or self.DefaultCurrBagFilterID
    end
    if nil ~= Params.ActiveParams.DecomposeUI.DecomposeType then
      TargetDecomposeType = tonumber(Params.ActiveParams.DecomposeUI.DecomposeType) or self.DefaultDecomposeType
    end
    if nil ~= Params.ActiveParams.DecomposeUI.FilterType then
      TargetFilterType = tonumber(Params.ActiveParams.DecomposeUI.FilterType)
    end
  else
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:OnSystemFunctionActive: Params.ActiveParams.DecomposeUI is nil")
  end
  self:SetCurrBagFilterID(TargetBagFilterID)
  self:SetCurrDecomposeType(TargetDecomposeType)
  self.CurrFilterType = TargetFilterType
  self:UnSelectAllItems()
  _SP.Logger.LogFormat("s_CSM_DUI_DecomposeUI:OnSystemFunctionActive: CurrBagFilterID: %d, CurrDecomposeType: %d", self.CurrBagFilterID, self.CurrDecomposeType)
  self:UpdateDecomposeUI()
  self.ViewModel:OpenWidget("UMG_Bag_Decompose_Main")
  self:TrackDataReport_Bag_BagDecomposeSubView({})
end

function s_CSM_DUI_DecomposeUI:OnSystemFunctionDeActive(Params)
  self:TrackDataReport_Bag_BagDecomposeSubView({button_name = "1"})
  self:TrackDataReport_Bag_BagItemConfirm({confirm_type = "0"})
  self.ViewModel:CloseWidget("UMG_Bag_Decompose_Main")
end

function s_CSM_DUI_DecomposeUI:OnSystemFunctionLoad(Params, WaitingList)
  self.SwitcherHandle = Params.SwitcherHandle
end

function s_CSM_DUI_DecomposeUI:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_DUI_DecomposeUI:_OnRecvDecomposeResult(DecomposeType, DecomposeResultItems)
  if DecomposeType == self.CurrDecomposeType then
    self:UpdateDecomposeUI()
    self.OnItemListUpdate:Broadcast()
  end
  if not DecomposeResultItems or #DecomposeResultItems < 1 then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:_OnRecvDecomposeResult: DecomposeResultItems is nil or empty")
    return
  end
  _SP.Logger.LogFormat("s_CSM_DUI_DecomposeUI:_OnRecvDecomposeResult: DecomposeType: %d, DecomposeResultItems: %d", DecomposeType, #DecomposeResultItems)
  local DisplayRewardItems = {}
  for _, DecomposeResultItem in pairs(DecomposeResultItems) do
    local ItemInfo = self.ItemTableReader:GetItemInfoById(DecomposeResultItem.ItemID)
    if ItemInfo then
      local DisplayRewardItem = {
        id = DecomposeResultItem.ItemID,
        num = DecomposeResultItem.ItemCount,
        Rare = ItemInfo.Rare
      }
      DisplayRewardItems[#DisplayRewardItems + 1] = DisplayRewardItem
    else
      _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:_OnRecvDecomposeResult: ItemInfo is nil ItemID: %d", DecomposeResultItem.ItemID)
    end
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController and #DisplayRewardItems > 0 then
    SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", DisplayRewardItems, "ObtainItemsUI")
  end
end

function s_CSM_DUI_DecomposeUI:_OnBagItemChanged(NewItemDataList, Reason, Operation)
  if "Remove" == Operation then
    local item_data = NewItemDataList[1]
    local is_motive = nil ~= item_data and nil ~= item_data.MotiveData
    local is_equipment = nil ~= item_data and nil ~= item_data.EquipmentData
    local decompose_type = _SP.DataManager.DataEnumTypeConfig.EDecomposeType
    if is_motive and self.CurrDecomposeType ~= decompose_type.Motive or is_equipment and self.CurrDecomposeType ~= decompose_type.Equip then
      return
    end
  end
  self:UpdateDecomposeUI()
  self.OnItemListUpdate:Broadcast()
end

function s_CSM_DUI_DecomposeUI:_OnMotiveLockChanged(UniqueID, LockState)
  if self.CurrDecomposeType ~= _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
    return
  end
  self:UpdateDecomposeUI()
  self.OnSelectItemLockUpdate:Broadcast(UniqueID, LockState)
end

function s_CSM_DUI_DecomposeUI:_OnEquipmentLockChanged(UID, LockState)
  if self.CurrDecomposeType ~= _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
    return
  end
  self:UpdateDecomposeUI()
  self.OnSelectItemLockUpdate:Broadcast(UID, LockState)
end

function s_CSM_DUI_DecomposeUI:UpdateDecomposeUI()
  self:UpdateCurrDecomposeItemList()
end

function s_CSM_DUI_DecomposeUI:UpdateCurrDecomposeItemList()
  self.CurrDecomposeItemList = self.DecomposeModule:GetDecomposeItemsByFilterID(self.CurrDecomposeType, self.CurrBagFilterID)
  if self.CurrDecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
    local FilterType = _SP.DataManager.DataEnumTypeConfig.FilterType
    if self.CurrFilterType == FilterType.Equip or self.CurrFilterType == FilterType.MainEquip then
      local FilteredList = {}
      local bWantMainEquip = self.CurrFilterType == FilterType.MainEquip
      for _, DecomposeItem in ipairs(self.CurrDecomposeItemList) do
        if DecomposeItem.IsMainEquipment == bWantMainEquip then
          FilteredList[#FilteredList + 1] = DecomposeItem
        end
      end
      self.CurrDecomposeItemList = FilteredList
    end
  end
  self.CurrDecomposeItemIDs = {}
  local StrParts = {}
  local PartIndex = 1
  for Index, DecomposeItem in ipairs(self.CurrDecomposeItemList) do
    local ItemKey = self:GetItemKey(self.CurrDecomposeType, DecomposeItem)
    local LogParts = {}
    if self.CurrDecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
      self.CurrDecomposeItemIDs[ItemKey] = 1
      LogParts = {
        "UniqueID:",
        tostring(ItemKey),
        ",ItemID:",
        tostring(DecomposeItem.ItemID),
        ","
      }
    elseif self.CurrDecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
      self.CurrDecomposeItemIDs[ItemKey] = DecomposeItem.item_num
      DecomposeItem.item_count = DecomposeItem.item_num
      DecomposeItem.item_num = 1
      LogParts = {
        "ItemID:",
        tostring(ItemKey),
        ",item_num:",
        tostring(DecomposeItem.item_num),
        ","
      }
    elseif self.CurrDecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Equip then
      self.CurrDecomposeItemIDs[ItemKey] = 1
      LogParts = {
        "UID:",
        tostring(ItemKey),
        ",TID:",
        tostring(DecomposeItem.TID),
        ","
      }
    end
    for _, part in ipairs(LogParts) do
      StrParts[PartIndex] = part
      PartIndex = PartIndex + 1
    end
  end
  local StrCurrDecomposeItemIDs = table.concat(StrParts, "")
  _SP.Logger.LogFormat("s_CSM_DUI_DecomposeUI:UpdateCurrDecomposeItemList: CurrDecomposeItemIDs: %s", StrCurrDecomposeItemIDs)
end

function s_CSM_DUI_DecomposeUI:SortDecomposeItems(DecomposeItems)
  if not DecomposeItems then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:SortDecomposeItems: DecomposeItems is nil")
    return
  end
  table.sort(DecomposeItems, function(A, B)
    if A.Rare ~= B.Rare then
      return A.Rare > B.Rare
    elseif A.item_num ~= B.item_num then
      return A.item_num < B.item_num
    else
      return A.ItemID < B.ItemID
    end
  end)
end

function s_CSM_DUI_DecomposeUI:SortMotiveItems(DecomposeItems)
  if not DecomposeItems then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:SortMotiveItems: DecomposeItems is nil")
    return
  end
  table.sort(DecomposeItems, function(A, B)
    if A.Rare ~= B.Rare then
      return A.Rare > B.Rare
    else
      return A.UniqueID < B.UniqueID
    end
  end)
end

function s_CSM_DUI_DecomposeUI:GetItemKey(DecomposeType, DecomposeItem)
  local EDecomposeType = _SP.DataManager.DataEnumTypeConfig.EDecomposeType
  if DecomposeType == EDecomposeType.Motive then
    return DecomposeItem.UniqueID
  elseif DecomposeType == EDecomposeType.Item then
    return DecomposeItem.ItemID
  elseif DecomposeType == EDecomposeType.Equip then
    return DecomposeItem.UID
  end
  return nil
end

function s_CSM_DUI_DecomposeUI:GetCurrentDecomposeItems()
  return self.CurrDecomposeItemList
end

function s_CSM_DUI_DecomposeUI:GetCurrentDecomposeItemIDs()
  return self.CurrDecomposeItemIDs
end

function s_CSM_DUI_DecomposeUI:GetCurrentDecomposeItemsFromBag()
  self:UpdateCurrDecomposeItemList()
  return self.CurrDecomposeItemList
end

function s_CSM_DUI_DecomposeUI:SetCurrDecomposeType(DecomposeType)
  self.CurrDecomposeType = DecomposeType
end

function s_CSM_DUI_DecomposeUI:GetCurrDecomposeType()
  return self.CurrDecomposeType
end

function s_CSM_DUI_DecomposeUI:SetCurrBagFilterID(BagFilterID)
  self.CurrBagFilterID = BagFilterID
end

function s_CSM_DUI_DecomposeUI:GetCurrBagFilterID()
  return self.CurrBagFilterID
end

function s_CSM_DUI_DecomposeUI:GetCurrFilterType()
  return self.CurrFilterType
end

function s_CSM_DUI_DecomposeUI:GetSelectItems()
  return self.SelectedDecomposeItemMap
end

function s_CSM_DUI_DecomposeUI:SelectedAllItems(bSelect)
  self.SelectedDecomposeItemMap = {}
  if not bSelect then
    return
  end
  if not self.CurrDecomposeItemList or #self.CurrDecomposeItemList <= 0 then
    return
  end
  for Index, DecomposeItem in ipairs(self.CurrDecomposeItemList) do
    local CanSelect = self:TrySelectDecomposeItem(self.CurrDecomposeType, DecomposeItem, true)
    if CanSelect then
      self.OnSelectItemLockUpdate:Broadcast(Index, false)
    end
  end
end

function s_CSM_DUI_DecomposeUI:UnSelectAllItems()
  self.SelectedDecomposeItemMap = {}
end

function s_CSM_DUI_DecomposeUI:TrySelectDecomposeItem(DecomposeType, DecomposeItem, bSelect)
  local EDecomposeType = _SP.DataManager.DataEnumTypeConfig.EDecomposeType
  if not DecomposeItem then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:TrySelectDecomposeItem: DecomposeItem is nil")
    return false
  end
  if DecomposeType ~= self.CurrDecomposeType then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:TrySelectDecomposeItem: DecomposeType mismatch. Input:%d, Current:%d", DecomposeType, self.CurrDecomposeType)
    return false
  end
  local ItemKey = self:GetItemKey(DecomposeType, DecomposeItem)
  if not ItemKey or not self.CurrDecomposeItemIDs[ItemKey] then
    local keyName = DecomposeType == EDecomposeType.Motive and "UniqueID" or DecomposeType == EDecomposeType.Item and "ItemID" or DecomposeType == EDecomposeType.Equip and "UID"
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:TrySelectDecomposeItem: ItemKey (%s) is not in CurrDecomposeItemIDs", keyName)
    return false
  end
  if not bSelect then
    self.SelectedDecomposeItemMap[ItemKey] = nil
    return false
  end
  if self.DecomposeModule:CanDecompose(DecomposeType, DecomposeItem, false, true) then
    self.SelectedDecomposeItemMap[ItemKey] = DecomposeItem
    return true
  end
  return false
end

function s_CSM_DUI_DecomposeUI:UnSelectItem(DecomposeType, DecomposeItem)
  local ItemKey = self:GetItemKey(DecomposeType, DecomposeItem)
  if ItemKey then
    return
  end
  self.SelectedDecomposeItemMap[ItemKey] = nil
end

function s_CSM_DUI_DecomposeUI:CalculateSelectedDecomposeResult()
  local DecomposeResultItems = self.DecomposeModule:CalculateDecomposeResult(self.CurrDecomposeType, self.SelectedDecomposeItemMap)
  local StrDecomposeResultItems = ""
  for _, DecomposeResultItem in ipairs(DecomposeResultItems) do
    StrDecomposeResultItems = StrDecomposeResultItems .. DecomposeResultItem.ItemID .. ":" .. DecomposeResultItem.item_num .. ","
  end
  return DecomposeResultItems
end

function s_CSM_DUI_DecomposeUI:ReqDecomposeSelectedItems()
  if not self.SelectedDecomposeItemMap or _SP.SPUtil.CountTableNum(self.SelectedDecomposeItemMap) < 1 then
    _SP.Logger.LogWarn("s_CSM_DUI_DecomposeUI:ReqDecomposeSelectedItems: SelectedDecomposeItemMap is nil or empty")
    return
  end
  local FinalDecomposeItems = {}
  for _, DecomposeItem in pairs(self.SelectedDecomposeItemMap) do
    FinalDecomposeItems[#FinalDecomposeItems + 1] = DecomposeItem
  end
  if self.CurrDecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Motive then
    self:SortMotiveItems(FinalDecomposeItems)
  elseif self.CurrDecomposeType == _SP.DataManager.DataEnumTypeConfig.EDecomposeType.Item then
    self:SortDecomposeItems(FinalDecomposeItems)
  end
  self.DecomposeModule:ReqDecompose(self.CurrDecomposeType, FinalDecomposeItems)
  self:TrackDataReport_Bag_BagDecomposeSubView({button_name = "2"})
  local selectedNum = _SP.SPUtil.CountTableNum(self.SelectedDecomposeItemMap)
  local totalNum = self.CurrDecomposeItemList and _SP.SPUtil.CountTableNum(self.CurrDecomposeItemList) or 0
  local isAllSelect = selectedNum > 0 and selectedNum == totalNum and 1 or 0
  self:TrackDataReport_Bag_BagItemConfirm({confirm_type = "1", is_all_select = isAllSelect})
end

function s_CSM_DUI_DecomposeUI:RegisterOnItemListUpdate(LuaObject, Callback, ...)
  return self.OnItemListUpdate:Register(LuaObject, Callback, ...)
end

function s_CSM_DUI_DecomposeUI:UnRegisterOnItemListUpdate(BindID)
  self.OnItemListUpdate:UnRegister(BindID)
end

function s_CSM_DUI_DecomposeUI:RegisterOnSelectItemUpdate(LuaObject, Callback, ...)
  return self.OnSelectItemUpdate:Register(LuaObject, Callback, ...)
end

function s_CSM_DUI_DecomposeUI:UnRegisterOnSelectItemUpdate(BindID)
  self.OnSelectItemUpdate:UnRegister(BindID)
end

function s_CSM_DUI_DecomposeUI:RegisterOnSelectItemLockUpdate(LuaObject, Callback, ...)
  return self.OnSelectItemLockUpdate:Register(LuaObject, Callback, ...)
end

function s_CSM_DUI_DecomposeUI:UnRegisterOnSelectItemLockUpdate(BindID)
  self.OnSelectItemLockUpdate:UnRegister(BindID)
end

function s_CSM_DUI_DecomposeUI:UpdateMotiveFilter(Filter)
  _SP.CopyTable(Filter, self.MotiveFilterState)
end

function s_CSM_DUI_DecomposeUI:GetMotiveFilter()
  return self.MotiveFilterState
end

function s_CSM_DUI_DecomposeUI:TrackDataReport_Bag_BagDecomposeSubView(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(Params.current_tab or self:GetCurrentTabForTrack())
  event_data.button_name = tostring(Params.button_name or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Bag_Decompose_Sub_View, event_data)
end

function s_CSM_DUI_DecomposeUI:TrackDataReport_Bag_BagItemConfirm(Params)
  Params = Params or {}
  if not Params.confirm_type then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(Params.current_tab or self:GetCurrentTabForTrack())
  event_data.confirm_type = tostring(Params.confirm_type)
  if event_data.confirm_type == "1" then
    event_data.is_all_select = tonumber(Params.is_all_select or 0)
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Bag_Item_Confirm, event_data)
end

function s_CSM_DUI_DecomposeUI:GetCurrentTabForTrack()
  return self.CurrFilterType or 0
end

return s_CSM_DUI_DecomposeUI

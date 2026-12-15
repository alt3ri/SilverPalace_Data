local s_Common_Bag_ItemShow = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local recoverType = {
  Blood = 1,
  PermanentLiquid = 2,
  LiquidSilver = 3
}

function s_Common_Bag_ItemShow:GetShowItemList()
  return self.itemShowList
end

function s_Common_Bag_ItemShow:OnLoadRoleBloodIcon(DelegateID, Object, roleBloodPath)
  if Object and roleBloodPath then
    self.roleEnergyList[roleBloodPath] = Object
  end
end

function s_Common_Bag_ItemShow:SetMainFilterType(newFilterType)
  if self.filterType ~= newFilterType then
    self.filterType = newFilterType
    self.ParentSubModule:SetSwitcherParams({
      FilterType = self:OnGetMainFilterType()
    })
    self:RefreshSortData()
  end
end

function s_Common_Bag_ItemShow:RestoreMainFilterType(newFilterType)
  self.filterType = newFilterType
  self:OnSetCurFilterType(self.ItemFilterTable[newFilterType].FilterType)
  self:UpdateItemList(self:GetSlotBySubIndex(self.CurSubIndex))
end

function s_Common_Bag_ItemShow:UpdateCurFilterTypeTab(FilterID)
  if not FilterID then
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow:UpdateCurFilterTypeTab FilterID is nil")
    return
  end
  local UMG_BagMain = self.ViewModel:GetWidgetLuaObject("UMG_BagMain")
  if UMG_BagMain then
    UMG_BagMain:SelectPrimaryTabByFilterID(FilterID)
  else
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow:UpdateCurFilterTypeTab UMG_BagMain is nil")
  end
end

function s_Common_Bag_ItemShow:RestoreSelectedItemId(SelectedItemId)
  self.SelectedItemId = SelectedItemId
end

function s_Common_Bag_ItemShow:GetSelectedItemId()
  local result = self.SelectedItemId
  self.SelectedItemId = nil
  return result
end

function s_Common_Bag_ItemShow:OnGetMainFilterType()
  return self.filterType
end

function s_Common_Bag_ItemShow:BroadcastRefreshPanel()
  self.RefreshPanelDelegate:Broadcast()
end

function s_Common_Bag_ItemShow:OnGetItemAttrIcon(ID)
  local itemAttrTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemEffectTable)
  local itemEffectTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemEffectTypeTable)
  for _, v in pairs(itemAttrTable) do
    if ID == v.ID then
      local icon = itemEffectTypeTable[v.TypeID].BuffIcon
      if icon then
        return icon
      end
    end
  end
  return nil
end

function s_Common_Bag_ItemShow:GetFilterName(newFilterType)
  if self.ItemFilterTable and 0 ~= _SP.SPUtil.CountTableNum(self.ItemFilterTable) then
    if self.ItemFilterTable[newFilterType] then
      return _SP.MultiLanguageManager:GetLanguageTransData(self.ItemFilterTable[newFilterType].FilterName)
    else
      _SP.Logger.LogWarn("s_Common_Bag_ItemShow:GetFilterName ItemFilterTable Name is nil newFilterType:  " .. newFilterType)
      return "nil"
    end
  else
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow:GetFilterName ItemFilterTable is nil")
    return "nil"
  end
end

function s_Common_Bag_ItemShow:GetIsShowEffectByID(ID)
  local type = self.ItemTableReader:GetItemEffectType(ID)
  return type
end

function s_Common_Bag_ItemShow:GetShowEffectValueByID(ID)
  local itemData = self.ItemTableReader:GetReadonlyItemInfoById(ID)
  if not itemData then
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow:GetShowEffectValueByID GetItemInfoById  ItemData. is nil ID:  " .. ID)
    return 0
  end
  if not itemData.AttrData then
    return 0
  end
  local attrData = itemData.AttrData
  local type = self:GetIsShowEffectByID(ID)
  local str = ""
  local buffID = self.ItemTableReader:GetItemEffectTableDataByID(itemData.Param[1])
  if not buffID then
    return 0
  end
  local OutsideBuffSubModule = self:GetOtherSubModule("OutsideBuff")
  if not OutsideBuffSubModule then
    return 0
  end
  if type == _SP.DataManager.DataEnumTypeConfig.ItemEffectType.Blood then
    local hp = OutsideBuffSubModule:FindHPHealInfo(buffID.BuffList[1])
    if hp.HealValue and 0 ~= hp.HealValue then
      return hp.HealValue
    elseif hp.HealRatio and 0 ~= hp.HealRatio then
      local hpRatio = hp.HealRatio / 10000
      return hpRatio
    else
      _SP.Logger.LogWarn("s_Common_Bag_ItemShow:GetShowEffectValueByID  HP HPPercent is nil ID:  " .. ID)
      return 0
    end
  elseif type == _SP.DataManager.DataEnumTypeConfig.ItemEffectType.LiquidSilver then
    local LiquidSilver = OutsideBuffSubModule:GetBuffTemporaryLiquidInfo(buffID.BuffList[1])
    return LiquidSilver
  elseif type == _SP.DataManager.DataEnumTypeConfig.ItemEffectType.PermanentLiquid then
    local Liquid = OutsideBuffSubModule:FindPermanentLiquidHealInfo(buffID.BuffList[1])
    if not Liquid or 0 == _SP.SPUtil.CountTableNum(Liquid) then
      return nil
    else
      return Liquid
    end
  end
end

function s_Common_Bag_ItemShow:GetMainEffectDescTextByID(ID)
  local itemData = self.ItemTableReader:GetReadonlyItemInfoById(ID)
  if not itemData then
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow:GetMainEffectDescTextByID GetReadonlyItemInfoById ItemData is nil ID: " .. ID)
    return ""
  end
  local AttrData = itemData.AttrData
  local BuffList = AttrData and AttrData.BuffList
  local BuffID = BuffList and BuffList[1]
  if not BuffID then
    return ""
  end
  local OutsideBuffModule = self:GetOtherSubModule("OutsideBuff")
  if not OutsideBuffModule then
    return ""
  end
  return OutsideBuffModule:GetBuffDescText(BuffID) or ""
end

function s_Common_Bag_ItemShow:GetIsShowTeamByID(ID)
  local retVal = self.ItemTableReader:GetItemUseType(ID)
  if retVal then
    if retVal.bSelectCharacter then
      return false
    else
      return true
    end
  else
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow:GetIsShowTeam retVal is nil")
    return false
  end
end

function s_Common_Bag_ItemShow:GetIsSatietyByID(ID)
  local retVal = self.ItemTableReader:GetItemUseType(ID)
  if retVal then
    return retVal.bShowSatiety
  end
end

function s_Common_Bag_ItemShow:GetSatietyValueByID(ID)
  local itemData = self.ItemTableReader:GetReadonlyItemInfoById(ID)
  if itemData then
    if itemData.AttrData and itemData.AttrData.Satiety then
      return itemData.AttrData.Satiety
    else
      _SP.Logger.LogWarn("s_Common_Bag_ItemShow:GetSatietyValueByID ItemData.AttrData.Satiety is nil ID:  " .. ID)
      return 0
    end
  else
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow:GetSatietyValueByID GetItemInfoById  ItemData. is nil ID:  " .. ID)
  end
end

function s_Common_Bag_ItemShow:GetIsShowByID(ID)
  local itemData = self.ItemTableReader:GetReadonlyItemInfoById(ID)
  if not itemData then
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow:GetIsShowByID GetItemInfoById  ItemData. is nil ID:  " .. ID)
    return false
  end
  if itemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyAttr then
    return true
  else
    return false
  end
end

function s_Common_Bag_ItemShow:OpenItemUsePopup(ItemData)
  local ItemID = ItemData and (ItemData.item_id or ItemData.ItemID)
  if not ItemID then
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow:OpenItemUsePopup invalid item data")
    return
  end
  local ParamData = {
    ItemID = ItemID,
    CurrentTabName = self:GetCurrentTabName()
  }
  if ItemData.expire_time then
    ParamData.expire_time = ItemData.expire_time
  end
  _SP.SystemFunctionController:SwitchGroupByUserOperation(self.SubModuleConfig.ItemUseGroupName, ParamData)
end

function s_Common_Bag_ItemShow:OnConstruct()
  self.RefreshPanelDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TimedItemCountdownRefreshDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bTimedItemCountdownEnabled = false
  self.bBroadcastingTimedItemCountdown = false
  self._TimedItemCountdownElapsed = 0
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator : PlayerDetailDataModule is nil")
    return
  end
  self.BagDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not self.BagDataSystem then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator : BagDataSystem is nil")
    return
  end
  self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReader then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator : ItemTableReader is nil")
    return
  end
  self.CharacterData = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterData then
    _SP.Logger.LogWarn("s_CSM_RoleManager_CharacterOperator : CharacterData is nil")
    return
  end
  local filterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable)
  for _, v in pairs(filterTable) do
    if 1 == v.Index then
      self.CurFilterType = v.FilterType
      self.filterType = v.ID
    end
  end
  self.CurFilterCurrencyList = {}
  self.itemChangeBindID = self.BagDataSystem:RegisterOnBagItemChanged(self, self.OnItemDataChanged)
  self.TimedItemStateChangedBindID = self.BagDataSystem:RegisterOnTimedItemStateChanged(self, self.OnTimedItemStateChanged)
  self.HPChangeBindID = self.CharacterData:RegisterOnHPChange(self, self.OnCharacterHPChange)
  self.characterHPcache = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function s_Common_Bag_ItemShow:OnInitialize()
  self.ItemFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable)
  self.P_BagTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BagTable)
  self.BagWidgetOpen = false
  self.itemList = {}
  self.itemShowList = {}
  self.roleEnergyList = {}
  self.filterSortType = {}
  self.filterSortOrderType = {}
  self.CurFilterItemList = {}
  self:UpdateItemList()
  self.EquipmentFilterDataMap = {}
end

function s_Common_Bag_ItemShow:GetMaxBagCell(FilterType)
  for _, v in pairs(self.P_BagTable) do
    if v.BagFilterType == FilterType then
      return v.MaxCell
    end
  end
  if self.P_BagTable[1] then
    return self.P_BagTable[1].MaxCell or 0
  end
  return 0
end

function s_Common_Bag_ItemShow:OnLeaveBagWidget()
  local ViewModel = self.ParentSubModule:GetViewModel()
  if ViewModel and ViewModel.bIsFadeSwitch == true then
    _SP.Logger.Log("s_Common_Bag_ItemShow:OpenBagWidget Current is in switch")
    return
  end
  self.BagWidgetOpen = true
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
    if PopupSystem then
      PopupSystem:OnCloseDialog()
    else
      _SP.Logger.LogWarn("s_Common_Bag_ItemShow : PopupSystem is nil")
    end
  else
    _SP.Logger.LogWarn("s_Common_Bag_ItemShow : Popup is nil")
  end
  self:TrackDataReport_Bag_BagExit({})
  self:OnExitShow()
end

function s_Common_Bag_ItemShow:OnExitShow()
  self.BagWidgetOpen = false
  self.ParentSubModule:TryExitSystem()
end

function s_Common_Bag_ItemShow:OnDeleteCharacterHPcache()
  self.characterHPcache = {}
end

function s_Common_Bag_ItemShow:OnGetRoleBloodIcon(Path)
  return self.roleEnergyList[Path]
end

function s_Common_Bag_ItemShow:OnUnInitialize()
  self:SetTimedItemCountdownEnabled(false)
  self.TimedItemCountdownRefreshDelegate:RemoveAll()
  self.materialList = {}
  self.taskList = {}
  self.bagItemList = {}
  self.BagDataSystem:UnRegisterOnBagItemChanged(self.itemChangeBindID)
  if self.TimedItemStateChangedBindID then
    self.BagDataSystem:UnRegisterOnTimedItemStateChanged(self.TimedItemStateChangedBindID)
    self.TimedItemStateChangedBindID = nil
  end
  self.CharacterData:UnRegisterOnHPChange(self.HPChangeBindID)
  self.EquipmentFilterDataMap = nil
  self.PlayerDetailDataModule = nil
  self.CurSubIndex = nil
end

function s_Common_Bag_ItemShow:_GetTimedItemConfig()
  return self.ParentSubModule.SubModuleConfig.TimedItem
end

function s_Common_Bag_ItemShow:RegisterTimedItemCountdownRefresh(LuaObject, Callback)
  return self.TimedItemCountdownRefreshDelegate:Register(LuaObject, Callback)
end

function s_Common_Bag_ItemShow:UnRegisterTimedItemCountdownRefresh(RegisterID)
  self.TimedItemCountdownRefreshDelegate:UnRegister(RegisterID)
end

function s_Common_Bag_ItemShow:SetTimedItemCountdownEnabled(bEnabled)
  if self.bTimedItemCountdownEnabled == bEnabled then
    return
  end
  self.bTimedItemCountdownEnabled = bEnabled
  self._TimedItemCountdownElapsed = 0
end

function s_Common_Bag_ItemShow:RequestTimedItemCountdownRefresh()
  if self.bBroadcastingTimedItemCountdown then
    return
  end
  self.bBroadcastingTimedItemCountdown = true
  local NowTime
  if _SP.GameTimeClockSystem:IsServerTimeValid() then
    NowTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  end
  self.TimedItemCountdownRefreshDelegate:Broadcast(NowTime)
  self.bBroadcastingTimedItemCountdown = false
end

function s_Common_Bag_ItemShow:OnCoreTick(DeltaTime)
  if not self.bTimedItemCountdownEnabled then
    return
  end
  local Interval = self:_GetTimedItemConfig().TickIntervalSeconds
  self._TimedItemCountdownElapsed = self._TimedItemCountdownElapsed + DeltaTime
  if Interval > self._TimedItemCountdownElapsed then
    return
  end
  self._TimedItemCountdownElapsed = self._TimedItemCountdownElapsed % Interval
  self:RequestTimedItemCountdownRefresh()
end

function s_Common_Bag_ItemShow:UseItemByInstance(itemData, characterID)
  if not self.PlayerDetailDataModule or type(itemData) ~= "table" then
    return false
  end
  return self.PlayerDetailDataModule:UseItemWithCharacterID(itemData, characterID)
end

function s_Common_Bag_ItemShow:FormatTimedItemRemainingTime(remainingSeconds)
  local TimedConfig = self:_GetTimedItemConfig()
  local RemainingTime = math.max(math.floor(remainingSeconds), TimedConfig.Zero)
  local TimeValue, TimeFormat
  if RemainingTime >= TimedConfig.SecondsPerDay then
    TimeValue = math.floor(RemainingTime / TimedConfig.SecondsPerDay)
    TimeFormat = TimedConfig.SingleUnitTimeFormat.Day
  elseif RemainingTime >= TimedConfig.SecondsPerHour then
    TimeValue = math.floor(RemainingTime / TimedConfig.SecondsPerHour)
    TimeFormat = TimedConfig.SingleUnitTimeFormat.Hour
  elseif RemainingTime >= TimedConfig.SecondsPerMinute then
    TimeValue = math.floor(RemainingTime / TimedConfig.SecondsPerMinute)
    TimeFormat = TimedConfig.SingleUnitTimeFormat.Minute
  else
    TimeValue = RemainingTime
    TimeFormat = TimedConfig.SingleUnitTimeFormat.Second
  end
  local TimeTag = string.format(TimeFormat, TimeValue)
  return _SP.RichTextUtil.TryRichTextConversation(TimeTag)
end

function s_Common_Bag_ItemShow:OnSetCurFilterType(CurFilterType)
  self.CurFilterType = CurFilterType
end

function s_Common_Bag_ItemShow:OnGetCurFilterType()
  return self.CurFilterType
end

function s_Common_Bag_ItemShow:OnSetCurSubIndex(CurSubIndex)
  self.CurSubIndex = CurSubIndex
end

function s_Common_Bag_ItemShow:OnGetCurSubIndex()
  return self.CurSubIndex
end

function s_Common_Bag_ItemShow:GetSlotBySubIndex()
  if not self.CurSubIndex or self.filterType ~= _SP.DataManager.DataEnumTypeConfig.FilterType.Equip then
    return
  end
  local SubfilterData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SubItemFilterTable)
  return SubfilterData[self.CurSubIndex] and SubfilterData[self.CurSubIndex].FilterValue
end

function s_Common_Bag_ItemShow:OnItemDataChanged(newItemDataList, msgReason, operation)
  self:UpdateItemList()
  if "Remove" ~= operation then
    self:UpdateItemChangeRedDot(newItemDataList)
  end
  self.RefreshPanelDelegate:Broadcast()
end

function s_Common_Bag_ItemShow:_RemoveTimedItemsFromListCache(itemList, groupKeySet)
  if type(itemList) ~= "table" then
    return false
  end
  local ItemCount = #itemList
  if ItemCount <= 0 then
    return false
  end
  local bChanged = false
  local WriteIndex = 1
  for ReadIndex = 1, ItemCount do
    local ItemData = itemList[ReadIndex]
    local GroupKey = self.BagDataSystem and self.BagDataSystem:GetTimedItemGroupKey(ItemData) or nil
    if GroupKey and groupKeySet[GroupKey] then
      bChanged = true
    else
      itemList[WriteIndex] = ItemData
      WriteIndex = WriteIndex + 1
    end
  end
  for ClearIndex = ItemCount, WriteIndex, -1 do
    itemList[ClearIndex] = nil
  end
  return bChanged
end

function s_Common_Bag_ItemShow:_RemoveTimedItemsFromShowList(groupKeyList)
  local GroupKeySet = {}
  for _, GroupKey in ipairs(groupKeyList or {}) do
    GroupKeySet[GroupKey] = true
  end
  if next(GroupKeySet) == nil then
    return false
  end
  local bChanged = self:_RemoveTimedItemsFromListCache(self.itemShowList, GroupKeySet)
  bChanged = self:_RemoveTimedItemsFromListCache(self.CurFilterItemList, GroupKeySet) or bChanged
  return bChanged
end

function s_Common_Bag_ItemShow:OnTimedItemStateChanged(event)
  if not event then
    return
  end
  if event.reason == "DataChanged" then
    return
  end
  if event.reason == "Expired" or event.reason == "TimeInvalid" then
    if self:_RemoveTimedItemsFromShowList(event.item_group_key_list) then
      self:BroadcastRefreshPanel()
    end
    return
  end
  self:UpdateItemList(self:GetSlotBySubIndex(self.CurSubIndex))
  self:BroadcastRefreshPanel()
end

function s_Common_Bag_ItemShow:OnCharacterHPChange(characterID, newHP)
  if self.characterHPcache[characterID] == nil then
    self.characterHPcache[characterID] = newHP
    return
  end
  self.characterHPcache[characterID] = newHP
end

function s_Common_Bag_ItemShow:UpdateItemList(Slot)
  self.itemShowList = {}
  self.CurFilterItemList = {}
  self:SortItemList(Slot)
end

function s_Common_Bag_ItemShow:SortTable(itemShowList)
  table.sort(itemShowList, function(a, b)
    local rareA = a.Rare or 0
    local rareB = b.Rare or 0
    local itemNumA = a.item_num or 0
    local itemNumB = b.item_num or 0
    local itemIDA = a.item_id or 0
    local itemIDB = b.item_id or 0
    if rareA == rareB then
      if itemNumA == itemNumB then
        return itemIDA < itemIDB
      else
        return itemNumA > itemNumB
      end
    else
      return rareA > rareB
    end
  end)
end

function s_Common_Bag_ItemShow:GetFilterByFilterType(FilterType)
  return self.BagDataSystem:GetFilterData(FilterType)
end

function s_Common_Bag_ItemShow:SetFilterSortRule(FilterType, RuleID)
  self.BagDataSystem:UpdateFilterSortRule(FilterType, RuleID)
  self:RefreshSortDataBySlot()
end

function s_Common_Bag_ItemShow:SetFilterSortOrderType(FilterType, SortOrder)
  self.BagDataSystem:UpdateFilterSortOrderType(FilterType, SortOrder)
  self:RefreshSortDataBySlot()
end

function s_Common_Bag_ItemShow:RefreshSortDataBySlot()
  self:UpdateItemList(self:GetSlotBySubIndex(self.CurSubIndex))
  self:DoFilterBaseEquipData()
  self.RefreshPanelDelegate:Broadcast()
end

function s_Common_Bag_ItemShow:GetRecoverItemNum(RecoverType)
  local table = self.CurFilterItemList
  local num = 0
  for _, v in pairs(table) do
    local type = self:GetIsShowEffectByID(v.item_id)
    if type == RecoverType then
      local ItemNum = self.BagDataSystem:GetItemNumByID(v.item_id)
      num = num + ItemNum
    end
  end
  return num
end

function s_Common_Bag_ItemShow:SetFilterRule(FilterType, FilterTable)
  self.BagDataSystem:SetFilterRule(FilterType, FilterTable)
  self:RefreshSortData()
end

function s_Common_Bag_ItemShow:GetFilterRule(FilterType)
  return self.BagDataSystem:GetFilterRule(FilterType)
end

function s_Common_Bag_ItemShow:GetItemListLength(FilterType)
  if FilterType == self.filterType then
    local len = #self.CurFilterItemList
    return len
  end
  return 0
end

function s_Common_Bag_ItemShow:GetFilterSystem()
  if self.FilterSystem ~= nil then
    return self.FilterSystem
  end
  return nil
end

function s_Common_Bag_ItemShow:UpdateFilterSortRule(ItemFilterRuleID)
  self.BagDataSystem:UpdateFilterSortRule(self.filterType, ItemFilterRuleID)
  self:RefreshSortData()
end

function s_Common_Bag_ItemShow:UpdateFilterSortOrder(ItemFilterSortOrderType)
  self.BagDataSystem:UpdateFilterSortOrder(self.filterType, ItemFilterSortOrderType)
  self:RefreshSortData()
end

function s_Common_Bag_ItemShow:RefreshSortData()
  self:UpdateItemList()
  self.RefreshPanelDelegate:Broadcast()
end

function s_Common_Bag_ItemShow:ClearEffectFilter()
  local FilterSystem = self:GetFilterSystem()
  if nil ~= FilterSystem then
    return FilterSystem:ClearEffectFilter()
  end
end

function s_Common_Bag_ItemShow:GetMainFilterType()
  local Data = self.ItemFilterTable[self.filterType]
  if nil ~= Data then
    return Data.FilterType
  end
  return _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation
end

function s_Common_Bag_ItemShow:SortItemList(Slot)
  self.itemShowList = {}
  self.CurFilterItemList = {}
  local copy = self.BagDataSystem:SortItemList(self.filterType, Slot)
  local MotiveFilter
  if self:GetMainFilterType() == _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation then
    MotiveFilter = self.PlayerDetailDataModule:MakeBagMotiveDataFilter()
  end
  for _, v in ipairs(copy) do
    if nil == MotiveFilter or MotiveFilter(v) then
      self.itemShowList[#self.itemShowList + 1] = v
    end
  end
  local EquippedItems = {}
  local UnequippedItems = {}
  for _, ItemData in ipairs(self.itemShowList) do
    local Data = ItemData.EquipmentData or ItemData.MotiveData
    local OwnerID = Data and (Data.OwnerUID or Data.OwnerInstID) or 0
    if 0 ~= OwnerID then
      EquippedItems[#EquippedItems + 1] = ItemData
    else
      UnequippedItems[#UnequippedItems + 1] = ItemData
    end
  end
  for _, ItemData in ipairs(UnequippedItems) do
    EquippedItems[#EquippedItems + 1] = ItemData
  end
  self.itemShowList = EquippedItems
  local FilterItems = self.BagDataSystem:GetAllItemListByFilterType(self.filterType)
  for _, v in pairs(FilterItems) do
    self.CurFilterItemList[#self.CurFilterItemList + 1] = v
  end
end

function s_Common_Bag_ItemShow:UpdateConsumMaterialFilter()
  local ParamData = {
    IsShowNum = true,
    LuaObject = self,
    Function = self.ConsumMaterialFilterCallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("ConsumableFilterUI", ParamData)
end

function s_Common_Bag_ItemShow:ConsumMaterialFilterCallBack(filterIDs)
  self:SetFilterRule(self:OnGetMainFilterType(), filterIDs)
end

function s_Common_Bag_ItemShow:UpdateMotivationFilter()
  local ParamData = {
    CurInstID = nil,
    IsBag = true,
    LuaObject = self,
    Function = self.MotivationFilterCallBack
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation("MotiveFilterUI", ParamData)
end

function s_Common_Bag_ItemShow:MotivationFilterCallBack(filterIDs)
  self.PlayerDetailDataModule:SetBagMotiveFilterMap(filterIDs)
  self:RefreshSortData()
end

function s_Common_Bag_ItemShow:OnGetMotiveFilterMap()
  return self.PlayerDetailDataModule:GetBagMotiveFilterMap()
end

function s_Common_Bag_ItemShow:CheckFilter(OutList, Data)
  local FilterTypeList = self:GetFilterRule(self.filterType)
  local motiveTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveTable)
  if _SP.SPUtil.CountTableNum(FilterTypeList) > 0 then
    for ID, Value in pairs(FilterTypeList) do
      local Type = 0
      local RuleData = self.ItemTableReader:GetItemFilterRuleDataById(Value)
      local FilterType = self.ItemTableReader:GetItemFilterDataById(RuleData.FilterID).FilterType
      if FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.ConsumMaterial then
        Type = self:GetIsShowEffectByID(Data.item_id)
      elseif FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation and nil ~= motiveTable then
        local motiveData = motiveTable[Data.item_id]
        if nil ~= motiveData then
          Type = motiveData.Identity
        end
      end
      if Type == RuleData.FilterTypeValue then
        OutList[#OutList + 1] = Data
        break
      end
    end
  else
    OutList[#OutList + 1] = Data
  end
end

function s_Common_Bag_ItemShow:OnGetCurrencyType()
  local filterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable)
  if not filterTable then
    return nil
  end
  return filterTable[self.filterType].ShowCurrency
end

function s_Common_Bag_ItemShow:OnGetCurrencyShowNum()
  local filterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable)
  if not filterTable then
    return nil
  end
  return filterTable[self.filterType].ShowNum
end

function s_Common_Bag_ItemShow:CheckItemCanUse()
  local UMG_BagItemInfo_Widget = self.ViewModel:GetWidgetBlueprintObject("UMG_BagItemInfo")
  if UMG_BagItemInfo_Widget and UMG_BagItemInfo_Widget:IsVisible() and UMG_BagItemInfo_Widget.UMG_Common_Button_UseItem:IsVisible() then
    return true
  end
  return false
end

function s_Common_Bag_ItemShow:GetBagMaxCell(type)
  local MaxCell = self.BagDataSystem:GetBagMaxCell(type)
  if MaxCell then
    local CurNum = self:GetItemListLength(self.filterType)
    local ret = {CurNum = CurNum, MaxCell = MaxCell}
    return ret
  end
  return nil
end

function s_Common_Bag_ItemShow:RegisterRedDotLayerByFilterType(FilterID, FilterType)
  local FilterItems = self.BagDataSystem:GetAllItemListByFilterType(FilterID)
  for _, ItemData in pairs(FilterItems) do
    if self.RedDotUIModule then
      self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
        {
          RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_New,
          DynamicId = FilterType
        },
        {
          RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_New,
          DynamicId = ItemData.item_id
        }
      })
      self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
        {
          RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab,
          DynamicId = FilterType
        },
        {
          RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item,
          DynamicId = ItemData.item_id
        }
      })
    end
  end
end

function s_Common_Bag_ItemShow:UpdateItemChangeRedDot(ItemDataList)
  for _, ItemData in pairs(ItemDataList) do
    local ItemFilterType = self.ItemTableReader:GetItemFilterTypeByItemType(ItemData.ShowType)
    if self.RedDotUIModule and ItemFilterType > 0 then
      if 0 == ItemData.RedPointType then
        self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_New,
            DynamicId = ItemFilterType
          },
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_New,
            DynamicId = ItemData.item_id
          }
        })
      elseif 1 == ItemData.RedPointType then
        self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab,
            DynamicId = ItemFilterType
          },
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item,
            DynamicId = ItemData.item_id
          }
        })
      elseif 2 == ItemData.RedPointType then
        self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab,
            DynamicId = ItemFilterType
          },
          {
            RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item,
            DynamicId = ItemData.item_id
          }
        })
      end
    end
  end
end

function s_Common_Bag_ItemShow:MarkItemRedDotRead()
end

function s_Common_Bag_ItemShow:UpdateEquipFilter()
  self:UpdateItemList(self:GetSlotBySubIndex(self.CurSubIndex))
  local EquipmentFilterData = self.EquipmentFilterDataMap[self.filterType] and self.EquipmentFilterDataMap[self.filterType][1]
  local SystemGroupName = self.filterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Equip and "EquipmentFilterUI" or "MainEquipmentFilterUI"
  local ParamData = {
    EquipmentFilterContext = EquipmentFilterData,
    EquipmentDataList = self.itemShowList,
    LuaFunctionName = "EquipmentFilterCallBack",
    LuaObject = self
  }
  _SP.SystemFunctionController:SwitchGroupByUserOperation(SystemGroupName, ParamData)
end

function s_Common_Bag_ItemShow:EquipmentFilterCallBack(OutEquipDataList, EquipmentFilterContext, IsSave, IsDefault)
  if not IsSave then
    self.EquipmentFilterDataMap[self.filterType] = {EquipmentFilterContext, IsDefault}
    self.itemShowList = OutEquipDataList
    self.RefreshPanelDelegate:Broadcast()
  else
    local filterCount = 0
    local suitIDs = {}
    if not IsDefault and EquipmentFilterContext then
      if EquipmentFilterContext.suit_id_list then
        filterCount = filterCount + _SP.SPUtil.CountTableNum(EquipmentFilterContext.suit_id_list)
        for _, suitID in ipairs(EquipmentFilterContext.suit_id_list) do
          suitIDs[#suitIDs + 1] = tostring(suitID)
        end
      end
      if EquipmentFilterContext.main_attribute_list then
        filterCount = filterCount + _SP.SPUtil.CountTableNum(EquipmentFilterContext.main_attribute_list)
      end
      if EquipmentFilterContext.sub_attribute_list then
        filterCount = filterCount + _SP.SPUtil.CountTableNum(EquipmentFilterContext.sub_attribute_list)
      end
    end
    self:TrackDataReport_Bag_BagFilter({
      button_name = "3",
      filter_content = table.concat(suitIDs, ","),
      filter_count = filterCount
    })
  end
end

function s_Common_Bag_ItemShow:GetEquipmentFilterData()
  local EquipmentFilterData = self.EquipmentFilterDataMap[self.filterType]
  if EquipmentFilterData then
    return not EquipmentFilterData[2]
  else
    return false
  end
end

function s_Common_Bag_ItemShow:UpdateBaseEquipDataBySlot(Slot)
  self:UpdateItemList(Slot)
  self:DoFilterBaseEquipData()
  self.RefreshPanelDelegate:Broadcast()
end

function s_Common_Bag_ItemShow:DoFilterBaseEquipData()
  if self.filterType ~= _SP.DataManager.DataEnumTypeConfig.FilterType.Equip and self.filterType ~= _SP.DataManager.DataEnumTypeConfig.FilterType.MainEquip then
    return
  end
  local EquipmentFilterData = self.EquipmentFilterDataMap[self.filterType]
  if EquipmentFilterData and self.PlayerDetailDataModule then
    self.itemShowList = self.PlayerDetailDataModule:FilterEquipmentData(EquipmentFilterData[1], self.itemShowList)
  end
end

function s_Common_Bag_ItemShow:GetCurrentCharacterData()
  return self.PlayerDetailDataModule:GetCurrentCharacterData()
end

function s_Common_Bag_ItemShow:GetCurrentTabName()
  return self.CurFilterType or self:GetMainFilterType() or 0
end

function s_Common_Bag_ItemShow:_BuildItemJsonForTrack()
  if not self.BagDataSystem then
    return ""
  end
  local segs = {}
  local list = self.CurFilterItemList or {}
  for _, v in pairs(list) do
    if v and v.item_id then
      segs[#segs + 1] = tostring(v.item_id) .. ":" .. tostring(v.item_num or 0)
    end
  end
  return table.concat(segs, ",")
end

function s_Common_Bag_ItemShow:_GetOunceReactorCntForTrack()
  if self:GetCurrentTabName() ~= _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation then
    return 0, 0
  end
  local currencyList = self:OnGetCurrencyType()
  local ounceType = currencyList and currencyList[1]
  local reactorType = currencyList and currencyList[2]
  local ounceCnt = tonumber(ounceType and self.BagDataSystem:GetMoneyCountByType(ounceType) or 0) or 0
  local reactorCnt = tonumber(reactorType and self.BagDataSystem:GetMoneyCountByType(reactorType) or 0) or 0
  return ounceCnt, reactorCnt
end

function s_Common_Bag_ItemShow:TrackDataReport_Bag_BagEnter(Params)
  Params = Params or {}
  if not self.BagDataSystem then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Bag")
  event_data.current_tab = tostring(self:GetCurrentTabName())
  event_data.from_tab = tostring(Params.from_tab or event_data.current_tab)
  local usedSlots = self.CurFilterItemList and _SP.SPUtil.CountTableNum(self.CurFilterItemList) or 0
  event_data.capacity_limit = tonumber(self:GetMaxBagCell(self.CurFilterType) or 0)
  event_data.used_slots = tonumber(usedSlots)
  event_data.item_json = tostring(self:_BuildItemJsonForTrack())
  event_data.ounce_cnt, event_data.reactor_cnt = self:_GetOunceReactorCntForTrack()
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Bag, config.SubCategoryType.Bag_Enter, event_data)
end

function s_Common_Bag_ItemShow:TrackDataReport_Bag_BagExit(Params)
  Params = Params or {}
  if not self.BagDataSystem then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Bag") or -1
  event_data.current_tab = tostring(self:GetCurrentTabName())
  local usedSlots = self.CurFilterItemList and _SP.SPUtil.CountTableNum(self.CurFilterItemList) or 0
  event_data.capacity_limit = tonumber(self:GetMaxBagCell(self.CurFilterType) or 0)
  event_data.used_slots = tonumber(usedSlots)
  event_data.item_json = tostring(self:_BuildItemJsonForTrack())
  event_data.ounce_cnt, event_data.reactor_cnt = self:_GetOunceReactorCntForTrack()
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Bag, config.SubCategoryType.Bag_Exit, event_data)
end

function s_Common_Bag_ItemShow:TrackDataReport_Bag_BagSortClick(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(self:GetCurrentTabName())
  event_data.sort_type = tostring(Params.sort_type or "")
  event_data.sort_content = tostring(Params.sort_content or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Bag_Sort_Click, event_data)
end

function s_Common_Bag_ItemShow:TrackDataReport_Bag_BagFilter(Params)
  Params = Params or {}
  if not Params.button_name then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(self:GetCurrentTabName())
  event_data.button_name = tostring(Params.button_name)
  event_data.filter_content = tostring(Params.filter_content or "")
  event_data.filter_count = tonumber(Params.filter_count or 0)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Bag_Filter, event_data)
end

function s_Common_Bag_ItemShow:TrackDataReport_Bag_BagUpgradeClick(Params)
  Params = Params or {}
  if not Params.button_name or not Params.item_id then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(self:GetCurrentTabName())
  event_data.button_name = tostring(Params.button_name)
  event_data.item_id = tonumber(Params.item_id)
  event_data.item_quality = tonumber(Params.item_quality or 0)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Bag_Upgrade_Click, event_data)
end

function s_Common_Bag_ItemShow:TrackDataReport_Bag_BagDecomposeClick(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(self:GetCurrentTabName())
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Bag_Decompose_Click, event_data)
end

function s_Common_Bag_ItemShow:TrackDataReport_Bag_ItemGainWayClick(Params)
  Params = Params or {}
  if not Params.item_id then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(self:GetCurrentTabName())
  event_data.item_id = tonumber(Params.item_id)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Item_Gain_Way_Click, event_data)
end

function s_Common_Bag_ItemShow:TrackDataReport_Bag_ItemLockSuccess(Params)
  Params = Params or {}
  if not Params.item_id or not Params.after_status then
    return
  end
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.current_tab = tostring(self:GetCurrentTabName())
  event_data.item_id = tonumber(Params.item_id)
  event_data.item_id_uid = tonumber(Params.item_id_uid or 0)
  event_data.item_quality = tonumber(Params.item_quality or 0)
  event_data.after_status = tostring(Params.after_status)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Bag, config.SubCategoryType.Item_Lock_Success, event_data)
end

return s_Common_Bag_ItemShow

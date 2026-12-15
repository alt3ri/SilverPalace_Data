local s_CSM_SUIV2_StoreUI_GiftGoods = _SP.MakeClass("Module/CommonSubModule/SubModule_StoreUIV2/ModuleSystem/MainSystem/s_CSM_SUIV2_StoreUI_SpecificSystemBase")
s_CSM_SUIV2_StoreUI_GiftGoods.GoodsBoxType = "Gift"

function s_CSM_SUIV2_StoreUI_GiftGoods:OnConstruct(waitingList)
  self.SysStoreUI = self.ParentSubModule:GetSubModuleSystem("CommonSys")
  self.SysUtilUI = self.ParentSubModule:GetSubModuleSystem("StoreUI_Util")
  self.SysPopupUI = self.ParentSubModule:GetSubModuleSystem("StoreUI_Popup")
  self.CurSubTabIndex = -1
  self.SubTabIndexToSubStoreIDMap = {}
  self.GoodsEntryIndexToGoodsIDMap = {}
  self.GoodsIdToEntryIndexMap = {}
  self._SubTabRedDotRegisterIds = {}
  self._NewSubTabRedDotRegisterIds = {}
  self.MainController = nil
  self.StoreID = nil
  self.CurGoodsListWidgetName = nil
  self.DefaultGoodsListWidgetName = nil
  self.bGoodsDataReady = false
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnInitChargeType()
  self.ChargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.StoreGift
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnInitialize(waitingList)
  self:OnInitChargeType()
  local StoreModule = _SP.ModuleManager.CurrentModule.SubModules.StoreModule
  if not StoreModule then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_GiftGoods:OnInitialize StoreModule is nil (%s)", tostring(self.SubSystemName))
    return
  end
  self.StoreModule = StoreModule
  local GoodsConfig = self.ParentSubModule.SubModuleConfig.ChargeTypeGoodsConfig
  local MyConfig = GoodsConfig and GoodsConfig[self.ChargeType]
  self.DefaultGoodsListWidgetName = MyConfig and MyConfig.WidgetName or nil
  self.CurGoodsListWidgetName = self.DefaultGoodsListWidgetName
  self.HandleStoreUpdate = StoreModule:RegisterOnStoreDataUpdate(self, self.OnStoreInfoUpdate)
  self.HandleStoreDataChange = StoreModule:RegisterOnStoreDataChange(self, self.OnStoreDataChange)
  self.HandleStorePayResult = StoreModule:RegisterOnStorePayResult(self, self.OnPayResultReturn)
  self.HandleStoreShipped = StoreModule:RegisterOnStoreShipped(self, self.OnShippedReturn)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnInitializeNetworkData(waitingList)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnActive()
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnClear(waitingList)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnUnInitialize()
  local StoreModule = self.StoreModule
  if StoreModule then
    if self.HandleStoreUpdate then
      StoreModule:UnRegisterOnStoreDataUpdate(self.HandleStoreUpdate)
      self.HandleStoreUpdate = nil
    end
    if self.HandleStoreDataChange then
      StoreModule:UnRegisterOnStoreDataChange(self.HandleStoreDataChange)
      self.HandleStoreDataChange = nil
    end
    if self.HandleStorePayResult then
      StoreModule:UnRegisterOnStorePayResult(self.HandleStorePayResult)
      self.HandleStorePayResult = nil
    end
    if self.HandleStoreShipped then
      StoreModule:UnRegisterOnStoreShipped(self.HandleStoreShipped)
      self.HandleStoreShipped = nil
    end
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnActivateByTab(StoreID, SubStoreID)
  self.bGoodsDataReady = false
  self:RequestStoreData()
  self.StoreID = StoreID
  self:BuildSubStoreIdsToMap()
  local TargetSubTabIndex = 0
  if nil ~= SubStoreID then
    local Idx = self:GetSubTabIndexBySubStoreId(SubStoreID)
    if nil ~= Idx then
      TargetSubTabIndex = Idx
    end
  end
  self:OnActivateBySubPage(TargetSubTabIndex)
  self:PushMainTabActivated()
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnDeActivateByTab()
  self:UnRegisterSubTabRedDot()
  if self.MainController then
    self.MainController:ClearMountedGoodsList()
  end
  self:ReleaseStoreData()
  self.CurSubTabIndex = -1
  self.SubTabIndexToSubStoreIDMap = {}
  self.GoodsEntryIndexToGoodsIDMap = {}
  self.GoodsIdToEntryIndexMap = {}
  self.MainController = nil
  self.StoreID = nil
  self.CurGoodsListWidgetName = self.DefaultGoodsListWidgetName
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnActivateBySubPage(SubTabIndex)
  if self:GetSubTabCount() < 1 then
    self:OnDeActivateBySubPage()
    self:SetCurSubTabIndex(-1)
    local Main = self:GetMainUMGController()
    if Main then
      Main:ClearMountedGoodsList()
      Main:SetEmptyPlaceholderVisible(true)
    end
    self:UpdateMainShopBg()
    return
  end
  self:SetCurSubTabIndex(SubTabIndex)
  self:RebuildCurGoodsIdMap()
  self:ResolveCurGoodsListWidgetName()
  if self.bGoodsDataReady then
    self:RefreshGoodsList(true)
  else
    local Main = self:GetMainUMGController()
    if Main then
      Main:ClearMountedGoodsList()
      Main:SetEmptyPlaceholderVisible(false)
    end
  end
  self:UpdateMainShopBg()
  self:UpdateMainCurrency()
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnDeActivateBySubPage()
  self.GoodsEntryIndexToGoodsIDMap = {}
  self.GoodsIdToEntryIndexMap = {}
end

function s_CSM_SUIV2_StoreUI_GiftGoods:RequestStoreData()
  if self.StoreModule then
    self.StoreModule:OpenStore(self.ChargeType)
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:ReleaseStoreData()
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurChargeType()
  return self.ChargeType
end

function s_CSM_SUIV2_StoreUI_GiftGoods:BuildSubStoreIdsToMap()
  if not self.StoreModule or not self.StoreID then
    return
  end
  local SortSubStoreIds = self:GetCurSortedSubStoreIDs()
  if not SortSubStoreIds then
    return
  end
  self.SubTabIndexToSubStoreIDMap = {}
  for index, value in ipairs(SortSubStoreIds) do
    self.SubTabIndexToSubStoreIDMap[index - 1] = value
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurSortedSubStoreIDs()
  if not self.StoreModule or not self.StoreID then
    return nil
  end
  local SubStoreIDs = self.StoreModule:GetSortedSubIDs(self.StoreID)
  local VisibleSubStoreIDs = {}
  local InsertIndex = 1
  for _, SubStoreID in ipairs(SubStoreIDs) do
    if self.SysStoreUI and self.SysStoreUI:IsSubStoreVisible(SubStoreID) then
      VisibleSubStoreIDs[InsertIndex] = SubStoreID
      InsertIndex = InsertIndex + 1
    end
  end
  return VisibleSubStoreIDs
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetSubTabCount()
  local SortSubStoreIds = self:GetCurSortedSubStoreIDs()
  return SortSubStoreIds and _SP.SPUtil.CountTableNum(SortSubStoreIds) or 0
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetSubStoreIdByTabIndex(SubTabIndex)
  return self.SubTabIndexToSubStoreIDMap[SubTabIndex]
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetSubTabIndexBySubStoreId(SubStoreID)
  if not SubStoreID then
    return nil
  end
  for SubTabIndex, LocalSubStoreID in pairs(self.SubTabIndexToSubStoreIDMap) do
    if LocalSubStoreID == SubStoreID then
      return SubTabIndex
    end
  end
  return nil
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurSubStoreId()
  return self:GetSubStoreIdByTabIndex(self.CurSubTabIndex)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurSubStoreInfo()
  return self.SysStoreUI:GetSubStoreInfoById(self:GetCurSubStoreId())
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetSingleSubStoreInfoBySubTabIndex(SubTabIndex)
  local TargetSubStoreID = self:GetSubStoreIdByTabIndex(SubTabIndex)
  if not TargetSubStoreID then
    return nil
  end
  return self.SysStoreUI:GetSubStoreInfoById(TargetSubStoreID)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:SetCurSubTabIndex(SubTabIndex)
  self.CurSubTabIndex = SubTabIndex
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurSubTabIndex()
  return self.CurSubTabIndex
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurShowCurrencyList()
  return self.SysStoreUI:GetSubStoreShowCurrencyList(self:GetCurSubStoreId())
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnUnlockConditionChange(UnlockConditionID)
  if self:HasTargetUnlockCondition(UnlockConditionID) then
    self:_RebuildSubTabsKeepSelection()
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnSystemFunctionEnableChange(SystemFunctionType)
  if self:HasTargetSystemFunctionType(SystemFunctionType) then
    self:_RebuildSubTabsKeepSelection()
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:_RebuildSubTabsKeepSelection()
  local AvailableSubStoreIDs = self:GetCurSortedSubStoreIDs()
  local CurSubStoreID = self:GetCurSubStoreId()
  self:BuildSubStoreIdsToMap()
  local bCurStillVisible = false
  for _, SubStoreID in ipairs(AvailableSubStoreIDs or {}) do
    if SubStoreID == CurSubStoreID then
      bCurStillVisible = true
      break
    end
  end
  if bCurStillVisible then
    self:SetCurSubTabIndex(self:GetSubTabIndexBySubStoreId(CurSubStoreID))
  else
    self:OnActivateBySubPage(0)
  end
  local Main = self:GetMainUMGController()
  if Main then
    Main:RefreshSubTabListCount()
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurSortedGoodsList()
  local CurSubStoreId = self:GetCurSubStoreId()
  if not CurSubStoreId then
    return nil
  end
  local ChargeType = self:GetCurChargeType()
  if not ChargeType then
    return nil
  end
  return self:GetGoodsBySubTab(ChargeType, CurSubStoreId)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetGoodsBySubTab(ChargeType, SubStoreID)
  if not self.StoreModule then
    return nil
  end
  return self.StoreModule:GetGoodsBySubTab(ChargeType, SubStoreID)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurRawGoodsInfoById(GoodsID)
  if not self.StoreModule then
    return nil
  end
  local ChargeType = self:GetCurChargeType()
  if not ChargeType then
    return nil
  end
  return self.StoreModule:GetGoodsByID(ChargeType, GoodsID)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:RebuildCurGoodsIdMap()
  local GoodsList = self:GetCurSortedGoodsList()
  if not GoodsList then
    self.GoodsEntryIndexToGoodsIDMap = {}
    self.GoodsIdToEntryIndexMap = {}
    return
  end
  local GoodsIdSort, GoodsIdReverse = {}, {}
  for index, GoodsInfo in ipairs(GoodsList) do
    local GoodsId = GoodsInfo.GoodsId or GoodsInfo.ID
    if GoodsId then
      GoodsIdSort[index - 1] = GoodsId
      GoodsIdReverse[GoodsId] = index - 1
    end
  end
  self.GoodsEntryIndexToGoodsIDMap = GoodsIdSort
  self.GoodsIdToEntryIndexMap = GoodsIdReverse
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurGoodsIdByIndex(Index)
  return self.GoodsEntryIndexToGoodsIDMap[Index]
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurGoodsIndexById(GoodsID)
  return self.GoodsIdToEntryIndexMap[GoodsID]
end

function s_CSM_SUIV2_StoreUI_GiftGoods:GetCurGoodsCount()
  if not self.GoodsEntryIndexToGoodsIDMap then
    return nil
  end
  return _SP.SPUtil.CountTableNum(self.GoodsEntryIndexToGoodsIDMap)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:MakeSingleGoodsInfo(EntryIndex)
  local CurGoodId = self:GetCurGoodsIdByIndex(EntryIndex)
  if not CurGoodId then
    return nil
  end
  local RawInfo = self:GetCurRawGoodsInfoById(CurGoodId)
  return self:OnBuildGoodsInfo(RawInfo)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:CopyRawGoodsInfo(RawGoodsInfo)
  if not RawGoodsInfo then
    return nil
  end
  local Info = {}
  for Key, Value in pairs(RawGoodsInfo) do
    Info[Key] = Value
  end
  return Info
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnBuildGoodsInfo(RawGoodsInfo)
  local Info = self:CopyRawGoodsInfo(RawGoodsInfo)
  if not Info then
    return nil
  end
  local GoodsID = RawGoodsInfo.GoodsId or RawGoodsInfo.ID
  local GoodsCfg = GoodsID and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_StoreTable_Gift, GoodsID) or nil
  if GoodsCfg then
    Info.Tag_Recommend = GoodsCfg.Tag_Recommend
    Info.Tag_Discount = GoodsCfg.Tag_Discount
    Info.Tag_CP_Original = GoodsCfg.Tag_CP_Original
    Info.Tag_CP_On_Sale = GoodsCfg.Tag_CP_On_Sale
    Info.Icon_Path = GoodsCfg.Icon_Path
    Info.Sold_Out_Display = GoodsCfg.Sold_Out_Display or _SP.DataManager.DataEnumTypeConfig.SoldOutDisplayType.Disappear
    Info.Bg_Rank_Type = GoodsCfg.Bg_Rank_Type
  end
  local ItemTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, Info.ItemId)
  if nil ~= ItemTableInfo then
    Info.Name_Key = ItemTableInfo.Name
  end
  local GiftImageTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StoreGiftImageTable, tonumber(Info.Bg_Rank_Type))
  if nil ~= GiftImageTableInfo then
    Info.BG_Icon = GiftImageTableInfo.GiftBGIcon
  end
  return Info
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnStoreInfoUpdate(chargeType)
  if chargeType ~= self.ChargeType then
    return
  end
  if not self.StoreID then
    return
  end
  self:RebuildCurGoodsIdMap()
  self:RefreshSubTabRedDotChain()
  self.bGoodsDataReady = true
  self:RefreshGoodsList()
  self.SysStoreUI:TryOpenPendingGoodsPopup(self.ChargeType)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnStoreDataChange(chargeType)
  if chargeType ~= self.ChargeType then
    return
  end
  self:RebuildCurGoodsIdMap()
  self:RefreshMountedGoodsListData()
  self.SysPopupUI:OnStoreGoodsDataChanged()
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnPayResultReturn(chargeType, payRet)
  if chargeType ~= self.ChargeType then
    return
  end
  if self.SysPopupUI then
    self.SysPopupUI:OnStorePayResultClosePopup(chargeType, payRet)
  end
  if not payRet or not self.SysPopupUI then
    return
  end
  if 0 == payRet.ret then
  else
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnShippedReturn(ret)
  if not ret or ret.chargeType ~= self.ChargeType then
    return
  end
  if self.SysPopupUI then
    self.SysPopupUI:OnStoreShippedClosePopup(ret)
  end
  if not self.SysPopupUI then
    return
  end
  if 0 == ret.ret then
  else
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:PushMainTabActivated()
  local Main = self:GetMainUMGController()
  if not Main then
    return
  end
  Main:RefreshSubTabListCount()
end

function s_CSM_SUIV2_StoreUI_GiftGoods:UpdateMainCurrency()
  local Main = self:GetMainUMGController()
  if not Main then
    return
  end
  Main:UpdateCurrency(self:GetCurShowCurrencyList())
end

function s_CSM_SUIV2_StoreUI_GiftGoods:UpdateMainShopBg()
  local Main = self:GetMainUMGController()
  if not Main then
    return
  end
  local SubStoreInfo = self:GetCurSubStoreInfo()
  Main:UpdateShopBg(SubStoreInfo and SubStoreInfo.UIBgBP_Name or nil)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:ResolveCurGoodsListWidgetName()
  local WidgetName = self.DefaultGoodsListWidgetName
  local SubStoreInfo = self:GetCurSubStoreInfo()
  if SubStoreInfo and SubStoreInfo.UIBP_Name and SubStoreInfo.UIBP_Name ~= "" then
    WidgetName = SubStoreInfo.UIBP_Name
  end
  self.CurGoodsListWidgetName = WidgetName
end

function s_CSM_SUIV2_StoreUI_GiftGoods:RemountGoodsList()
  local Main = self:GetMainUMGController()
  if not Main or not self.CurGoodsListWidgetName then
    return false
  end
  Main:ClearMountedGoodsList()
  local Success = self.SysUtilUI:RegisterGoodsUMGByType(self.GoodsBoxType, self.CurGoodsListWidgetName, Main, Main.WidgetBP.Slot_List)
  if Success then
    Main:NotifyGoodsListMounted(self.GoodsBoxType)
  end
  return Success
end

function s_CSM_SUIV2_StoreUI_GiftGoods:RefreshGoodsList(bForceRemount)
  local Main = self:GetMainUMGController()
  if not Main or not self.CurGoodsListWidgetName then
    return
  end
  local UtilUI = self.SysUtilUI
  local CurGoodsCount = self:GetCurGoodsCount()
  if (CurGoodsCount or 0) < 1 then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_GiftGoods:RefreshGoodsList None GoodsInfo")
    Main:ClearMountedGoodsList()
    Main:SetEmptyPlaceholderVisible(true)
    return
  end
  if not bForceRemount and UtilUI:GetMountedGoodsBoxType() == self.GoodsBoxType then
    Main:SetEmptyPlaceholderVisible(false)
    self:RefreshMountedGoodsListData()
    return
  end
  local Success = self:RemountGoodsList()
  Main:SetEmptyPlaceholderVisible(not Success)
  if Success then
    local ProductIdList = {}
    local GoodsInfoList = {}
    for i = 0, CurGoodsCount - 1 do
      local Gid = self.GoodsEntryIndexToGoodsIDMap[i]
      if nil ~= Gid then
        ProductIdList[#ProductIdList + 1] = Gid
        local RawGoodsInfo = self:GetCurRawGoodsInfoById(Gid)
        if RawGoodsInfo then
          GoodsInfoList[#GoodsInfoList + 1] = RawGoodsInfo
        end
      end
    end
    self.SysStoreUI:TrackDataReport_Store_GoodsExposure({product_id_list = ProductIdList, goods_info_list = GoodsInfoList})
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:RefreshMountedGoodsListData()
  local UtilUI = self.SysUtilUI
  if not UtilUI or UtilUI:GetMountedGoodsBoxType() ~= self.GoodsBoxType then
    return
  end
  local MountedPanel = UtilUI:GetMountedGoodsListPanel()
  if MountedPanel and MountedPanel.RefreshItemListCount then
    MountedPanel:RefreshItemListCount()
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:OnItemClickPopup(ItemIndex)
  local GoodsID = self:GetCurGoodsIdByIndex(ItemIndex)
  if GoodsID then
    self.SysStoreUI:TryMarkGoodsRedDotRead(GoodsID)
    self.SysStoreUI:TrackDataReport_Store_GoodsClick({product_id = GoodsID})
  end
  self.SysPopupUI:PopupGoodsContent(ItemIndex)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:RegisterSubTabRedDot(SubStoreID, RedDotWidget)
  self:_UnRegisterSubTabRedDotBySubStoreId(SubStoreID)
  local RegisterId, NewRegisterId = self.SysStoreUI:RegisterSubTabRedDotWidget(SubStoreID, RedDotWidget)
  if RegisterId then
    self._SubTabRedDotRegisterIds[SubStoreID] = RegisterId
  end
  if NewRegisterId then
    self._NewSubTabRedDotRegisterIds[SubStoreID] = NewRegisterId
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:UnRegisterSubTabRedDot()
  for SubStoreID, RegisterId in pairs(self._SubTabRedDotRegisterIds) do
    self.SysStoreUI:UnRegisterRedDotWidgetPair(RegisterId, self._NewSubTabRedDotRegisterIds[SubStoreID])
  end
  self._SubTabRedDotRegisterIds = {}
  self._NewSubTabRedDotRegisterIds = {}
end

function s_CSM_SUIV2_StoreUI_GiftGoods:_UnRegisterSubTabRedDotBySubStoreId(SubStoreID)
  local RegisterId = self._SubTabRedDotRegisterIds[SubStoreID]
  local NewRegisterId = self._NewSubTabRedDotRegisterIds[SubStoreID]
  if nil == RegisterId and nil == NewRegisterId then
    return
  end
  self.SysStoreUI:UnRegisterRedDotWidgetPair(RegisterId, NewRegisterId)
  self._SubTabRedDotRegisterIds[SubStoreID] = nil
  self._NewSubTabRedDotRegisterIds[SubStoreID] = nil
end

function s_CSM_SUIV2_StoreUI_GiftGoods:RefreshSubTabRedDotChain()
  for _, SubStoreID in pairs(self.SubTabIndexToSubStoreIDMap) do
    for _, GoodsInfo in ipairs(self:GetGoodsBySubTab(self.ChargeType, SubStoreID) or {}) do
      local GoodsID = GoodsInfo.GoodsId or GoodsInfo.ID
      if GoodsID then
        self.SysStoreUI:RegisterGoodsRedDotChain(SubStoreID, GoodsID)
      end
    end
  end
end

function s_CSM_SUIV2_StoreUI_GiftGoods:RegisterGoodsRedDot(GoodsID, RedDotWidget)
  return self.SysStoreUI:RegisterGoodsRedDotWidget(GoodsID, RedDotWidget)
end

function s_CSM_SUIV2_StoreUI_GiftGoods:UnRegisterGoodsRedDot(RegisterId, NewRegisterId)
  self.SysStoreUI:UnRegisterRedDotWidgetPair(RegisterId, NewRegisterId)
end

return s_CSM_SUIV2_StoreUI_GiftGoods

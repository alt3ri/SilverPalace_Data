local StoreTrackHelper = require("Module.CommonSubModule.SubModule_StoreUIV2.ModuleSystem.lt_Common_Store_TrackHelper")
local s_CSM_SUIV2_StoreUI_Common = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SUIV2_StoreUI_Common:OnConstruct()
  self:ClearData()
  self.AudioIdTab = {14029, 14060}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.FirstStoreTextID = 1010700152
  self.CurTabIndex = -1
  self.TabIndexToStoreIDMap = {}
  self.TargetStoreID = nil
  self.TargetSubStoreID = nil
  self.ActiveTabSystem = nil
  self.bStoreOpened = false
  self.TrackEnterSource = ""
  self.GoodsPopupPendingTimeout = self.ParentSubModule.SubModuleConfig.GoodsPopupPendingTimeout or 5
end

function s_CSM_SUIV2_StoreUI_Common:OnInitialize()
  self.StoreModule = _SP.ModuleManager.CurrentModule.SubModules.StoreModule
  if not self.StoreModule then
    return
  end
  self._RedDotUI = self:GetOtherSubModule("RedDotUI")
  self.HandleStoreActivate = self.StoreModule:RegisterOnStoreActivate(self, self.OnStoreActivate)
  self.HandleStoreDeactivate = self.StoreModule:RegisterOnStoreDeactivate(self, self.OnStoreDeactivate)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    self.HandleBagItemChanged = PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.OnBagItemChanged)
  end
  local DebtSubModule = self:GetOtherSubModule("Debt")
  if DebtSubModule then
    self.HandleDebtStateChange = DebtSubModule:RegisterDebtStateChangeDelegate(self, self.OnDebtStateChange)
  end
  self.ConditionSystem = _SP.ModuleManager:GetSubModule("GlobalEvent")
  if self.ConditionSystem then
    self.OnConditionChangeHandle = self.ConditionSystem:RegisterUnlockConditionChange(self, self._OnUnlockConditionChange)
  else
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:OnInitialize, can not find GlobalEvent sub module")
  end
  if self.OnSystemFunctionEnableChangeHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(self.OnSystemFunctionEnableChangeHandle)
    self.OnSystemFunctionEnableChangeHandle = nil
  end
  self.OnSystemFunctionEnableChangeHandle = _SP.SystemFunctionController:RegisterOnSystemFunctionEnable(self, self._OnSystemFunctionEnableChange)
  local ConnectEvent = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig").ConnectEvent
  if self.StoreReconnectingHandle then
    _SP.NetWork:UnRegisterNetHandler(self.StoreReconnectingHandle)
    self.StoreReconnectingHandle = nil
  end
  self.StoreReconnectingHandle = _SP.NetWork:RegisterNetHandler(ConnectEvent.Reconnecting, self, self._OnStoreReconnecting)
  local PaymentModule = self:GetOtherSubModule("Payment")
  if PaymentModule then
    self.HandleTrackPayDone = PaymentModule:RegisterPayDone(self, self._OnTrackMonthCardPayDone)
  end
end

function s_CSM_SUIV2_StoreUI_Common:OnActive()
end

function s_CSM_SUIV2_StoreUI_Common:OnUnInitialize()
  if self.StoreReconnectingHandle then
    _SP.NetWork:UnRegisterNetHandler(self.StoreReconnectingHandle)
    self.StoreReconnectingHandle = nil
  end
  if self.HandleBagItemChanged then
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      PlayerDetailDataModule:UnRegisterOnBagItemChanged(self.HandleBagItemChanged)
    end
    self.HandleBagItemChanged = nil
  end
  if self.HandleDebtStateChange then
    local DebtSubModule = self:GetOtherSubModule("Debt")
    if DebtSubModule then
      DebtSubModule:UnRegisterDebtStateChangeDelegate(self.HandleDebtStateChange)
    end
    self.HandleDebtStateChange = nil
  end
  if self.StoreModule then
    if self.HandleStoreActivate then
      self.StoreModule:UnRegisterOnStoreActivate(self.HandleStoreActivate)
      self.HandleStoreActivate = nil
    end
    if self.HandleStoreDeactivate then
      self.StoreModule:UnRegisterOnStoreDeactivate(self.HandleStoreDeactivate)
      self.HandleStoreDeactivate = nil
    end
  end
  if self.OnConditionChangeHandle then
    if self.ConditionSystem then
      self.ConditionSystem:UnregisterUnlockConditionChange(self.OnConditionChangeHandle)
    end
    self.OnConditionChangeHandle = nil
  end
  if self.OnSystemFunctionEnableChangeHandle then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(self.OnSystemFunctionEnableChangeHandle)
    self.OnSystemFunctionEnableChangeHandle = nil
  end
  if self.HandleTrackPayDone then
    local PaymentModule = self:GetOtherSubModule("Payment")
    if PaymentModule then
      PaymentModule:UnRegisterPayDone(self.HandleTrackPayDone)
    end
    self.HandleTrackPayDone = nil
  end
  self._TrackPendingPurchase = nil
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_CSM_SUIV2_StoreUI_Common:OnStoreActivate(storeType)
  self.ActivatedChargeType = storeType
end

function s_CSM_SUIV2_StoreUI_Common:OnStoreDeactivate(storeType)
  if storeType == self.ActivatedChargeType then
    self.ActivatedChargeType = nil
  end
end

function s_CSM_SUIV2_StoreUI_Common:OnBagItemChanged(ItemDataList)
  if type(ItemDataList) ~= "table" or #ItemDataList < 1 then
    return
  end
  local _, SubStoreID = self:GetCurStoreIdAndSubStoreId()
  if not SubStoreID then
    return
  end
  local ShowCurrencyList = self:GetSubStoreShowCurrencyList(SubStoreID)
  if not ShowCurrencyList or #ShowCurrencyList < 1 then
    return
  end
  local ShowCurrencySet = {}
  for _, ItemID in ipairs(ShowCurrencyList) do
    ShowCurrencySet[ItemID] = true
  end
  for _, ItemData in pairs(ItemDataList) do
    if ItemData and ShowCurrencySet[ItemData.ItemID] then
      local ActiveSys = self.ActiveTabSystem
      if ActiveSys and ActiveSys.RefreshMountedGoodsListData then
        ActiveSys:RefreshMountedGoodsListData()
      end
      return
    end
  end
end

function s_CSM_SUIV2_StoreUI_Common:OnDebtStateChange(bDebt)
  if not self.bStoreOpened then
    return
  end
  local bSelectionChanged = self:_RebuildTabsKeepSelection()
  if bSelectionChanged then
    return
  end
  local MainController = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_StoreUI_Main_V2")
  if MainController and MainController.ClearMountedGoodsList then
    MainController:ClearMountedGoodsList()
  end
  if self.ActiveTabSystem and self.ActiveTabSystem.RefreshGoodsList then
    self.ActiveTabSystem:RefreshGoodsList()
  end
end

function s_CSM_SUIV2_StoreUI_Common:SetTargetStore(StoreID, SubStoreID)
  self.TargetStoreID = StoreID
  self.TargetSubStoreID = SubStoreID
end

function s_CSM_SUIV2_StoreUI_Common:OpenStore(StoreID, SubStoreID)
  local bTrackWasOpened = self.bStoreOpened
  local TrackBeforeStoreId, TrackBeforeSubStoreId
  if bTrackWasOpened then
    TrackBeforeStoreId, TrackBeforeSubStoreId = self:GetCurStoreIdAndSubStoreId()
  end
  if StoreID then
    self:SetTargetStore(StoreID, SubStoreID)
  end
  if not self.StoreModule then
    return
  end
  self.bStoreOpened = true
  if not bTrackWasOpened then
    self.StoreModule:RequestCumulativeSignGiftList()
  end
  if self.CurTabIndex < 0 then
    self:InitTabToStoreIdMap()
    if not self.TabIndexToStoreIDMap[0] then
      _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:OpenStore no store tab config, skip")
      return
    end
  end
  local TargetTabIndex
  if self.TargetStoreID ~= nil then
    TargetTabIndex = self:GetTabIndexByStoreId(self.TargetStoreID)
  end
  if self.CurTabIndex < 0 then
    self:SetCurTabIndex(TargetTabIndex or 0)
  elseif nil ~= TargetTabIndex then
    self:SetCurTabIndex(TargetTabIndex)
  end
  local CurStoreId = self:GetCurStoreId()
  local ChargeType = self:GetChargeTypeByStoreId(CurStoreId)
  if not ChargeType then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:OpenStore no chargeType for target store, skip")
    return
  end
  self.ActivatedChargeType = ChargeType
  self:ActivateTab(CurStoreId, self.TargetSubStoreID)
  self.TargetStoreID = nil
  self.TargetSubStoreID = nil
  if not bTrackWasOpened then
    self:TrackDataReport_Store_StoreEnter({
      source = self.TrackEnterSource
    })
  else
    local TrackAfterStoreId = self:GetCurStoreId()
    if TrackBeforeStoreId ~= TrackAfterStoreId then
      self:TrackDataReport_Store_StoreChange({
        before_shop_id = StoreTrackHelper.GetShopIdByChargeType(self:GetChargeTypeByStoreId(TrackBeforeStoreId)),
        before_shop_tab_id = TrackBeforeSubStoreId
      })
    end
  end
end

function s_CSM_SUIV2_StoreUI_Common:ActivateTab(StoreID, SubStoreID)
  if not StoreID then
    return
  end
  local ChargeType = self:GetChargeTypeByStoreId(StoreID)
  if not ChargeType then
    return
  end
  if self.PendingGoodsPopup and self.PendingGoodsPopup.ChargeType ~= ChargeType then
    self.PendingGoodsPopup = nil
  end
  local OwnerName = self.ParentSubModule.SubModuleConfig.ChargeTypeToTabOwnerSystemMap[ChargeType]
  local OwnerSys = self.ParentSubModule:GetSubModuleSystem(OwnerName)
  if not OwnerSys then
    _SP.Logger.LogWarn(string.format("s_CSM_SUIV2_StoreUI_Common:ActivateTab owner system %s not found", OwnerName))
    return
  end
  local OldSys = self.ActiveTabSystem
  if OldSys and OldSys ~= OwnerSys then
    OldSys:OnDeActivateByTab()
  end
  self.ActiveTabSystem = OwnerSys
  OwnerSys:OnActivateByTab(StoreID, SubStoreID)
end

function s_CSM_SUIV2_StoreUI_Common:GetActiveTabSystem()
  return self.ActiveTabSystem
end

function s_CSM_SUIV2_StoreUI_Common:DeActivateActiveTab()
  if self.ActiveTabSystem and self.ActiveTabSystem.OnDeActivateByTab then
    self.ActiveTabSystem:OnDeActivateByTab()
  end
  self.ActiveTabSystem = nil
end

function s_CSM_SUIV2_StoreUI_Common:SwitchTabByChargeType(ChargeType)
  if not ChargeType or not self.StoreModule then
    return
  end
  local TrackBeforeStoreId, TrackBeforeSubStoreId = self:GetCurStoreIdAndSubStoreId()
  local StoreID = self:GetStoreIdByChargeType(ChargeType)
  if not StoreID then
    return
  end
  local TargetTabIndex = self:GetTabIndexByStoreId(StoreID)
  if nil ~= TargetTabIndex then
    self:SetCurTabIndex(TargetTabIndex)
  end
  local NewChargeType = self:GetChargeTypeByStoreId(StoreID)
  if NewChargeType then
    self.ActivatedChargeType = NewChargeType
  end
  self:ActivateTab(StoreID, nil)
  if self.bStoreOpened and TrackBeforeStoreId ~= StoreID then
    self:TrackDataReport_Store_StoreChange({
      before_shop_id = StoreTrackHelper.GetShopIdByChargeType(self:GetChargeTypeByStoreId(TrackBeforeStoreId)),
      before_shop_tab_id = TrackBeforeSubStoreId
    })
  end
end

function s_CSM_SUIV2_StoreUI_Common:CloseStore()
  if self.bStoreOpened then
    self:TrackDataReport_Store_StoreLeave({})
  end
  self.bStoreOpened = false
  self:_CloseGoodsPopupAndClearPending()
  self:DeActivateActiveTab()
  self.ParentSubModule:CloseStore()
  if not self.StoreModule then
    return
  end
  self.StoreModule:CloseStore()
end

function s_CSM_SUIV2_StoreUI_Common:ClearData()
  self.StoreID = -1
  self.CurTabIndex = -1
  self.TabIndexToStoreIDMap = {}
  self.TargetStoreID = nil
  self.TargetSubStoreID = nil
  self.PendingGoodsPopup = nil
  self.ActivatedChargeType = nil
  self.ActiveTabSystem = nil
  self.bStoreOpened = false
  self.bPendingFocusRechargeFirstGoods = nil
  self.isPopUpShow = false
  self._TabRedDotRegisterIds = {}
  self._NewTabRedDotRegisterIds = {}
end

function s_CSM_SUIV2_StoreUI_Common:GetSortedStoreIDs()
  if self.StoreModule == nil then
    return nil
  end
  local StoreIDs = self.StoreModule:GetSortedStoreIDs() or {}
  local VisibleStoreIDs = {}
  for _, StoreID in ipairs(StoreIDs) do
    local StoreInfo = self:GetStoreInfoById(StoreID)
    if nil ~= StoreInfo and self:_IsStoreTabVisible(StoreInfo.ChargeType, StoreInfo.UnLockTyoe, StoreInfo.SystemFunctionType) then
      VisibleStoreIDs[_SP.SPUtil.CountTableNum(VisibleStoreIDs) + 1] = StoreID
    end
  end
  return VisibleStoreIDs
end

function s_CSM_SUIV2_StoreUI_Common:RefreshStorePage(chargeType)
  self:_RebuildTabsKeepSelection()
  self:_NotifyPopupTabVisibilityChanged()
end

function s_CSM_SUIV2_StoreUI_Common:_RebuildTabsKeepSelection()
  local previousStoreID = self:GetCurStoreId()
  self:InitTabToStoreIdMap()
  local nextTabIndex = self:GetTabIndexByStoreId(previousStoreID)
  local bSelectionChanged = nil == nextTabIndex
  self:SetCurTabIndex(nextTabIndex or 0)
  local MainController = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_StoreUI_Main_V2")
  if MainController then
    MainController:RefreshTabListCount()
  end
  if not bSelectionChanged then
    return false
  end
  local nextStoreID = self:GetCurStoreId()
  local nextChargeType = self:GetChargeTypeByStoreId(nextStoreID)
  if nil == nextStoreID or nil == nextChargeType then
    if self.ActiveTabSystem and self.ActiveTabSystem.OnDeActivateByTab then
      self.ActiveTabSystem:OnDeActivateByTab()
    end
    self.ActiveTabSystem = nil
    self.ActivatedChargeType = nil
    return true
  end
  self.ActivatedChargeType = nextChargeType
  self:ActivateTab(nextStoreID, nil)
  if MainController then
    MainController:UpdateShopSystemName()
  end
  return true
end

function s_CSM_SUIV2_StoreUI_Common:GetStoreInfoByCurTab()
  return self:GetStoreInfoByTabIndex(self.CurTabIndex)
end

function s_CSM_SUIV2_StoreUI_Common:GetStoreIdByTabIndex(TabIndex)
  return self.TabIndexToStoreIDMap[TabIndex]
end

function s_CSM_SUIV2_StoreUI_Common:GetStoreInfoByTabIndex(TabIndex)
  local LocalStoreId = self.TabIndexToStoreIDMap[TabIndex]
  if nil ~= LocalStoreId then
    return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NewStoreTable, LocalStoreId)
  end
  return nil
end

function s_CSM_SUIV2_StoreUI_Common:GetCurStoreId()
  return self:GetStoreIdByTabIndex(self.CurTabIndex)
end

function s_CSM_SUIV2_StoreUI_Common:GetCurStoreIdAndSubStoreId()
  local SubStoreID
  if self.ActiveTabSystem then
    SubStoreID = self.ActiveTabSystem:GetCurSubStoreId()
  end
  return self:GetCurStoreId(), SubStoreID
end

function s_CSM_SUIV2_StoreUI_Common:GetChargeTypeByStoreId(StoreID)
  if not StoreID then
    return nil
  end
  local StoreInfo = self:GetStoreInfoById(StoreID)
  if not StoreInfo then
    return nil
  end
  return StoreInfo.ChargeType
end

function s_CSM_SUIV2_StoreUI_Common:GetStoreIdByChargeType(ChargeType)
  if not ChargeType then
    return nil
  end
  local SortStoreIds = self:GetSortedStoreIDs()
  if not SortStoreIds then
    return nil
  end
  for _, StoreID in ipairs(SortStoreIds) do
    local StoreInfo = self:GetStoreInfoById(StoreID)
    if StoreInfo and StoreInfo.ChargeType == ChargeType then
      return StoreID
    end
  end
  return nil
end

function s_CSM_SUIV2_StoreUI_Common:GetStoreInfoById(StoreID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NewStoreTable, StoreID)
end

function s_CSM_SUIV2_StoreUI_Common:GetCurChargeType()
  return self.ActivatedChargeType
end

function s_CSM_SUIV2_StoreUI_Common:IsStoreUnlockedByTabID(TabIndex)
  local LocalStoreId = self:GetStoreIdByTabIndex(TabIndex)
  return self:IsStoreUnlocked(LocalStoreId)
end

function s_CSM_SUIV2_StoreUI_Common:IsStoreUnlocked(StoreID)
  local StoreInfo = self:GetStoreInfoById(StoreID)
  if not StoreInfo then
    return false
  end
  return self:IsUnlockConditionReached(StoreInfo.UnLockTyoe)
end

function s_CSM_SUIV2_StoreUI_Common:IsStoreTabVisible(StoreID)
  local StoreInfo = self:GetStoreInfoById(StoreID)
  if not StoreInfo then
    return false
  end
  return self:_IsStoreTabVisible(StoreInfo.ChargeType, StoreInfo.UnLockTyoe, StoreInfo.SystemFunctionType)
end

function s_CSM_SUIV2_StoreUI_Common:GetSubStoreInfoById(SubStoreID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_NewSubStoreTable, SubStoreID)
end

function s_CSM_SUIV2_StoreUI_Common:IsSubStoreVisible(SubStoreID)
  local SubStoreInfo = self:GetSubStoreInfoById(SubStoreID)
  if not SubStoreInfo then
    return false
  end
  if not self:IsUnlockConditionReached(SubStoreInfo.UnLockTyoe) then
    return false
  end
  if not self:IsTabSystemFunctionEnable(SubStoreInfo.SystemFunctionType) then
    return false
  end
  return true
end

function s_CSM_SUIV2_StoreUI_Common:_IsInAudit()
  local VersionMgr = _SP.VersionUpdateManager
  local Authentic = VersionMgr and VersionMgr.Authentic
  return nil ~= Authentic and Authentic:IsInAudit() == true
end

function s_CSM_SUIV2_StoreUI_Common:GetSubStoreShowCurrencyList(SubStoreID)
  local SubStoreInfo = self:GetSubStoreInfoById(SubStoreID)
  if not SubStoreInfo then
    return nil
  end
  local ShowCurrency = SubStoreInfo.ShowCurrency
  if self:_IsInAudit() and SubStoreInfo.ShowCurrency_IOS then
    ShowCurrency = SubStoreInfo.ShowCurrency_IOS
  end
  if not ShowCurrency then
    return nil
  end
  local CurrencyList = {}
  if type(ShowCurrency) == "table" then
    for _, CurrencyID in ipairs(ShowCurrency) do
      local ItemID = tonumber(CurrencyID)
      if ItemID then
        CurrencyList[_SP.SPUtil.CountTableNum(CurrencyList) + 1] = ItemID
      end
    end
  elseif type(ShowCurrency) == "string" then
    for CurrencyID in string.gmatch(ShowCurrency, "[^#]+") do
      local ItemID = tonumber(CurrencyID)
      if ItemID then
        CurrencyList[_SP.SPUtil.CountTableNum(CurrencyList) + 1] = ItemID
      end
    end
  else
    local ItemID = tonumber(ShowCurrency)
    if ItemID then
      CurrencyList[_SP.SPUtil.CountTableNum(CurrencyList) + 1] = ItemID
    end
  end
  return CurrencyList
end

function s_CSM_SUIV2_StoreUI_Common:IsStaminaCurrency(ItemID)
  if not ItemID then
    return false
  end
  local StaminaExchange = self:GetOtherSubModule("StaminaExchange")
  return nil ~= StaminaExchange and nil ~= StaminaExchange.GetStaminaTypeByItemID and nil ~= StaminaExchange:GetStaminaTypeByItemID(ItemID, true)
end

function s_CSM_SUIV2_StoreUI_Common:CanExchange(TargetItemID)
  TargetItemID = tonumber(TargetItemID) or 0
  if TargetItemID <= 0 then
    return false
  end
  local ItemExchangeModule = self:GetOtherSubModule("ItemExchange")
  if not ItemExchangeModule then
    return false
  end
  local bHasConfig, ExchangeData = ItemExchangeModule:GetExchangeItemCost(TargetItemID)
  if not bHasConfig or not ExchangeData then
    return false
  end
  return true
end

function s_CSM_SUIV2_StoreUI_Common:RouteCurrencyReplenish(CurrencyItemID)
  if not CurrencyItemID then
    return
  end
  if self:IsStaminaCurrency(CurrencyItemID) then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
      StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.Common
    }, "StaminaExchangeUI")
    return
  end
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if ItemTableReader and ItemTableReader.IsPremiumCurrency and ItemTableReader:IsPremiumCurrency(CurrencyItemID) then
    self:GoToRechargeTab()
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup or not Popup.ShowCommonItemExchangePopup then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:RouteCurrencyReplenish Popup not found")
    return
  end
  if self:CanExchange(CurrencyItemID) then
    local ItemExchangeModule = self:GetOtherSubModule("ItemExchange")
    if nil == ItemExchangeModule then
      _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:ItemExchangeModule is nil ")
      return
    end
    local _, SourceItemID = ItemExchangeModule:GetNeedItemID(CurrencyItemID)
    local ExchangeParams = {
      SourceItemID = SourceItemID or 0,
      TargetItemID = CurrencyItemID,
      LuaObject = self
    }
    if ItemTableReader and ItemTableReader.IsPremiumCurrency and ItemTableReader:IsPremiumCurrency(SourceItemID) then
      function ExchangeParams.OnExchangeFail()
        self:OpenGoRechargeConfirm(SourceItemID)
      end
    else
      function ExchangeParams.OnExchangeFail()
        self:ShowSourceInsufficientToast(SourceItemID)
      end
    end
    Popup:ShowCommonItemExchangePopup(ExchangeParams)
  end
end

function s_CSM_SUIV2_StoreUI_Common:SwitchTabToStore(StoreID, SubStoreID)
  local TargetTabIndex = StoreID and self:GetTabIndexByStoreId(StoreID)
  if not TargetTabIndex then
    return false
  end
  local MainController = self.ParentSubModule.ViewModel and self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_StoreUI_Main_V2")
  if not MainController then
    return false
  end
  MainController:SwitchTabByIndex(TargetTabIndex, SubStoreID)
  return true
end

function s_CSM_SUIV2_StoreUI_Common:GoToTargetChargeTypeTab(TargetChargeType)
  if nil == TargetChargeType then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:GoToTargetChargeTypeTab TargetChargeType is nil")
    return
  end
  local RechargeStoreID = self:GetStoreIdByChargeType(TargetChargeType)
  self:SwitchTabToStore(RechargeStoreID)
end

function s_CSM_SUIV2_StoreUI_Common:GoToRechargeTab()
  self.bPendingFocusRechargeFirstGoods = true
  self:GoToTargetChargeTypeTab(_SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney)
end

function s_CSM_SUIV2_StoreUI_Common:GoToStoreAndOpenGoodsPopup(TargetChargeType, GoodsID, SubStoreID)
  local StoreID = TargetChargeType and self:GetStoreIdByChargeType(TargetChargeType)
  if not StoreID or not GoodsID then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:GoToStoreAndOpenGoodsPopup param invalid ChargeType[%s] GoodsID[%s]", tostring(TargetChargeType), tostring(GoodsID))
    return
  end
  self.PendingGoodsPopup = {
    ChargeType = TargetChargeType,
    GoodsID = GoodsID,
    Timestamp = os.clock()
  }
  if self:GetCurStoreId() == StoreID then
    self:ActivateTab(StoreID, SubStoreID)
  elseif not self:SwitchTabToStore(StoreID, SubStoreID) then
    self.PendingGoodsPopup = nil
    return
  end
  self:TryOpenPendingGoodsPopup(TargetChargeType, true)
end

function s_CSM_SUIV2_StoreUI_Common:TryOpenPendingGoodsPopup(ChargeType, bKeepPendingOnMissing)
  local Pending = self.PendingGoodsPopup
  if not Pending or Pending.ChargeType ~= ChargeType then
    return
  end
  if Pending.Timestamp and os.clock() - Pending.Timestamp > self.GoodsPopupPendingTimeout then
    self.PendingGoodsPopup = nil
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:TryOpenPendingGoodsPopup expired, drop GoodsID[%s]", tostring(Pending.GoodsID))
    return
  end
  local ActiveTabSystem = self:GetActiveTabSystem()
  if not ActiveTabSystem or ActiveTabSystem.ChargeType ~= ChargeType then
    if not bKeepPendingOnMissing then
      self.PendingGoodsPopup = nil
      _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:TryOpenPendingGoodsPopup active system mismatch ChargeType[%s]", tostring(ChargeType))
    end
    return
  end
  local ItemIndex = ActiveTabSystem.GetCurGoodsIndexById and ActiveTabSystem:GetCurGoodsIndexById(Pending.GoodsID)
  if nil == ItemIndex then
    if bKeepPendingOnMissing then
      return
    end
    self.PendingGoodsPopup = nil
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:TryOpenPendingGoodsPopup goods not found GoodsID[%s]", tostring(Pending.GoodsID))
    return
  end
  self.PendingGoodsPopup = nil
  local PopupSys = self.ParentSubModule:GetSubModuleSystem("StoreUI_Popup")
  if PopupSys then
    PopupSys:PopupGoodsContent(ItemIndex)
  end
end

function s_CSM_SUIV2_StoreUI_Common:OpenGoRechargeConfirm(SourceItemID)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:OpenGoRechargeConfirm Popup is nil")
    return
  end
  Popup:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(1010700182),
    content = _SP.MultiLanguageManager:TryGetLocalizedText(1010700230, nil, self:GetItemNameByID(SourceItemID)),
    confirmCallBack = self.GoToRechargeTab,
    cancelCallBack = function()
    end,
    luaObject = self
  })
end

function s_CSM_SUIV2_StoreUI_Common:ShowSourceInsufficientToast(SourceItemID)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:ShowSourceInsufficientToast Popup is nil")
    return
  end
  Popup:ShowToastWidgetByID(1010700260, nil, self:GetItemNameByID(SourceItemID))
end

function s_CSM_SUIV2_StoreUI_Common:GetItemNameByID(ItemID)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    return ""
  end
  local ItemData = ItemTableReader:GetItemInfoById(ItemID)
  local NameID = ItemData and (ItemData.NameID or ItemData.Name)
  return NameID and _SP.MultiLanguageManager:GetLanguageTransData(NameID) or ""
end

function s_CSM_SUIV2_StoreUI_Common:InitTabToStoreIdMap()
  local SortStoreIds = self:GetSortedStoreIDs()
  if not SortStoreIds then
    return nil
  end
  self.TabIndexToStoreIDMap = {}
  for index, value in ipairs(SortStoreIds) do
    self.TabIndexToStoreIDMap[index - 1] = value
  end
end

function s_CSM_SUIV2_StoreUI_Common:SetCurTabIndex(TabIndex)
  self.CurTabIndex = TabIndex
end

function s_CSM_SUIV2_StoreUI_Common:GetCurTabIndex()
  return self.CurTabIndex
end

function s_CSM_SUIV2_StoreUI_Common:GetCurTabName()
  local localInfo = self:GetStoreInfoByCurTab()
  if not localInfo then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:GetStoreInfoByCurTab is nil")
    return nil
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(localInfo.Name)
end

function s_CSM_SUIV2_StoreUI_Common:GetStoreNameId()
  local StoreInfo = self:GetStoreInfoByCurTab()
  if not StoreInfo then
    return self.FirstStoreTextID
  end
  return StoreInfo.Name or self.FirstStoreTextID
end

function s_CSM_SUIV2_StoreUI_Common:GetTabIndexByStoreId(StoreID)
  if not StoreID then
    return nil
  end
  for TabIndex, LocalStoreID in pairs(self.TabIndexToStoreIDMap) do
    if LocalStoreID == StoreID then
      return TabIndex
    end
  end
  return nil
end

function s_CSM_SUIV2_StoreUI_Common:GetStoreTabCount()
  local SortStoreIds = self:GetSortedStoreIDs()
  return SortStoreIds and _SP.SPUtil.CountTableNum(SortStoreIds) or 0
end

function s_CSM_SUIV2_StoreUI_Common:_IsStoreTabVisible(chargeType, UnLockTyoe, SystemFunctionType)
  if self.StoreModule == nil then
    return false
  end
  if not self:IsUnlockConditionReached(UnLockTyoe) then
    return false
  end
  if not self:IsTabSystemFunctionEnable(SystemFunctionType) then
    return false
  end
  local DebtSubModule = self:GetOtherSubModule("Debt")
  if nil ~= DebtSubModule then
    local RechargeStoreType = _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney or nil
    if DebtSubModule:IsDebt() and chargeType ~= RechargeStoreType then
      return false
    end
  end
  local CumulativeSignGiftType = _SP.DataManager.DataEnumTypeConfig.ChargeType.CumulativeSignGift or nil
  if nil ~= CumulativeSignGiftType and chargeType == CumulativeSignGiftType then
    return self.StoreModule:HasVisibleCumulativeSignGift()
  end
  return true
end

function s_CSM_SUIV2_StoreUI_Common:IsUnlockConditionReached(UnLockTyoe)
  if not UnLockTyoe or UnLockTyoe <= 0 then
    return true
  end
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:IsUnlockConditionReached GlobalEvent is nil")
    return true
  end
  return GlobalEventModule:IsUnlockConditionReached(UnLockTyoe)
end

function s_CSM_SUIV2_StoreUI_Common:_OnUnlockConditionChange(UnlockConditionID, bConditionSatisfy)
  if not self.bStoreOpened then
    return
  end
  if self:HasTargetStoreUnlockCondition(UnlockConditionID) then
    self:_RebuildTabsKeepSelection()
  else
    local TabSystem = self.ActiveTabSystem
    if TabSystem and TabSystem.OnUnlockConditionChange then
      TabSystem:OnUnlockConditionChange(UnlockConditionID)
    end
  end
  self:_NotifyPopupTabVisibilityChanged()
end

function s_CSM_SUIV2_StoreUI_Common:HasTargetStoreUnlockCondition(UnlockConditionID)
  local StoreIDs = self.StoreModule:GetSortedStoreIDs() or {}
  for _, StoreID in ipairs(StoreIDs) do
    local StoreInfo = self:GetStoreInfoById(StoreID)
    if nil ~= StoreInfo and StoreInfo.UnLockTyoe == UnlockConditionID then
      return true
    end
  end
  return false
end

function s_CSM_SUIV2_StoreUI_Common:ParseSystemFunctionTypeList(SystemFunctionTypeValue)
  local TypeList = {}
  
  local function AddType(TypeValue)
    local Type = tonumber(TypeValue)
    if Type and Type > 0 then
      TypeList[#TypeList + 1] = Type
    end
  end
  
  if type(SystemFunctionTypeValue) == "table" then
    for _, TypeValue in ipairs(SystemFunctionTypeValue) do
      AddType(TypeValue)
    end
  elseif type(SystemFunctionTypeValue) == "string" then
    for TypeValue in string.gmatch(SystemFunctionTypeValue, "[^#]+") do
      AddType(TypeValue)
    end
  else
    AddType(SystemFunctionTypeValue)
  end
  return TypeList
end

function s_CSM_SUIV2_StoreUI_Common:_IsDisabledOnlyByReconnecting(SystemFunctionType)
  local Reasons = _SP.SystemFunctionController:GetSystemFunctionDisableInfo(SystemFunctionType)
  local Reconnecting = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Reconnecting
  if not Reasons or nil == Reasons[Reconnecting] then
    return false
  end
  for Source in pairs(Reasons) do
    if Source ~= Reconnecting then
      return false
    end
  end
  return true
end

function s_CSM_SUIV2_StoreUI_Common:_IsSystemFunctionEnableIgnoreReconnecting(SystemFunctionType)
  return not _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType) and self.bStoreOpened and self:_IsDisabledOnlyByReconnecting(SystemFunctionType)
end

function s_CSM_SUIV2_StoreUI_Common:IsTabSystemFunctionEnable(SystemFunctionTypeValue)
  local TypeList = self:ParseSystemFunctionTypeList(SystemFunctionTypeValue)
  for _, Type in ipairs(TypeList) do
    if not self:_IsSystemFunctionEnableIgnoreReconnecting(Type) then
      return false
    end
  end
  return true
end

function s_CSM_SUIV2_StoreUI_Common:_CloseGoodsPopupAndClearPending()
  self.PendingGoodsPopup = nil
  if nil ~= self.ParentSubModule then
    local Popup = self.ParentSubModule:GetSubModuleSystem("StoreUI_Popup")
    if Popup then
      Popup:CloseGoodsContentPopup()
    end
  end
end

function s_CSM_SUIV2_StoreUI_Common:_OnStoreReconnecting()
  if self.bStoreOpened then
    self:_CloseGoodsPopupAndClearPending()
  end
end

function s_CSM_SUIV2_StoreUI_Common:_OnSystemFunctionEnableChange(SystemFunctionType, bEnable, Params)
  if not self.bStoreOpened then
    return
  end
  if false == bEnable and self:_IsDisabledOnlyByReconnecting(SystemFunctionType) then
    return
  end
  if false == bEnable and SystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.StoreUI then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:_OnSystemFunctionEnableChange StoreUI disabled, close store")
    self:CloseStore()
    return
  end
  if self:HasTargetStoreSystemFunctionType(SystemFunctionType) then
    self:_RebuildTabsKeepSelection()
  else
    local TabSystem = self.ActiveTabSystem
    if TabSystem and TabSystem.OnSystemFunctionEnableChange then
      TabSystem:OnSystemFunctionEnableChange(SystemFunctionType)
    end
  end
  self:_NotifyPopupTabVisibilityChanged()
end

function s_CSM_SUIV2_StoreUI_Common:_NotifyPopupTabVisibilityChanged()
  local Popup = self.ParentSubModule:GetSubModuleSystem("StoreUI_Popup")
  if Popup and Popup.OnTabVisibilityChanged then
    Popup:OnTabVisibilityChanged()
  end
end

function s_CSM_SUIV2_StoreUI_Common:HasTargetStoreSystemFunctionType(SystemFunctionType)
  local TargetType = tonumber(SystemFunctionType)
  if not TargetType then
    return false
  end
  local StoreIDs = self.StoreModule:GetSortedStoreIDs() or {}
  for _, StoreID in ipairs(StoreIDs) do
    local StoreInfo = self:GetStoreInfoById(StoreID)
    if nil ~= StoreInfo then
      for _, TabType in ipairs(self:ParseSystemFunctionTypeList(StoreInfo.SystemFunctionType)) do
        if TabType == TargetType then
          return true
        end
      end
    end
  end
  return false
end

function s_CSM_SUIV2_StoreUI_Common:RegisterTabRedDot(ChargeType, RedDotWidget)
  if self._RedDotUI == nil then
    _SP.Logger.LogWarn("s_CSM_SUIV2_StoreUI_Common:RegisterTabRedDot _RedDotUI is nil")
    return
  end
  if nil ~= RedDotWidget then
    local RegisterId = self._RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ChargeGoodsTab, RedDotWidget, ChargeType)
    self._TabRedDotRegisterIds[ChargeType] = RegisterId
    local NewRegisterId = self._RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ChargeGoodsTab_New, RedDotWidget, ChargeType)
    self._NewTabRedDotRegisterIds[ChargeType] = NewRegisterId
  end
end

function s_CSM_SUIV2_StoreUI_Common:UnRegisterTabRedDot()
  if self._RedDotUI == nil then
    return
  end
  for ChargeType, RegisterId in pairs(self._TabRedDotRegisterIds) do
    self._RedDotUI:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  end
  for ChargeType, RegisterId in pairs(self._NewTabRedDotRegisterIds) do
    self._RedDotUI:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  end
  self._TabRedDotRegisterIds = {}
  self._NewTabRedDotRegisterIds = {}
end

function s_CSM_SUIV2_StoreUI_Common:RegisterSubTabRedDotWidget(SubStoreID, RedDotWidget)
  if self._RedDotUI == nil or nil == RedDotWidget then
    return nil, nil
  end
  local RegisterId = self._RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Store_SubTab, RedDotWidget, SubStoreID)
  local NewRegisterId = self._RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Store_SubTab_New, RedDotWidget, SubStoreID)
  return RegisterId, NewRegisterId
end

function s_CSM_SUIV2_StoreUI_Common:RegisterGoodsRedDotWidget(GoodsID, RedDotWidget)
  if self._RedDotUI == nil or nil == RedDotWidget then
    return nil, nil
  end
  local RegisterId = self._RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ChargeGoods, RedDotWidget, GoodsID)
  local NewRegisterId = self._RedDotUI:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ChargeGoods_New, RedDotWidget, GoodsID)
  return RegisterId, NewRegisterId
end

function s_CSM_SUIV2_StoreUI_Common:RegisterGoodsRedDotChain(SubStoreID, GoodsID)
  if self._RedDotUI == nil or nil == SubStoreID or nil == GoodsID then
    return
  end
  local RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  self._RedDotUI:AddMultiLayerDynamicRedDotNode({
    {
      RedDotConfigType = RedDotConfigType.Store_SubTab,
      DynamicId = SubStoreID
    },
    {
      RedDotConfigType = RedDotConfigType.ChargeGoods,
      DynamicId = GoodsID
    }
  })
  self._RedDotUI:AddMultiLayerDynamicRedDotNode({
    {
      RedDotConfigType = RedDotConfigType.Store_SubTab_New,
      DynamicId = SubStoreID
    },
    {
      RedDotConfigType = RedDotConfigType.ChargeGoods_New,
      DynamicId = GoodsID
    }
  })
end

function s_CSM_SUIV2_StoreUI_Common:UnRegisterRedDotWidgetPair(RegisterId, NewRegisterId)
  if self._RedDotUI == nil then
    return
  end
  if RegisterId then
    self._RedDotUI:UnRegisterRedDotWidgetByRegisterID(RegisterId)
  end
  if NewRegisterId then
    self._RedDotUI:UnRegisterRedDotWidgetByRegisterID(NewRegisterId)
  end
end

function s_CSM_SUIV2_StoreUI_Common:TryMarkGoodsRedDotRead(GoodsID)
  if self._RedDotUI == nil or nil == GoodsID then
    return
  end
  local RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if self._RedDotUI:IsRedDotActive(RedDotConfigType.ChargeGoods, GoodsID) then
    self._RedDotUI:MarkDynamicRedDotRead(RedDotConfigType.ChargeGoods, {GoodsID})
  end
  if self._RedDotUI:IsRedDotActive(RedDotConfigType.ChargeGoods_New, GoodsID) then
    self._RedDotUI:MarkDynamicRedDotRead(RedDotConfigType.ChargeGoods_New, {GoodsID})
  end
end

function s_CSM_SUIV2_StoreUI_Common:TryMarkTabNewRedDotRead(ChargeType)
  if self._RedDotUI == nil or nil == ChargeType then
    return
  end
  local RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  if self._RedDotUI:IsRedDotActive(RedDotConfigType.ChargeGoodsTab_New, ChargeType) then
    self._RedDotUI:MarkDynamicRedDotRead(RedDotConfigType.ChargeGoodsTab_New, {ChargeType})
  end
end

function s_CSM_SUIV2_StoreUI_Common:_GetStoreTrackShopId()
  return StoreTrackHelper.GetShopIdByChargeType(self:GetCurChargeType())
end

function s_CSM_SUIV2_StoreUI_Common:_GetStoreTrackShopTabId()
  local _, SubStoreID = self:GetCurStoreIdAndSubStoreId()
  return SubStoreID and tostring(SubStoreID) or ""
end

function s_CSM_SUIV2_StoreUI_Common:_GetStoreTrackPayGoodsId(ProductID)
  if nil == ProductID then
    return ""
  end
  local TabSys = self.ActiveTabSystem
  if not TabSys or not TabSys.GetCurRawGoodsInfoById then
    return ""
  end
  return StoreTrackHelper.GetPayGoodsId(TabSys:GetCurRawGoodsInfoById(ProductID))
end

function s_CSM_SUIV2_StoreUI_Common:TrackDataReport_Store_StoreEnter(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Store")
  event_data.source = tostring(Params.source or "")
  event_data.is_red_dot = tostring(Params.is_red_dot or "0")
  event_data.coin_info = StoreTrackHelper.EncodeCoinInfo(Params.coin_info_map)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Store, config.SubCategoryType.Store_Enter, event_data)
end

function s_CSM_SUIV2_StoreUI_Common:TrackDataReport_Store_StoreLeave(Params)
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Store") or -1
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Store, config.SubCategoryType.Store_Leave, event_data)
end

function s_CSM_SUIV2_StoreUI_Common:TrackDataReport_Store_StoreChange(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Store") or -1
  event_data.is_red_dot = tostring(Params.is_red_dot or "0")
  event_data.before_shop_id = Params.before_shop_id ~= nil and tostring(Params.before_shop_id) or self:_GetStoreTrackShopId()
  event_data.before_shop_tab_id = tostring(Params.before_shop_tab_id or "")
  event_data.shop_id = nil ~= Params.shop_id and tostring(Params.shop_id) or self:_GetStoreTrackShopId()
  event_data.shop_tab_id = nil ~= Params.shop_tab_id and tostring(Params.shop_tab_id) or self:_GetStoreTrackShopTabId()
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Store, config.SubCategoryType.Store_Change, event_data)
end

function s_CSM_SUIV2_StoreUI_Common:TrackDataReport_Store_GoodsExposure(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Store") or -1
  event_data.shop_id = Params.shop_id ~= nil and tostring(Params.shop_id) or self:_GetStoreTrackShopId()
  event_data.shop_tab_id = nil ~= Params.shop_tab_id and tostring(Params.shop_tab_id) or self:_GetStoreTrackShopTabId()
  event_data.product_info = StoreTrackHelper.ConcatGoodsInfo(Params.product_id_list)
  event_data.goods_info = StoreTrackHelper.ConcatPayGoodsInfo(Params.goods_info_list)
  event_data.time_info = StoreTrackHelper.BuildTimeInfoJson(Params.time_list)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Store, config.SubCategoryType.Goods_Exposure, event_data)
end

function s_CSM_SUIV2_StoreUI_Common:TrackDataReport_Store_GoodsClick(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Store") or -1
  event_data.shop_id = Params.shop_id ~= nil and tostring(Params.shop_id) or self:_GetStoreTrackShopId()
  event_data.shop_tab_id = nil ~= Params.shop_tab_id and tostring(Params.shop_tab_id) or self:_GetStoreTrackShopTabId()
  event_data.product_id = tostring(Params.product_id or "")
  event_data.goods_id = nil ~= Params.goods_id and tostring(Params.goods_id) or self:_GetStoreTrackPayGoodsId(Params.product_id)
  event_data.time_info = StoreTrackHelper.BuildTimeInfoJson(Params.time_list)
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Store, config.SubCategoryType.Shop_Goods_Click, event_data)
end

function s_CSM_SUIV2_StoreUI_Common:TrackDataReport_Store_PayExposure(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Store") or -1
  event_data.shop_id = Params.shop_id ~= nil and tostring(Params.shop_id) or self:_GetStoreTrackShopId()
  event_data.shop_tab_id = nil ~= Params.shop_tab_id and tostring(Params.shop_tab_id) or self:_GetStoreTrackShopTabId()
  event_data.product_id = tostring(Params.product_id or "")
  event_data.goods_id = nil ~= Params.goods_id and tostring(Params.goods_id) or self:_GetStoreTrackPayGoodsId(Params.product_id)
  event_data.button_name = tostring(Params.button_name or "1")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Store, config.SubCategoryType.Pay_Exposure, event_data)
end

function s_CSM_SUIV2_StoreUI_Common:TrackDataReport_Store_PayClick(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Store") or -1
  event_data.shop_id = Params.shop_id ~= nil and tostring(Params.shop_id) or self:_GetStoreTrackShopId()
  event_data.shop_tab_id = nil ~= Params.shop_tab_id and tostring(Params.shop_tab_id) or self:_GetStoreTrackShopTabId()
  event_data.product_id = tostring(Params.product_id or "")
  event_data.goods_id = nil ~= Params.goods_id and tostring(Params.goods_id) or self:_GetStoreTrackPayGoodsId(Params.product_id)
  event_data.goods_num = tonumber(Params.goods_num) or 1
  event_data.button_name = tostring(Params.button_name or "1")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Store, config.SubCategoryType.Shop_Pay_Click, event_data)
end

function s_CSM_SUIV2_StoreUI_Common:TrackDataReport_Store_PayResult(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:GetActionID("Store") or -1
  event_data.product_id = tostring(Params.product_id or "")
  event_data.goods_id = tostring(Params.goods_id or "")
  event_data.goods_num = tonumber(Params.goods_num) or 1
  event_data.result = tonumber(Params.result) or 1
  event_data.message = tostring(Params.message or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Store, config.SubCategoryType.Shop_Pay_Result, event_data)
end

function s_CSM_SUIV2_StoreUI_Common:RecordTrackPendingPurchase(ChargeType, ProductID, GoodsID, GoodsNum, bFiat)
  local Pending = self._TrackPendingPurchase or {}
  Pending.ChargeType = ChargeType
  Pending.ProductID = ProductID
  Pending.GoodsID = GoodsID or ""
  Pending.GoodsNum = tonumber(GoodsNum) or 1
  Pending.bFiat = bFiat and true or false
  self._TrackPendingPurchase = Pending
end

function s_CSM_SUIV2_StoreUI_Common:OnTrackPayResult(ChargeType, PayRet, bSuccessIsFinal)
  local Pending = self._TrackPendingPurchase
  if not Pending or Pending.ChargeType ~= ChargeType or not Pending.bFiat then
    return
  end
  local Ret = PayRet and PayRet.ret
  local bSuccess = 0 == Ret
  if bSuccess and not bSuccessIsFinal then
    return
  end
  self:TrackDataReport_Store_PayResult({
    product_id = Pending.ProductID,
    goods_id = Pending.GoodsID,
    goods_num = Pending.GoodsNum,
    result = bSuccess and 0 or 1,
    message = (bSuccess or nil == Ret) and "" or tostring(Ret)
  })
  self._TrackPendingPurchase = nil
end

function s_CSM_SUIV2_StoreUI_Common:OnTrackShipped(ShippedRet)
  local Pending = self._TrackPendingPurchase
  if not (ShippedRet and Pending) or Pending.ChargeType ~= ShippedRet.chargeType then
    return
  end
  if ShippedRet.goodsID == nil or ShippedRet.goodsID ~= Pending.ProductID then
    return
  end
  local bSuccess = 0 == ShippedRet.ret
  self:TrackDataReport_Store_PayResult({
    product_id = Pending.ProductID,
    goods_id = Pending.GoodsID,
    goods_num = ShippedRet.num or Pending.GoodsNum,
    result = bSuccess and 0 or 1,
    message = bSuccess and "" or tostring(ShippedRet.ret or "")
  })
  self._TrackPendingPurchase = nil
end

local TRACK_MONTH_CARD_CHARGE_TYPE = "MonthCard"

function s_CSM_SUIV2_StoreUI_Common:TrackMonthCardPurchase(CardID, ChargeID)
  self:TrackDataReport_Store_PayClick({
    product_id = CardID,
    goods_id = ChargeID or "",
    goods_num = 1,
    button_name = "1"
  })
  self:RecordTrackPendingPurchase(TRACK_MONTH_CARD_CHARGE_TYPE, CardID, ChargeID and tostring(ChargeID) or "", 1, true)
end

function s_CSM_SUIV2_StoreUI_Common:_OnTrackMonthCardPayDone(PayRet)
  self:OnTrackPayResult(TRACK_MONTH_CARD_CHARGE_TYPE, PayRet, true)
end

return s_CSM_SUIV2_StoreUI_Common

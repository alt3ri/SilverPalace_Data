local s_CSM_SUI_StoreUI_Common = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SUI_StoreUI_Common:OnConstruct()
  self:ClearData()
  self.AudioIdTab = {14029, 14060}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_CSM_SUI_StoreUI_Common:OnInitialize()
  self.StoreModule = _SP.ModuleManager.CurrentModule.SubModules.StoreModule
  if not self.StoreModule then
    return
  end
  self.SysStoreMain = self.StoreModule.SubSystems.StoreManager
  if self.SysStoreMain then
    self.OnBuyItemReturnHandle = self.StoreModule:RegisterNormalBuyCommodityInfo(self, self.OnBuyCommodityReturn)
    self.OnBuySDKReturnHandle = self.StoreModule:RegisterSDKBuyCommodityInfo(self, self.OnBuySDKReturn)
    self.OnPayDoneReturnHandle = self.StoreModule:RegisterOnPayDone(self, self.OnPayDoneReturn)
  end
end

function s_CSM_SUI_StoreUI_Common:OnActive()
  self.PayLimitErrorCodeTransTab = {}
  self.PayLimitErrorCodeTransTab[40016] = 1010700094
  self.PayLimitErrorCodeTransTab[40013] = 1010700095
  self.PayLimitErrorCodeTransTab[40019] = 1010700120
  self.PayLimitErrorCodeTransTab[40011] = 1010700096
  self.PayLimitErrorCodeTransTab[40014] = 1010700096
  self.PayLimitErrorCodeTransTab[40017] = 1010700096
  self.PayLimitErrorCodeTransTab[40001] = 1010700098
  self.PayLimitErrorCodeTransTab[40020] = 1010700098
  self.PayLimitErrorCodeTransTab[40015] = 1010700099
  self.PayLimitErrorCodeTransTab[40012] = 1010700100
  self.PayLimitErrorCodeTransTab[40018] = 1010700121
end

function s_CSM_SUI_StoreUI_Common:OnUnInitialize()
  if self.SysStoreMain then
    if self.OnBuyItemReturnHandle then
      self.StoreModule:UnRegisterNormalBuyCommodityInfo(self.OnBuyItemReturnHandle)
    end
    if self.OnBuySDKReturnHandle then
      self.StoreModule:UnRegisterSDKBuyCommodityInfo(self.OnBuySDKReturnHandle)
    end
    if self.OnPayDoneReturnHandle then
      self.StoreModule:UnRegisterOnPayDone(self.OnPayDoneReturnHandle)
    end
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_CSM_SUI_StoreUI_Common:ClearData()
  self.StoreID = -1
  self.SubStoreID = -1
  self.StoreNameId = 0
  self.SubStoreType = -1
  self.CurTabIndex = -1
  self.CurSubTabIndex = -1
  self.SubStoreIdSort = {}
  self.GroupIdSort = {}
  self.ItemIdSort = {}
  self.CurMoneyTypeList = {}
  self.isPopUpShow = false
end

function s_CSM_SUI_StoreUI_Common:OnCoreTick(DeltaTime)
end

function s_CSM_SUI_StoreUI_Common:OpenStore(StoreID, SubStoreId, StoreType)
  self.StoreID = StoreID or 1
  _SP.Logger.Log(string.format("s_CSM_SUI_StoreUI_Common:OpenStore  StoreID:%d", self.StoreID))
  if SubStoreId then
    self.SubStoreID = SubStoreId
  elseif StoreType then
    self.SubStoreID = self:GetSubStoreIdByStoreType(StoreType) or -1
  end
end

function s_CSM_SUI_StoreUI_Common:InitStoreRegisterOnShow()
  self.StoreModule:OpenStore(self.StoreID)
  self:RefreshStoreTabSort()
  if self.SubStoreID < 0 then
    self:SetCurTabIndex(1)
  else
    local Len = #self.SubStoreIdSort
    for i = 1, Len do
      if self.SubStoreIdSort[i] == self.SubStoreID then
        self:SetCurTabIndex(i)
        break
      end
    end
  end
end

function s_CSM_SUI_StoreUI_Common:RefreshStoreTabSort()
  local StoreData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_StoreTable, self.StoreID)
  if StoreData then
    self.StoreNameId = StoreData.Name or 0
    if StoreData.SubStoreArray then
      local SubStoreTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SubStoreTable)
      local ArrLen = #StoreData.SubStoreArray
      for i = 1, ArrLen do
        local SubStoreID = StoreData.SubStoreArray[i]
        local SubStoreData = SubStoreTable[SubStoreID]
        if SubStoreData then
          self.SubStoreIdSort[i] = SubStoreID
        end
      end
    else
      self.SubStoreIdSort = {}
    end
  end
end

function s_CSM_SUI_StoreUI_Common:RefreshSubStoreTabSort()
  local SellOutItemIdSort = {}
  SellOutItemIdSort[self.SubStoreID] = {}
  local GroupIdTab = {}
  self.ItemIdSort[self.SubStoreID] = {}
  self.GroupIdSort[self.SubStoreID] = {}
  if not self.SysStoreMain then
    return
  end
  local SubStoreId = self.SubStoreIdSort[self.CurTabIndex]
  if not SubStoreId then
    return
  end
  local ActiveSubStoreList = self.SysStoreMain:GetActiveSubStoreList()
  local GoodsData = ActiveSubStoreList[SubStoreId]:GetGoodsData()
  if not GoodsData then
    return
  end
  local IsExistSubTab = false
  local IsExistSellOutItemId = false
  local StoreMoneyTypeTab = {}
  for CommodityID, CommodityInfos in pairs(GoodsData) do
    local SortTabObj = self.ItemIdSort
    if CommodityInfos.LimitNum and CommodityInfos.StoreNum and CommodityInfos.LimitNum > 0 and CommodityInfos.StoreNum < 1 then
      SortTabObj = SellOutItemIdSort
      IsExistSellOutItemId = true
    end
    if CommodityInfos.GroupID then
      if not SortTabObj[self.SubStoreID][CommodityInfos.GroupID] then
        SortTabObj[self.SubStoreID][CommodityInfos.GroupID] = {}
        if not GroupIdTab[CommodityInfos.GroupID] then
          GroupIdTab[CommodityInfos.GroupID] = 1
          local GroupIdTabLen = #self.GroupIdSort[self.SubStoreID] + 1
          self.GroupIdSort[self.SubStoreID][GroupIdTabLen] = CommodityInfos.GroupID
          IsExistSubTab = true
        end
      end
      local ItemTabLen = #SortTabObj[self.SubStoreID][CommodityInfos.GroupID] + 1
      SortTabObj[self.SubStoreID][CommodityInfos.GroupID][ItemTabLen] = CommodityID
    else
      local ItemTabLen = #SortTabObj[self.SubStoreID] + 1
      SortTabObj[self.SubStoreID][ItemTabLen] = CommodityID
    end
    if CommodityInfos.PayType ~= _SP.DataManager.DataEnumTypeConfig.PayType.SDK and CommodityInfos.MoneyType then
      StoreMoneyTypeTab[CommodityInfos.MoneyType] = 1
    else
      StoreMoneyTypeTab[2] = 1
    end
  end
  if self.GroupIdSort[self.SubStoreID][1] then
    table.sort(self.GroupIdSort[self.SubStoreID], function(a, b)
      return a < b
    end)
  end
  self:ItemIdSortByPriority(self.ItemIdSort, IsExistSubTab, GoodsData)
  if IsExistSellOutItemId then
    self:ItemIdSortByPriority(SellOutItemIdSort, IsExistSubTab, GoodsData)
    if IsExistSubTab then
      for _, GroupID in pairs(self.GroupIdSort[self.SubStoreID]) do
        if SellOutItemIdSort[self.SubStoreID][GroupID] then
          local SellOutItemIdSortLen = #SellOutItemIdSort[self.SubStoreID][GroupID]
          if not self.ItemIdSort[self.SubStoreID][GroupID] then
            self.ItemIdSort[self.SubStoreID][GroupID] = {}
          end
          local ItemTabLen = #self.ItemIdSort[self.SubStoreID][GroupID]
          for i = 1, SellOutItemIdSortLen do
            self.ItemIdSort[self.SubStoreID][GroupID][ItemTabLen + i] = SellOutItemIdSort[self.SubStoreID][GroupID][i]
          end
        end
      end
    else
      local SellOutItemIdSortLen = #SellOutItemIdSort[self.SubStoreID]
      local ItemIdSortLen = #self.ItemIdSort[self.SubStoreID]
      for i = 1, SellOutItemIdSortLen do
        self.ItemIdSort[self.SubStoreID][ItemIdSortLen + i] = SellOutItemIdSort[self.SubStoreID][i]
      end
    end
  end
  self.CurMoneyTypeList = {}
  for k, v in pairs(StoreMoneyTypeTab) do
    self:AddCurStoreMoneyType(k)
  end
end

function s_CSM_SUI_StoreUI_Common:ItemIdSortByPriority(ItemIdSortTab, IsExistSubTab, GoodsData)
  if not ItemIdSortTab or not ItemIdSortTab[self.SubStoreID] then
    return
  end
  if IsExistSubTab then
    for GroupID, GroupList in pairs(ItemIdSortTab[self.SubStoreID]) do
      local GroupLen = #GroupList
      for i = 1, GroupLen do
        table.sort(ItemIdSortTab[self.SubStoreID][GroupID], function(a, b)
          if GoodsData[a].Priority and GoodsData[b].Priority then
            return GoodsData[a].Priority < GoodsData[b].Priority
          else
            return a < b
          end
        end)
      end
    end
  else
    table.sort(ItemIdSortTab[self.SubStoreID], function(a, b)
      if GoodsData[a].Priority and GoodsData[b].Priority then
        return GoodsData[a].Priority < GoodsData[b].Priority
      else
        return a < b
      end
    end)
  end
end

function s_CSM_SUI_StoreUI_Common:CloseStore()
  _SP.Logger.Log(string.format("s_CSM_SUI_StoreUI_Common:CloseStore "))
  self.ParentSubModule:CloseStore()
  if self.StoreModule then
    self.StoreModule:CloseStore(self.StoreID)
  end
  self:ClearData()
end

function s_CSM_SUI_StoreUI_Common:ReqBuyItem(ItemID, ItemNum)
  local BuyGoods = {}
  BuyGoods.ID = ItemID
  BuyGoods.Num = ItemNum
  _SP.Logger.Log(string.format("s_CSM_SUI_StoreUI_Common:ReqBuyItem SubStoreID:%d  ItemID:%d  ItemNum:%d", self.SubStoreID, ItemID, ItemNum))
  if self.SysStoreMain then
    self.SysStoreMain.OnBuyCommodityBtnPressedDelegate:Broadcast(self.SubStoreID, BuyGoods)
  end
end

function s_CSM_SUI_StoreUI_Common:OnBuyCommodityReturn(MsgInfo)
  if not MsgInfo then
    return
  end
end

function s_CSM_SUI_StoreUI_Common:OnBuySDKReturn(MsgInfo)
  _SP.Logger.Log(string.format("s_CSM_SUI_StoreUI_Common:OnBuySDKReturn   MsgInfo:%s", _SP.TableToString(MsgInfo)))
  if not MsgInfo then
    return
  end
  local resultCode = MsgInfo.result or MsgInfo.ret
  if 0 == resultCode then
    self:ShowPopupPurchaseSuccess(MsgInfo.goods)
  else
  end
end

function s_CSM_SUI_StoreUI_Common:OnPayDoneReturn(MsgInfo)
  _SP.Logger.Log(string.format("s_CSM_SUI_StoreUI_Common:OnPayDoneReturn   MsgInfo:%s", _SP.TableToString(MsgInfo)))
  if not MsgInfo then
    return
  end
  if 0 == MsgInfo.ret then
  else
  end
end

function s_CSM_SUI_StoreUI_Common:SetCurTabIndex(TabIndex)
  if self.SubStoreIdSort[TabIndex] then
    self.CurTabIndex = TabIndex
    self.SubStoreID = self.SubStoreIdSort[TabIndex]
    local SubStoreTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SubStoreTable)
    local SubStoreData = SubStoreTable[self.SubStoreID]
    if SubStoreData then
      self.SubStoreType = SubStoreData.StoreType
      if self.SubStoreType == _SP.DataManager.DataEnumTypeConfig.StoreType.MonthCard then
        self.ViewModel:SetWidgetLuaBindingValueNoControllerID("ItemPageVisi", UE.ESlateVisibility.Collapsed)
        self.ParentSubModule:SetMonthCardMainUIOpen(true, self.SubStoreID)
        self.CurMoneyTypeList = {}
        self:AddCurStoreMoneyType(_SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond)
      elseif self.ViewModel.MonthlyCardVsi == UE.ESlateVisibility.SelfHitTestInvisible then
        self.ViewModel:SetWidgetLuaBindingValueNoControllerID("ItemPageVisi", UE.ESlateVisibility.Collapsed)
        self.ParentSubModule:SetMonthCardMainUIOpen(false)
      end
    end
    self.StoreModule:OpenSubStore(self.SubStoreID)
  end
end

function s_CSM_SUI_StoreUI_Common:GetCurStoreIdAndSubStoreId()
  return self.StoreID, self.SubStoreID
end

function s_CSM_SUI_StoreUI_Common:GetStoreNameId()
  return self.StoreNameId
end

function s_CSM_SUI_StoreUI_Common:GetCurTabIndex()
  return self.CurTabIndex
end

function s_CSM_SUI_StoreUI_Common:GetCurSubStoreType()
  return self.SubStoreType
end

function s_CSM_SUI_StoreUI_Common:SetCurSubTabIndex(SubTabIndex)
  self.CurSubTabIndex = SubTabIndex
end

function s_CSM_SUI_StoreUI_Common:GetCurSubTabIndex()
  return self.CurSubTabIndex
end

function s_CSM_SUI_StoreUI_Common:GetTabInfo()
  local TabInfo = {}
  local Len = #self.SubStoreIdSort
  for i = 1, Len do
    local SubStoreData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubStoreTable, self.SubStoreIdSort[i])
    TabInfo[i] = SubStoreData.Name or 0
  end
  return TabInfo
end

function s_CSM_SUI_StoreUI_Common:GetSubTabInfo()
  return self.GroupIdSort[self.SubStoreID]
end

function s_CSM_SUI_StoreUI_Common:GetCurItemListSort()
  if self.CurSubTabIndex > 0 then
    local GroupId = self.GroupIdSort[self.SubStoreID][self.CurSubTabIndex]
    return self.ItemIdSort[self.SubStoreID][GroupId]
  else
    return self.ItemIdSort[self.SubStoreID]
  end
end

function s_CSM_SUI_StoreUI_Common:GetCurItemInfoById(ItemId)
  if self.SysStoreMain then
    return self.SysStoreMain:GetStoreGoodsDataByID(self.SubStoreID, ItemId)
  end
end

function s_CSM_SUI_StoreUI_Common:SetCurShopMoneyType(MoneyType)
  self.CurShopMoneyType = MoneyType
end

function s_CSM_SUI_StoreUI_Common:GetCurStoreMoneyType()
  return self.CurMoneyTypeList
end

function s_CSM_SUI_StoreUI_Common:AddCurStoreMoneyType(MoneyType)
  if MoneyType then
    local TypeLen = #self.CurMoneyTypeList
    self.CurMoneyTypeList[TypeLen + 1] = MoneyType
  end
end

function s_CSM_SUI_StoreUI_Common:GetDropIDTab(ItemId)
  local P_ItemTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemId)
  if not P_ItemTableInfo then
    return
  end
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_SUI_StoreUI_Common : PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = _SP.ModuleManager.CurrentModule.SubModules.ItemTableReader
  local ItemType = ItemTableReader:GetItemTypeByID(ItemId)
  if not ItemType or not P_ItemTableInfo.Param then
    return
  end
  if ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.FixedDropAuto then
    return
  end
  local FixedDropTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FixedDropTable)
  if not FixedDropTable then
    return
  end
  local DropIDTab = {}
  for _, Info in pairs(FixedDropTable) do
    for _, DropID in pairs(P_ItemTableInfo.Param) do
      if Info.DropID == DropID then
        local Len = #DropIDTab + 1
        if Info.ItemID and Info.ItemCount then
          DropIDTab[Len] = {
            Info.ItemID,
            Info.ItemCount
          }
        end
      end
    end
  end
  return DropIDTab
end

function s_CSM_SUI_StoreUI_Common:GetSubStoreIdByStoreType(StoreType)
  local SubStoreTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SubStoreTable)
  for SubStoreId, info in pairs(SubStoreTable) do
    if info.StoreType == StoreType then
      return SubStoreId
    end
  end
  return nil
end

function s_CSM_SUI_StoreUI_Common:GetSubStoreIndexByStoreType(StoreType)
  local SubStoreTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SubStoreTable)
  for StoreIndex, SubStoreID in pairs(self.SubStoreIdSort) do
    if SubStoreTable[SubStoreID] and SubStoreTable[SubStoreID].StoreType == StoreType then
      return StoreIndex
    end
  end
  return nil
end

function s_CSM_SUI_StoreUI_Common:ShowPopupTipsPurchaseFailed(LimitErrorCode, ParamTab)
  _SP.Logger.Log(string.format("s_CSM_SUI_StoreUI_Common:ShowPopupTipsPurchaseFailed  LimitErrorCode:%d", LimitErrorCode))
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("s_CSM_SUI_StoreUI_Common:ShowPopupTipsPurchaseFailed    Popup is nil ")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {}
  local titleId = 1010700093
  if 40020 == LimitErrorCode then
    titleId = 1010700097
  end
  local tipsId = self.PayLimitErrorCodeTransTab[LimitErrorCode]
  if not tipsId then
    titleId = 1010600008
    tipsId = 1010700091
  end
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(titleId)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(tipsId)
  if LimitErrorCode > 40011 and LimitErrorCode < 40014 or LimitErrorCode > 40017 and LimitErrorCode < 40021 then
    local CostLimit = 0
    if ParamTab and ParamTab.RemainPaymentAmount then
      CostLimit = tonumber(ParamTab.RemainPaymentAmount)
      CostLimit = math.floor(CostLimit)
    end
    CostLimit = tostring(CostLimit)
    args.content = UE.USPFunctionLibrary.FormatText_CPP(tips, CostLimit)
  else
    args.content = string.format(tips)
  end
  args.confirmCallBack = self.PopUpTipsClose
  args.luaObject = self
  PopupSystem:OnOpenDialog(args)
end

function s_CSM_SUI_StoreUI_Common:ShowPopupPurchaseSuccess(MsgInfoGoods)
  if not MsgInfoGoods then
    return
  end
  if #MsgInfoGoods < 1 then
    return
  end
  local P_ChargeAwardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ChargeAwardTable)
  if not P_ChargeAwardTable then
    return
  end
  local GoodsTab = {}
  for _, v in pairs(MsgInfoGoods) do
    local P_ChargeAwardTableInfo = P_ChargeAwardTable[v.id]
    if P_ChargeAwardTableInfo then
      local TempItemTab = {}
      if P_ChargeAwardTableInfo.ChargeType == _SP.DataManager.DataEnumTypeConfig.EnmChargeType.ShopGift then
        local P_GiftTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_GiftTable, v.id)
        if P_GiftTableInfo then
          TempItemTab = self:GetDropIDTab(P_GiftTableInfo.ItemID) or {}
        end
      elseif P_ChargeAwardTableInfo.ChargeType == _SP.DataManager.DataEnumTypeConfig.EnmChargeType.MonthCard then
        local P_MonthCardTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MonthCardTable, v.id)
        if P_MonthCardTableInfo then
          TempItemTab[1] = {
            P_MonthCardTableInfo.NowItemId,
            P_MonthCardTableInfo.NowNum
          }
        end
      elseif P_ChargeAwardTableInfo.ChargeType == _SP.DataManager.DataEnumTypeConfig.EnmChargeType.WeekCard then
      elseif P_ChargeAwardTableInfo.ChargeType == _SP.DataManager.DataEnumTypeConfig.EnmChargeType.MoneyShop then
        do
          local P_ChargeMoneyTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ChargeMoneyTable, v.id)
          if P_ChargeMoneyTableInfo then
            local MoneyItemNum = P_ChargeMoneyTableInfo.BaseNum
            if v.isFirstPreSent then
              MoneyItemNum = MoneyItemNum + P_ChargeMoneyTableInfo.FirstPresentNum
            else
              MoneyItemNum = MoneyItemNum + P_ChargeMoneyTableInfo.PresentNum
            end
            TempItemTab[1] = {
              P_ChargeMoneyTableInfo.MoneyItemId,
              MoneyItemNum
            }
          end
        end
      end
      for _, GoodInfo in pairs(TempItemTab) do
        local TempItemInfo = {}
        TempItemInfo.id = GoodInfo[1]
        TempItemInfo.num = GoodInfo[2]
        local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, GoodInfo[1])
        if ItemUIInfo then
          table.insert(GoodsTab, TempItemInfo)
        end
      end
    end
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController then
    SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", GoodsTab, "ObtainItemsUI")
  end
end

function s_CSM_SUI_StoreUI_Common:ShowPopupTipsPurchaseConfirmation(GoodCost, GoodName, GoodsTab)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("s_CSM_SUI_StoreUI_Common:ShowPopupTipsPurchaseConfirmation    Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010700090)
  local tips = _SP.MultiLanguageManager:GetLanguageTransData(1010700092)
  args.content = UE.USPFunctionLibrary.FormatText_CPP(tips, GoodCost, GoodName)
  args.confirmCallBack = self.PopUpTipsPurchaseConfirm
  args.cancelCallBack = self.PopUpTipsClose
  args.luaObject = self
  args.dates = GoodsTab
  PopupSystem:OnOpenDialog(args)
end

function s_CSM_SUI_StoreUI_Common:PopUpTipsPurchaseConfirm(GoodsTab)
  _SP.Logger.Log(string.format("s_CSM_MCUI_MonthCardUI:ReqBuyItems SubStoreID: %d", self.SubStoreID))
  self.StoreModule:OnBuyCommodityBtnPressed(self.SubStoreID, GoodsTab)
end

function s_CSM_SUI_StoreUI_Common:PopUpTipsClose()
end

function s_CSM_SUI_StoreUI_Common:SetIsPopUpShow(IsShow)
  self.isPopUpShow = IsShow
end

function s_CSM_SUI_StoreUI_Common:GetIsPopUpShow()
  return self.isPopUpShow
end

function s_CSM_SUI_StoreUI_Common:AddChildPage(PageWidget, SlotName)
  local UMG_StoreUI_Main_Lua = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_StoreUI_Main")
  local PageSlotName = UMG_StoreUI_Main_Lua.StoreUIName[SlotName]
  if nil ~= PageWidget and nil ~= PageSlotName then
    PageSlotName:AddChild(PageWidget)
  end
end

return s_CSM_SUI_StoreUI_Common

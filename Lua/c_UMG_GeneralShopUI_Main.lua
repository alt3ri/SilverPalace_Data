local c_UMG_GeneralShopUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GeneralShopUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_TabLeft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Tab_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RedDotWidgetRegisterIDTable = {}
  self.RedDotTabRegisterIDTable = {}
  self.RedDotShopTypeRegisterIDTable = {}
  if not self.RedPointType then
    self.RedPointType = {
      ShopType = 1,
      Tab = 2,
      Item = 3
    }
  end
  self.Bind_ShopList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TabLeft.BP_OnEntryInitialized, self, self.RefreshShopList)
  self.Bind_ShopListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TabLeft.BP_OnEntryReleased, self, self.ReleasedShopList)
  self.Bind_PageTypeList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TabTop.BP_OnEntryInitialized, self, self.RefreshPageTypeList)
  self.Bind_PageTypeListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TabTop.BP_OnEntryReleased, self, self.ReleasedPageTypeList)
  self.Bind_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_ScrollBar.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.Bind_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_ScrollBar.BP_OnEntryReleased, self, self.ReleasedItemList)
  self.Bind_ItemListFinished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_ScrollBar.BP_OnListInitFinished, self, self.OnItemListFinish)
  self.GeneralShopUISys = self:GetSubModuleSystem("GeneralShopUI")
  if self.GeneralShopUISys then
    self.ShopModule = self.GeneralShopUISys:GetOtherSubModule("ShopModule")
    if self.ShopModule then
      self.ShopMainSystem = self.ShopModule:GetSubModuleSystem("MainShopSystem")
    end
    self.GeneralShopUISys.Delegate_RefreshItemCount:Bind(self, self.RefreshItemInfo)
    self.Handle_RefreshItemTime = self.GeneralShopUISys:RegisterRefreshItemTimeDelegate(self, self.RefreshItemListTime)
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.BindTab_ShopTabListChild = {}
  self.BindTab_ItemListChild = {}
  self.BindTab_ItemListChildState = {
    {},
    {},
    {},
    {}
  }
  self.BindTab_PageTypeListChild = {}
  self.CurItemListChildIndex = -1
  self.CurItemListChildId = -1
  self.GoodGradeUITable = nil
  self:SetWidgetLuaBindingLocalizedText("EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1019900060)
  self.StoreTabList = self.WidgetBP.UniFallView_TabTop
end

function c_UMG_GeneralShopUI_Main:RefreshShopItemsDragState()
  local FallView = self.WidgetBP.UniFallView_ScrollBar
  if not FallView then
    return
  end
  local bCanDrag = FallView:IsScrollable()
  FallView:SetIsPointerScrollingEnabled(bCanDrag)
end

function c_UMG_GeneralShopUI_Main:OnUnInitialize()
  if self.Bind_ShopList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ShopList)
    self.Bind_ShopList = nil
  end
  if self.Bind_ShopListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ShopListReleased)
    self.Bind_ShopListReleased = nil
  end
  if self.Bind_PageTypeList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_PageTypeList)
    self.Bind_PageTypeList = nil
  end
  if self.Bind_PageTypeListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_PageTypeListReleased)
    self.Bind_PageTypeListReleased = nil
  end
  if self.Bind_ItemList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemList)
    self.Bind_ItemList = nil
  end
  if self.Bind_ItemListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemListReleased)
    self.Bind_ItemListReleased = nil
  end
  if self.Bind_ItemListFinished then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemListFinished)
    self.Bind_ItemListFinished = nil
  end
  self:UnRegisterAllRedPoints()
  if self.GeneralShopUISys then
    self.GeneralShopUISys.Delegate_RefreshItemCount:UnBind()
    if self.Handle_RefreshItemTime then
      self.GeneralShopUISys:UnRegisterRefreshItemTimeDelegate(self.Handle_RefreshItemTime)
      self.Handle_RefreshItemTime = nil
    end
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, v in pairs(self.BindTab_ShopTabListChild or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_ItemListChild or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_ItemListChildState or {}) do
    if v and type(v) == "table" then
      for _, vv in pairs(v) do
        _SP.DelegateEntry:UnRegisterCppDelegate(vv)
      end
    end
  end
  for _, v in pairs(self.BindTab_PageTypeListChild or {}) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
end

function c_UMG_GeneralShopUI_Main:OnShow()
  self:UpdateTopNameAndIcon()
  self:UpdateCurrencyWidget()
end

function c_UMG_GeneralShopUI_Main:UpdateTopNameAndIcon(itemIndex)
  local ShopModule = self.ParentSubModule.ShopModule
  if not ShopModule then
    _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Main:UpdateTopNameAndIcon ShopModule is nil")
    return
  end
  local ShopInfo = ShopModule:GetCurrentShopInfo()
  if not ShopInfo then
    _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Main:UpdateTopNameAndIcon ShopInfo is nil")
    return
  end
  local ShopGroupID = ShopInfo.ShopGroup
  local SystemName = _SP.MultiLanguageManager:GetLanguageTransData(1040020031)
  local ShopIdTab = self.GeneralShopUISys:GetShopIdTab()
  local IndexNum = itemIndex and itemIndex + 1 or 1
  local ShopIdHere = ShopIdTab[IndexNum]
  if ShopIdHere then
    SystemName, _ = self.GeneralShopUISys:GetShopNameAndIconPath(ShopIdHere)
  end
  if ShopGroupID then
    local ShopGroupData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopGroupTable, ShopGroupID)
    if not ShopGroupData then
      _SP.Logger.LogCfgError("c_UMG_GeneralShopUI_Main:UpdateTopNameAndIcon", ShopGroupID, "ID", "[GeneralShopUI]c_UMG_GeneralShopUI_Main:UpdateTopNameAndIcon ShopGroupData is nil, ShopGroupID=%q", ShopGroupID)
      return
    end
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", ShopGroupData.GroupName)
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", SystemName)
    if ShopGroupData and ShopGroupData.GroupIcon and ShopGroupData.GroupIcon ~= "" then
      self.IconLoader:LoadIcon(ShopGroupData.GroupIcon, self, self.OnLoadShopIcon)
    end
  else
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", SystemName)
    local CurShopID = self.GeneralShopUISys:GetCurShopId()
    local ShopUITableRow = CurShopID and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ShopUITable, CurShopID)
    if ShopUITableRow and ShopUITableRow.Icon and "" ~= ShopUITableRow.Icon then
      self.IconLoader:LoadIcon(ShopUITableRow.Icon, self, self.OnLoadShopIcon)
    end
  end
end

function c_UMG_GeneralShopUI_Main:OnLoadShopIcon(Image)
  if Image then
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetIcon(Image)
  end
end

function c_UMG_GeneralShopUI_Main:OnHidden()
  self.CurItemListChildIndex = -1
  self.CurItemListChildId = -1
  self.WidgetBP:StopAllAnimations()
end

function c_UMG_GeneralShopUI_Main:UpdateCurrencyWidget()
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if nil == CurrencyController then
    _SP.Logger.Log("c_UMG_GeneralShopUI_Main:UpdateCurrencyWidget  CurrencyController  is null")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.Log("c_UMG_GeneralShopUI_Main:UpdateCurrencyWidget  PlayerDetailDataModule  is null")
    return
  end
  CurrencyController:SetFeatureKey(nil)
  local CurShopMoneyTypeTab = self.GeneralShopUISys:GetCurShopMoneyType() or {}
  local CurrencyInfoList = {}
  for i, ItemID in pairs(CurShopMoneyTypeTab) do
    local bShowAddButton = self.GeneralShopUISys:IsCurrencyReplenishable(ItemID)
    CurrencyInfoList[i] = {
      ItemID = ItemID,
      bShowAddButton = bShowAddButton,
      LuaObject = self,
      ButtonCallback = self.OnClickAddCoin,
      ButtonCallbackParam = {
        {ItemListIds = CurShopMoneyTypeTab, Index = i}
      }
    }
  end
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_GeneralShopUI_Main:OnClickAddCoin(Params)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Main : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = Params.ItemListIds,
    CurClickIndex = Params.Index
  }
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_GeneralShopUI_Main:RefreshItemInfo(IsFirst)
  if IsFirst then
    self:RefreshShopListCount()
    self:RefreshPageTypeListCount()
  end
  self:RefreshItemListCount()
end

function c_UMG_GeneralShopUI_Main:RefreshShopListCount()
  local ShopIdTab = self.GeneralShopUISys:GetShopIdTab()
  local ShopIdTabLen = #ShopIdTab
  if ShopIdTabLen > 1 then
    self.WidgetBP.UniFallView_TabLeft:BP_SetListItems(ShopIdTabLen)
    self:SetWidgetLuaBindingValue("UniFallView_TabLeft_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UniFallView_TabLeft_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_GeneralShopUI_Main:RefreshPageTypeListCount()
  local PageTypeTab = self.GeneralShopUISys:GetPageTypeTab()
  local PageTypeTabLen = #PageTypeTab
  if PageTypeTabLen > 0 then
    self.WidgetBP.UniFallView_TabTop:BP_ResetItems(PageTypeTabLen)
    self.WidgetBP.UniFallView_TabTop:BP_SetSelectedItem(0)
    self:SetWidgetLuaBindingValue("HorizontalBox_Tab_Top_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("HorizontalBox_Tab_Top_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_GeneralShopUI_Main:RefreshItemListCount()
  self.CurItemListChildIndex = -1
  local ItemListData = self.GeneralShopUISys:GetCurPageItemListDataSort()
  local ItemsLen = #ItemListData
  self.WidgetBP.UniFallView_ScrollBar:BP_SetListItems(ItemsLen)
  self.WidgetBP.UniFallView_ScrollBar:ScrollToTop()
  if ItemsLen > 0 then
    self.WidgetBP.EmptyPlaceHolder:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.EmptyPlaceHolder:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_GeneralShopUI_Main:RefreshShopList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local ShopIdTab = self.GeneralShopUISys:GetShopIdTab()
  local ShopIdHere = ShopIdTab[IndexNum]
  local ShopName, _ = self.GeneralShopUISys:GetShopNameAndIconPath(ShopIdHere)
  ShopName = ShopName or ""
  self:RegisterRedPoint(self.RedPointType.ShopType, IndexNum, ItemListChild, ShopIdHere)
  if ShopIdHere == self.GeneralShopUISys:GetCurShopId() then
    ItemListChild:WBPSetSelect(true)
    self.WidgetBP.UniFallView_TabLeft:BP_SetSelectedItem(itemIndex)
  else
    ItemListChild:WBPSetSelect(false)
  end
  ItemListChild.Text_Tab:SetText(ShopName)
  self.BindTab_ShopTabListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnClicked, self, self.OnClicked_ShopTabListChild, itemIndex)
end

function c_UMG_GeneralShopUI_Main:ReleasedShopList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_ShopTabListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ShopTabListChild[IndexNum])
    self.BindTab_ShopTabListChild[IndexNum] = nil
  end
  if self.RedDotShopTypeRegisterIDTable and self.RedDotShopTypeRegisterIDTable[IndexNum] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotShopTypeRegisterIDTable[IndexNum])
    self.RedDotShopTypeRegisterIDTable[IndexNum] = nil
  end
end

function c_UMG_GeneralShopUI_Main:RefreshPageTypeList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local PageTypeTab = self.GeneralShopUISys:GetCurShopPageSortInfo()
  local PageTypeIdHere = PageTypeTab[IndexNum]
  self:RegisterRedPoint(self.RedPointType.Tab, IndexNum, ItemListChild, PageTypeIdHere)
  local PageTypeTabNameId = self.GeneralShopUISys:GetPageTypeTabNameIdById(PageTypeIdHere)
  if not PageTypeTabNameId then
    return
  end
  local currentPageID = self.GeneralShopUISys:GetCurShopPageId()
  if PageTypeIdHere == currentPageID then
    ItemListChild:NativeSetSelect(true)
  else
    ItemListChild:NativeSetSelect(false)
  end
  local TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(PageTypeTabNameId)
  ItemListChild.Text_Tab:SetText(TempTextStr)
  self.BindTab_PageTypeListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnClicked, self, self.OnClicked_PageTypeListChild, itemIndex)
end

function c_UMG_GeneralShopUI_Main:ReleasedPageTypeList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_PageTypeListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_PageTypeListChild[IndexNum])
    self.BindTab_PageTypeListChild[IndexNum] = nil
  end
  if self.RedDotTabRegisterIDTable and self.RedDotTabRegisterIDTable[IndexNum] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotTabRegisterIDTable[IndexNum])
    self.RedDotTabRegisterIDTable[IndexNum] = nil
  end
end

function c_UMG_GeneralShopUI_Main:RegisterRedPoint(redPointType, index, widget, param)
  if not (self.RedDotUIModule and widget) or not widget.UMG_Common_RedDot then
    return
  end
  local configType, registerTable
  if redPointType == self.RedPointType.ShopType then
    configType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.CommonShopRefreshType
    registerTable = self.RedDotShopTypeRegisterIDTable
  elseif redPointType == self.RedPointType.Tab then
    configType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.CommonShopRefreshTab
    registerTable = self.RedDotTabRegisterIDTable
  elseif redPointType == self.RedPointType.Item then
    configType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.CommonShopRefreshItem
    registerTable = self.RedDotWidgetRegisterIDTable
  else
    return
  end
  if not registerTable then
    return
  end
  if registerTable[index] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(registerTable[index])
    registerTable[index] = nil
  end
  registerTable[index] = self.RedDotUIModule:RegisterRedDotWidget(configType, widget.UMG_Common_RedDot, param)
end

function c_UMG_GeneralShopUI_Main:RegisterMultiRedPoint(commodityID)
  local shopID, pageTabID = self.GeneralShopUISys:GetShopAndPageByCommodity(commodityID)
  local DynamicInfos = {
    {
      RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.CommonShopRefreshType,
      DynamicId = shopID
    },
    {
      RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.CommonShopRefreshTab,
      DynamicId = pageTabID
    },
    {
      RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.CommonShopRefreshItem,
      DynamicId = commodityID
    }
  }
  self.RedDotUIModule:AddMultiLayerDynamicRedDotNode(DynamicInfos)
end

function c_UMG_GeneralShopUI_Main:UnRegisterAllRedPoints()
  if not self.RedDotUIModule then
    _SP.Logger.LogError("c_UMG_GeneralShopUI_Main:UnRegisterAllRedPoints RedDotUI is nil!")
    return
  end
  if self.RedDotShopTypeRegisterIDTable then
    for _, regID in pairs(self.RedDotShopTypeRegisterIDTable) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(regID)
    end
    self.RedDotShopTypeRegisterIDTable = nil
  end
  if self.RedDotTabRegisterIDTable then
    for _, regID in pairs(self.RedDotTabRegisterIDTable) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(regID)
    end
    self.RedDotTabRegisterIDTable = nil
  end
  if self.RedDotWidgetRegisterIDTable then
    for _, regID in pairs(self.RedDotWidgetRegisterIDTable) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(regID)
    end
    self.RedDotWidgetRegisterIDTable = nil
  end
end

function c_UMG_GeneralShopUI_Main:RefreshItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local ItemListDataSort = self.GeneralShopUISys:GetCurPageItemListDataSort()
  local ItemListData = self.GeneralShopUISys:GetCurShopItemListData()
  local ItemId = ItemListDataSort[IndexNum] or 0
  local ChildInfo = ItemListData[ItemId]
  if ChildInfo and ChildInfo.RedPointWhenRefresh then
    self:RegisterRedPoint(self.RedPointType.Item, IndexNum, ItemListChild, ItemId)
    self:RegisterMultiRedPoint(ItemId)
  end
  if ItemId == self.CurItemListChildId and ChildInfo and ChildInfo.StoreNum <= 0 then
    self.CurItemListChildId = -1
  end
  local TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700016)
  ItemListChild.TextSellOut:SetText(TempTextStr)
  TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700074)
  ItemListChild.CornerTag_PurchaseLimit.TextLimit:SetText(TempTextStr)
  ItemListChild.Icon_InCartState:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemListChild.Img_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
  local ChildName = ""
  local IsNoSellOutInt = 0
  local IsLocked = false
  local PrecondInfo
  if nil ~= ChildInfo then
    ChildName = ChildInfo.Name
    PrecondInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopGoodsPreconditionTable, ChildInfo.CommodityID)
    if 0 == ChildInfo.StoreNum then
      IsNoSellOutInt = 1
    elseif PrecondInfo and 1 == ChildInfo.PreCondition then
      IsNoSellOutInt = 1
      IsLocked = true
    end
    if ChildInfo.IsLimitCount then
      ItemListChild.CornerTag_PurchaseLimit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local LimitCountStrTab = {
        "0",
        "/",
        "0"
      }
      LimitCountStrTab[1] = tostring(ChildInfo.StoreNum)
      LimitCountStrTab[3] = tostring(ChildInfo.StoreMaxNum)
      local LimitCountStr = table.concat(LimitCountStrTab)
      ItemListChild.CornerTag_PurchaseLimit.TextLimitCount:SetText(LimitCountStr)
    else
      ItemListChild.CornerTag_PurchaseLimit:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if "" ~= ChildInfo.Cost_TypePath then
      self.IconLoader:LoadIcon(ChildInfo.Cost_TypePath, self, self.OnLoadListIcon, self.WidgetBP.UniFallView_ScrollBar, itemIndex, "Icon_Currency")
      ItemListChild.Icon_Currency:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      ItemListChild.Icon_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local MyCoinNum = self.GeneralShopUISys:GetPlayerCoinNum(ChildInfo.CostID)
    local CoinsNumStr = tostring(ChildInfo.Cost_Money)
    if MyCoinNum < ChildInfo.Cost_Money then
      local CostMoneyTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010700080)
      CoinsNumStr = UE.USPFunctionLibrary.FormatText_CPP(CostMoneyTrans, CoinsNumStr)
    end
    if ChildInfo.DiscountVal > 0 then
      TempTextStr = tostring(ChildInfo.OriginalCost)
      ItemListChild.Text_PrediscountPrice:SetText(TempTextStr)
      local DiscountStrTab = {
        "-",
        "",
        "%"
      }
      DiscountStrTab[2] = tostring(ChildInfo.DiscountVal)
      TempTextStr = table.concat(DiscountStrTab)
      ItemListChild.Text_Discount:SetText(TempTextStr)
      ItemListChild.Switch_Discount:SetActiveWidgetIndex(0)
      ItemListChild.CornerTag_Discount:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      ItemListChild.Switch_Discount:SetActiveWidgetIndex(1)
      ItemListChild.CornerTag_Discount:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local args = {
      bShowMarkers = false,
      bShowItemNum = true,
      bShowSatiety = false
    }
    if "" ~= ChildInfo.BuffIcon then
      args.bShowMarkers = true
    end
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, ItemListChild, ChildInfo.ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.CommodityBG, args, true)
    local ItemBGName = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.ExchangeBG, ChildInfo.GoodGrade)
    if ItemBGName then
      self.IconLoader:LoadIcon(ItemBGName, self, self.OnLoadIcon, ItemListChild.Img_Bg)
    end
    local ItemIconName = ChildInfo.Icon
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    local ItemType = 0
    if ItemTableReader then
      ItemType = ItemTableReader:GetItemTypeByID(ChildInfo.ItemID)
    end
    self.IconLoader:LoadIcon(ItemIconName, self, self.OnListLoadGoodsIcon, ItemListChild, ItemType)
    ItemListChild.Text_Price:SetText(CoinsNumStr)
    if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.HomeFurniture then
      self:SetCornerTag(ItemListChild, ChildInfo.SizeType)
    end
    local ExistTimeLimit, TextCountdown = self.GeneralShopUISys:GetLimitTimeStrByEndTime(ChildInfo.LimitEndTime)
    local IsCdLimit = ChildInfo.LimitTimeType >= _SP.DataManager.DataEnumTypeConfig.GoodsTimeType.NaturalMonth
    if ExistTimeLimit then
      if "0" == TextCountdown then
        self.GeneralShopUISys:ReqUpdateCurShopItems()
      end
      ItemListChild.CornerTag_LimitedTimeSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.CornerTag_LimitedTimeSale.Text_LimitedTimeSale:SetText(TextCountdown)
      local ClockIconPath = ""
      if IsCdLimit then
        ClockIconPath = self.ParentSubModule.SubModuleConfig.LimitTimeIconPath.LimitCycle
      else
        ClockIconPath = self.ParentSubModule.SubModuleConfig.LimitTimeIconPath.LimitOnce
      end
    else
      ItemListChild.CornerTag_LimitedTimeSale:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  ItemListChild.CornerTag_RefreshingTimeSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemListChild.Text_Name:SetText(ChildName)
  if 0 == IsNoSellOutInt then
    ItemListChild.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    ItemListChild.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemListChild.SW_NotForSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local LocalizedText
    if IsLocked then
      ItemListChild.SW_NotForSale:SetActiveWidgetIndex(2)
      if PrecondInfo and PrecondInfo.PrecondType1 == _SP.DataManager.DataEnumTypeConfig.ShopPrecondType.IntelCenterLevel then
        LocalizedText = _SP.MultiLanguageManager:TryGetLocalizedText(1890000141, nil, PrecondInfo.Params1[1])
      else
        LocalizedText = _SP.MultiLanguageManager:TryGetLocalizedText(1010700201)
      end
    else
      ItemListChild.SW_NotForSale:SetActiveWidgetIndex(2)
      LocalizedText = _SP.MultiLanguageManager:TryGetLocalizedText(1010700016)
    end
    if LocalizedText then
      ItemListChild.TextSellOut:SetText(LocalizedText)
      ItemListChild.Text_SellOut:SetText(LocalizedText)
    end
  end
  ItemListChild.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.BindTab_ItemListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnClicked, self, function()
    _SP.Logger.Log("c_UMG_GeneralShopUI_Main:OnClicked_ItemListChild")
    if not IsLocked then
      self:OnClicked_ItemListChild(IndexNum, ItemId)
    end
  end)
  _SP.Logger.Log("c_UMG_GeneralShopUI_Main:RegisterMulticastCPPDelegate Bind Item->OnClicked  ")
  self.BindTab_ItemListChildState[1][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnHovered, self, self.OnHovered_ItemListChild, itemIndex)
  self.BindTab_ItemListChildState[2][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnUnHovered, self, self.OnUnHovered_ItemListChild, itemIndex)
  self.BindTab_ItemListChildState[3][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnPressed, self, self.OnPressed_ItemListChild, itemIndex)
  self.BindTab_ItemListChildState[4][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnReleased, self, self.OnReleased_ItemListChild, itemIndex)
  if self.CurItemListChildId > 0 then
    if self.CurItemListChildId == ItemId then
      self.CurItemListChildIndex = IndexNum
    end
  elseif self.CurItemListChildIndex < 0 and 0 == IsNoSellOutInt then
    self.CurItemListChildIndex = IndexNum
    self.CurItemListChildId = ItemId
  end
end

function c_UMG_GeneralShopUI_Main:ReleasedItemList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ItemListChild[IndexNum])
    self.BindTab_ItemListChild[IndexNum] = nil
  end
  if self.RedDotWidgetRegisterIDTable and self.RedDotWidgetRegisterIDTable[IndexNum] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotWidgetRegisterIDTable[IndexNum])
    self.RedDotWidgetRegisterIDTable[IndexNum] = nil
  end
  for k, v in pairs(self.BindTab_ItemListChildState) do
    if v and type(v) == "table" and v[IndexNum] then
      _SP.DelegateEntry:UnRegisterCppDelegate(v[IndexNum])
      self.BindTab_ItemListChildState[k][IndexNum] = nil
    end
  end
end

function c_UMG_GeneralShopUI_Main:OnItemListFinish()
  self.WidgetBP.UniFallView_ScrollBar:BP_SetSelectedItem(0)
  self:RefreshShopItemsDragState()
end

function c_UMG_GeneralShopUI_Main:RefreshItemListTime()
  local minInterval = math.huge
  local ItemsNum = self.WidgetBP.UniFallView_ScrollBar:GetListItems()
  ItemsNum = ItemsNum - 1
  for Index = 0, ItemsNum do
    local ChildWidget = self.WidgetBP.UniFallView_ScrollBar:GetEntryWidgetFromItem(Index)
    if ChildWidget then
      local interval = self:RefreshItemTimeSolo(Index, ChildWidget)
      if interval and interval >= 0 then
        minInterval = math.min(minInterval, interval)
      end
    end
  end
  if minInterval == math.huge then
    self.GeneralShopUISys.RefreshItemListTimeCycle = nil
  else
    self.GeneralShopUISys.RefreshItemListTimeThreshold = math.max(minInterval, 5)
  end
end

function c_UMG_GeneralShopUI_Main:RefreshItemTimeSolo(Index, ChildWidget)
  local ExistTimeLimit = false
  local TextCountdown = ""
  local NextRefreshInterval = -1
  local EntryIndex = self.WidgetBP.UniFallView_ScrollBar:GetEntryIndex(Index)
  local ItemListDataSort = self.GeneralShopUISys:GetCurPageItemListDataSort()
  local ItemListData = self.GeneralShopUISys:GetCurShopItemListData()
  local ItemId = ItemListDataSort[EntryIndex + 1] or 0
  local ChildInfo = ItemListData[ItemId]
  if ChildInfo then
    ExistTimeLimit, TextCountdown, NextRefreshInterval = self.GeneralShopUISys:GetLimitTimeStrByEndTime(ChildInfo.LimitEndTime)
  end
  if ExistTimeLimit then
    ChildWidget.CornerTag_LimitedTimeSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ChildWidget.CornerTag_LimitedTimeSale.Text_LimitedTimeSale:SetText(TextCountdown)
    if "0" == TextCountdown then
      self.GeneralShopUISys:ReqUpdateCurShopItems()
    end
  else
    ChildWidget.CornerTag_LimitedTimeSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  ChildWidget.CornerTag_RefreshingTimeSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  return NextRefreshInterval
end

function c_UMG_GeneralShopUI_Main:OnClicked_ShopTabListChild(delegateID, itemIndex)
  local ShopIdTab = self.GeneralShopUISys:GetShopIdTab()
  local CurShopId = self.GeneralShopUISys:GetCurShopId()
  local NextShopId = ShopIdTab[itemIndex + 1]
  if NextShopId == CurShopId then
    return
  end
  local TabItemWidget = self.WidgetBP.UniFallView_TabLeft:GetEntryWidgetFromItem(itemIndex)
  self.WidgetBP.UniFallView_TabLeft:BP_SetSelectedItem(itemIndex)
  if TabItemWidget then
    for index, shopId in pairs(ShopIdTab) do
      if CurShopId == shopId then
        local PreTabItemWidget = self.WidgetBP.UniFallView_TabLeft:GetEntryWidgetFromItem(index - 1)
        if PreTabItemWidget then
          PreTabItemWidget:WBPSetSelect(false)
        end
        break
      end
    end
    TabItemWidget:WBPSetSelect(true)
    self.GeneralShopUISys:SetCurShopId(NextShopId)
    self:UpdateTopNameAndIcon(itemIndex)
    self:RefreshPageTypeListCount()
    self:RefreshItemListCount()
    self:UpdateCurrencyWidget()
    if not self.ShopMainSystem then
      return
    end
    self:TrackShop(self.ShopMainSystem.ShopButtonType.SwitchShopTab, {before_shop_id = CurShopId})
  end
end

function c_UMG_GeneralShopUI_Main:TrackShop(buttonType, extraParams)
  if not self.ShopModule or not self.ShopMainSystem then
    return
  end
  extraParams = extraParams or {}
  extraParams.shop_id = self.GeneralShopUISys:GetCurShopId()
  extraParams.shop_tab_id = self.GeneralShopUISys:GetCurShopPageId()
  extraParams.goods_info = self.GeneralShopUISys:GetGoodsInfoForTrack()
  self.ShopModule:TrackShopChange(buttonType, extraParams)
end

function c_UMG_GeneralShopUI_Main:OnClicked_PageTypeListChild(delegateID, itemIndex)
  local ShopPageTab = self.GeneralShopUISys:GetCurShopPageSortInfo()
  local CurShopPageId = self.GeneralShopUISys:GetCurShopPageId()
  local NextShopPageId = ShopPageTab[itemIndex + 1]
  if NextShopPageId == CurShopPageId then
    return
  end
  local TabItemWidget = self.WidgetBP.UniFallView_TabTop:GetEntryWidgetFromItem(itemIndex)
  self.WidgetBP.UniFallView_TabTop:BP_SetSelectedItem(itemIndex)
  if TabItemWidget then
    for index, pageTypeId in pairs(ShopPageTab) do
      if CurShopPageId == pageTypeId then
        local PreTabItemWidget = self.WidgetBP.UniFallView_TabTop:GetEntryWidgetFromItem(index - 1)
        if PreTabItemWidget then
          PreTabItemWidget:NativeSetSelect(false)
        end
        break
      end
    end
    TabItemWidget:NativeSetSelect(true)
    self.GeneralShopUISys:SetCurShopPageId(NextShopPageId)
    self:RefreshItemListCount()
    if not self.ShopMainSystem then
      return
    end
    self:TrackShop(self.ShopMainSystem.ShopButtonType.SwitchGoodsTab, {before_shop_tab_id = CurShopPageId})
  end
end

function c_UMG_GeneralShopUI_Main:BuildItemClickTrackParams(ItemId)
  local ItemListData = self.GeneralShopUISys:GetCurShopItemListData()
  local ChildInfo = ItemListData and ItemListData[ItemId]
  local TrackParams = {goods_id = ItemId}
  if ChildInfo then
    TrackParams.cost_num = ChildInfo.Cost_Money
    TrackParams.discount_num = ChildInfo.OriginalCost
    if ChildInfo.DiscountVal and ChildInfo.DiscountVal > 0 then
      TrackParams.discount = ChildInfo.DiscountVal
    end
    if ChildInfo.LimitEndTime and ChildInfo.LimitEndTime > 0 then
      local CurTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
      if CurTime then
        local duration = ChildInfo.LimitEndTime - CurTime
        if duration > 0 then
          TrackParams.duration = duration
        end
      end
    end
  end
  TrackParams.shop_id = self.GeneralShopUISys:GetCurShopId()
  TrackParams.shop_tab_id = self.GeneralShopUISys:GetCurShopPageId()
  local ButtonType = self.ShopMainSystem.ShopButtonType.ClickGoodsDetail
  if ChildInfo and ChildInfo.Cost_Money and ChildInfo.CostID then
    local MyCoinNum = self.GeneralShopUISys:GetPlayerCoinNum(ChildInfo.CostID)
    if MyCoinNum >= ChildInfo.Cost_Money and ChildInfo.StoreNum > 0 then
      ButtonType = self.ShopMainSystem.ShopButtonType.ClickBuyOrCart
    end
  end
  return ButtonType, TrackParams
end

function c_UMG_GeneralShopUI_Main:OnClicked_ItemListChild(ItemTabIndex, ItemId)
  _SP.Logger.Log(string.format("c_UMG_GeneralShopUI_Main:OnClicked_ItemListChild    ItemTabIndex:%d ,ItemId:%d", ItemTabIndex, ItemId))
  if self.CurItemListChildIndex ~= ItemTabIndex then
    self.CurItemListChildIndex = ItemTabIndex
    self.CurItemListChildId = ItemId
  end
  if self.RedDotUIModule then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.CommonShopRefreshItem, {ItemId})
  end
  if self.GeneralShopUISys then
    self.GeneralShopUISys:OpenPopPurchaseItem(ItemId)
    local buttonType, trackParams = self:BuildItemClickTrackParams(ItemId)
    self:TrackShop(buttonType, trackParams)
  end
end

function c_UMG_GeneralShopUI_Main:OnHovered_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_ScrollBar:GetEntryWidgetFromItem(Index)
  if Item then
  end
end

function c_UMG_GeneralShopUI_Main:OnUnHovered_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_ScrollBar:GetEntryWidgetFromItem(Index)
  if Item then
  end
end

function c_UMG_GeneralShopUI_Main:OnPressed_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_ScrollBar:GetEntryWidgetFromItem(Index)
  if Item then
    Item:PlayAnimation(Item.Pressed)
  end
end

function c_UMG_GeneralShopUI_Main:OnReleased_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_ScrollBar:GetEntryWidgetFromItem(Index)
  if Item then
    Item:PlayAnimation(Item.Pressed, 0, 1, 1)
  end
end

function c_UMG_GeneralShopUI_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.Log("c_UMG_GeneralShopUI_Main:BindEvent_UMG_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked ")
  self.ParentSubModule:TryExitSystem(true, self.ShopMainSystem.ShopButtonType.CloseShop)
end

function c_UMG_GeneralShopUI_Main:OnLoadStaticIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_GeneralShopUI_Main:OnLoadListIcon(Texture, ListWidget, itemIndex, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(itemIndex)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_GeneralShopUI_Main:OnUINavigationHappened(WidgetPath, bIsTrigger, DirectionFor, CurrentNavigationInfo)
  if true ~= bIsTrigger or DirectionFor == _SP.UIManager.UIManagerConfig.UINavigationEvent.Exit then
  end
end

function c_UMG_GeneralShopUI_Main:IsEnableGamepadKey()
  if self.ControllerID ~= nil and _SP.UIManager:GetCurrentNavigationUserWidgetID() == self.ControllerID then
    return true
  end
  return false
end

function c_UMG_GeneralShopUI_Main:OnShowPlatformCallFunc()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_GeneralShopUI_Main:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListKeyboard = {}
  local OperationListGamepad = {
    {DescID = 1000012120},
    {DescID = 1000012121},
    {DescID = 1000012122}
  }
  Controller:SetOperationOnKeyboard(OperationListKeyboard)
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_GeneralShopUI_Main:OnListLoadGoodsIcon(Texture, ListWidget, ItemType)
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Equipment then
    ListWidget.SW_Icon:SetActiveWidgetIndex(2)
    ListWidget.Image_WeaponIcon:SetBrushFromTexture(Texture)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    ListWidget.SW_Icon:SetActiveWidgetIndex(1)
    ListWidget.Icon_Character:SetBrushFromTexture(Texture)
  else
    ListWidget.SW_Icon:SetActiveWidgetIndex(0)
    ListWidget.Icon_Prop:SetBrushFromTexture(Texture)
  end
end

function c_UMG_GeneralShopUI_Main:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_GeneralShopUI_Main:SetCornerTag(ItemListChild, SizeType)
  local SizeEnum = _SP.DataManager.DataEnumTypeConfig.HomeDecorationSizeType
  local SizeTexts = {
    [SizeEnum.XS] = "XS",
    [SizeEnum.S] = "S",
    [SizeEnum.M] = "M",
    [SizeEnum.L] = "L",
    [SizeEnum.XL] = "XL",
    [SizeEnum.XXL] = "XXL",
    [SizeEnum.XXXL] = "XXXL"
  }
  local SizeText = SizeTexts[SizeType]
  ItemListChild.CornerTag_Size.Text_Size:SetText(SizeText or "")
  local SizeVisibility = SizeText and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  ItemListChild.CornerTag_Size:SetVisibility(SizeVisibility)
end

return c_UMG_GeneralShopUI_Main

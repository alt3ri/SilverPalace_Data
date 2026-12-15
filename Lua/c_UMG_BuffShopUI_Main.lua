local c_UMG_BuffShopUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BuffShopUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_66_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_66_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_66_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_66_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_Button_Delete_DeleteKeyBegin_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_Button_Delete_DeleteKeyEnd_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_Img_Preview_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_FunctionTip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_FunctionTip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_Common_Btn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SatietyShopUI_Panel_1_Common_Btn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_BuffListTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_BoxBuffListTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_TextNoBuff_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_BoxNoBuffShow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_CartTextNone_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_TextShoppingCart_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.RedDotWidgetRegisterIDTable = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.Bind_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_ScrollBar.BP_OnEntryInitialized, self, self.RefreshItemListChild)
  self.Bind_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_ScrollBar.BP_OnEntryReleased, self, self.ReleasedItemListChild)
  self.Bind_ItemListFinished = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_ScrollBar.BP_OnListInitFinished, self, self.OnItemListFinish)
  self.Bind_ShoppingCartList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_SatietyShopUI_Panel_1.UniFallView_ScrollBar.BP_OnEntryInitialized, self, self.RefreshShoppingCartList)
  self.Bind_ShoppingCartListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_SatietyShopUI_Panel_1.UniFallView_ScrollBar.BP_OnEntryReleased, self, self.ReleasedShoppingCartList)
  self.Bind_BuffList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_SatietyShopUI_Panel_1.FallViewBuffEntries.BP_OnEntryInitialized, self, self.RefreshBuffList)
  self.Bind_BuffListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_SatietyShopUI_Panel_1.FallViewBuffEntries.BP_OnEntryReleased, self, self.ReleasedBuffList)
  self.BuffShopUISys = self:GetSubModuleSystem("BuffShopUI")
  self.ShopModule = self.BuffShopUISys:GetOtherSubModule("ShopModule")
  if self.ShopModule then
    self.ShopMainSystem = self.ShopModule:GetSubModuleSystem("MainShopSystem")
  end
  self.BuffShopUISys.Delegate_ItemCountChanged:Bind(self, self.ItemCountChanged)
  self.BuffShopUISys.Delegate_CartListChanged:Bind(self, self.CartListChanged)
  self.Handle_RefreshItemTime = self.BuffShopUISys:RegisterRefreshItemTimeDelegate(self, self.RefreshItemListTime)
  if self.WidgetBP.UMG_SatietyShopUI_Panel_1.Common_Btn and self.WidgetBP.UMG_SatietyShopUI_Panel_1.Common_Btn.Key_Console then
    self.WidgetBP.UMG_SatietyShopUI_Panel_1.Common_Btn.Key_Console:WBPSetText("<img id=\"Gamepad_FaceButton_Top\"/>")
    self.WidgetBP.UMG_SatietyShopUI_Panel_1.Common_Btn.Text_Info:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(1951000030))
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.BindTab_ItemListChild = {}
  self.BindTab_ItemListChildState = {
    {},
    {},
    {},
    {}
  }
  self.ReduceClickBind = {}
  self.BindTab_CartListChild = {}
  self.CurSelectedItemIndex = -1
  self.IsShoppingCartDelState = false
  self.CartScrollItemIndex = 0
  self.LastUniFallView_ScrollBarCount = 0
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_BuffShopUI_Main:UnRegisterAllRedPoints()
  if self.RedDotWidgetRegisterIDTable and self.RedDotUIModule then
    for _, regID in pairs(self.RedDotWidgetRegisterIDTable) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(regID)
    end
    self.RedDotWidgetRegisterIDTable = nil
  end
end

function c_UMG_BuffShopUI_Main:OnUnInitialize()
  if self.Bind_ItemList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemList)
  end
  if self.Bind_ItemListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemListReleased)
  end
  if self.Bind_ItemListFinished then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemListFinished)
    self.Bind_ItemListFinished = nil
  end
  if self.Bind_ShoppingCartList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ShoppingCartList)
  end
  if self.Bind_ShoppingCartListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ShoppingCartListReleased)
  end
  if self.Bind_BuffList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_BuffList)
  end
  if self.Bind_BuffListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_BuffListReleased)
  end
  for _, v in pairs(self.BindTab_ItemListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_ItemListChildState) do
    if v and type(v) == "table" then
      for _, vv in pairs(v) do
        _SP.DelegateEntry:UnRegisterCppDelegate(vv)
      end
    end
  end
  for _, v in pairs(self.ReduceClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_CartListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BuffShopUISys.Delegate_ItemCountChanged:UnBind()
  self.BuffShopUISys.Delegate_CartListChanged:UnBind()
  if self.Handle_RefreshItemTime then
    self.BuffShopUISys:UnRegisterRefreshItemTimeDelegate(self.Handle_RefreshItemTime)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:UnRegisterAllRedPoints()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_BuffShopUI_Main:OnShow()
  self.WidgetBP.UMG_SatietyShopUI_Panel_1.BoxNoItemShow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("BuffListNoBuffVisi", UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_SatietyShopUI_Panel_1.BoxItemShow:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.IsShoppingCartDelState = false
  self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_Button_Delete_DeleteKeyEnd_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_Button_Delete_DeleteKeyBegin_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:InitTextOnce()
  self:RefreshItemListCount()
  self:RefreshShoppingCartListCount()
  self:RefreshBuffListCount()
  self:InitSatiety()
  self:OnShowCurrencyWidget()
  self.WidgetBP.UMG_SatietyShopUI_Panel_1:PlayAnimation(self.WidgetBP.UMG_SatietyShopUI_Panel_1.Common_Loop, 0, 0)
end

function c_UMG_BuffShopUI_Main:InitTextOnce()
  local TempTextStr, IconPath = self.BuffShopUISys:GetShopNameAndIconPath()
  local CurShopID = self.BuffShopUISys.CurShopId
  local ShopUITableRow = CurShopID and _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffShopUITable, CurShopID)
  if ShopUITableRow and ShopUITableRow.Icon and ShopUITableRow.Icon ~= "" then
    self.IconLoader:LoadIcon(ShopUITableRow.Icon, self, self.OnLoadShopIcon)
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Top_66_WBP_Common_Title_Size_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Top_66_WBP_Common_Title_Txt_Title_Text", TempTextStr)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_66_WBP_Common_Title_Txt_System_Text", 1040020031)
  self:SetWidgetLuaBindingLocalizedText("UMG_SatietyShopUI_Panel_1_TextShoppingCart_Text", 1010700028)
  self:SetWidgetLuaBindingLocalizedText("UMG_SatietyShopUI_Panel_1_BuffListTitle_Text", 1010700027)
  self:SetWidgetLuaBindingLocalizedText("UMG_SatietyShopUI_Panel_1_Common_Btn_Text_Info_Text", 1010700029)
  self:SetWidgetLuaBindingLocalizedText("UMG_SatietyShopUI_Panel_1_TextNoBuff_Text", 1010700049)
  self:SetWidgetLuaBindingLocalizedText("UMG_SatietyShopUI_Panel_1_CartTextNone_Text", 1010700048)
end

function c_UMG_BuffShopUI_Main:OnLoadShopIcon(Image)
  if Image then
    self:SetWidgetLuaBindingValue("UMG_Common_Top_66_WBP_Common_Title_Img_Icon_SetBrushFromTexture", Image)
  end
end

function c_UMG_BuffShopUI_Main:OnHidden()
  self:UnInitSatiety()
  if self.popup and self.bindCurrencyCreateHandle then
    if self.UMG_Common_CurrencyList then
      _SP.UIManager:RemoveSelfFocusObserverView(self.UMG_Common_CurrencyList.WidgetBP, self.WidgetBP.UMG_SatietyShopUI_Panel_1.Common_Btn)
      self.popup:GetViewModel():CloseWidgetByID(self.UMG_Common_CurrencyList.ControllerID)
      self.UMG_Common_CurrencyList = nil
    end
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
  for _, v in pairs(self.BindTab_ItemListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_ItemListChildState) do
    if v and type(v) == "table" then
      for _, vv in pairs(v) do
        _SP.DelegateEntry:UnRegisterCppDelegate(vv)
      end
    end
  end
  for _, v in pairs(self.ReduceClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.BindTab_CartListChild) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.WidgetBP:StopAllAnimations()
end

function c_UMG_BuffShopUI_Main:OnShowCurrencyWidget()
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top_66.UMG_Common_TopInfo_Group)
  if nil == CurrencyController then
    _SP.Logger.Log("c_UMG_BuffShopUI_Main:OnShowCurrencyWidget  CurrencyController  is null")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    _SP.Logger.Log("c_UMG_BuffShopUI_Main:OnShowCurrencyWidget  PlayerDetailDataModule  is null")
    return
  end
  CurrencyController:SetFeatureKey("BuffShop")
  local currencyCostID = self.BuffShopUISys:GetCurShopCostID()
  local CurrencyInfoList = {}
  local bShowAddButton = self.BuffShopUISys:IsCurrencyReplenishable(currencyCostID)
  CurrencyInfoList[1] = {
    ItemID = currencyCostID,
    bShowAddButton = bShowAddButton,
    LuaObject = self,
    ButtonCallback = self.OnClickAddCoin,
    ButtonCallbackParam = {
      {
        ItemListIds = {currencyCostID},
        Index = 1
      }
    }
  }
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_BuffShopUI_Main:OnClickAddCoin(Params)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_BuffShopUI_Main : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = Params.ItemListIds,
    CurClickIndex = Params.Index
  }
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_BuffShopUI_Main:BindEvent_UMG_SatietyShopUI_Panel_1_Button_Delete_Btn_ClickArea_OnClicked()
  local UniFallView_ScrollBarCount = self.WidgetBP.UMG_SatietyShopUI_Panel_1.UniFallView_ScrollBar:GetListItems()
  if UniFallView_ScrollBarCount < 1 then
    self.WidgetBP.UMG_SatietyShopUI_Panel_1.BoxNoItemShow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if UniFallView_ScrollBarCount < self.LastUniFallView_ScrollBarCount then
      self.WidgetBP.UMG_SatietyShopUI_Panel_1:PlayAnimation(self.WidgetBP.UMG_SatietyShopUI_Panel_1.Anim_ShoppingCart_Delete)
    end
    if not self.IsShoppingCartDelState then
      return
    end
  end
  self.LastUniFallView_ScrollBarCount = UniFallView_ScrollBarCount
  self.IsShoppingCartDelState = not self.IsShoppingCartDelState
  if self.IsShoppingCartDelState then
    self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_Button_Delete_DeleteKeyEnd_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_Button_Delete_DeleteKeyBegin_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_Button_Delete_DeleteKeyEnd_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_Button_Delete_DeleteKeyBegin_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  for i = 1, UniFallView_ScrollBarCount do
    local CurItemWidget = self.WidgetBP.UMG_SatietyShopUI_Panel_1.UniFallView_ScrollBar:GetEntryWidgetFromItem(i - 1)
    if CurItemWidget then
      if self.IsShoppingCartDelState then
        CurItemWidget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        CurItemWidget.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Visible)
      else
        CurItemWidget.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
        CurItemWidget.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    else
      return
    end
  end
end

function c_UMG_BuffShopUI_Main:RefreshItemListCount()
  local ItemListIdTab = self.BuffShopUISys:GetShopItemListDataSort()
  local ItemsLen = _SP.SPUtil.CountTableNum(ItemListIdTab)
  self.WidgetBP.UniFallView_ScrollBar:BP_SetListItems(ItemsLen)
end

function c_UMG_BuffShopUI_Main:RefreshItemList()
  local ItemListIdTab = self.BuffShopUISys:GetShopItemListDataSort()
  local ItemListIdLen = #ItemListIdTab
  if ItemListIdLen > 0 then
    for Index = 1, ItemListIdLen do
      local CurItemWidget = self.WidgetBP.UniFallView_ScrollBar:GetEntryWidgetFromItem(Index - 1)
      if CurItemWidget then
        self:RefreshItemListChild(nil, Index - 1, CurItemWidget)
      end
    end
  end
end

function c_UMG_BuffShopUI_Main:RegisterRedPointInfo(CurInfo, index, ItemListChild, CommodityID)
  if CurInfo and CurInfo.RedPointWhenRefresh and self.RedDotUIModule then
    self.RedDotWidgetRegisterIDTable[index] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.CommonShopRefreshItem, ItemListChild.UMG_Common_RedDot, CommodityID)
  end
end

function c_UMG_BuffShopUI_Main:RefreshItemListChild(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local ItemListIdTab = self.BuffShopUISys:GetShopItemListDataSort()
  local ItemId = ItemListIdTab[IndexNum]
  if not ItemId then
    _SP.Logger.LogWarn(string.format("c_UMG_BuffShopUI_Main:RefreshItemListChild    BuffShop->ItemList Tab Index:%d  Info is nil", IndexNum))
    return
  end
  local ChildInfo = self.BuffShopUISys:GetShopItemDataById(ItemId)
  self:RegisterRedPointInfo(ChildInfo, IndexNum, ItemListChild, ItemId)
  local ChildName = ""
  local CoinsNumStr = "0"
  local IsInCartList = self.BuffShopUISys:IsInShoppingCartByItemId(ItemId)
  local IsSelectedType = self.BuffShopUISys:IsTypeInShoppingCartByItemId(ItemId)
  local IsSellOut = false
  if nil ~= ChildInfo then
    ChildName = ChildInfo.Name
    if "" ~= ChildInfo.Cost_TypePath then
      self.IconLoader:LoadIcon(ChildInfo.Cost_TypePath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView_ScrollBar, IndexNum, "Icon_Currency")
      ItemListChild.Icon_Currency:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      ItemListChild.Icon_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local MyCoinNum = self.BuffShopUISys:GetPlayerCoinNum()
    local MoneyCostInfo = self.BuffShopUISys:GetCurMoneyCostInfo()
    local CostCoinNum = MoneyCostInfo[ChildInfo.CostID] or 0
    MyCoinNum = MyCoinNum - CostCoinNum
    CoinsNumStr = tostring(ChildInfo.Cost_Money)
    if MyCoinNum < ChildInfo.Cost_Money and not IsInCartList then
      local CostMoneyTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010700080)
      CoinsNumStr = UE.USPFunctionLibrary.FormatText_CPP(CostMoneyTrans, CoinsNumStr)
    end
    local ItemBGName = ChildInfo.GoodTypePath
    if ItemBGName then
      ItemListChild.Overlay_Markers:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.IconLoader:LoadIcon(ItemBGName, self, self.OnLoadIcon, ItemListChild.Icon_Buff)
    else
      ItemListChild.Overlay_Markers:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local TempTextStr = ""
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
    if ChildInfo.IsLimitCount then
      local LimitCountStrTab = {
        "99",
        "/",
        "99"
      }
      LimitCountStrTab[1] = ChildInfo.StoreNum
      LimitCountStrTab[3] = ChildInfo.StoreMaxNum
      local LimitCountStr = table.concat(LimitCountStrTab)
      ItemListChild.TextLimitCount:SetText(LimitCountStr)
      if ChildInfo.StoreNum < 1 then
        IsSellOut = true
      end
      ItemListChild.CornerTag_PurchaseLimit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      ItemListChild.CornerTag_PurchaseLimit:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local args = {
      bShowMarkers = true,
      bShowItemNum = true,
      bShowSatiety = false
    }
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, ItemListChild, ChildInfo.ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.CommodityBG, args, true)
    local ItemBGName = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.ExchangeBG, ChildInfo.GoodGrade)
    if ItemBGName then
      self.IconLoader:LoadIcon(ItemBGName, self, self.OnLoadIcon, ItemListChild.Img_Bg)
    end
    local ExistTimeLimit, TextCountdown = self.BuffShopUISys:GetLimitTimeStrByEndTime(ChildInfo.LimitEndTime)
    local IsCdLimit = ChildInfo.LimitTimeType >= _SP.DataManager.DataEnumTypeConfig.GoodsTimeType.NaturalMonth
    if ExistTimeLimit then
      if "0" == TextCountdown then
        self.BuffShopUISys:ReqUpdateCurShopItems()
      end
      ItemListChild.CornerTag_LimitedTimeSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.TextCountdown:SetText(TextCountdown)
    else
      ItemListChild.CornerTag_LimitedTimeSale:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local ItemIconName = ChildInfo.Icon
    local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
    local ItemType = 0
    if ItemTableReader then
      ItemType = ItemTableReader:GetItemTypeByID(ChildInfo.ItemID)
    end
    self.IconLoader:LoadIcon(ItemIconName, self, self.OnListLoadGoodsIcon, ItemListChild, ItemType)
  end
  ItemListChild.Text_Name:SetText(ChildName)
  ItemListChild.Text_Price:SetText(CoinsNumStr)
  self:SetGoodItemUIState(ItemListChild, IsInCartList, IsSellOut, IsSelectedType)
  if delegateID then
    self.BindTab_ItemListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnClicked, self, function()
      self:OnClicked_ItemListChild(IndexNum, ItemId)
    end)
    self.BindTab_ItemListChildState[1][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnHovered, self, self.OnHovered_ItemListChild, itemIndex)
    self.BindTab_ItemListChildState[2][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnUnHovered, self, self.OnUnHovered_ItemListChild, itemIndex)
    self.BindTab_ItemListChildState[3][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnPressed, self, self.OnPressed_ItemListChild, itemIndex)
    self.BindTab_ItemListChildState[4][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_Click.OnReleased, self, self.OnReleased_ItemListChild, itemIndex)
  end
end

function c_UMG_BuffShopUI_Main:ReleasedItemListChild(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  if self.BindTab_ItemListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_ItemListChild[IndexNum])
    self.BindTab_ItemListChild[IndexNum] = nil
  end
  for k, v in pairs(self.BindTab_ItemListChildState) do
    if v and type(v) == "table" and v[IndexNum] then
      _SP.DelegateEntry:UnRegisterCppDelegate(v[IndexNum])
      self.BindTab_ItemListChildState[k][IndexNum] = nil
    end
  end
end

function c_UMG_BuffShopUI_Main:RefreshItemListTime()
  local UniFallViewObj = self.WidgetBP.UniFallView_ScrollBar
  local ItemsNum = UniFallViewObj:GetListItems()
  ItemsNum = ItemsNum - 1
  local minInterval = 3600
  for Index = 0, ItemsNum do
    local ChildWidget = UniFallViewObj:GetEntryWidgetFromItem(Index)
    if ChildWidget then
      local interval = self:RefreshItemTimeSolo(Index, ChildWidget)
      if interval and interval >= 0 and minInterval > interval then
        minInterval = interval
      end
    end
  end
  self.BuffShopUISys.RefreshItemListTimeThreshold = math.max(minInterval, 1)
end

function c_UMG_BuffShopUI_Main:RefreshItemTimeSolo(Index, ChildWidget)
  local EntryIndex = self.WidgetBP.UniFallView_ScrollBar:GetEntryIndex(Index)
  local ItemListDataSort = self.BuffShopUISys:GetShopItemListDataSort()
  local ItemId = ItemListDataSort[EntryIndex + 1] or 0
  local ChildInfo = self.BuffShopUISys:GetShopItemDataById(ItemId)
  if ChildInfo then
    local ExistTimeLimit, TextCountdown, NextRefreshInterval = self.BuffShopUISys:GetLimitTimeStrByEndTime(ChildInfo.LimitEndTime)
    if ExistTimeLimit then
      if "0" == TextCountdown then
        self.BuffShopUISys:ReqUpdateCurShopItems()
        self.BuffShopUISys:ShoppingCartDel(ItemId)
      else
        ChildWidget.CornerTag_LimitedTimeSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        ChildWidget.TextCountdown:SetText(TextCountdown)
      end
    else
      ChildWidget.CornerTag_LimitedTimeSale:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    return NextRefreshInterval
  end
  return nil
end

function c_UMG_BuffShopUI_Main:ItemCountChanged()
  self:RefreshItemListCount()
end

function c_UMG_BuffShopUI_Main:CartListChanged()
  self:RefreshShoppingCartListCount()
  self:RefreshItemList()
  self:RefreshBuffListCount()
  self:UpdateSatietyNew()
end

function c_UMG_BuffShopUI_Main:RefreshShoppingCartListCount()
  local ShoppingCartItemIdTab = self.BuffShopUISys:GetShoppingCartItemIdList()
  local ItemsLen = _SP.SPUtil.CountTableNum(ShoppingCartItemIdTab)
  self.WidgetBP.UMG_SatietyShopUI_Panel_1.UniFallView_ScrollBar:BP_SetListItems(ItemsLen)
  self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_BoxNoBuffShow_Visibility", UE.ESlateVisibility.Collapsed)
  if ItemsLen > 0 then
    local UniFallView_ScrollBarCount = self.WidgetBP.UMG_SatietyShopUI_Panel_1.UniFallView_ScrollBar:GetListItems()
    if UniFallView_ScrollBarCount > self.LastUniFallView_ScrollBarCount then
      self.WidgetBP.UMG_SatietyShopUI_Panel_1:PlayAnimation(self.WidgetBP.UMG_SatietyShopUI_Panel_1.Anim_ShoppingCart_Delete)
      self.WidgetBP.UMG_SatietyShopUI_Panel_1:StopAnimation(self.WidgetBP.UMG_SatietyShopUI_Panel_1.Anim_ShoppingCart_Delete)
    end
    self.WidgetBP.UMG_SatietyShopUI_Panel_1.BoxNoItemShow:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.UMG_SatietyShopUI_Panel_1.BoxItemShow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_SatietyShopUI_Panel_1.Button_Delete:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetConfirmBtnEnable(true)
  else
    if not self.IsShoppingCartDelState then
      self.WidgetBP.UMG_SatietyShopUI_Panel_1.BoxNoItemShow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.UMG_SatietyShopUI_Panel_1.BoxItemShow:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_BoxNoBuffShow_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self.WidgetBP.UMG_SatietyShopUI_Panel_1.Button_Delete:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetConfirmBtnEnable(false)
    self:BindEvent_UMG_SatietyShopUI_Panel_1_Button_Delete_Btn_ClickArea_OnClicked()
  end
  self:UpdateBtnCheckOutEnable()
end

function c_UMG_BuffShopUI_Main:RefreshShoppingCartList(delegateID, ItemTabIndex, ItemListChild)
  local ItemListIdTab = self.BuffShopUISys:GetShoppingCartItemIdList()
  local IndexNum = ItemTabIndex + 1
  local ItemId = ItemListIdTab[IndexNum]
  local ChildInfo = self.BuffShopUISys:GetShopItemDataById(ItemId)
  if nil ~= ChildInfo then
    if ChildInfo.SmallIconPath ~= "" then
      self.IconLoader:LoadIcon(ChildInfo.SmallIconPath, self, self.OnListLoadIcon, self.WidgetBP.UMG_SatietyShopUI_Panel_1.UniFallView_ScrollBar, IndexNum, "Img_Item")
    end
    local ItemGradePath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, ChildInfo.GoodGrade)
    if "" ~= ItemGradePath then
      self.IconLoader:LoadIcon(ItemGradePath, self, self.OnListLoadIcon, self.WidgetBP.UMG_SatietyShopUI_Panel_1.UniFallView_ScrollBar, IndexNum, "Img_Bg_Quality")
    end
  end
  ItemListChild.ItemContent.Overlay_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemListChild.Slot_Reduce:SetActiveByTag("Reduce")
  _SP.UIManager:SetNavigationContextId(ItemListChild, 4)
  if self.IsShoppingCartDelState then
    ItemListChild.Slot_Reduce:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemListChild.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Visible)
  else
    ItemListChild.Slot_Reduce:SetVisibility(UE.ESlateVisibility.Collapsed)
    ItemListChild.Btn_ClickArea:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local reduceWidget = ItemListChild.Slot_Reduce:GetActiveChildWidget()
  if reduceWidget then
    if self.ReduceClickBind[IndexNum] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.ReduceClickBind[IndexNum])
    end
    self.ReduceClickBind[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(reduceWidget.UMG_Common_Btn_Reduce.Btn_ClickArea.OnClicked, self, function()
      self:OnClicked_CartListChild(ItemId)
    end)
  end
  if self.BindTab_CartListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_CartListChild[IndexNum])
  end
  self.BindTab_CartListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.Btn_ClickArea.OnClicked, self, function()
    self:OnClicked_CartListChild(ItemId)
  end)
  ItemListChild.Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_BuffShopUI_Main:ReleasedShoppingCartList(delegateID, ItemTabIndex, ItemListChild)
  local IndexNum = ItemTabIndex + 1
  if self.ReduceClickBind[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReduceClickBind[IndexNum])
    self.ReduceClickBind[IndexNum] = nil
  end
  if self.BindTab_CartListChild[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_CartListChild[IndexNum])
    self.BindTab_CartListChild[IndexNum] = nil
  end
end

function c_UMG_BuffShopUI_Main:RefreshItemListCoinAndSatiety()
  local UniFallViewObj = self.WidgetBP.UniFallView_ScrollBar
  local ItemsNum = UniFallViewObj:GetListItems()
  ItemsNum = ItemsNum - 1
  for Index = 0, ItemsNum do
    local ChildWidget = UniFallViewObj:GetEntryWidgetFromItem(Index)
    if ChildWidget then
      local EntryIndex = UniFallViewObj:GetEntryIndex(Index)
      local ItemListDataSort = self.BuffShopUISys:GetShopItemListDataSort()
      local ItemId = ItemListDataSort[EntryIndex + 1] or 0
      local ChildInfo = self.BuffShopUISys:GetShopItemDataById(ItemId)
      if ChildInfo then
        local MyCoinNum = self.BuffShopUISys:GetPlayerCoinNum()
        local MoneyCostInfo = self.BuffShopUISys:GetCurMoneyCostInfo()
        local CostCoinNum = MoneyCostInfo[ChildInfo.CostID] or 0
        MyCoinNum = MyCoinNum - CostCoinNum
        local IsInCartList = self.BuffShopUISys:IsInShoppingCartByItemId(ItemId)
        local CoinsNumStr = tostring(ChildInfo.Cost_Money)
        if MyCoinNum < ChildInfo.Cost_Money and not IsInCartList then
          local CostMoneyTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010700080)
          CoinsNumStr = UE.USPFunctionLibrary.FormatText_CPP(CostMoneyTrans, CoinsNumStr)
        end
        ChildWidget.Text_Price:SetText(CoinsNumStr)
      end
    end
  end
end

function c_UMG_BuffShopUI_Main:OnClicked_CartListChild(ItemId)
  self.BuffShopUISys:ShoppingCartDel(ItemId)
end

function c_UMG_BuffShopUI_Main:SetGoodItemUIState(ItemWidget, IsInShoppingCart, IsSellOut, IsSelectedType)
  local bDisAddCartStateVisi = false
  local bDisAddCartStateSwit = false
  if IsInShoppingCart then
    ItemWidget.Icon_InCartState:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if self.IsShoppingCartDelState then
      bDisAddCartStateVisi = true
    end
  else
    ItemWidget.Icon_InCartState:SetVisibility(UE.ESlateVisibility.Collapsed)
    local TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700016)
    if IsSellOut then
      ItemWidget.SW_NotForSale:SetActiveWidgetIndex(1)
      bDisAddCartStateVisi = true
      bDisAddCartStateSwit = true
      ItemWidget.TextSellOut:SetText(TempTextStr)
    elseif IsSelectedType then
      ItemWidget.SW_NotForSale:SetActiveWidgetIndex(0)
      bDisAddCartStateVisi = true
      bDisAddCartStateSwit = true
      TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(1010700024)
      ItemWidget.TextSellOut:SetText(TempTextStr)
    elseif self.IsShoppingCartDelState then
      bDisAddCartStateVisi = true
    end
  end
  if bDisAddCartStateVisi then
    ItemWidget.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    ItemWidget.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if bDisAddCartStateSwit then
    ItemWidget.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    ItemWidget.Overlay_NotForSale:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  ItemWidget.Img_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_BuffShopUI_Main:TrackShop(buttonType, extraParams)
  if not self.BuffShopUISys.ShopModule or not self.ShopMainSystem then
    return
  end
  extraParams = extraParams or {}
  extraParams.shop_id = self.BuffShopUISys.CurShopId
  extraParams.shop_tab_id = self.BuffShopUISys.CurPageId
  self.BuffShopUISys.ShopModule:TrackShopChange(buttonType, extraParams)
end

function c_UMG_BuffShopUI_Main:BuildItemClickTrackParams(ItemId)
  local ChildInfo = self.BuffShopUISys.ShopItemListData[ItemId]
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
  local ButtonType = self.ShopMainSystem.ShopButtonType.ClickGoodsDetail
  if ChildInfo and ChildInfo.Cost_Money then
    local MyCoinNum = self.BuffShopUISys:GetPlayerCoinNum()
    if MyCoinNum >= ChildInfo.Cost_Money and ChildInfo.StoreNum > 0 then
      ButtonType = self.ShopMainSystem.ShopButtonType.ClickBuyOrCart
    end
  end
  return ButtonType, TrackParams
end

function c_UMG_BuffShopUI_Main:OnClicked_ItemListChild(ItemTabIndex, ItemId)
  if self.IsShoppingCartDelState then
    if self:GetOtherSubModule("Popup") then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010700036)
    end
    return
  end
  self:SetItemChildSelected(ItemTabIndex)
  if self.BuffShopUISys then
    local IsSellOut = self.BuffShopUISys:IsSellOutByItemId(ItemId)
    local IsInShoppingCart = self.BuffShopUISys:IsInShoppingCartByItemId(ItemId)
    local IsTypeInShoppingCart = self.BuffShopUISys:IsTypeInShoppingCartByItemId(ItemId)
    local IsEnableClickAddBtn = IsSellOut or IsTypeInShoppingCart
    IsEnableClickAddBtn = not IsEnableClickAddBtn or IsInShoppingCart
    self.BuffShopUISys:OpenPopPurchaseItem(ItemId, IsInShoppingCart, IsEnableClickAddBtn)
    self:OnClickRedDelete(ItemId)
    local btnType, trackParams = self:BuildItemClickTrackParams(ItemId)
    self:TrackShop(btnType, trackParams)
    if 1 == ItemTabIndex then
      self.ParentSubModule:OnGuideAction("BuffShop_Main_Item1")
    end
  end
end

function c_UMG_BuffShopUI_Main:OnClickRedDelete(ItemId)
  local BuffShopItemInfo = self.BuffShopUISys:GetShopItemDataById(ItemId)
  if not BuffShopItemInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_BuffShopUI_Main:OnClickRedDelete GetShopItemDataById Get ItemId Failed! ItemId is: %q", ItemId))
    return
  end
  if not self.RedDotUIModule then
    _SP.Logger.LogError(string.format("c_UMG_BuffShopUI_Main:OnClickRedDelete GetShopItemDataById Get RedDotUI Failed!"))
    return
  end
  if BuffShopItemInfo.RedPointWhenRefresh then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.CommonShopRefreshItem, {ItemId})
  end
end

function c_UMG_BuffShopUI_Main:OnHovered_ItemListChild(delegateID, Index)
  local TempU = self.WidgetBP.UniFallView_ScrollBar
  local Item = TempU:GetEntryWidgetFromItem(Index)
  if Item then
  end
end

function c_UMG_BuffShopUI_Main:OnUnHovered_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_ScrollBar:GetEntryWidgetFromItem(Index)
  if Item then
  end
end

function c_UMG_BuffShopUI_Main:OnPressed_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_ScrollBar:GetEntryWidgetFromItem(Index)
  if Item then
    Item:PlayAnimation(Item.Pressed)
  end
end

function c_UMG_BuffShopUI_Main:OnReleased_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView_ScrollBar:GetEntryWidgetFromItem(Index)
  if Item then
    Item:PlayAnimation(Item.Pressed, 0, 1, 1)
  end
end

function c_UMG_BuffShopUI_Main:SetItemChildSelected(ItemIndex)
  if self.CurSelectedItemIndex == ItemIndex then
    return
  end
  self.CurSelectedItemIndex = ItemIndex
end

function c_UMG_BuffShopUI_Main:RefreshBuffListCount()
  local BuffListIdTab = self.BuffShopUISys:GetShoppingCartBuffList()
  local ItemsLen = _SP.SPUtil.CountTableNum(BuffListIdTab)
  self.WidgetBP.UMG_SatietyShopUI_Panel_1.FallViewBuffEntries:BP_SetListItems(ItemsLen)
  if ItemsLen > 0 then
    self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_BoxBuffListTitle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_FunctionTip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_Img_Preview_Bg_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_BoxBuffListTitle_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_FunctionTip_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_Img_Preview_Bg_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self.WidgetBP.UMG_SatietyShopUI_Panel_1.FunctionTip:WBPSetState(0)
end

function c_UMG_BuffShopUI_Main:RefreshBuffList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  local BuffList = self.BuffShopUISys:GetShoppingCartBuffList()
  local ChildInfo = BuffList[IndexNum]
  if nil ~= ChildInfo then
    if ChildInfo.IconPath ~= "" then
      self.IconLoader:LoadIcon(ChildInfo.IconPath, self, self.OnListLoadIcon, self.WidgetBP.UMG_SatietyShopUI_Panel_1.FallViewBuffEntries, IndexNum, "BuffIcon")
    end
    local BuffDesc = self.BuffShopUISys:FormatBuffDescription(ChildInfo.DescID, ChildInfo.DescParams)
    ItemListChild.BuffDesc:SetText(BuffDesc)
  end
end

function c_UMG_BuffShopUI_Main:ReleasedBuffList(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
end

function c_UMG_BuffShopUI_Main:InitSatiety()
  self:UpdateCostText()
end

function c_UMG_BuffShopUI_Main:UpdateSatietyNew()
  self:UpdateCostText()
end

function c_UMG_BuffShopUI_Main:UpdateSatietyCur()
end

function c_UMG_BuffShopUI_Main:UnInitSatiety()
end

function c_UMG_BuffShopUI_Main:UpdateCostText()
  local CostID = self.BuffShopUISys:GetCurShopCostID()
  local MoneyTableEnum, IconPathStr, MoneyTableId
  if self.CostType == _SP.DataManager.DataEnumTypeConfig.ItemType.Currency then
    MoneyTableEnum = _SP.DataManager.DBConfig.TableType.C_MoneyTable
    IconPathStr = "IconPath"
    MoneyTableId = self.BuffShopUISys:GetMoneyTabIdByItemId(CostID)
  else
    MoneyTableEnum = _SP.DataManager.DBConfig.TableType.C_ItemUITable
    IconPathStr = "Icon"
    MoneyTableId = CostID
  end
  local SingleInfoByCostID = _SP.DataManager:GetTableRowByID(MoneyTableEnum, MoneyTableId)
  local CurrencyRichText = "<img id=\"T_Item_0004\"/>"
  if SingleInfoByCostID and SingleInfoByCostID.RichText then
    CurrencyRichText = SingleInfoByCostID.RichText
  end
  local MoneyCostInfo = self.BuffShopUISys:GetCurMoneyCostInfo()
  local CostID = self.BuffShopUISys:GetCurShopCostID()
  local CoinNum = MoneyCostInfo[CostID] or 0
  local CoinNumStr = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1880000201), CurrencyRichText, CoinNum)
  self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_FunctionTip_Text_Limit_Text", CoinNumStr)
  self:RefreshItemListCoinAndSatiety()
end

function c_UMG_BuffShopUI_Main:BindEvent_UMG_SatietyShopUI_Panel_1_Common_Btn_ButtonClickedEvent()
  self.BuffShopUISys:ReqBuyItems()
  self.ParentSubModule:OnGuideAction("BuffShop_Main_Buy")
end

function c_UMG_BuffShopUI_Main:UpdateBtnCheckOutEnable()
  local ShoppingCartItemIdList = self.BuffShopUISys:GetShoppingCartItemIdList()
  local CanBuy = #ShoppingCartItemIdList > 0
  self.WidgetBP.UMG_SatietyShopUI_Panel_1.Common_Btn:WBPSetDisableNotHit(not CanBuy)
end

function c_UMG_BuffShopUI_Main:BindEvent_UMG_Common_Top_66_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ParentSubModule:TryExitSystem(true, self.ShopMainSystem.ShopButtonType.CloseShop)
end

function c_UMG_BuffShopUI_Main:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_BuffShopUI_Main:OnListLoadIcon(Texture, ListWidget, Index, WidgetName, WidgetName2)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  if not WidgetName2 then
    if not ImgWidget[WidgetName] and ImgWidget.ItemContent then
      ImgWidget.ItemContent[WidgetName]:SetBrushFromTexture(Texture, false)
    else
      ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
    end
  else
    ImgWidget[WidgetName][WidgetName2]:SetBrushFromTexture(Texture)
  end
end

function c_UMG_BuffShopUI_Main:OnItemListFinish()
  self:RefreshShopItemsDragState()
end

function c_UMG_BuffShopUI_Main:RefreshShopItemsDragState()
  local FallView = self.WidgetBP.UniFallView_ScrollBar
  if not FallView then
    return
  end
  local bCanDrag = FallView:IsScrollable()
  FallView:SetIsPointerScrollingEnabled(bCanDrag)
end

function c_UMG_BuffShopUI_Main:OnListLoadGoodsIcon(Texture, ListWidget, ItemType)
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

function c_UMG_BuffShopUI_Main:SetConfirmBtnEnable(isEnableBtn)
  self:SetWidgetLuaBindingValue("UMG_SatietyShopUI_Panel_1_Common_Btn_Btn_ClickArea_bIsEnabled", isEnableBtn)
end

function c_UMG_BuffShopUI_Main:OnInputDeviceChanged(InputDeviceType)
  if self.IsShoppingCartDelState then
    self:BindEvent_UMG_SatietyShopUI_Panel_1_Button_Delete_Btn_ClickArea_OnClicked()
    if 2 == InputDeviceType then
      _SP.UIManager:SwitchFocus(self.WidgetBP.UMG_SatietyShopUI_Panel_1.UniFallView_ScrollBar)
    end
  end
end

return c_UMG_BuffShopUI_Main

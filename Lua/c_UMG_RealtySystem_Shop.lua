local c_UMG_RealtySystem_Shop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Shop:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Currency_Cell_Btn_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Currency_Cell_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Hint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RS_ShopBtn_Icon_Currency_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_RS_ShopBtn_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RS_ShopBtn_Text_Currency_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_RS_ShopBtn_Img_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RS_ShopBtn_Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Currency_Cell_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.ShopUISys = self:GetSubModuleSystem("ShopUISys")
  self.ShopUISys.Delegate_ItemCountChanged:Bind(self, self.RefreshItemListInfo)
  self.HouseModule = self:GetOtherSubModule("House")
  self.VipInfoChangeHandle = self.HouseModule:RegisterVipInfoChangeDelegate(self, self.RefreshVipInfo)
  self.Bind_ItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.RefreshItemListChild)
  self.Bind_ItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.ReleasedItemListChild)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Rule_Cell_Text_Info_Text", 1030000203)
  self:SetWidgetLuaBindingValue("UMG_Common_Currency_Cell_Btn_Add_Visibility", UE.ESlateVisibility.Collapsed)
  self.CoinType = _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins
  self.Str_Unlock = _SP.MultiLanguageManager:GetLanguageTransData(1920100171)
  self.Str_SellOut = _SP.MultiLanguageManager:GetLanguageTransData(1010700016)
  self.Str_Limit = _SP.MultiLanguageManager:GetLanguageTransData(1010700074)
  self.BindTab_ItemListChild = {}
  self.BindTab_ItemListChildState = {
    {},
    {},
    {},
    {}
  }
end

function c_UMG_RealtySystem_Shop:OnUnInitialize()
  self.ShopUISys.Delegate_ItemCountChanged:UnBind()
  if self.VipInfoChangeHandle then
    self.HouseModule:UnRegisterVipInfoChangeDelegate(self.VipInfoChangeHandle)
  end
  if self.Bind_ItemList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemList)
  end
  if self.Bind_ItemListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Bind_ItemListReleased)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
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
end

function c_UMG_RealtySystem_Shop:OnShow()
  self:InitTopInfo()
  self:RefreshItemListCount()
  self:RefreshVipInfo()
  self.ShopUISys:InitAsyLoadPopAsset()
end

function c_UMG_RealtySystem_Shop:InitTopInfo()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1920100170)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    return
  end
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local CoinInfo = ItemTableReader:GetItemInfoById(_SP.DataManager.DataEnumTypeConfig.CurrencyType.HouseCoins) or {}
  local CoinIconPath = CoinInfo.Icon
  if CoinIconPath then
    self.IconLoader:LoadIcon(CoinIconPath, self, self.OnLoadCoinIcon)
  end
  self.ShopUISys:SetCoinPath(CoinInfo.Icon)
  self.OnCoinNumChangeHandle = _SP.NetWork:GetMoneyDelegate(self.CoinType):Register(self, self.OnUpdataCurCoin)
  self:OnUpdataCurCoin()
end

function c_UMG_RealtySystem_Shop:RefreshVipInfo()
  if not self.bIsShow then
    return
  end
  local VipLv = self.HouseModule:GetVipLevel()
  local VipStr = "V" .. tostring(VipLv)
  self:SetWidgetLuaBindingValue("Text_Level_Text", VipStr)
  local VipExp = self.HouseModule:GetVipExp()
  local P_HouseShopMemberLevelTableInfo = self.ShopUISys:GetLvInfoById(VipLv)
  if P_HouseShopMemberLevelTableInfo then
    local ExpLack = P_HouseShopMemberLevelTableInfo.Exp - VipExp
    if ExpLack <= 0 then
      self:SetWidgetLuaBindingLocalizedText("Text_Hint_Text", 1920100173)
    else
      self:SetWidgetLuaBindingLocalizedText("Text_Hint_Text", 1920100172, nil, ExpLack)
    end
    local Percent = VipExp / P_HouseShopMemberLevelTableInfo.Exp
    self:SetWidgetLuaBindingValue("ProgressBar_Percent", Percent)
  end
  local RefreshCost = self.HouseModule:GetRefreshCost()
  self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Text_Currency_Text", tostring(RefreshCost))
  if RefreshCost > self.HouseSumMoney then
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Btn_Click_bIsEnabled", false)
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Img_Disable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Text_Currency_ColorAndOpacity", self.WidgetBP.UMG_RS_ShopBtn.TextColor[2])
  else
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Btn_Click_bIsEnabled", true)
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Img_Disable_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Text_Currency_ColorAndOpacity", self.WidgetBP.UMG_RS_ShopBtn.TextColor[1])
  end
end

function c_UMG_RealtySystem_Shop:OnHidden()
  if self.OnCoinNumChangeHandle then
    _SP.NetWork:GetMoneyDelegate(self.CoinType):UnRegister(self.OnCoinNumChangeHandle)
    self.OnCoinNumChangeHandle = nil
  end
  self.ShopUISys:ReleasePopAsset()
end

function c_UMG_RealtySystem_Shop:RefreshItemListCount()
  if not self.bIsShow then
    return
  end
  local ItemsLen = self.ShopUISys:GetItemsCountMax()
  self.WidgetBP.UniFallView:BP_SetListItems(ItemsLen)
end

function c_UMG_RealtySystem_Shop:RefreshItemListInfo()
  if not self.bIsShow then
    return
  end
  local ItemsCountCur = self.ShopUISys:GetItemsCountCur()
  ItemsCountCur = ItemsCountCur - 1
  for Index = 0, ItemsCountCur do
    local Item = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index)
    if Item then
      self:RefreshItemListChild(nil, Index, Item)
    end
  end
end

function c_UMG_RealtySystem_Shop:RefreshItemListChild(delegateID, itemIndex, ItemListChild)
  local IndexNum = itemIndex + 1
  ItemListChild.UMG_Common_Item_Commodity.InCartState:SetVisibility(UE.ESlateVisibility.Collapsed)
  ItemListChild.UMG_Common_Item_Commodity.Overlay_Countdown:SetVisibility(UE.ESlateVisibility.Collapsed)
  local ItemId, ItemInfo = self.ShopUISys:GetItemInfoByIndexN(IndexNum)
  if ItemId and ItemInfo then
    ItemListChild.WidgetSwitcher:SetActiveWidgetIndex(0)
    local args = {
      bShowMarkers = false,
      bShowItemNum = true,
      bShowSatiety = false
    }
    _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, ItemListChild.UMG_Common_Item_Commodity, ItemId, _SP.DataManager.DataEnumTypeConfig.ItemBgType.CommodityBG, args, true)
    local NameStr = _SP.MultiLanguageManager:GetLanguageTransData(ItemInfo.NameId)
    ItemListChild.UMG_Common_Item_Commodity.ItemName:SetText(NameStr)
    local CoinIconPath = self.ShopUISys:GetCoinPath()
    if CoinIconPath and "" ~= CoinIconPath then
      self.IconLoader:LoadIcon(CoinIconPath, self, self.OnListLoadIcon, self.WidgetBP.UniFallView, itemIndex, "UMG_Common_Item_Commodity", "Icon_Coin")
      ItemListChild.UMG_Common_Item_Commodity.Icon_Coin:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      ItemListChild.UMG_Common_Item_Commodity.Icon_Coin:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local MyCoinNum = self.ShopUISys:GetPlayerCoinNum()
    local CoinsNumStr = tostring(ItemInfo.Price)
    if MyCoinNum < ItemInfo.Price then
      local CostMoneyTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010700080)
      CoinsNumStr = UE.USPFunctionLibrary.FormatText_CPP(CostMoneyTrans, CoinsNumStr)
    end
    ItemListChild.UMG_Common_Item_Commodity.TextBlock_ItemNum:SetText(CoinsNumStr)
    if ItemInfo.IsSellOut then
      ItemListChild.UMG_Common_Item_Commodity.DisAddCartState:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.UMG_Common_Item_Commodity.DisAddCartStateSwit:SetActiveWidgetIndex(2)
      ItemListChild.UMG_Common_Item_Commodity.DisAddCartStateSwit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemListChild.UMG_Common_Item_Commodity.TextSellOut:SetText(self.Str_SellOut)
    else
      ItemListChild.UMG_Common_Item_Commodity.DisAddCartState:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    ItemListChild.UMG_Common_Item_Commodity.TextLimit:SetText(self.Str_Limit)
    ItemListChild.UMG_Common_Item_Commodity.BoxLimitInfo:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local LimitCountStrTab = {
      "0",
      "/",
      "0"
    }
    LimitCountStrTab[1] = tostring(ItemInfo.RemainCnt)
    LimitCountStrTab[3] = tostring(ItemInfo.TotalCnt)
    local LimitCountStr = table.concat(LimitCountStrTab)
    ItemListChild.UMG_Common_Item_Commodity.TextLimitCount:SetText(LimitCountStr)
    if delegateID or not self.BindTab_ItemListChild[IndexNum] then
      self.BindTab_ItemListChild[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.UMG_Common_Item_Commodity.Button_OnSele.OnClicked, self, self.OnClicked_ItemListChild, itemIndex)
      self.BindTab_ItemListChildState[1][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.UMG_Common_Item_Commodity.Button_OnSele.OnHovered, self, self.OnHovered_ItemListChild, itemIndex)
      self.BindTab_ItemListChildState[2][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.UMG_Common_Item_Commodity.Button_OnSele.OnUnHovered, self, self.OnUnHovered_ItemListChild, itemIndex)
      self.BindTab_ItemListChildState[3][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.UMG_Common_Item_Commodity.Button_OnSele.OnPressed, self, self.OnPressed_ItemListChild, itemIndex)
      self.BindTab_ItemListChildState[4][IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.UMG_Common_Item_Commodity.Button_OnSele.OnReleased, self, self.OnReleased_ItemListChild, itemIndex)
    end
  else
    ItemListChild.WidgetSwitcher:SetActiveWidgetIndex(1)
    local LvNum = self.ShopUISys:GetItemLvByIndexN(IndexNum)
    local TextTab = {
      "V",
      "",
      self.Str_Unlock
    }
    TextTab[2] = tostring(LvNum)
    local TextStr = table.concat(TextTab)
    ItemListChild.Text_UnlockConditions:SetText(TextStr)
  end
end

function c_UMG_RealtySystem_Shop:ReleasedItemListChild(delegateID, itemIndex, ItemListChild)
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

function c_UMG_RealtySystem_Shop:OnClicked_ItemListChild(delegateID, itemIndex)
  _SP.Logger.Log(string.format("c_UMG_RealtySystem_Shop:OnClicked_ItemListChild    ItemTabIndex:%d", itemIndex))
  local IndexN = itemIndex + 1
  local ItemInfo = self.ShopUISys:GetItemInfoByIndexN(IndexN)
  if not ItemInfo then
  else
    self.ShopUISys:OpenPopPurchaseItemByIndexN(IndexN)
  end
end

function c_UMG_RealtySystem_Shop:OnHovered_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index)
  if Item then
    Item.UMG_Common_Item_Commodity.Image_OnSele:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Item.UMG_Common_Item_Commodity:PlayAnimation(Item.UMG_Common_Item_Commodity.Hover)
  end
end

function c_UMG_RealtySystem_Shop:OnUnHovered_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index)
  if Item then
    Item.UMG_Common_Item_Commodity:PlayAnimation(Item.UMG_Common_Item_Commodity.Hover, 0, 1, 1)
  end
end

function c_UMG_RealtySystem_Shop:OnPressed_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index)
  if Item then
    Item.UMG_Common_Item_Commodity:PlayAnimation(Item.UMG_Common_Item_Commodity.Press)
  end
end

function c_UMG_RealtySystem_Shop:OnReleased_ItemListChild(delegateID, Index)
  local Item = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index)
  if Item then
    Item.UMG_Common_Item_Commodity:PlayAnimation(Item.UMG_Common_Item_Commodity.Press, 0, 1, 1)
  end
end

function c_UMG_RealtySystem_Shop:BindEvent_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  local FeatureInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatureInfoModule then
    FeatureInfoModule:ShowFeatureInfo("RealtyShop")
  end
end

function c_UMG_RealtySystem_Shop:BindEvent_UMG_Common_Currency_Cell_ButtonClickedEvent()
  local Popup = self:GetOtherSubModule("Popup")
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not Popup or not PlayerDetailDataModule then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIds = {}
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  ItemListIds[#ItemListIds + 1] = ItemTableReader:GetMoneyItemID(self.CoinType)
  local args = {ItemListIds = ItemListIds, CurClickIndex = 1}
  PopupSystem:OnShowPropsTips(args)
end

function c_UMG_RealtySystem_Shop:OnUpdataCurCoin()
  if not self.bIsShow then
    return
  end
  self.HouseSumMoney = _SP.NetWork:GetMoneyAmount(self.CoinType)
  local NumStr
  if self.HouseSumMoney > 1000000000 then
    NumStr = string.format("%.2f", self.HouseSumMoney / 1000000000)
    NumStr = NumStr .. "B"
  else
    NumStr = self.HouseSumMoney
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Currency_Cell_Text_Num_Text", NumStr)
  local RefreshCost = self.HouseModule:GetRefreshCost()
  if RefreshCost > self.HouseSumMoney then
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Btn_Click_bIsEnabled", false)
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Img_Disable_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Text_Currency_ColorAndOpacity", self.WidgetBP.UMG_RS_ShopBtn.TextColor[2])
  else
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Btn_Click_bIsEnabled", true)
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Img_Disable_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Text_Currency_ColorAndOpacity", self.WidgetBP.UMG_RS_ShopBtn.TextColor[1])
  end
end

function c_UMG_RealtySystem_Shop:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ShopUISys:TryExitSystem()
end

function c_UMG_RealtySystem_Shop:BindEvent_UMG_RS_ShopBtn_Btn_Click_OnClicked()
  self.HouseModule:Req_ShopRefresh()
end

function c_UMG_RealtySystem_Shop:BindEvent_UMG_RS_ShopBtn_Btn_Click_OnPressed()
end

function c_UMG_RealtySystem_Shop:BindEvent_UMG_RS_ShopBtn_Btn_Click_OnReleased()
end

function c_UMG_RealtySystem_Shop:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_RealtySystem_Shop:OnLoadCoinIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Currency_Cell_Img_Icon_SetBrushFromTexture", Texture)
  self:SetWidgetLuaBindingValue("UMG_RS_ShopBtn_Icon_Currency_SetBrushFromTexture", Texture)
end

function c_UMG_RealtySystem_Shop:OnListLoadIcon(Texture, ListWidget, Index, WidgetName, WidgetName2)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index)
  if not ImgWidget then
    return
  end
  if not WidgetName2 then
    ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
  else
    ImgWidget[WidgetName][WidgetName2]:SetBrushFromTexture(Texture)
  end
end

return c_UMG_RealtySystem_Shop

local c_UMG_RealtySystem_Shop_Purchase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Shop_Purchase:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_PurchasePopup_Panel_UMG_PurchasePopup_Icon_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_PurchasePopup_Panel_Text_GoodsName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_PurchasePopup_Panel_Text_GoodsType_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_PurchasePopup_Panel_Text_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_PurchasePopup_Panel_Text_Desc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_PurchasePopup_Panel_Text_Desc_IP_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_PurchasePopup_Panel_Text_Desc_IP_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_View_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_PurchasePopup_Panel_UMG_PurchasePopup_Icon_Img_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_PurchasePopup_Slider_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_PurchasePopup_Slider_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_PurchasePopup_Slider_Btn_Reduce_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_PurchasePopup_Slider_ProgressBar_Num_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_PurchasePopup_Slider_Slider_ExchangeCountShow_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_PurchasePopup_Slider_Slider_ExchangeCount_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_PurchasePopup_Slider_Slider_ExchangeCount_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_PurchasePopup_Slider_Text_Num_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_PurchasePopup_Slider_Btn_Add_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_UMG_Popup_Tip_SPRichTextLimit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_UMG_Popup_Tip_ImgLimitTime_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_Btn_1_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_PurchasePopup_Slider_Btn_Reduce_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_PurchasePopup_Slider_Btn_Add_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.ShopUISys = self:GetSubModuleSystem("ShopUISys")
  self.ShopUISys.Delegate_RefreshPopupInfo:Bind(self, self.RefreshPopItemInfo)
  self.CurItemId = 0
  self.Pop_ItemSingleCost = 0
  self.Pop_ItemCostType = _SP.DataManager.DataEnumTypeConfig.MoneyType.HouseCoins
  self.Pop_ItemCurStoreNum = 0
  self.ExchangeItemCost = 0
  self.ExchangeItemNum = 1
  self.RichTextLimitInfoTab = {}
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.itemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
    if not self.itemTableReader then
      _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Purchase:OnInitialize self.itemTableReader is nil")
    end
  end
  self.RefreshType = 0
  self.BindBuffList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Common_PurchasePopup_Panel.UniFallView_Effect.BP_OnEntryInitialized, self, self.RefreshBuffList)
  self.BindBuffListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UMG_Common_PurchasePopup_Panel.UniFallView_Effect.BP_OnEntryReleased, self, self.ReleasedBuffList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_Btn_2_Text_Info_Text", 1010700006)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_Btn_1_Text_Info_Text", 1010700082)
end

function c_UMG_RealtySystem_Shop_Purchase:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.BindBuffListReleased then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBuffListReleased)
  end
  if self.BindBuffList then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindBuffList)
  end
  self.ShopUISys.Delegate_RefreshPopupInfo:UnBind()
end

function c_UMG_RealtySystem_Shop_Purchase:OnShow()
  self.popup = self:GetOtherSubModule("Popup")
  if self.popup then
    self.popup:OnCreateCurrencyWidget(self.WidgetName)
    self.bindCurrencyCreateHandle = self.popup:RegisterOnCurrencyCreateFinished(self, self.InitCoin)
  else
    _SP.Logger.LogError("c_UMG_RealtySystem_Shop_Purchase:OnShow popup is nil")
  end
  self.WidgetBP.UMG_Common_PurchasePopup_Panel.ScrollBox_Content:ScrollToStart()
end

function c_UMG_RealtySystem_Shop_Purchase:OnHidden()
  self:UnInitCoin()
  if self.bindPreChaBtn then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindPreChaBtn)
    self.bindPreChaBtn = nil
  end
  self.CurItemId = 0
  self.MotiveAttr = nil
end

function c_UMG_RealtySystem_Shop_Purchase:InitCoin()
  local UMG_Common_CurrencyList = self.popup:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_PurchasePopup_Panel.Slot_Currency_1, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.popup:GetViewModel():OpenWidgetByID(UMG_Common_CurrencyList.ControllerID)
  local currencyTypeList = {}
  currencyTypeList[1] = {
    currencyID = self.Pop_ItemCostType
  }
  UMG_Common_CurrencyList:OnShowListCurrencyByItemIDs(currencyTypeList)
end

function c_UMG_RealtySystem_Shop_Purchase:UnInitCoin()
  if self.popup and self.bindCurrencyCreateHandle then
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_RealtySystem_Shop_Purchase:RefreshPopItemInfo(ItemId, ItemShopSysData, ItemUIData)
  self.CurItemId = ItemId
  self.SliderNumData = nil
  if not ItemUIData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Purchase:RefreshPopItemInfo ItemUIData not found")
    return false
  end
  if not ItemShopSysData then
    _SP.Logger.LogWarn(string.format("c_UMG_RealtySystem_Shop_Purchase:RefreshPopItemInfo  Get Shop Item SysData Failed  ShopItemId:%d", ItemId))
    return false
  end
  self.LimitEndTime = ItemShopSysData.LimitEndTime
  self.RichTextLimitInfoTab = {
    "",
    "",
    "",
    "",
    "",
    "",
    ""
  }
  if ItemUIData.Desc then
    self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_Text_Desc_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_PurchasePopup_Panel_Text_Desc_Text", ItemUIData.Desc)
  else
    self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_Text_Desc_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if ItemUIData.BackgroundDesc then
    self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_Text_Desc_IP_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_PurchasePopup_Panel_Text_Desc_IP_Text", ItemUIData.BackgroundDesc)
  else
    self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_Text_Desc_IP_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:InitItemIcon(ItemId, ItemUIData.Icon)
  local ImgQualityPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.PopupBig_2K, ItemUIData.Rare)
  local ImgQualityObj = self.ShopUISys:GetPopAsset(ImgQualityPath)
  if ImgQualityObj then
    self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_UMG_PurchasePopup_Icon_Img_Quality_SetBrushFromTexture", ImgQualityObj)
  else
    self.IconLoader:LoadIcon(ImgQualityPath, self, self.OnLoadIcon, self.WidgetBP.UMG_Common_PurchasePopup_Panel.UMG_PurchasePopup_Icon.Img_Quality)
  end
  local ItemTypeText = ""
  local ItemTypeTextId = self.ShopUISys:GetItemTypeDesc(ItemId)
  if ItemTypeTextId and "" ~= ItemTypeTextId then
    ItemTypeText = _SP.MultiLanguageManager:GetLanguageTransData(ItemTypeTextId)
  end
  self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_Text_GoodsType_Text", ItemTypeText)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_PurchasePopup_Panel_Text_GoodsName_Text", ItemShopSysData.NameId)
  self.Pop_ItemSingleCost = ItemShopSysData.Price
  if "" ~= ItemShopSysData.Cost_TypePath then
    self.IconLoader:LoadIcon(ItemShopSysData.Cost_TypePath, self, self.OnLoadCoinIcon)
  end
  local MyCoinNum = self.ShopUISys:GetPlayerCoinNum()
  self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_UMG_Popup_Tip_ImgLimitTime_Visibility", UE.ESlateVisibility.Collapsed)
  self.Pop_ItemCurStoreNum = 0
  if ItemShopSysData.RemainCnt < 1 then
    self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_WBP_PopupTip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_UMG_Popup_Tip_SPRichTextLimit_Text", 1010700023)
    self.WidgetBP.UMG_Common_PurchasePopup_Panel.UMG_Popup_Bottom_ButtonTip.UMG_Popup_Tip:SetState(2)
    self:SetConfirmBtnEnable(false)
  elseif MyCoinNum < self.Pop_ItemSingleCost then
    self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_WBP_PopupTip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_UMG_Popup_Tip_SPRichTextLimit_Text", 1010700046)
    self.WidgetBP.UMG_Common_PurchasePopup_Panel.UMG_Popup_Bottom_ButtonTip.UMG_Popup_Tip:SetState(1)
    self:SetConfirmBtnEnable(false)
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Text_Num_2_Text", "1")
    _SP.Logger.Log(string.format("c_UMG_RealtySystem_Shop_Purchase:RefreshPopItemInfo  CostID:%d   MoneyCount:%d", self.Pop_ItemCostType, MyCoinNum))
  else
    local ItemCount = MyCoinNum / self.Pop_ItemSingleCost
    if ItemCount < ItemShopSysData.RemainCnt then
      self.Pop_ItemCurStoreNum = math.floor(ItemCount)
    else
      self.Pop_ItemCurStoreNum = ItemShopSysData.RemainCnt
    end
    self:SetConfirmBtnEnable(true)
    self.RichTextLimitInfoTab[3] = _SP.MultiLanguageManager:GetLanguageTransData(1010700018)
    self.RichTextLimitInfoTab[4] = ":"
    self.RichTextLimitInfoTab[5] = tostring(ItemShopSysData.RemainCnt)
    self.RichTextLimitInfoTab[6] = "/"
    self.RichTextLimitInfoTab[7] = tostring(ItemShopSysData.TotalCnt)
    local RichTextLimitInfo = table.concat(self.RichTextLimitInfoTab)
    self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_UMG_Popup_Tip_SPRichTextLimit_Text", RichTextLimitInfo)
    self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_WBP_PopupTip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.UMG_Common_PurchasePopup_Panel.UMG_Popup_Bottom_ButtonTip.UMG_Popup_Tip:SetState(0)
  end
  if self.Pop_ItemCurStoreNum < 1 then
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Text_Num_2_Text", "1")
  else
    local TextBlock_MaxNum_TextStr = tostring(self.Pop_ItemCurStoreNum)
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Text_Num_2_Text", TextBlock_MaxNum_TextStr)
  end
  local InitSliderPercent = 0
  if self.Pop_ItemCurStoreNum <= 1 then
    InitSliderPercent = 1
  else
    InitSliderPercent = 0
  end
  self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCount_bIsEnabled", true)
  self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCount_Value", InitSliderPercent)
  self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCountShow_Value", InitSliderPercent)
  self:BindEvent_UMG_PurchasePopup_Slider_Slider_ExchangeCount_OnValueChanged(InitSliderPercent, true)
  local ItemData = self.itemTableReader:GetItemInfoById(self.CurItemId)
  if not ItemData then
    _SP.Logger.LogError("c_UMG_RealtySystem_Shop_Purchase:RefreshPopItemInfo() ItemData is nil  ItemID = " .. self.CurItemId)
    return
  end
  local ItemType = ItemData.ItemType
  if ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    self.RefreshType = 0
  end
  self:SetWidgetLuaBindingValue("Btn_View_Visibility", UE.ESlateVisibility.Collapsed)
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    self.RefreshType = _SP.DataManager.DataEnumTypeConfig.ItemType.Motive
    self:OnShowMotiveInfo(ItemData)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    self:OnShowCharacter(ItemData)
  else
    self.BuffIDListTab = ItemShopSysData.BuffIDListTab or {}
    local Len = #self.BuffIDListTab
    self.WidgetBP.UMG_Common_PurchasePopup_Panel.UniFallView_Effect:BP_SetListItems(Len)
  end
  self.ParentSubModule:OpenWidget("UMG_PurchasePopup_RealtySystem")
end

function c_UMG_RealtySystem_Shop_Purchase:OnShowMotiveInfo(ItemData)
  local motiveData = self.PlayerDetailDataModule:BuildMotivePreviewData(ItemData.ItemID)
  if not motiveData or _SP.SPUtil.CountTableNum(motiveData) <= 0 then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Purchase:OnShowMotiveInfo : ItemID is nil")
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_Text_Desc_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local motiveMaxLevel = self.PlayerDetailDataModule:GetMotiveCurrentMaxLevelByTableID(motiveData.ID, 0)
  local levelTitle = _SP.MultiLanguageManager:GetLanguageTransData(1010700061)
  local levelText = table.concat({
    levelTitle,
    math.floor(motiveData.Level),
    "/",
    math.floor(motiveMaxLevel)
  })
  self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_Text_GoodsType_Text", levelText)
  local motiveAttrData = self.PlayerDetailDataModule:GetMotiveLevelUpAttributeByTableID(motiveData.ID, motiveData.Level, motiveData.Break, motiveData.Refine)
  table.sort(motiveAttrData, function(a, b)
    local AmainAttr = a.ID == motiveData.MainAttribute and not a.IsPercentValue
    local BmainAttr = b.ID == motiveData.MainAttribute and not b.IsPercentValue
    if AmainAttr ~= BmainAttr then
      return AmainAttr and not BmainAttr
    elseif a.order ~= b.order then
      return a.order < b.order
    elseif a.IsPercent ~= b.IsPercent then
      return a.IsPercent and not b.IsPercent
    end
    return false
  end)
  local motiveAttr = {}
  for _, attr in pairs(motiveAttrData) do
    motiveAttr[#motiveAttr + 1] = {
      Name = attr.ShowName,
      Value = attr.ValueBefore,
      IconPath = attr.Icon,
      IsMainAttr = attr.ID == motiveData.MainAttribute
    }
  end
  self.MotiveAttr = motiveAttr
  self.WidgetBP.UMG_Common_PurchasePopup_Panel.UniFallView_Effect:BP_SetListItems(#motiveAttr)
  local motiveIdentity = motiveData.Identity
  local motiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, motiveIdentity)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_PurchasePopup_Panel_Text_Desc_Text", 1010900037, _SP.LocalizeUtil.LocalizeMark(0), motiveIdentityData.Name)
  self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_Text_Desc_IP_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_Shop_Purchase:MotiveAttrDescEntryInitialized(delegateID, index, widget)
  local index = index + 1
  widget.Text_Description:SetText(self.MotiveAttr[index].Name)
  if self.MotiveAttr[index].IconPath then
    self.IconLoader:LoadIcon(self.MotiveAttr[index].IconPath, self, self.OnLoadListIcon, self.WidgetBP.UniFallViewBuff, index, "Icon")
  end
end

function c_UMG_RealtySystem_Shop_Purchase:OnShowCharacter(ItemData)
  local characterID = tonumber(ItemData.Param[1])
  if characterID <= 0 then
    return
  end
  self:SetWidgetLuaBindingValue("Btn_View_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.bindPreChaBtn = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_View.Btn_ClickArea.OnClicked, self, self.Btn_Search_OnClicked, characterID)
end

function c_UMG_RealtySystem_Shop_Purchase:Btn_Search_OnClicked(DelegateID, CharacterID)
  if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterShow) then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      local PopupSystem = PopupModule:GetSubModuleSystem("PopupSystem")
      if PopupSystem then
        PopupSystem:ShowToastWidgetByID(1010900093)
      end
    end
    return
  end
  if CharacterID then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {CharacterID = CharacterID}, "Preview")
  end
end

function c_UMG_RealtySystem_Shop_Purchase:InitItemIcon(ItemID, IconPath)
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Purchase :InitItemIcon PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Purchase :InitItemIcon ItemTableReader is nil")
    return
  end
  local itemData = {}
  itemData = ItemTableReader:GetItemInfoById(ItemID)
  if _SP.SPUtil.CountTableNum(itemData) <= 0 then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Shop_Purchase :InitItemIcon  itemData is nil ItemID: " .. ItemID)
    return
  end
  if itemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    IconPath = itemData.HudIcon
  end
  if IconPath and "" ~= IconPath then
    local ImgObj = self.ShopUISys:GetPopAsset(IconPath)
    if ImgObj then
      self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_UMG_PurchasePopup_Icon_Img_Icon_SetBrushFromTexture", ImgObj)
    else
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.UMG_Common_PurchasePopup_Panel.UMG_PurchasePopup_Icon.Img_Icon)
    end
  end
  local CoinIconPath = self.ShopUISys:GetCoinPath()
  if CoinIconPath and "" ~= CoinIconPath then
    self.IconLoader:LoadIcon(CoinIconPath, self, self.OnLoadIcon, self.WidgetBP.UMG_PurchasePopup_Slider.Icon_Currency)
  end
end

function c_UMG_RealtySystem_Shop_Purchase:SetConfirmBtnEnable(isEnableBtn)
  self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_Btn_1_bDisable", not isEnableBtn)
  self:SetWidgetLuaBindingValue("UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_Btn_1_Btn_ClickArea_bIsEnabled", isEnableBtn)
end

function c_UMG_RealtySystem_Shop_Purchase:RefreshBuffList(delegateID, itemIndex, ItemListChild)
  if self.RefreshType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    self:MotiveAttrDescEntryInitialized(delegateID, itemIndex, ItemListChild)
  else
    if not self.BuffIDListTab then
      return
    end
    local IndexNum = itemIndex + 1
    local CurItemSysData = self.ShopUISys:GetShopItemDataById(self.CurItemId)
    local BuyBuffInfo = self.BuffIDListTab[IndexNum]
    if BuyBuffInfo then
      self.IconLoader:LoadIcon(BuyBuffInfo.IconPath, self, self.OnListLoadIcon, self.WidgetBP.UMG_Common_PurchasePopup_Panel.UniFallView_Effect, IndexNum, "Icon")
      local TextStr
      if self.ShopUISys.FormatBuffDescription then
        TextStr = self.ShopUISys:FormatBuffDescription(BuyBuffInfo.DescID, BuyBuffInfo.DescParams)
      else
        TextStr = _SP.MultiLanguageManager:GetLanguageTransData(BuyBuffInfo.DescID)
      end
      ItemListChild.Text_Description:SetText(TextStr)
    end
  end
end

function c_UMG_RealtySystem_Shop_Purchase:ReleasedBuffList(delegateID, itemIndex, ItemListChild)
end

function c_UMG_RealtySystem_Shop_Purchase:InitSliderData()
  self.SliderNumData = {}
  local CurMaxNum = self.Pop_ItemCurStoreNum - 1
  if CurMaxNum > 0 then
    for i = 1, self.Pop_ItemCurStoreNum do
      self.SliderNumData[i] = (i - 1) / CurMaxNum * 10000
      self.SliderNumData[i] = math.floor(self.SliderNumData[i])
    end
  elseif 0 == CurMaxNum then
    self.SliderNumData[1] = 10000
  end
end

function c_UMG_RealtySystem_Shop_Purchase:GetExchangeNumBySliderVal(SliderVal)
  if not self.SliderNumData then
    self:InitSliderData()
    return nil
  end
  local SliderValInt = math.floor(SliderVal * 10000)
  local ReturnVal = 0
  for i = 1, self.Pop_ItemCurStoreNum do
    if SliderValInt - self.SliderNumData[i] + 1 >= 0 then
      ReturnVal = i
    else
      break
    end
  end
  local CurVmPercentInt = math.floor(self.Percent_ExchangeCount_Percent * 10000)
  if SliderValInt < CurVmPercentInt and (SliderValInt > self.SliderNumData[ReturnVal] + 1 or SliderValInt < self.SliderNumData[ReturnVal] - 1) and ReturnVal < self.Pop_ItemCurStoreNum then
    ReturnVal = ReturnVal + 1
  end
  local SliderPercentVal = self.SliderNumData[ReturnVal]
  if SliderPercentVal then
    SliderPercentVal = SliderPercentVal / 10000
  else
    SliderPercentVal = 1
  end
  return ReturnVal, SliderPercentVal
end

function c_UMG_RealtySystem_Shop_Purchase:BindEvent_UMG_PurchasePopup_Slider_Slider_ExchangeCount_OnValueChanged(fValue, NotPlayAudio)
  local ExchangeCount, PercentValue = self:GetExchangeNumBySliderVal(fValue)
  local ExchangeCountStr = ""
  if not ExchangeCount then
    ExchangeCount = (self.Pop_ItemCurStoreNum - 1) * fValue
    ExchangeCount = math.floor(ExchangeCount)
    ExchangeCount = ExchangeCount + 1
    PercentValue = fValue
    ExchangeCountStr = tostring(ExchangeCount)
  else
    ExchangeCountStr = tostring(ExchangeCount)
    if ExchangeCountStr == self.ExchangeItemNum then
      return
    end
  end
  if not (not NotPlayAudio and self.Percent_ExchangeCount_Percent) or fValue < self.Percent_ExchangeCount_Percent then
  else
  end
  self.Percent_ExchangeCount_Percent = PercentValue
  self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_ProgressBar_Num_Percent", PercentValue)
  self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCountShow_Value", PercentValue)
  self.ExchangeItemNum = tonumber(ExchangeCountStr)
  local CoinsNumStr = ""
  local CostMoneyTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010700080)
  if self.Pop_ItemCurStoreNum < 1 then
    self:SetWidgetLuaBindingLocalizedText("UMG_PurchasePopup_Slider_Text_Num_Text", 1010700149, nil, 1)
    CoinsNumStr = tostring(self.Pop_ItemSingleCost)
  else
    self:SetWidgetLuaBindingLocalizedText("UMG_PurchasePopup_Slider_Text_Num_Text", 1010700149, nil, ExchangeCount)
    self.ExchangeItemCost = self.Pop_ItemSingleCost * ExchangeCount
    CoinsNumStr = tostring(self.ExchangeItemCost)
  end
  self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Text_Price_Text", CoinsNumStr)
  if self.Pop_ItemCurStoreNum > 1 then
    if 1 == ExchangeCount then
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Add_Btn_ClickArea_bIsEnabled", true)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Add_bDisable", true)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_Btn_ClickArea_bIsEnabled", true)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_bDisable", true)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Reduce_Btn_ClickArea_bIsEnabled", false)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Reduce_bDisable", false)
    elseif ExchangeCount == self.Pop_ItemCurStoreNum then
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Add_Btn_ClickArea_bIsEnabled", false)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Add_bDisable", false)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_Btn_ClickArea_bIsEnabled", false)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_bDisable", false)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Reduce_Btn_ClickArea_bIsEnabled", true)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Reduce_bDisable", true)
    else
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Add_Btn_ClickArea_bIsEnabled", true)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Add_bDisable", true)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_Btn_ClickArea_bIsEnabled", true)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_bDisable", true)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Reduce_Btn_ClickArea_bIsEnabled", true)
      self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Reduce_bDisable", true)
    end
  else
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Add_Btn_ClickArea_bIsEnabled", false)
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Add_bDisable", false)
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_Btn_ClickArea_bIsEnabled", false)
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_bDisable", false)
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Reduce_Btn_ClickArea_bIsEnabled", false)
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Btn_Reduce_bDisable", false)
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCount_bIsEnabled", false)
  end
end

function c_UMG_RealtySystem_Shop_Purchase:BindEvent_UMG_PurchasePopup_Slider_Btn_Add_ButtonClickedEvent()
  if not self.WidgetBinding.UMG_PurchasePopup_Slider_Btn_Add_Btn_ClickArea_bIsEnabled then
    return
  end
  local CurMaxNum = self.Pop_ItemCurStoreNum
  if CurMaxNum > self.ExchangeItemNum then
    CurMaxNum = CurMaxNum - 1
    local Percent = self.ExchangeItemNum / CurMaxNum
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCount_Value", Percent)
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCountShow_Value", Percent)
  end
end

function c_UMG_RealtySystem_Shop_Purchase:BindEvent_UMG_PurchasePopup_Slider_Btn_Reduce_ButtonClickedEvent()
  if not self.WidgetBinding.UMG_PurchasePopup_Slider_Btn_Reduce_Btn_ClickArea_bIsEnabled then
    return
  end
  local ExchangeItemNum = self.ExchangeItemNum
  local CurMaxNum = self.Pop_ItemCurStoreNum - 1
  if ExchangeItemNum > 0 then
    ExchangeItemNum = ExchangeItemNum - 2
    local Percent = ExchangeItemNum / CurMaxNum
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCount_Value", Percent)
    self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCountShow_Value", Percent)
  end
end

function c_UMG_RealtySystem_Shop_Purchase:BindEvent_UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_ButtonClickedEvent()
  if not self.WidgetBinding.UMG_PurchasePopup_Slider_UMG_Common_Btn_RoundL_Btn_ClickArea_bIsEnabled then
    return
  end
  self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCount_Value", 1)
  self:SetWidgetLuaBindingValue("UMG_PurchasePopup_Slider_Slider_ExchangeCountShow_Value", 1)
end

function c_UMG_RealtySystem_Shop_Purchase:BindEvent_UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_Btn_2_ButtonClickedEvent()
  if not self.bIsShow then
    return
  end
  self.ParentSubModule:CloseWidget("UMG_PurchasePopup_RealtySystem")
end

function c_UMG_RealtySystem_Shop_Purchase:BindEvent_UMG_Common_PurchasePopup_Panel_UMG_Popup_Bottom_ButtonTip_Btn_1_ButtonClickedEvent()
  if not self.bIsShow then
    return
  end
  local MyCoinNum = self.ShopUISys:GetPlayerCoinNum()
  if MyCoinNum >= self.ExchangeItemCost then
    local ItemId = self.CurItemId
    if self.ExchangeItemNum > 0 then
      self.ShopUISys:ReqBuyItems(ItemId, self.ExchangeItemNum)
      self.ParentSubModule:CloseWidget("UMG_PurchasePopup_RealtySystem")
    end
  else
    self.ShopUISys:ShowTipNoCoinForBuy(self.Pop_ItemCostType)
  end
end

function c_UMG_RealtySystem_Shop_Purchase:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_RealtySystem_Shop_Purchase:OnListLoadIcon(Texture, ListWidget, Index, WidgetName, WidgetName2)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  if not WidgetName2 then
    ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
  else
    ImgWidget[WidgetName][WidgetName2]:SetBrushFromTexture(Texture)
  end
end

return c_UMG_RealtySystem_Shop_Purchase

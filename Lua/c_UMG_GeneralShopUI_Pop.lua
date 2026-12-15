local c_UMG_GeneralShopUI_Pop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GeneralShopUI_Pop:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemIcon2K_Overlay_Discount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemIcon2K_Text_Discount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Attribute_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Identity_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemTitleName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PropsType_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemDes_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Item_Entry_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BoxDetailDesc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTextExchangeItemNumDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CoinIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RichTextExchangeItemCost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_ReduceNum_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Percent_ExchangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_ExchangeCountShow_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_ExchangeCount_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_ExchangeCount_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_AddNum_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ToMaxNum_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BoxLimitInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    LimitInfoBgSwit_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ImgLimitTime_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ImgLimitTime_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    SPRichTextLimit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Button_Cancel_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Button_Add_Button_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Button_Add_ButtonText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_ItemDetailDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Popup_2_Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GeneralShopUISys = self:GetSubModuleSystem("GeneralShopUI")
  self.Handle_RefreshItemTime = self.GeneralShopUISys:RegisterRefreshItemTimeDelegate(self, self.RefreshLimitTime)
  self.GeneralShopUISys.Delegate_RefreshPopupInfo:Bind(self, self.RefreshPopItemInfo)
  self.CurItemId = 0
  self.Pop_ItemSingleCost = 0
  self.Pop_ItemCostType = _SP.DataManager.DataEnumTypeConfig.MoneyType.Coins
  self.Pop_ItemCurStoreNum = 0
  self.ExchangeItemCost = 0
  self.ExchangeItemNum = 1
  self.RichTextLimitInfoTab = {}
  self.LimitEndTime = 0
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.itemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
    if not self.itemTableReader then
      _SP.Logger.LogWarn("c_UMG_Popup_PropsTips:OnInitialize self.itemTableReader is nil")
    end
  end
  self.RefreshType = 0
  self.BindBuffList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallViewBuff.BP_OnEntryInitialized, self, self.RefreshBuffList)
  self.BindBuffListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallViewBuff.BP_OnEntryReleased, self, self.ReleasedBuffList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingValue("UMG_Common_Popup_2_Button_Close_Visibility", UE.ESlateVisibility.Collapsed)
  self.BindValueChangeID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Slider_ExchangeCount.OnValueChanged, self, self.BindEvent_Slider_ExchangeCount_OnValueChanged)
end

function c_UMG_GeneralShopUI_Pop:OnUnInitialize()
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
  self.GeneralShopUISys.Delegate_RefreshPopupInfo:UnBind()
  if self.Handle_RefreshItemTime then
    self.GeneralShopUISys:UnRegisterRefreshItemTimeDelegate(self.Handle_RefreshItemTime)
  end
  self.RefreshType = nil
  if self.BindValueChangeID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindValueChangeID)
    self.BindValueChangeID = nil
  end
end

function c_UMG_GeneralShopUI_Pop:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Button_Cancel_ButtonText_Text", 1010700006)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Button_Add_ButtonText_Text", 1010700082)
  self.popup = self:GetOtherSubModule("Popup")
  if self.popup then
    self.popup:OnCreateCurrencyWidget(self.WidgetName)
    self.bindCurrencyCreateHandle = self.popup:RegisterOnCurrencyCreateFinished(self, self.InitCoin)
  else
    _SP.Logger.LogError("c_UMG_GeneralShopUI_Pop:OnShow popup is nil")
  end
  self.WidgetBP.ScrollBoxDesc:ScrollToStart()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnTickFunc)
end

function c_UMG_GeneralShopUI_Pop:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self:UnInitCoin()
  self.RefreshLimitTimeCycle = nil
  self.CurItemId = 0
  self:OnUnBindDelegate()
  self.MotiveAttr = nil
end

function c_UMG_GeneralShopUI_Pop:InitCoin()
  local UMG_Common_CurrencyList = self.popup:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.popup:GetViewModel():OpenWidgetByID(UMG_Common_CurrencyList.ControllerID)
  local currencyTypeList = {}
  local CurShopMoneyTypeTab = self.GeneralShopUISys:GetCurShopMoneyType()
  for k, v in pairs(CurShopMoneyTypeTab) do
    currencyTypeList[k] = {
      currencyID = v or 1,
      isShowAdd = false,
      luaObject = self,
      Callback = self.OnClickAddCoin,
      args = {Param_CoinType = CurShopMoneyTypeTab, Index = k}
    }
  end
  if #currencyTypeList > 0 and UMG_Common_CurrencyList then
    UMG_Common_CurrencyList:OnShowListCurrencyByItemIDs(currencyTypeList)
  end
end

function c_UMG_GeneralShopUI_Pop:OnClickAddCoin(ParamTab)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = ParamTab.Param_CoinType,
    CurClickIndex = ParamTab.Index
  }
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_GeneralShopUI_Pop:UnInitCoin()
  if self.popup and self.bindCurrencyCreateHandle then
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_GeneralShopUI_Pop:RefreshPopItemInfo(ItemId, ItemShopSysData)
  self.CurItemId = ItemId
  self.SliderNumData = nil
  local ShopItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopGoodsTable, ItemId)
  if not ShopItemInfo then
    _SP.Logger.LogCfgError("P_ShopGoodsTable", ItemId, nil, "c_UMG_GeneralShopUI_Pop:RefreshPopItemInfo ItemId:%d not found", ItemId)
  end
  local GoodUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ShopItemInfo.ItemID)
  if not GoodUIInfo then
    _SP.Logger.LogCfgError("C_ItemUITable", ShopItemInfo.ItemID, nil, "c_UMG_GeneralShopUI_Pop:RefreshPopItemInfo GoodUIInfo not found")
  end
  if not ItemShopSysData then
    _SP.Logger.LogCfgError("P_ShopGoodsTable", ItemId, nil, "c_UMG_GeneralShopUI_Pop:RefreshPopItemInfo  Get Shop Item SysData Failed  ShopItemId:%d", ItemId)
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
  if GoodUIInfo.Desc then
    self:SetWidgetLuaBindingValue("ItemDes_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("ItemDes_Text", GoodUIInfo.Desc)
  else
    self:SetWidgetLuaBindingValue("ItemDes_Visibility", UE.ESlateVisibility.Collapsed)
  end
  if GoodUIInfo.BackgroundDesc then
    self:SetWidgetLuaBindingValue("BoxDetailDesc_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("RichText_ItemDetailDes_Text", GoodUIInfo.BackgroundDesc)
  else
    self:SetWidgetLuaBindingValue("BoxDetailDesc_Visibility", UE.ESlateVisibility.Collapsed)
  end
  self:InitItemIcon(ShopItemInfo.ItemID, GoodUIInfo.Icon)
  local ImgQualityPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.PopupBig_2K, ItemShopSysData.GoodGrade)
  self.IconLoader:LoadIcon(ImgQualityPath, self, self.OnLoadIcon, self.WidgetBP.ItemIcon2K.Image_Quality)
  if ItemShopSysData.DiscountVal > 0 then
    local DiscountStrTab = {
      "-",
      "",
      "%"
    }
    DiscountStrTab[2] = tostring(ItemShopSysData.DiscountVal)
    local TempTextStr = table.concat(DiscountStrTab)
    self:SetWidgetLuaBindingValue("ItemIcon2K_Text_Discount_Text", TempTextStr)
    self:SetWidgetLuaBindingValue("ItemIcon2K_Overlay_Discount_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("ItemIcon2K_Overlay_Discount_Visibility", UE.ESlateVisibility.Collapsed)
  end
  local ItemTypeText = ""
  local ItemTypeTextId = self.GeneralShopUISys:GetItemTypeDesc(ItemShopSysData.ItemID)
  if ItemTypeTextId and "" ~= ItemTypeTextId then
    ItemTypeText = _SP.MultiLanguageManager:GetLanguageTransData(ItemTypeTextId)
  end
  self:SetWidgetLuaBindingValue("PropsType_Text", ItemTypeText)
  self:SetWidgetLuaBindingValue("ItemTitleName_Text", ItemShopSysData.Name)
  self.Pop_ItemSingleCost = ItemShopSysData.Cost_Money
  self.Pop_ItemCostType = ItemShopSysData.CostID
  if "" ~= ItemShopSysData.Cost_TypePath then
    self.IconLoader:LoadIcon(ItemShopSysData.Cost_TypePath, self, self.OnLoadCoinIcon)
  end
  local MyCoinNum = self.GeneralShopUISys:GetPlayerCoinNum(self.Pop_ItemCostType)
  self.Pop_ItemCurStoreNum = 0
  if ItemShopSysData.StoreNum < 1 then
    self:SetWidgetLuaBindingValue("ImgLimitTime_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("BoxLimitInfo_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("SPRichTextLimit_Text", 1010700023)
    self:SetWidgetLuaBindingValue("LimitInfoBgSwit_ActiveWidgetIndex", 2)
    self:SetConfirmBtnEnable(false)
  elseif MyCoinNum < self.Pop_ItemSingleCost then
    self:SetWidgetLuaBindingValue("ImgLimitTime_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("BoxLimitInfo_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("SPRichTextLimit_Text", 1010700046)
    self:SetWidgetLuaBindingValue("LimitInfoBgSwit_ActiveWidgetIndex", 1)
    self:SetConfirmBtnEnable(false)
    self:SetWidgetLuaBindingValue("TextBlock_MaxNum_Text", "1")
    _SP.Logger.Log(string.format("c_UMG_GeneralShopUI_Pop:RefreshPopItemInfo  CostID:%d   MoneyCount:%d", ItemShopSysData.CostID, MyCoinNum))
  else
    local ItemCount = MyCoinNum / self.Pop_ItemSingleCost
    if ItemCount < ItemShopSysData.StoreNum then
      self.Pop_ItemCurStoreNum = math.floor(ItemCount)
    else
      self.Pop_ItemCurStoreNum = ItemShopSysData.StoreNum
    end
    self:SetConfirmBtnEnable(true)
    local ExistTimeLimit, TextCountdown = self.GeneralShopUISys:GetLimitTimeStrByEndTime(ItemShopSysData.LimitEndTime)
    if ExistTimeLimit then
      self.RefreshLimitTimeCycle = 0
      self.RichTextLimitInfoTab[1] = TextCountdown
      self:SetWidgetLuaBindingValue("ImgLimitTime_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      if "0" == TextCountdown then
        self:SetConfirmBtnEnable(false)
      end
    else
      self:SetWidgetLuaBindingValue("ImgLimitTime_Visibility", UE.ESlateVisibility.Collapsed)
    end
    if ItemShopSysData.IsLimitCount then
      if ExistTimeLimit then
        self.RichTextLimitInfoTab[2] = " | "
      end
      self.RichTextLimitInfoTab[3] = _SP.MultiLanguageManager:GetLanguageTransData(1010700018)
      self.RichTextLimitInfoTab[4] = ":"
      self.RichTextLimitInfoTab[5] = tostring(ItemShopSysData.StoreNum)
      self.RichTextLimitInfoTab[6] = "/"
      self.RichTextLimitInfoTab[7] = tostring(ItemShopSysData.StoreMaxNum)
      local RichTextLimitInfo = table.concat(self.RichTextLimitInfoTab)
      self:SetWidgetLuaBindingValue("SPRichTextLimit_Text", RichTextLimitInfo)
    else
      self:SetWidgetLuaBindingValue("SPRichTextLimit_Text", self.RichTextLimitInfoTab[1])
    end
    if not ExistTimeLimit and not ItemShopSysData.IsLimitCount then
      self:SetWidgetLuaBindingValue("BoxLimitInfo_Visibility", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("BoxLimitInfo_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      local ClockIconPath = ""
      local IsCdLimit = 0 == ItemShopSysData.LimitTimeType or ItemShopSysData.LimitTimeType >= _SP.DataManager.DataEnumTypeConfig.GoodsTimeType.NaturalMonth
      if IsCdLimit then
        self:SetWidgetLuaBindingValue("LimitInfoBgSwit_ActiveWidgetIndex", 0)
        ClockIconPath = self.ParentSubModule.SubModuleConfig.LimitTimeIconPath.LimitCycle
      else
        self:SetWidgetLuaBindingValue("LimitInfoBgSwit_ActiveWidgetIndex", 1)
        ClockIconPath = self.ParentSubModule.SubModuleConfig.LimitTimeIconPath.LimitOnce
      end
      self.IconLoader:LoadIcon(ClockIconPath, self, self.OnLoadLimitIcon)
    end
  end
  if self.Pop_ItemCurStoreNum < 1 then
    self:SetWidgetLuaBindingValue("TextBlock_MaxNum_Text", "1")
  else
    local TextBlock_MaxNum_TextStr = tostring(self.Pop_ItemCurStoreNum)
    self:SetWidgetLuaBindingValue("TextBlock_MaxNum_Text", TextBlock_MaxNum_TextStr)
  end
  local InitSliderPercent = 0
  if self.Pop_ItemCurStoreNum <= 1 then
    InitSliderPercent = 1
  else
    InitSliderPercent = 0
  end
  self:SetWidgetLuaBindingValue("Slider_ExchangeCount_bIsEnabled", true)
  self:SetWidgetLuaBindingValue("Slider_ExchangeCount_Value", InitSliderPercent)
  self:SetWidgetLuaBindingValue("Slider_ExchangeCountShow_Value", InitSliderPercent)
  self:BindEvent_Slider_ExchangeCount_OnValueChanged()
  local ItemData = self.itemTableReader:GetItemInfoById(ItemShopSysData.ItemID)
  if not ItemData then
    _SP.Logger.LogError("c_UMG_GeneralShopUI_Pop:RefreshPopItemInfo() ItemData is nil  ItemID = " .. ItemId)
    return
  end
  local ItemType = ItemData.ItemType
  if ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    self.RefreshType = 0
    local ItemsLen = _SP.SPUtil.CountTableNum(ItemShopSysData.BuffDesTab)
    self.WidgetBP.UniFallViewBuff:BP_SetListItems(ItemsLen)
  end
  self:SetWidgetLuaBindingValue("Identity_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Attribute_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Item_Entry_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Btn_Visibility", UE.ESlateVisibility.Collapsed)
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    self.RefreshType = _SP.DataManager.DataEnumTypeConfig.ItemType.Motive
    self:OnShowMotiveInfo(ItemData)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    self:OnShowCharacter(ItemData)
  end
  return true
end

function c_UMG_GeneralShopUI_Pop:OnShowMotiveInfo(ItemData)
  local motiveData = self.PlayerDetailDataModule:BuildMotivePreviewData(ItemData.ItemID)
  if not motiveData or _SP.SPUtil.CountTableNum(motiveData) <= 0 then
    _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop:OnShowMotiveInfo : ItemID is nil")
    return
  end
  self:SetWidgetLuaBindingValue("Identity_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Item_Entry_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("ItemDes_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local motiveMaxLevel = self.PlayerDetailDataModule:GetMotiveCurrentMaxLevelByTableID(motiveData.ID, 0)
  local levelTitle = _SP.MultiLanguageManager:GetLanguageTransData(1010700061)
  local levelText = table.concat({
    levelTitle,
    math.floor(motiveData.Level),
    "/",
    math.floor(motiveMaxLevel)
  })
  self:SetWidgetLuaBindingValue("PropsType_Text", levelText)
  local motiveIdentity = motiveData.Identity
  local IdentityInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, motiveIdentity)
  local identityPath = IdentityInfo and IdentityInfo.IconPath or ""
  self.IconLoader:LoadIcon(identityPath, self, self.OnLoadIcon, self.WidgetBP.Identity_Icon)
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
  self.WidgetBP.UniFallViewBuff:BP_SetListItems(#motiveAttr)
  local motiveIdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, motiveIdentity)
  self:SetWidgetLuaBindingLocalizedText("ItemDes_Text", 1010900037, _SP.LocalizeUtil.LocalizeMark(0), motiveIdentityData.Name)
  local motiveRefine = motiveData.Refine
  self:SetWidgetLuaBindingLocalizedText("MotiveInfoText", 1010700079, nil, motiveRefine)
  self.WidgetBP.ItemEntry_1:SetText(self.ViewModel.MotiveInfoText)
  local motive_effect_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MotiveEffectTable, motiveData.EffectID)
  if motive_effect_cfg.Desc then
    self:SetWidgetLuaBindingLocalizedText("MotiveInfoText", motive_effect_cfg.Desc, nil, table.unpack(motive_effect_cfg.DescParams))
    self.WidgetBP.ItemEntry_2:SetText(self.ViewModel.MotiveInfoText)
  end
end

function c_UMG_GeneralShopUI_Pop:MotiveAttrDescEntryInitialized(delegateID, index, widget)
  local index = index + 1
  local imageName = "Icon"
  local textWidget = widget.Desc
  local numWidget = widget.Desc_1
  if 1 == index and self.MotiveAttr[index].IsMainAttr then
    widget.WidgetSwitcher_Attr:SetActiveWidgetIndex(0)
  else
    widget.WidgetSwitcher_Attr:SetActiveWidgetIndex(1)
    imageName = "Icon_1"
    textWidget = widget.Desc_2
    numWidget = widget.Desc_3
  end
  textWidget:SetText(self.MotiveAttr[index].Name)
  numWidget:SetText(self.MotiveAttr[index].Value)
  numWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.MotiveAttr[index].IconPath then
    self.IconLoader:LoadIcon(self.MotiveAttr[index].IconPath, self, self.OnLoadListIcon, self.WidgetBP.UniFallViewBuff, index, imageName)
  end
end

function c_UMG_GeneralShopUI_Pop:OnShowCharacter(ItemData)
  local characterID = tonumber(ItemData.Param[1])
  if characterID <= 0 then
    return
  end
  self:SetWidgetLuaBindingValue("Overlay_Btn_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Identity_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Attribute_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local characterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, characterID)
  local ElementType = nil ~= characterConfig and characterConfig.Element_Type or _SP.DataManager.DataEnumTypeConfig.ElementType.Fire
  local identityType = nil ~= characterConfig and characterConfig.Identity_Type or _SP.DataManager.DataEnumTypeConfig.IdentityType.Hero
  local characterElementTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable, ElementType)
  self.IconLoader:LoadIcon(characterElementTable.ElementIconColor, self, self.OnLoadIcon, self.WidgetBP.Attribute_Icon)
  local CharacterIdentityInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, identityType)
  local characterIdentityIcon = CharacterIdentityInfo and CharacterIdentityInfo.IconPath or ""
  self.IconLoader:LoadIcon(characterIdentityIcon, self, self.OnLoadIcon, self.WidgetBP.Identity_Icon)
  self.bindPreChaBtn = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.BtnSearch.OnClicked, self, self.Btn_Search_OnClicked, characterID)
end

function c_UMG_GeneralShopUI_Pop:OnUnBindDelegate()
  if self.bindPreChaBtn then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.bindPreChaBtn)
  end
  self.bindPreChaBtn = nil
end

function c_UMG_GeneralShopUI_Pop:Btn_Search_OnClicked(DelegateID, CharacterID)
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

function c_UMG_GeneralShopUI_Pop:InitItemIcon(ItemID, IconPath)
  local PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop :InitItemIcon PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop :InitItemIcon ItemTableReader is nil")
    return
  end
  local itemData = {}
  itemData = ItemTableReader:GetItemInfoById(ItemID)
  if _SP.SPUtil.CountTableNum(itemData) <= 0 then
    _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop :InitItemIcon  itemData is nil ItemID: " .. ItemID)
    return
  end
  if not self.WidgetBP.ItemIcon2K.half_length_photo or not self.WidgetBP.ItemIcon2K.Image_Icon then
    _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Pop :InitItemIcon Image_Icon or half_length_photo is nil")
    return
  end
  if itemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    local ItemIconName = itemData.HudIcon
    if ItemIconName then
      self.WidgetBP.ItemIcon2K.half_length_photo:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.IconLoader:LoadIcon(ItemIconName, self, self.OnLoadMaterialIcon, self.WidgetBP.ItemIcon2K.half_length_photo, "BaseTexture")
    else
      self.WidgetBP.ItemIcon2K.half_length_photo:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.WidgetBP.ItemIcon2K.Image_Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    if IconPath and "" ~= IconPath then
      self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.ItemIcon2K.Image_Icon)
      self.WidgetBP.ItemIcon2K.Image_Icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self.WidgetBP.ItemIcon2K.Image_Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.WidgetBP.ItemIcon2K.half_length_photo:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_GeneralShopUI_Pop:OnTickFunc(DeltaTime)
  self:EnableAutoChangeExchangeCount(DeltaTime)
end

function c_UMG_GeneralShopUI_Pop:SetConfirmBtnEnable(isEnableBtn)
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor.A = 1
  if isEnableBtn then
    SlateColor.SpecifiedColor.R = 0.005182
    SlateColor.SpecifiedColor.G = 0.004777
    SlateColor.SpecifiedColor.B = 0.004777
    self.WidgetBP.UMG_Common_Button_Add.ButtonText:SetDefaultColorAndOpacity(SlateColor)
  else
    SlateColor.SpecifiedColor.R = 1
    SlateColor.SpecifiedColor.G = 1
    SlateColor.SpecifiedColor.B = 1
    self.WidgetBP.UMG_Common_Button_Add.ButtonText:SetDefaultColorAndOpacity(SlateColor)
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Button_Add_Button_bIsEnabled", isEnableBtn)
end

function c_UMG_GeneralShopUI_Pop:RefreshLimitTime(DeltaTime)
  if not self.RefreshLimitTimeCycle then
    return
  end
  local ExistTimeLimit, TextCountdown, _ = self.GeneralShopUISys:GetLimitTimeStrByEndTime(self.LimitEndTime)
  if ExistTimeLimit then
    self.RichTextLimitInfoTab[1] = TextCountdown
    local RichTextLimitInfo = table.concat(self.RichTextLimitInfoTab)
    self:SetWidgetLuaBindingValue("SPRichTextLimit_Text", RichTextLimitInfo)
    if "0" == TextCountdown then
      self:SetConfirmBtnEnable(false)
    end
  end
end

function c_UMG_GeneralShopUI_Pop:RefreshBuffList(delegateID, itemIndex, ItemListChild)
  if self.RefreshType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    self:MotiveAttrDescEntryInitialized(delegateID, itemIndex, ItemListChild)
  else
    local IndexNum = itemIndex + 1
    local CurSysData = self.GeneralShopUISys:GetCurShopItemListData()
    local CurItemSysData = CurSysData[self.CurItemId]
    local BuyBuffDesc = CurItemSysData.BuffDesTab[IndexNum]
    if BuyBuffDesc then
      if CurItemSysData.BuffIcon ~= "" then
        self.IconLoader:LoadIcon(CurItemSysData.BuffIcon, self, self.OnLoadListIcon, self.WidgetBP.UniFallViewBuff, IndexNum, "Icon")
      end
      local desc_params = CurItemSysData.BuffDesParamsTab and CurItemSysData.BuffDesParamsTab[IndexNum]
      local RichTextHere
      if CurItemSysData.BuffDesParamsSeparator == "$" then
        local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
        RichTextHere = ItemTableReader and ItemTableReader:FormatItemEffectDescription(BuyBuffDesc, desc_params) or _SP.MultiLanguageManager:GetLanguageTransData(BuyBuffDesc)
      else
        if type(desc_params) == "string" and "" ~= desc_params then
          desc_params = _SP.SPUtil.split(desc_params, "#", true)
        end
        local desc = _SP.MultiLanguageManager:GetLanguageTransData(BuyBuffDesc)
        RichTextHere = type(desc_params) == "table" and #desc_params > 0 and _SP.LocalizeUtil.FormatText(desc, table.unpack(desc_params)) or desc
      end
      ItemListChild.Desc:SetText(RichTextHere)
      ItemListChild.Desc_1:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_GeneralShopUI_Pop:ReleasedBuffList(delegateID, itemIndex, ItemListChild)
end

function c_UMG_GeneralShopUI_Pop:InitSliderData()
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

function c_UMG_GeneralShopUI_Pop:GetExchangeNumBySliderVal(SliderVal)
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
  local CurVmPercentInt = math.floor(self.WidgetBinding.Percent_ExchangeCount_Percent * 10000)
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

function c_UMG_GeneralShopUI_Pop:BindEvent_Slider_ExchangeCount_OnValueChanged()
  local fValue = self.WidgetBP.Slider_ExchangeCount:GetValue()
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
  self:SetWidgetLuaBindingValue("Percent_ExchangeCount_Percent", PercentValue)
  self:SetWidgetLuaBindingValue("Slider_ExchangeCountShow_Value", PercentValue)
  self.ExchangeItemNum = tonumber(ExchangeCountStr)
  local CoinsNumStr = ""
  local CostMoneyTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010700080)
  if self.Pop_ItemCurStoreNum < 1 then
    self:SetWidgetLuaBindingLocalizedText("RichTextExchangeItemNumDesc_Text", 1010700149, nil, 1)
    CoinsNumStr = tostring(self.Pop_ItemSingleCost)
    CoinsNumStr = UE.USPFunctionLibrary.FormatText_CPP(CostMoneyTrans, CoinsNumStr)
  else
    self:SetWidgetLuaBindingLocalizedText("RichTextExchangeItemNumDesc_Text", 1010700149, nil, ExchangeCount)
    self.ExchangeItemCost = self.Pop_ItemSingleCost * ExchangeCount
    local MyCoinNum = self.GeneralShopUISys:GetPlayerCoinNum(self.Pop_ItemCostType)
    CoinsNumStr = tostring(self.ExchangeItemCost)
    if MyCoinNum < self.ExchangeItemCost then
      CoinsNumStr = UE.USPFunctionLibrary.FormatText_CPP(CostMoneyTrans, CoinsNumStr)
    end
  end
  self:SetWidgetLuaBindingValue("RichTextExchangeItemCost_Text", CoinsNumStr)
  if self.Pop_ItemCurStoreNum > 1 then
    if 1 == ExchangeCount then
      self:SetWidgetLuaBindingValue("Button_AddNum_bIsEnabled", true)
      self:SetWidgetLuaBindingValue("Btn_ToMaxNum_bIsEnabled", true)
      self:SetWidgetLuaBindingValue("Button_ReduceNum_bIsEnabled", false)
    elseif ExchangeCount == self.Pop_ItemCurStoreNum then
      self:SetWidgetLuaBindingValue("Button_AddNum_bIsEnabled", false)
      self:SetWidgetLuaBindingValue("Btn_ToMaxNum_bIsEnabled", false)
      self:SetWidgetLuaBindingValue("Button_ReduceNum_bIsEnabled", true)
    else
      self:SetWidgetLuaBindingValue("Button_AddNum_bIsEnabled", true)
      self:SetWidgetLuaBindingValue("Btn_ToMaxNum_bIsEnabled", true)
      self:SetWidgetLuaBindingValue("Button_ReduceNum_bIsEnabled", true)
    end
  else
    self:SetWidgetLuaBindingValue("Button_AddNum_bIsEnabled", false)
    self:SetWidgetLuaBindingValue("Btn_ToMaxNum_bIsEnabled", false)
    self:SetWidgetLuaBindingValue("Button_ReduceNum_bIsEnabled", false)
    self:SetWidgetLuaBindingValue("Slider_ExchangeCount_bIsEnabled", false)
  end
end

function c_UMG_GeneralShopUI_Pop:BindEvent_Button_AddNum_OnClicked()
  if not self.WidgetBinding.Button_AddNum_bIsEnabled then
    return
  end
  local CurMaxNum = self.Pop_ItemCurStoreNum
  if CurMaxNum > self.ExchangeItemNum then
    CurMaxNum = CurMaxNum - 1
    local Percent = self.ExchangeItemNum / CurMaxNum
    self:SetWidgetLuaBindingValue("Slider_ExchangeCount_Value", Percent)
    self:SetWidgetLuaBindingValue("Slider_ExchangeCountShow_Value", Percent)
  end
end

function c_UMG_GeneralShopUI_Pop:BindEvent_Button_ReduceNum_OnClicked()
  if not self.WidgetBinding.Button_ReduceNum_bIsEnabled then
    return
  end
  local ExchangeItemNum = self.ExchangeItemNum
  local CurMaxNum = self.Pop_ItemCurStoreNum - 1
  if ExchangeItemNum > 0 then
    ExchangeItemNum = ExchangeItemNum - 2
    local Percent = ExchangeItemNum / CurMaxNum
    self:SetWidgetLuaBindingValue("Slider_ExchangeCount_Value", Percent)
    self:SetWidgetLuaBindingValue("Slider_ExchangeCountShow_Value", Percent)
  end
end

function c_UMG_GeneralShopUI_Pop:BindEvent_Btn_ToMaxNum_OnClicked()
  if not self.WidgetBinding.Btn_ToMaxNum_bIsEnabled then
    return
  end
  self:SetWidgetLuaBindingValue("Slider_ExchangeCount_Value", 1)
  self:SetWidgetLuaBindingValue("Slider_ExchangeCountShow_Value", 1)
end

function c_UMG_GeneralShopUI_Pop:BindEvent_UMG_Common_Popup_2_Button_Close_Close_Btn_OnClicked()
  if self.GeneralShopUISys then
    self.GeneralShopUISys:ClosePopPurchaseItem()
  end
end

function c_UMG_GeneralShopUI_Pop:BindEvent_UMG_Common_Button_Cancel_Button_OnClicked()
  if self.GeneralShopUISys then
    self.GeneralShopUISys:ClosePopPurchaseItem()
  end
end

function c_UMG_GeneralShopUI_Pop:BindEvent_UMG_Common_Button_Add_Button_OnClicked()
  if not self.GeneralShopUISys or self.CurItemId < 1 then
    return
  end
  local MyCoinNum = self.GeneralShopUISys:GetPlayerCoinNum(self.Pop_ItemCostType)
  if MyCoinNum >= self.ExchangeItemCost then
    local ItemId = self.CurItemId
    if self.ExchangeItemNum > 0 then
      local ItemIdAndCountData = {}
      local ItemIdAndCountTemp = {}
      ItemIdAndCountTemp.id = ItemId
      ItemIdAndCountTemp.num = self.ExchangeItemNum
      table.insert(ItemIdAndCountData, ItemIdAndCountTemp)
      self.GeneralShopUISys:ReqBuyItems(ItemIdAndCountData)
    end
  else
    self.GeneralShopUISys:ShowTipNoCoinForBuy(self.Pop_ItemCostType)
  end
end

function c_UMG_GeneralShopUI_Pop:OnClickXKey()
  self:BindEvent_Btn_ToMaxNum_OnClicked()
end

function c_UMG_GeneralShopUI_Pop:OnPressedRTKey()
  self.ExchangeCountAutoAdd = true
  self:EnableAutoChangeExchangeCount(0)
end

function c_UMG_GeneralShopUI_Pop:OnPressedLTKey()
  self.ExchangeCountAutoAdd = false
  self:EnableAutoChangeExchangeCount(0)
end

function c_UMG_GeneralShopUI_Pop:OnReleasedRTKey()
  self.ExchangeCountAutoAdd = nil
  self.AutoChangeExchangeCountInterval = nil
end

function c_UMG_GeneralShopUI_Pop:OnReleasedLTKey()
  self.ExchangeCountAutoAdd = nil
  self.AutoChangeExchangeCountInterval = nil
end

function c_UMG_GeneralShopUI_Pop:EnableAutoChangeExchangeCount(DTime)
  if self.ExchangeCountAutoAdd == nil then
    return
  end
  if nil ~= self.AutoChangeExchangeCountInterval then
    local NewTime = self.AutoChangeExchangeCountInterval + DTime
    if NewTime < 0.1 then
      self.AutoChangeExchangeCountInterval = NewTime
      return
    end
  end
  self.AutoChangeExchangeCountInterval = 0
  if self.ExchangeCountAutoAdd == true then
    self:BindEvent_Button_AddNum_OnClicked()
  elseif self.ExchangeCountAutoAdd == false then
    self:BindEvent_Button_ReduceNum_OnClicked()
  end
end

function c_UMG_GeneralShopUI_Pop:OnLoadIcon(Texture, ImgWidget)
  if not ImgWidget or not Texture then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture)
end

function c_UMG_GeneralShopUI_Pop:OnLoadCoinIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("CoinIcon_SetBrushFromTexture", Texture)
end

function c_UMG_GeneralShopUI_Pop:OnLoadLimitIcon(Texture)
  if not Texture then
    return
  end
  self:SetWidgetLuaBindingValue("ImgLimitTime_SetBrushFromTexture", Texture)
end

function c_UMG_GeneralShopUI_Pop:OnLoadMaterialIcon(Texture, ImgWidget, MaterialName)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_GeneralShopUI_Pop:OnLoadListIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

return c_UMG_GeneralShopUI_Pop

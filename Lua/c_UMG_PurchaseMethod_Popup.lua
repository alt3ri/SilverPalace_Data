local c_UMG_PurchaseMethod_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PurchaseMethod_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Pop_ItemTitleName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pop_BtnConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pop_BtnCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pop_ItemTypeText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pop_BuyCoinVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pop_LimitInfoBgSwit = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Pop_LimitTimeIconVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pop_LimitInfoVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pop_LimitInfoRichText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pop_ExchangeItemCost = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pop_ExchangeItemNumDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pop_ItemCountMaxNum = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pop_MaxBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pop_AddBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pop_ReduceBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pop_SliderState = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pop_Percent_Exchange = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pop_IconBoxVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pop_IconBtnPriceSwit = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Pop_IconPrice = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Pop_BuySDKVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pop_ConfirmBtnState = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.CurGoodId = 0
  self.Pop_ItemSingleCost = 0
  self.Pop_ItemCostType = nil
  self.Pop_ItemCurStoreNum = 0
  self.GoodGradeUITable = nil
  self.ExchangeItemCost = 0
  self.BindTab_DropItem = {}
  self.RichTextLimitInfoTab = {}
  self.LimitTimeType = nil
  self.SysStoreUI = self:GetSubModuleSystem("CommonSys")
  self.SysGiftPopupUI = self:GetSubModuleSystem("PopupGiftSys")
  self.SysGiftPopupUI.Delegate_RefreshPopItemInfo:Bind(self, self.RefreshPopItemInfo)
  self.BindItemList = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.RefreshItemList)
  self.BindItemListReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.ReleasedItemList)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_PurchaseMethod_Popup:OnUnInitialize()
  self.SysGiftPopupUI.Delegate_RefreshPopItemInfo:UnBind()
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindItemList)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BindItemListReleased)
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_PurchaseMethod_Popup:OnShow()
  self.SysGiftPopupUI:SetIsShowNow(true)
  self:SetWidgetLuaBindingLocalizedText("Pop_BtnCancel", 1010700006)
  self:SetWidgetLuaBindingLocalizedText("Pop_BtnConfirm", 1010700082)
  local InputSubModule = self:GetOtherSubModule("InputSystem")
  if InputSubModule then
    self.KeyHandleGamepadLT = InputSubModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.UISystem, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT, UE.ESPInputTriggerType.Pressed, self, self.OnClickLTKey)
    self.KeyHandleGamepadRT = InputSubModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.UISystem, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT, UE.ESPInputTriggerType.Pressed, self, self.OnClickRTKey)
    self.KeyHandleGamepadX = InputSubModule:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.UISystem, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_X, UE.ESPInputTriggerType.Pressed, self, self.OnClickXKey)
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_StoreUI_PopupBG.UMG_Common_Bg_Pop.Common_In)
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_StoreUI_PopupBG.UMG_Common_Popup_2.Common_In)
  if self.SysStoreUI then
    self.SysStoreUI:SetIsPopUpShow(true)
  end
  self.popup = self:GetOtherSubModule("Popup")
  if self.popup then
    self.popup:OnCreateCurrencyWidget(self.WidgetName)
    self.bindCurrencyCreateHandle = self.popup:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_PurchaseMethod_Popup:OnShow popup is nil")
  end
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.RefreshLimitTimeCycle = 0
end

function c_UMG_PurchaseMethod_Popup:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  local InputSubModule = self:GetOtherSubModule("InputSystem")
  if InputSubModule then
    if self.KeyHandleGamepadLT then
      InputSubModule:UnBindLogicKeyEvent(self.KeyHandleGamepadLT)
      self.KeyHandleGamepadLT = nil
    end
    if self.KeyHandleGamepadRT then
      InputSubModule:UnBindLogicKeyEvent(self.KeyHandleGamepadRT)
      self.KeyHandleGamepadRT = nil
    end
    if self.KeyHandleGamepadX then
      InputSubModule:UnBindLogicKeyEvent(self.KeyHandleGamepadX)
      self.KeyHandleGamepadX = nil
    end
  end
  for k, v in pairs(self.BindTab_DropItem) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindTab_DropItem = {}
  if self.SysStoreUI then
    self.SysStoreUI:SetIsPopUpShow(false)
  end
  if self.popup and self.bindCurrencyCreateHandle then
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.UMG_Common_CurrencyList = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
  self.RefreshLimitTimeCycle = nil
  self.CurGoodId = 0
end

function c_UMG_PurchaseMethod_Popup:OnCoreTick(DeltaTime)
  self:RefreshLimitTime(DeltaTime)
end

function c_UMG_PurchaseMethod_Popup:OnShowCurrencyWidget()
  self.UMG_Common_CurrencyList = self.popup:OnGetCurrencyWidgetByTag(self.WidgetName)
  self:InitCoin()
end

function c_UMG_PurchaseMethod_Popup:InitCoin()
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, self.UMG_Common_CurrencyList.WidgetBP, self.UMG_Common_CurrencyList.ControllerID)
  self.UMG_Common_CurrencyList.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local currencyTypeList = {}
  if self.Pop_ItemCostType then
    currencyTypeList[1] = self.Pop_ItemCostType
  end
  self.UMG_Common_CurrencyList:OnShowListCurrency(currencyTypeList)
end

function c_UMG_PurchaseMethod_Popup:UnInitCoin()
end

function c_UMG_PurchaseMethod_Popup:RefreshPopItemInfo(CurGoodId, GoodName)
  self.CurGoodId = CurGoodId
  self.LimitTimeType = nil
  if not self.SysStoreUI then
    return
  end
  local ItemInfo = self.SysStoreUI:GetCurItemInfoById(CurGoodId)
  if not ItemInfo then
    return
  end
  if not ItemInfo.ItemID then
    return
  end
  self.ItemID = ItemInfo.ItemID
  local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemInfo.ItemID)
  if not ItemUIInfo then
    return
  end
  local P_ItemTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemInfo.ItemID)
  if not P_ItemTableInfo then
    return
  end
  self.PlayerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_PurchaseMethod_Popup : PlayerDetailDataModule is nil")
    return
  end
  self.Pop_ItemSingleCost = tonumber(ItemInfo.CostNum)
  if ItemInfo.PayType == _SP.DataManager.DataEnumTypeConfig.PayType.Money then
    self:InitItemIconByMoneyInfo(ItemInfo, ItemUIInfo)
  elseif ItemInfo.PayType == _SP.DataManager.DataEnumTypeConfig.PayType.SDK then
    self:InitItemIconByChargeSDKInfo(ItemInfo, ItemUIInfo)
  else
    return
  end
  self:SetWidgetLuaBindingValue("Pop_IconBoxVisi", UE.ESlateVisibility.Collapsed)
  self.SliderNumData = nil
  self.RichTextLimitInfoTab = {
    "",
    "",
    "",
    "",
    "",
    "",
    ""
  }
  self:RefreshLimitInfo(ItemInfo)
  local ImgQualityPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.PopupBig_2K, P_ItemTableInfo.Rare)
  local IconPath = ItemUIInfo.Icon
  if IconPath and "" ~= IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, self.WidgetBP.UMG_StoreUI_PopupBG.UMG_ItemIcon_PopupBig02_2K, "Image_Icon")
  end
  self.IconLoader:LoadIcon(ImgQualityPath, self, self.OnLoadIcon, self.WidgetBP.UMG_StoreUI_PopupBG.UMG_ItemIcon_PopupBig02_2K, "Image_Quality")
  self:SetWidgetLuaBindingValue("Pop_ItemTitleName", GoodName)
  local ItemType = self:GetOtherSubModule("ItemTableReader"):GetItemTypeByID(self.ItemID)
  local ItemsLen = self:InitListInfo(ItemType, P_ItemTableInfo.Param)
  self.WidgetBP.UniFallView:BP_SetListItems(ItemsLen)
  self.ParentSubModule:SetMethodPopupOpen(true)
  return true
end

function c_UMG_PurchaseMethod_Popup:GetItemTypeDesc()
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_PurchaseMethod_Popup:GetItemTypeDesc GetOtherSubModule: PlayerDetailDataModule is nil")
    return
  end
  local P_ItemTableInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, self.ItemID)
  if not P_ItemTableInfo then
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_PurchaseMethod_Popup:GetItemTypeDesc    GetSubModuleSystem: ItemTableReader is nil")
    return
  end
  return ItemTableReader:GetItemTypeDesc(P_ItemTableInfo.ShowType)
end

function c_UMG_PurchaseMethod_Popup:InitListInfo(ItemType, DropIDParamTab)
  if not ItemType or not DropIDParamTab then
    return 0
  end
  if ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.FixedDropAuto then
    return 0
  end
  local FixedDropTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_FixedDropTable)
  if not FixedDropTable then
    return 0
  end
  self.DropIDTab = {}
  for _, Info in pairs(FixedDropTable) do
    for _, DropID in pairs(DropIDParamTab) do
      if Info.DropID == DropID then
        local Len = #self.DropIDTab + 1
        if Info.ItemID and Info.ItemCount then
          self.DropIDTab[Len] = {
            Info.ItemID,
            Info.ItemCount
          }
        end
      end
    end
  end
  return #self.DropIDTab
end

function c_UMG_PurchaseMethod_Popup:GetListInfoByIndex(TabIndex)
  return self.DropIDTab[TabIndex]
end

function c_UMG_PurchaseMethod_Popup:RefreshItemList(delegateID, itemIndex, ItemListChild)
  local itemIndexNum = itemIndex + 1
  local ListItemSingleInfo = self:GetListInfoByIndex(itemIndexNum)
  if not ListItemSingleInfo then
    return
  end
  local ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ListItemSingleInfo[1])
  if not ItemUIInfo then
    return
  end
  if 0 == itemIndex then
    ItemListChild.Text_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local TempText = _SP.MultiLanguageManager:GetLanguageTransData(1010700115)
    ItemListChild.Text_Tips:SetText(TempText)
  else
    ItemListChild.Text_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local args = {
    bShowMarkers = false,
    bShowItemNum = false,
    bShowSatiety = false
  }
  _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, ItemListChild.UMG_Common_ItemIcon_Mini_2K, ListItemSingleInfo[1], _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, args)
  local TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(ItemUIInfo.Name)
  ItemListChild.Text_PropsName:SetText(TempTextStr)
  TempTextStr = tostring(ListItemSingleInfo[2])
  if ListItemSingleInfo[2] > 1 then
    TempTextStr = "x" .. TempTextStr
  end
  ItemListChild.Text_PropsNumber:SetText(TempTextStr)
  if self.BindTab_DropItem[itemIndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_DropItem[itemIndexNum])
  end
  self.BindTab_DropItem[itemIndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ItemListChild.UMG_Common_ItemIcon_Mini_2K.Button_OnSele.OnClicked, self, self.OnClicked_DropItem, itemIndexNum)
end

function c_UMG_PurchaseMethod_Popup:ReleasedItemList(delegateID, itemIndex, ItemListChild)
  local itemIndexNum = itemIndex + 1
  if self.BindTab_DropItem[itemIndexNum] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindTab_DropItem[itemIndexNum])
    self.BindTab_DropItem[itemIndexNum] = nil
  end
end

function c_UMG_PurchaseMethod_Popup:OnClicked_DropItem(DelegateID, itemIndexNum)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_PurchaseMethod_Popup : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemIdIntTab = {}
  local DropIDTabLen = #self.DropIDTab
  if DropIDTabLen > 0 then
    for i = 1, DropIDTabLen do
      ItemIdIntTab[i] = self.DropIDTab[i][1]
    end
  end
  local args = {ItemListIds = ItemIdIntTab, CurClickIndex = itemIndexNum}
  self.PopupSystem:OnShowPropsTips(args, "StoreUI")
end

function c_UMG_PurchaseMethod_Popup:RefreshLimitInfo(ItemInfo)
  local MyCoinNum = _SP.NetWork:GetMoneyAmount(self.Pop_ItemCostType)
  self.Pop_ItemCurStoreNum = 0
  if ItemInfo.StoreNum < 1 then
    self:SetWidgetLuaBindingValue("Pop_LimitInfoBgSwit", 2)
    self:SetWidgetLuaBindingValue("Pop_LimitTimeIconVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Pop_LimitInfoVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Pop_LimitInfoRichText", 1010700023)
    self:SetConfirmBtnEnable(false)
  elseif MyCoinNum < self.Pop_ItemSingleCost and ItemInfo.PayType == _SP.DataManager.DataEnumTypeConfig.PayType.Money then
    self:SetWidgetLuaBindingValue("Pop_LimitInfoBgSwit", 1)
    self:SetWidgetLuaBindingValue("Pop_LimitTimeIconVisi", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Pop_LimitInfoVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Pop_LimitInfoRichText", 1010700046)
    self:SetConfirmBtnEnable(false)
    self:SetWidgetLuaBindingValue("Pop_ItemCountMaxNum", "1")
    _SP.Logger.Log(string.format("c_UMG_PurchaseMethod_Popup:RefreshLimitInfo  MoneyType:%d   MoneyCount:%d", self.Pop_ItemCostType, MyCoinNum))
  else
    self:SetWidgetLuaBindingValue("Pop_LimitInfoBgSwit", 0)
    local ExistTimeLimit, TextCountdown
    TextCountdown = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRefreshType(ItemInfo.LimitType)
    if not TextCountdown or "" == TextCountdown then
      ExistTimeLimit = false
    else
      ExistTimeLimit = true
    end
    if ExistTimeLimit then
      self.RichTextLimitInfoTab[1] = TextCountdown
      self:SetWidgetLuaBindingValue("Pop_LimitTimeIconVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self:SetWidgetLuaBindingValue("Pop_LimitTimeIconVisi", UE.ESlateVisibility.Collapsed)
    end
    if ItemInfo.PayType == _SP.DataManager.DataEnumTypeConfig.PayType.Money then
      local ItemCount = MyCoinNum / self.Pop_ItemSingleCost
      if ItemCount < ItemInfo.StoreNum then
        self.Pop_ItemCurStoreNum = math.floor(ItemCount)
      else
        self.Pop_ItemCurStoreNum = ItemInfo.StoreNum
      end
    end
    if ItemInfo.LimitNum and ItemInfo.LimitNum > 0 then
      if ExistTimeLimit then
        self.RichTextLimitInfoTab[2] = " | "
      end
      self.RichTextLimitInfoTab[3] = _SP.MultiLanguageManager:GetLanguageTransData(1010700018)
      self.RichTextLimitInfoTab[4] = ":"
      self.RichTextLimitInfoTab[5] = tostring(ItemInfo.StoreNum)
      self.RichTextLimitInfoTab[6] = "/"
      self.RichTextLimitInfoTab[7] = tostring(ItemInfo.LimitNum)
      local RichTextLimitInfo = table.concat(self.RichTextLimitInfoTab)
      self:SetWidgetLuaBindingValue("Pop_LimitInfoRichText", RichTextLimitInfo)
    else
      self:SetWidgetLuaBindingValue("Pop_LimitInfoRichText", self.RichTextLimitInfoTab[1])
    end
    if not ExistTimeLimit and (not ItemInfo.LimitNum or ItemInfo.LimitNum < 1) then
      self:SetWidgetLuaBindingValue("Pop_LimitInfoVisi", UE.ESlateVisibility.Collapsed)
    else
      self:SetWidgetLuaBindingValue("Pop_LimitInfoVisi", UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self:SetConfirmBtnEnable(true)
    self.RefreshLimitTimeCycle = 0
  end
end

function c_UMG_PurchaseMethod_Popup:InitItemIconByMoneyInfo(ItemInfo, ItemUIInfo)
  self:SetWidgetLuaBindingValue("Pop_BuySDKVisi", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Pop_BuyCoinVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  local ShowTypeTransId = self:GetItemTypeDesc()
  if ShowTypeTransId and "" ~= ShowTypeTransId then
    self:SetWidgetLuaBindingLocalizedText("Pop_ItemTypeText", ShowTypeTransId)
  end
  self.Pop_ItemCostType = ItemInfo.MoneyType
  if not self.Pop_ItemCostType then
    _SP.Logger.LogWarn(string.format("s_CSM_CommonShopUI_2K:InitShopInfo  Get MoneyType Failed"))
    return false
  end
  local MoneyTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MoneyTable)
  if not MoneyTable then
    _SP.Logger.LogCfgError("C_MoneyTable", nil, nil, "s_CSM_CommonShopUI_2K:InitShopInfo  Get C_MoneyTable Failed")
    return false
  end
  local Cost_TypePath = MoneyTable[self.Pop_ItemCostType].IconPath
  if "" ~= Cost_TypePath then
    self.IconLoader:LoadIcon(Cost_TypePath, self, self.OnLoadIcon, self.WidgetBP, "CoinIcon")
  end
  if not ItemInfo.StoreNum then
    return false
  end
  local Pop_ItemCurStoreNum = ItemUIInfo.LimitNum
  if Pop_ItemCurStoreNum < 1 then
    self:SetWidgetLuaBindingValue("Pop_ItemCountMaxNum", "1")
  else
    local Pop_ItemCountMaxNumStr = tostring(Pop_ItemCurStoreNum)
    self:SetWidgetLuaBindingValue("Pop_ItemCountMaxNum", Pop_ItemCountMaxNumStr)
  end
  local InitSliderPercent = 0
  if Pop_ItemCurStoreNum <= 1 then
    InitSliderPercent = 1
  else
    InitSliderPercent = 0
  end
  self:SetWidgetLuaBindingValue("Pop_SliderState", true)
  self.WidgetBP.UMG_Popup_ExchangeQuantity.Slider_ExchangeCount:SetValue(InitSliderPercent)
  self:Slider_ExchangeCount_OnValueChanged(InitSliderPercent)
  return true
end

function c_UMG_PurchaseMethod_Popup:InitItemIconByChargeSDKInfo(ItemInfo, ItemUIInfo)
  self:SetWidgetLuaBindingValue("Pop_BuySDKVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Pop_BuyCoinVisi", UE.ESlateVisibility.Collapsed)
  local CoinsNumStr = "\239\191\165" .. ItemInfo.CostNum
  self:SetWidgetLuaBindingValue("Pop_IconPrice", CoinsNumStr)
  self.Pop_ItemCostType = _SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond
  local ShowTypeTransId = self:GetItemTypeDesc()
  if ShowTypeTransId and "" ~= ShowTypeTransId then
    self:SetWidgetLuaBindingLocalizedText("Pop_ItemTypeText", ShowTypeTransId)
  end
end

function c_UMG_PurchaseMethod_Popup:RefreshLimitTime(DeltaTime)
  if not self.LimitTimeType then
    return
  end
  if not self.RefreshLimitTimeCycle then
    return
  end
  if self.RefreshLimitTimeCycle < 5 then
    self.RefreshLimitTimeCycle = self.RefreshLimitTimeCycle + DeltaTime
    return
  end
  self.RefreshLimitTimeCycle = 0
  local ExistTimeLimit, TextCountdown
  TextCountdown = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRefreshType(self.LimitTimeType)
  if not TextCountdown or "" == TextCountdown then
    ExistTimeLimit = false
  else
    ExistTimeLimit = true
  end
  if ExistTimeLimit then
    self.RichTextLimitInfoTab[1] = TextCountdown
    local RichTextLimitInfo = table.concat(self.RichTextLimitInfoTab)
    self:SetWidgetLuaBindingValue("Pop_LimitInfoRichText", RichTextLimitInfo)
  end
end

function c_UMG_PurchaseMethod_Popup:OnClosePlayAnimation()
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_StoreUI_PopupBG.UMG_Common_Bg_Pop.Common_Out)
  self.WidgetBP:PlayAnimation(self.WidgetBP.UMG_StoreUI_PopupBG.UMG_Common_Popup_2.Common_Out)
end

function c_UMG_PurchaseMethod_Popup:SetConfirmBtnEnable(isEnableBtn)
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor.A = 1
  if isEnableBtn then
    SlateColor.SpecifiedColor.R = 0.005182
    SlateColor.SpecifiedColor.G = 0.004777
    SlateColor.SpecifiedColor.B = 0.004777
    self.WidgetBP.UMG_StoreUI_PopupBG.UMG_Common_Button_Add.ButtonText:SetDefaultColorAndOpacity(SlateColor)
  else
    SlateColor.SpecifiedColor.R = 1
    SlateColor.SpecifiedColor.G = 1
    SlateColor.SpecifiedColor.B = 1
    self.WidgetBP.UMG_StoreUI_PopupBG.UMG_Common_Button_Add.ButtonText:SetDefaultColorAndOpacity(SlateColor)
  end
  self:SetWidgetLuaBindingValue("Pop_ConfirmBtnState", isEnableBtn)
end

function c_UMG_PurchaseMethod_Popup:Close_Btn_OnButtonClicked()
  local SysPopupUI = self:GetSubModuleSystem("PopupGiftSys")
  if SysPopupUI then
    self:OnClosePlayAnimation()
    SysPopupUI:ClosePopup()
  end
end

function c_UMG_PurchaseMethod_Popup:Confirm_Btn_OnButtonClicked()
  local SysPopupUI = self:GetSubModuleSystem("PopupGiftSys")
  if SysPopupUI then
    local GoodsTab = {}
    GoodsTab.ID = self.CurGoodId
    GoodsTab.Num = 1
    self:OnClosePlayAnimation()
    SysPopupUI:ClosePopup()
    self.SysStoreUI:ShowPopupTipsPurchaseConfirmation(self.ViewModel.Pop_IconPrice, self.ViewModel.Pop_ItemTitleName, GoodsTab)
  end
end

function c_UMG_PurchaseMethod_Popup:Cancel_Btn_OnButtonClicked()
  local SysPopupUI = self:GetSubModuleSystem("PopupGiftSys")
  if SysPopupUI then
    self:OnClosePlayAnimation()
    SysPopupUI:ClosePopup()
  end
end

function c_UMG_PurchaseMethod_Popup:Btn_ToMaxNum_OnButtonClicked()
end

function c_UMG_PurchaseMethod_Popup:Button_AddNum_OnButtonClicked()
end

function c_UMG_PurchaseMethod_Popup:Button_ReduceNum_OnButtonClicked()
end

function c_UMG_PurchaseMethod_Popup:Slider_ExchangeCount_OnValueChanged(fValue)
end

function c_UMG_PurchaseMethod_Popup:OnLoadIcon(Texture, ImgWidget, ImgWidgetIconName)
  if ImgWidget then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(Texture)
  end
  if "Image_Quality" == ImgWidgetIconName then
    self:SetWidgetLuaBindingValue("Pop_IconBoxVisi", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return c_UMG_PurchaseMethod_Popup

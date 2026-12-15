local c_UMG_PurchasePopup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PurchasePopup_Base:OnInitialize_Base()
  self.CurPurchaseCount = -1
  self.PurchaseCostNum = -1
  self.ActivePurchase = true
  self.CurQuantityMaxCount = nil
  self.GoodsRefreshBindId = nil
  self.bindCurrencyCreateHandle = nil
  self.GoodsClickPopupCommonSys = self:GetSubModuleSystem("GoodsClickPopup_Common")
  if self.WidgetBP.PurchasePopup_ExchangeCount.Text_Color then
    self.PriceTextColorList = self.WidgetBP.PurchasePopup_ExchangeCount.Text_Color:ToTable()
  end
end

function c_UMG_PurchasePopup_Base:OnUnInitialize_Base()
end

function c_UMG_PurchasePopup_Base:OnShow_Base(bSilentQuantityInit)
  local FramePopup = self.WidgetBP and self.WidgetBP.UMG_Common_Frame_Popup
  if nil ~= FramePopup then
    FramePopup.Btn_Close:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:BindFramePopupInAnim()
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  local WholeInfo = self.GoodsClickPopupCommonSys:GetWholeGoodsInfo()
  if nil == WholeInfo then
    _SP.Logger.LogWarn("c_asePopup_Base:OnShow_Base WholeInfo is nil")
    return
  end
  local ItemData = WholeInfo.ItemInfo
  if ItemData and nil ~= ItemData.Rare then
    local RareIconPath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.PopupBig_2K, tonumber(ItemData.Rare))
    if RareIconPath then
      self.IconLoader:LoadIcon(RareIconPath, self, self.OnLoadIcon, self.WidgetBP.ItemPopup_Icon.Img_Quality)
    else
      _SP.Logger.LogWarn("c_asePopup_Base:OnShow_Base Item RareIconPath is nil, Rare=%s", tostring(ItemData.Rare))
    end
  end
  local ConfirmTextID = tonumber(WholeInfo.ConfirmTextID) or 1010000034
  local CancelTextID = tonumber(WholeInfo.CancelTextID) or 1010000033
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text", ConfirmTextID)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text", CancelTextID)
  self:RefreshConfirmButtonState_Base()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1, 0, false)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:UpdateConsoleKeyVisibility()
  if ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.HomeFurniture then
    local DecorationItemID = ItemData.Param and ItemData.Param[1]
    local P_HomeDecorationItemDataRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HomeDecorationItemTable, DecorationItemID)
    if P_HomeDecorationItemDataRow then
      self:SetCornerTag(self.WidgetBP.ItemPopup_Icon, P_HomeDecorationItemDataRow.SizeType)
    end
  end
  self:UpdatePurchaseLimitTips()
  self.QuantityController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Common_ChangeQuantity)
  if not self.QuantityController then
    _SP.Logger.LogError("c_asePopup_Base:OnShow_Base QuantityController is nil")
  else
    self:BindSliderEvents()
  end
  if WholeInfo.CurrencyType == _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency then
    self:InitItemIconByChargeSDKInfo(WholeInfo.Price)
  else
    self:InitItemIconByMoneyInfo(WholeInfo.CurrencyItemID, WholeInfo.Price, bSilentQuantityInit)
    self:SetWidgetLuaBindingValue("VerticalBox_Slider_Visibility", WholeInfo.HideQuantitySlider == true and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:RefreshDiscountState_Base()
end

function c_UMG_PurchasePopup_Base:OnHidden_Base()
  self:UnBindSliderEvents()
  self.CurQuantityMaxCount = nil
  self:UnbindFramePopupInAnim()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.popup and self.bindCurrencyCreateHandle then
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.UMG_Common_CurrencyList = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
  if self.GoodsRefreshBindId then
    self.GoodsClickPopupCommonSys:UnRegisterDelegate_GoodsRefreshByIntervalTime(self.GoodsRefreshBindId)
    self.GoodsRefreshBindId = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_PurchasePopup_Base:RegisterTick_Base()
  self.GoodsRefreshBindId = self.GoodsClickPopupCommonSys:RegisterDelegate_GoodsRefreshByIntervalTime(self, self.OnGoodsRefreshByIntervalTime)
end

function c_UMG_PurchasePopup_Base:RefreshConfirmButtonState_Base()
  local StateEnum = self.GoodsClickPopupCommonSys.ConfirmBtnDisableState
  local DisableState = self.GoodsClickPopupCommonSys:GetConfirmBtnDisableState()
  local bDisable = DisableState ~= StateEnum.Normal
  local bDisableNotHit = DisableState == StateEnum.GrayNoHit
  local Btn_1 = self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1
  Btn_1:WBPSetDisableNotHit(bDisableNotHit)
  Btn_1:WBPSetDisable(bDisable)
  self.WidgetBinding.UMG_Popup_Bottom_Button_Btn_1_bDisable = bDisable
  self.bConfirmBtnDisableNotHit = bDisableNotHit
  self.WidgetBP.UMG_Popup_Bottom_Button.Btn_1.Btn_ClickArea:SetVisibility(bDisableNotHit and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
end

function c_UMG_PurchasePopup_Base:RefreshDiscountState_Base()
  local WholeInfo = self.GoodsClickPopupCommonSys:GetWholeGoodsInfo()
  if not WholeInfo then
    return
  end
  local DiscountCount = WholeInfo.Tag_Discount and tonumber(WholeInfo.Tag_Discount) or nil
  if nil ~= DiscountCount and DiscountCount > 0 then
    DiscountCount = -DiscountCount
  end
  local bShowDiscountTag = nil ~= DiscountCount and DiscountCount < 0
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_CornerTag_Discount_Visibility", bShowDiscountTag and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
  if bShowDiscountTag then
    self:SetWidgetLuaBindingValue("ItemPopup_Icon_CornerTag_Discount_Text_Discount_Text", tostring(DiscountCount))
    local DiscountTagPercent = self.WidgetBP and self.WidgetBP.ItemPopup_Icon and self.WidgetBP.ItemPopup_Icon.CornerTag_Discount and self.WidgetBP.ItemPopup_Icon.CornerTag_Discount.Text_Percen
    if DiscountTagPercent then
      DiscountTagPercent:SetText("%")
    end
  end
  local EffectivePrice = self.GoodsClickPopupCommonSys:SyncEffectivePrice()
  if WholeInfo.CurrencyType == _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency then
    self:SetWidgetLuaBindingValue("Price_Text_Num_Text", tostring(EffectivePrice or 0))
    return
  end
  self.PurchaseCostNum = tonumber(EffectivePrice) or self.PurchaseCostNum
  if self.QuantityController and (self.CurPurchaseCount or 0) > 0 then
    self:UpdatePurchaseNum()
  end
end

function c_UMG_PurchasePopup_Base:BindFramePopupInAnim()
  local FramePopup = self.WidgetBP and self.WidgetBP.UMG_Common_Frame_Popup
  FramePopup:UnbindAllFromAnimationFinished(FramePopup.Common_In)
  FramePopup:BindToAnimationFinished(FramePopup.Common_In, function()
    FramePopup.Btn_Close:SetVisibility(UE.ESlateVisibility.Visible)
  end)
end

function c_UMG_PurchasePopup_Base:UnbindFramePopupInAnim()
  local FramePopup = self.WidgetBP and self.WidgetBP.UMG_Common_Frame_Popup
  if FramePopup and FramePopup.Common_In then
    FramePopup:UnbindAllFromAnimationFinished(FramePopup.Common_In)
  end
end

function c_UMG_PurchasePopup_Base:InitGoodsCommonUI()
  self:InitGoodsIcon(self.GoodsClickPopupCommonSys:GetGoodsIcon())
  self:InitGoodsTitle(self.GoodsClickPopupCommonSys:GetGoodsName())
  self:InitGoodsTypeTitle(self.GoodsClickPopupCommonSys:GetItemShowType())
end

function c_UMG_PurchasePopup_Base:InitGoodsTitle(ItemName)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010700178)
  local GoodName = ""
  if type(ItemName) == "number" then
    GoodName = _SP.MultiLanguageManager:GetLanguageTransData(ItemName)
  elseif type(ItemName) == "string" then
    GoodName = ItemName
  end
  self:SetWidgetLuaBindingValue("ItemPopup_Title_Text_Title_Text", GoodName)
end

function c_UMG_PurchasePopup_Base:InitGoodsTypeTitle(ItemType)
  local ItemTableReader = self.GoodsClickPopupCommonSys:GetItemTableReader()
  if not ItemTableReader then
    _SP.Logger.LogWarn("c_asePopup_Base:InitGoodsTypeTitle ItemTableReader is nil")
    return nil
  end
  local ShowTypeTransId = ItemTableReader:GetItemTypeDesc(ItemType)
  if ShowTypeTransId and "" ~= ShowTypeTransId then
    self:SetWidgetLuaBindingLocalizedText("ItemPopup_Title_Text_Desc_Text", ShowTypeTransId)
  end
end

function c_UMG_PurchasePopup_Base:InitGoodsIcon(Icon)
  self.WidgetBP.ItemPopup_Icon.SW_Icon:SetActiveWidgetIndex(0)
  self:SetWidgetLuaBindingValue("ItemPopup_Icon_Icon_Prop_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.IconLoader:LoadIcon(Icon, self, self.OnLoadTexture, self.WidgetBP.ItemPopup_Icon.Icon_Prop)
end

function c_UMG_PurchasePopup_Base:InitItemDesc()
  local Desc, DescParams = self.GoodsClickPopupCommonSys:GetGoodsDesc()
  if Desc then
    local TextDesc = _SP.MultiLanguageManager:GetLanguageTransData(Desc)
    if type(DescParams) == "table" and #DescParams > 0 then
      TextDesc = _SP.LocalizeUtil.FormatText(TextDesc, table.unpack(DescParams))
    end
    self:SetWidgetLuaBindingValue("ItemInfo_Text_Description_Text", TextDesc)
  end
  local BackgroundDesc = self.GoodsClickPopupCommonSys:GetGoodsBackgroundDesc()
  if nil ~= BackgroundDesc and "" ~= BackgroundDesc then
    local TextBgDesc = _SP.MultiLanguageManager:GetLanguageTransData(BackgroundDesc)
    self:SetWidgetLuaBindingValue("ItemDesc_Text_PropDescription_Text", TextBgDesc)
  else
    self:SetWidgetLuaBindingValue("ItemDesc_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_PurchasePopup_Base:UpdatePurchaseLimitTips()
  local Reason = self.GoodsClickPopupCommonSys:GetPurchaseBlockReason()
  if nil ~= Reason then
    local TextID = self.GoodsClickPopupCommonSys:GetBlockReasonTextID(Reason)
    local State = self.GoodsClickPopupCommonSys:GetBlockReasonState(Reason)
    self:SetWidgetLuaBindingValue("Common_Function_Tip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Common_Function_Tip_State", State or 2)
    local TempTextStr = _SP.MultiLanguageManager:GetLanguageTransData(TextID)
    self:SetWidgetLuaBindingValue("Common_Function_Tip_Text_Limit_Text", TempTextStr)
    return
  end
  self:SetWidgetLuaBindingValue("Common_Function_Tip_State", self.GoodsClickPopupCommonSys:GetBlockReasonState(nil))
  local tips = self.GoodsClickPopupCommonSys:RefreshFunctionTips()
  if "" ~= tips then
    self:SetWidgetLuaBindingValue("Common_Function_Tip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Common_Function_Tip_Text_Limit_Text", tips)
  else
    self:SetWidgetLuaBindingValue("Common_Function_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_PurchasePopup_Base:UpdateCurrencyWidget(MoneyParam)
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Frame_Popup.UMG_Common_TopInfo_Group)
  if nil == CurrencyController then
    _SP.Logger.LogError("c_asePopup_Base:UpdateCurrencyWidget \230\142\167\228\187\182\229\173\152\229\156\168\228\189\134\230\151\160\229\138\168\230\128\129\230\142\167\229\136\182\229\153\168(\232\181\132\228\186\167\233\157\158\229\133\172\229\133\177 UMG_Common_TopInfo_Group_C?) ItemID=%s", tostring(MoneyParam))
    return
  end
  CurrencyController:SetFeatureKey(nil)
  local bShowAddButton = self.GoodsClickPopupCommonSys:IsCurrencyReplenishable(MoneyParam)
  local CurrencyInfo = {ItemID = MoneyParam, bShowAddButton = bShowAddButton}
  if bShowAddButton then
    CurrencyInfo.LuaObject = self
    CurrencyInfo.ButtonCallback = self.OnClickAddCurrency
  end
  local CurrencyInfoList = {CurrencyInfo}
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_PurchasePopup_Base:OnClickAddCurrency()
  local WholeInfo = self.GoodsClickPopupCommonSys:GetWholeGoodsInfo()
  local MoneyParam = WholeInfo and WholeInfo.CurrencyItemID
  self.GoodsClickPopupCommonSys:CloseGoodsClickPopup()
  self.GoodsClickPopupCommonSys:RouteCurrencyReplenish(MoneyParam)
end

function c_UMG_PurchasePopup_Base:InitItemIconByMoneyInfo(MoneyParam, CostNum, bSilentQuantityInit)
  self:SetWidgetLuaBindingValue("Price_Visibility", UE.ESlateVisibility.Collapsed)
  local MoneyData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, MoneyParam)
  if nil == MoneyData then
    _SP.Logger.LogWarning("c_asePopup_Base:InitItemIconByMoneyInfo MoneyData is nil")
    return false
  end
  self:UpdateCurrencyWidget(MoneyParam)
  local Cost_TypePath = MoneyData.Icon
  if "" ~= Cost_TypePath then
    self.IconLoader:LoadIcon(Cost_TypePath, self, self.OnLoadIcon, self.WidgetBP.PurchasePopup_ExchangeCount.Icon_Currency)
    self.WidgetBP.PurchasePopup_ExchangeCount.Icon_Currency:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.PurchasePopup_ExchangeCount.Icon_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:InitQuantityController(self:CalcQuantityMaxCount(), CostNum, nil, bSilentQuantityInit)
  return true
end

function c_UMG_PurchasePopup_Base:InitItemIconByChargeSDKInfo(Price)
  self:SetWidgetLuaBindingValue("VerticalBox_Slider_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility", UE.ESlateVisibility.Collapsed)
  if type(Price) == "string" and "" ~= Price then
    self:SetWidgetLuaBindingValue("Price_Text_Num_Text", Price)
    return
  end
  local PriceNum = Price or 0
  self:SetWidgetLuaBindingValue("Price_Text_Num_Text", tostring(PriceNum))
end

function c_UMG_PurchasePopup_Base:CalcQuantityMaxCount()
  local Reason = self.GoodsClickPopupCommonSys:GetPurchaseBlockReason()
  if nil ~= Reason and Reason ~= self.GoodsClickPopupCommonSys.PurchaseBlockReason.InsufficientCurrency then
    return 1
  end
  return math.max(1, self.GoodsClickPopupCommonSys:GetMaxPurchaseCount())
end

function c_UMG_PurchasePopup_Base:InitQuantityController(maxPurchaseNum, CostNum, CurCount, bSilentQuantityInit)
  self.PurchaseCostNum = CostNum or 0
  maxPurchaseNum = math.max(1, maxPurchaseNum or 1)
  self.CurQuantityMaxCount = maxPurchaseNum
  if not self.QuantityController then
    return
  end
  local Params = {
    CurCount = math.max(1, math.min(CurCount or 1, maxPurchaseNum)),
    MaxCount = maxPurchaseNum,
    MinCount = 1
  }
  self.QuantityController:SetParams(Params, bSilentQuantityInit)
end

function c_UMG_PurchasePopup_Base:RefreshQuantityController_Base()
  local WholeInfo = self.GoodsClickPopupCommonSys:GetWholeGoodsInfo()
  if not WholeInfo then
    return
  end
  if self.PurchaseCostNum < 0 then
    return
  end
  if WholeInfo.CurrencyType == _SP.DataManager.DataEnumTypeConfig.StoreCurrencyType.FiatCurrency then
    return
  end
  local MaxCount = self:CalcQuantityMaxCount()
  if MaxCount == self.CurQuantityMaxCount then
    return
  end
  local CurCount = self.CurPurchaseCount > 0 and self.CurPurchaseCount or 1
  self:InitQuantityController(MaxCount, self.PurchaseCostNum, CurCount)
end

function c_UMG_PurchasePopup_Base:OnQuantityChanged(Value)
  self.CurPurchaseCount = math.floor(Value + 0.5)
  self:UpdatePurchaseNum()
end

function c_UMG_PurchasePopup_Base:UpdatePurchaseNum()
  self:SetWidgetLuaBindingLocalizedText("PurchasePopup_ExchangeCount_Text_Num_Text", 1010700232, nil, "<_H_Title30>" .. self.CurPurchaseCount .. "</>")
  local CostNum = self.PurchaseCostNum * self.CurPurchaseCount
  self:SetWidgetLuaBindingValue("PurchasePopup_ExchangeCount_Text_Price_Text", CostNum)
  local bInsufficient = self.GoodsClickPopupCommonSys:GetPurchaseBlockReason() == self.GoodsClickPopupCommonSys.PurchaseBlockReason.InsufficientCurrency
  self:UpdatePriceTextColor(bInsufficient)
  self.GoodsClickPopupCommonSys:SetCurPurchase(self.CurPurchaseCount, CostNum)
end

function c_UMG_PurchasePopup_Base:UpdatePriceTextColor(bInsufficient)
  if not self.PriceTextColorList or not self.WidgetBP.PurchasePopup_ExchangeCount.Text_Price then
    return
  end
  local Color = bInsufficient and self.PriceTextColorList[2] or self.PriceTextColorList[1]
  if Color then
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = Color
    self.WidgetBP.PurchasePopup_ExchangeCount.Text_Price:SetColorAndOpacity(SlateColor)
  end
end

function c_UMG_PurchasePopup_Base:BindSliderEvents()
  if self.QuantityController then
    self.QuantityController:BindChangeValueEvent(self, self.OnQuantityChanged)
  end
end

function c_UMG_PurchasePopup_Base:UnBindSliderEvents()
  if self.QuantityController then
    self.QuantityController:UnBindChangeValueEvent()
  end
end

function c_UMG_PurchasePopup_Base:OnGoodsRefreshByIntervalTime()
  self:RefreshDiscountState_Base()
  self:RefreshQuantityController_Base()
  self:RefreshConfirmButtonState_Base()
  self:UpdateConsoleKeyVisibility()
  self:UpdatePurchaseLimitTips()
  self:UpdatePriceTextColor(self.GoodsClickPopupCommonSys:GetPurchaseBlockReason() == self.GoodsClickPopupCommonSys.PurchaseBlockReason.InsufficientCurrency)
end

function c_UMG_PurchasePopup_Base:OnInputDeviceChanged(InputDevice)
  self.bIsGamepadDevice = 2 == InputDevice
  self:UpdateConsoleKeyVisibility()
end

function c_UMG_PurchasePopup_Base:UpdateConsoleKeyVisibility()
  local BottomButton = self.WidgetBP.UMG_Popup_Bottom_Button
  if not (BottomButton and BottomButton.Btn_1) or not BottomButton.Btn_2 then
    return
  end
  local StateEnum = self.GoodsClickPopupCommonSys.ConfirmBtnDisableState
  local DisableState = self.GoodsClickPopupCommonSys:GetConfirmBtnDisableState()
  local HasKeyConsole = DisableState ~= StateEnum.GrayNoHit and self.bIsGamepadDevice
  BottomButton.Btn_1.Key_Console:SetVisibility(HasKeyConsole and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_PurchasePopup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.GoodsClickPopupCommonSys:OnCloseBtnClick()
end

function c_UMG_PurchasePopup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  if not self.WidgetBinding.UMG_Popup_Bottom_Button_Btn_2_bDisable then
    self.GoodsClickPopupCommonSys:OnCancelBtnClick()
  end
end

function c_UMG_PurchasePopup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  self.GoodsClickPopupCommonSys:OnConfirmBtnClick()
end

function c_UMG_PurchasePopup_Base:BindEvent_Btn_View_ButtonClickedEvent()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_asePopup_Base:BindEvent_Btn_View Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = {
      [1] = tonumber(self.GoodsClickPopupCommonSys:GetGoodsItemID())
    },
    CurClickIndex = 1
  }
  self.PopupSystem:OnShowPropsTips(args, "GoodsClickPopupUI")
end

function c_UMG_PurchasePopup_Base:OnLoadIcon(Texture, IconWidget, bMatchSize)
  if nil == Texture or nil == IconWidget then
    return
  end
  IconWidget:SetBrushFromTexture(Texture, bMatchSize or false)
end

function c_UMG_PurchasePopup_Base:OnLoadTexture(Texture, IconWidget)
  if nil == Texture or nil == IconWidget then
    return
  end
  if IconWidget and IconWidget.GetDynamicMaterial then
    local HoverMaterial = IconWidget:GetDynamicMaterial()
    if HoverMaterial then
      HoverMaterial:SetTextureParameterValue("BaseColorTexture", Texture)
    end
  end
end

function c_UMG_PurchasePopup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  self.GoodsClickPopupCommonSys:OnCloseBtnClick()
end

function c_UMG_PurchasePopup_Base:SetCornerTag(ItemListChild, SizeType)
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

return c_UMG_PurchasePopup_Base

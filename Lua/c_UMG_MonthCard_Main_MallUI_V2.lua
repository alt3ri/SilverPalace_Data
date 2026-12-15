local c_UMG_MonthCard_Main_MallUI_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MonthCard_Main_MallUI_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Store_TitleName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_RuleDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_ReceiveDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_RemainingDays = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_RemainingDaysUnit = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_TotalGainsDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_LabelSwitIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SPTextBlock_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Claim_Tips_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ReceiveDesc_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RemainDays_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.MonthCardModule = self:GetOtherSubModule("StoreModule")
  self.MonthCardBuyUI = self:GetSubModuleSystem("MonthCardBuyUISys")
  if not self.MonthCardModule then
    _SP.Logger.LogWarn("c_UMG_MonthCard_Main_MallUI_V2:OnInitialize MonthCardModule is nil")
    return
  end
  self.CardID = 0
  self.SubStoreId = 0
  self.MonthCardInfo = self.MonthCardModule:GetMonthCardInfo()
  self:InitTransText()
  _SP.Logger.LogFormat("c_UMG_MonthCard_Main_MallUI_V2:OnInitialize OnInitialize")
end

function c_UMG_MonthCard_Main_MallUI_V2:OnUnInitialize()
  _SP.Logger.LogFormat("c_UMG_MonthCard_Main_MallUI_V2:OnUnInitialize")
  self:UnRegisterDelegateEvents()
end

function c_UMG_MonthCard_Main_MallUI_V2:OnShow()
  _SP.Logger.LogFormat("c_UMG_MonthCard_Main_MallUI_V2:OnShow")
  self:RegisterDelegateEvents()
  self:RefreshUI()
end

function c_UMG_MonthCard_Main_MallUI_V2:OnHidden()
  _SP.Logger.LogFormat("c_UMG_MonthCard_Main_MallUI_V2:OnHidden")
  self:UnRegisterDelegateEvents()
end

function c_UMG_MonthCard_Main_MallUI_V2:OnMonthCardInfoChanged()
  if not self.bIsShow then
    return
  end
  if self.MonthCardModule then
    self.MonthCardInfo = self.MonthCardModule:GetMonthCardInfo()
  end
  self:RefreshUI()
end

function c_UMG_MonthCard_Main_MallUI_V2:OnMonthCardDisplayInfoChanged()
  if not self.bIsShow then
    return
  end
  if self.MonthCardModule then
    self.MonthCardInfo = self.MonthCardModule:GetMonthCardInfo()
  end
  self:RefreshUI()
end

function c_UMG_MonthCard_Main_MallUI_V2:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("Store_TotalGainsDesc", 1010700105)
  self:SetWidgetLuaBindingLocalizedText("Text_ReceiveDesc_1_Text", 1010700104)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Buy_WBPText", 1010700106)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Buy_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Store_TitleName", 1010700218)
end

function c_UMG_MonthCard_Main_MallUI_V2:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  if self.MonthCardModule and not self.MonthCardInfoHandle then
    self.MonthCardInfoHandle = self.MonthCardModule:RegisterOnGetMonthCardInfo(self, self.OnMonthCardInfoChanged)
  end
  if self.MonthCardBuyUI and not self.OnMonthCardDisplayInfoChangedBindID then
    self.OnMonthCardDisplayInfoChangedBindID = self.MonthCardBuyUI:RegisterOnMonthCardDisplayInfoChanged(self, self.OnMonthCardDisplayInfoChanged)
  end
end

function c_UMG_MonthCard_Main_MallUI_V2:UnRegisterDelegateEvents()
  _SP.Logger.LogFormat("c_UMG_MonthCard_Main_MallUI_V2:UnRegisterDelegateEvents")
  if self.MonthCardModule and self.MonthCardInfoHandle then
    self.MonthCardModule:UnRegisterOnMonthCardInfo(self.MonthCardInfoHandle)
    self.MonthCardInfoHandle = nil
  end
  if self.MonthCardBuyUI and self.OnMonthCardDisplayInfoChangedBindID then
    self.MonthCardBuyUI:UnRegisterOnMonthCardDisplayInfoChanged(self.OnMonthCardDisplayInfoChangedBindID)
    self.OnMonthCardDisplayInfoChangedBindID = nil
  end
end

function c_UMG_MonthCard_Main_MallUI_V2:RefreshUI()
  local bIsValidWidgetBP = self.WidgetBP and self.WidgetBP:IsValid() == true
  if not bIsValidWidgetBP then
    _SP.Logger.LogWarn("c_UMG_MonthCard_Main_MallUI_V2:RefreshUI WidgetBP\230\151\160\230\149\136\239\188\140\229\143\175\232\131\189\229\183\178\233\135\138\230\148\190")
    return
  end
  self:RefreshMonthCardInfo()
  self:UpdateRemainingDays()
  self:RefreshBuyBtnState()
end

function c_UMG_MonthCard_Main_MallUI_V2:RefreshMonthCardInfo()
  local MonthCardDisplayInfo = self.MonthCardBuyUI:GetMonthCardDisplayInfo()
  if MonthCardDisplayInfo then
    local Price = MonthCardDisplayInfo.Price or 0
    local DisplayPriceText = Price
    self:SetWidgetLuaBindingValue("SPTextBlock_Price_Text", DisplayPriceText)
  end
end

function c_UMG_MonthCard_Main_MallUI_V2:UpdateRemainingDays(DeltaTime)
  if self.MonthCardModule then
    local ActiveMonthCardID = self.MonthCardBuyUI:GetActiveMonthCardID()
    local PlayerMonthCardRemainDays = self.MonthCardModule:GetMonthCardTime(ActiveMonthCardID)
    local MonthCardInfo = self.MonthCardInfo[ActiveMonthCardID] or {}
    local ExpireTime = MonthCardInfo.expire_time or 0
    local CurrentTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or 0
    self:SetWidgetLuaBindingValue("VerticalBox_Claim_Tips_1_Visibility", ExpireTime < CurrentTime and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("RemainDays_1_Text", 1010700117, nil, tostring(PlayerMonthCardRemainDays))
  end
end

function c_UMG_MonthCard_Main_MallUI_V2:RefreshBuyBtnState()
  local bCanBuy = true
  local BuyBtnTextID = 1010700106
  if self.MonthCardModule then
    local ExpireTime, CurrentTime = 0, _SP.GameTimeClockSystem:GetGameServerTimeInSeconds() or 0
    local ActiveMonthCardID = self.MonthCardBuyUI:GetActiveMonthCardID()
    local MonthCardDisplayInfo = self.MonthCardModule:GetMonthCardDisplayInfo(ActiveMonthCardID)
    local bSystemDisable = self.MonthCardModule:IsMonthCardPurchaseDisabled(ActiveMonthCardID)
    if bSystemDisable then
      bCanBuy = false
      BuyBtnTextID = self.MonthCardModule.SubModuleConfig.ClientValidationText.SystemDisabled
    elseif MonthCardDisplayInfo then
      ExpireTime = MonthCardDisplayInfo.ExpireTime or 0
      local bHasExpired = CurrentTime > ExpireTime
      if not bHasExpired then
        local ExpectedRemainingDays = MonthCardDisplayInfo.RemainDays + MonthCardDisplayInfo.ChargeDays
        if ExpectedRemainingDays > MonthCardDisplayInfo.DaysUplimit then
          BuyBtnTextID = 1010700108
          bCanBuy = false
        else
          BuyBtnTextID = 1010700107
        end
      end
    end
  end
  if self.WidgetBP and self.WidgetBP:IsValid() then
    self.WidgetBP.UMG_Common_Btn_Buy:NativeSetDisable(not bCanBuy)
    self.WidgetBP.UMG_Common_Btn_Buy:NativeSetDisableNotHit(not bCanBuy)
    self.WidgetBP.UMG_Common_Btn_Buy:SetIsEnabled(bCanBuy)
  else
    _SP.Logger.LogWarn("c_UMG_MonthCard_Main_MallUI_V2:RefreshBuyBtnState WidgetBP:%s WidgetBP:IsValid():%s", self.WidgetBP, self.WidgetBP:IsValid())
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Buy_WBPText", BuyBtnTextID)
end

function c_UMG_MonthCard_Main_MallUI_V2:BindEvent_UMG_Common_Btn_Buy_ButtonClickedEvent()
  local ActiveCardID = self.MonthCardBuyUI:GetActiveMonthCardID()
  if self.MonthCardModule and ActiveCardID then
    local DisplayInfo = self.MonthCardModule:GetMonthCardDisplayInfo(ActiveCardID)
    local bSystemDisable = self.MonthCardModule:IsMonthCardPurchaseDisabled(ActiveCardID)
    if bSystemDisable then
      self.MonthCardModule:PayMonthCard(ActiveCardID)
      return
    end
    local SysStoreUI = self:GetSubModuleSystem("CommonSys")
    if SysStoreUI and DisplayInfo and DisplayInfo.CanPurchase then
      SysStoreUI:TrackMonthCardPurchase(ActiveCardID, DisplayInfo.ChargeID)
    end
    self.MonthCardModule:PayMonthCard(ActiveCardID)
  end
end

return c_UMG_MonthCard_Main_MallUI_V2

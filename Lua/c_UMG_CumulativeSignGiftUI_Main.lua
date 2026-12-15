local c_UMG_CumulativeSignGiftUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local RedDotCfgType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType

function c_UMG_CumulativeSignGiftUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RemainTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RemainTime_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Countdown_Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Explain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Price_Text_CurrencyNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ValueTag_Text_Greatvalue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ValueTag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CumulativeSignGiftStoreUI = self:GetSubModuleSystem("CumulativeSignGiftStoreUI")
  self.RedDotRewardBinds = {}
  self.BtnRewardBinds = {}
  self.PropBtnClickBinds = {}
  self.CutSysUIData = nil
  self._DiscountLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.TranslateText)
  self.ItemListView = self.WidgetBP.CustomView_Single
  if self.ItemListView then
    self.SingleListEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.ItemListView.BP_OnEntryInitialized, self, self.SingleViewEntryInitialized)
    self.SingleListEntryReleaseHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.ItemListView.BP_OnEntryReleased, self, self.SingleViewEntryReleased)
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if nil == self.PopupModule then
    _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main:OnInitialize: Popup module not found!")
  end
  if self.CumulativeSignGiftStoreUI == nil then
    _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main:OnInitialize: CumulativeSignGiftStoreUI module not found!")
  end
end

function c_UMG_CumulativeSignGiftUI_Main:OnShow()
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if self.CumulativeSignGiftStoreUI then
    self.SignGiftRenderModelChangedHandle = self.CumulativeSignGiftStoreUI:RegisterDelegate_RenderModelChanged(self, self.OnCumulativeSignGiftRenderModelChanged)
    self.CumulativeSignGiftPayResultHandle = self.CumulativeSignGiftStoreUI:RegisterDelegate_PayResult(self, self.OnCumulativeSignGiftPayResult)
  end
  self:_RefreshDisplays()
end

function c_UMG_CumulativeSignGiftUI_Main:_RefreshDisplays()
  self.CutSysUIData = self.CumulativeSignGiftStoreUI and self.CumulativeSignGiftStoreUI:GetRenderModel()
  if not self.CutSysUIData then
    _SP.Logger.Log("[CumulativeSignGiftUI] c_UMG_CumulativeSignGiftUI_Main:_RefreshDisplays  CutSysUIData missing!!!")
    if self.ItemListView then
      self.ItemListView:ClearItems()
    end
    self:SwitchBuyButtonState(false)
    self:TranslateText()
    return
  end
  local CutSysUIData = self.CutSysUIData or {}
  self.ItemDataList = CutSysUIData.Milestones or {}
  if self.ItemListView then
    self.ItemListView:ClearItems()
    local EntryList = {}
    local SelectIndex
    for i = 1, #self.ItemDataList do
      EntryList[i] = 0
      if self.ItemDataList[i] and self.ItemDataList[i].State == "Claimable" and nil == SelectIndex then
        SelectIndex = i - 1
      end
    end
    self.ItemListView:SetEntryList(EntryList)
    self.ItemListView:BP_SetSelectedItem(SelectIndex or 0)
  end
  self:TranslateText()
  self:SwitchBuyButtonState(CutSysUIData.bCanPurchase == true)
end

function c_UMG_CumulativeSignGiftUI_Main:OnUnInitialize()
  if self._DiscountLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self._DiscountLanguageChangedHandle)
    self._DiscountLanguageChangedHandle = nil
  end
  if self.SingleListEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SingleListEntryInitHandle)
    self.SingleListEntryInitHandle = nil
  end
  if self.SingleListEntryReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.SingleListEntryReleaseHandle)
    self.SingleListEntryReleaseHandle = nil
  end
end

function c_UMG_CumulativeSignGiftUI_Main:OnHidden()
  if self.ItemListView then
    self.ItemListView:ClearItems()
  end
  if self.CumulativeSignGiftStoreUI then
    if self.SignGiftRenderModelChangedHandle then
      self.CumulativeSignGiftStoreUI:UnRegisterDelegate_RenderModelChanged(self.SignGiftRenderModelChangedHandle)
      self.SignGiftRenderModelChangedHandle = nil
    end
    if self.CumulativeSignGiftPayResultHandle then
      self.CumulativeSignGiftStoreUI:UnRegisterDelegate_PayResult(self.CumulativeSignGiftPayResultHandle)
      self.CumulativeSignGiftPayResultHandle = nil
    end
  end
  local Binds = self.BtnRewardBinds or {}
  self.BtnRewardBinds = {}
  for _, Bind in pairs(Binds) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Bind)
  end
  if self.RedDotUIModule then
    Binds = self.RedDotRewardBinds or {}
    self.RedDotRewardBinds = {}
    for _, Bind in pairs(Binds) do
      if Bind then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(Bind)
      end
    end
  end
  Binds = self.PropBtnClickBinds or {}
  self.PropBtnClickBinds = {}
  for _, Bind in pairs(Binds) do
    if Bind then
      _SP.DelegateEntry:UnRegisterCppDelegate(Bind)
    end
  end
  self.PropBtnClickBinds = {}
  self.CutSysUIData = nil
end

function c_UMG_CumulativeSignGiftUI_Main:SingleViewEntryInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local ItemDataList = self.ItemDataList
  local ItemData = ItemDataList[ItemIndex] or {}
  self:RefreshItemWidget(Widget, ItemData, ItemIndex)
  if self.BtnRewardBinds[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnRewardBinds[ItemIndex])
    self.BtnRewardBinds[ItemIndex] = nil
  end
  if Widget.Btn_Click then
    self.BtnRewardBinds[ItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnBtnRewardClick)
  end
  if self.RedDotUIModule then
    if self.RedDotRewardBinds[ItemIndex] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotRewardBinds[ItemIndex])
    end
    self.RedDotRewardBinds[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(RedDotCfgType.CumulativeSignGift_RewardItem, Widget.RedDot, ItemData.RewardID)
  end
end

function c_UMG_CumulativeSignGiftUI_Main:SingleViewEntryReleased(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  if self.BtnRewardBinds[ItemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnRewardBinds[ItemIndex])
    self.BtnRewardBinds[ItemIndex] = nil
  end
  if self.RedDotUIModule and self.RedDotRewardBinds[ItemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotRewardBinds[ItemIndex])
    self.RedDotRewardBinds[ItemIndex] = nil
  end
  for i = 1, 2 do
    local PropIndex = (ItemIndex - 1) * 2 + i
    if self.PropBtnClickBinds[PropIndex] then
      _SP.DelegateEntry:UnRegisterCppDelegate(self.PropBtnClickBinds[PropIndex])
      self.PropBtnClickBinds[PropIndex] = nil
    end
  end
end

function c_UMG_CumulativeSignGiftUI_Main:RefreshItemWidget(ItemWidget, ItemData, WidgetIndex)
  ItemWidget.SPTextBlock_Num:SetText(string.format("%02d", tonumber(ItemData.Day or 0)))
  ItemWidget.Input_Prompt_CheckOut:WBPSetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(1000001025)))
  ItemWidget.Input_Prompt:WBPSetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(1000001001)))
  self:ItemWidgetSetupAnimEffects(ItemWidget, ItemData)
  local ItemClaimState = ItemData.State or ""
  local ItemRenderData = ItemData.Items or {}
  for i = 1, 2 do
    local Visibility = nil ~= ItemRenderData[i] and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    local PropWidget = ItemWidget["UMG_Item_" .. tostring(i)]
    if PropWidget then
      PropWidget:SetVisibility(Visibility)
      if nil ~= ItemRenderData[i] then
        local Index = ItemData.bJackpot and 0 or 1
        PropWidget.WidgetSwitcher_Bg:SetActiveWidgetIndex(Index)
        local RewardState = "Claimed" == ItemClaimState and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
        if PropWidget.UMG_Item then
          _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, PropWidget.UMG_Item, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemRenderData[i].ItemID, ItemRenderData[i].ItemCount, nil, true)
          _SP.UIManager.UIItemBPManager:SetItemSpecialState(PropWidget.UMG_Item, RewardState)
        end
        local PropIndex = (WidgetIndex - 1) * 2 + i
        if self.PropBtnClickBinds[PropIndex] then
          _SP.DelegateEntry:UnRegisterCppDelegate(self.PropBtnClickBinds[PropIndex])
        end
        if PropWidget and PropWidget.UMG_Item and PropWidget.UMG_Item.Btn_ClickArea then
          self.PropBtnClickBinds[PropIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(PropWidget.UMG_Item.Btn_ClickArea.OnClicked, self, self.OnPropBtnClick, PropIndex)
        end
      end
    end
  end
end

function c_UMG_CumulativeSignGiftUI_Main:ItemWidgetSetupAnimEffects(ItemWidget, ItemData)
  if ItemData and ItemWidget then
    local ItemClaimState = ItemData.State or ""
    local bClaimable = "Claimable" == ItemClaimState
    local bClaimed = "Claimed" == ItemClaimState
    if ItemWidget.Vx_Important_Bg then
      ItemWidget.Vx_Important_Bg:SetVisibility(ItemData.bJackpot and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      if ItemWidget.Switch_HighBtnBg then
        ItemWidget.Switch_HighBtnBg:SetActiveWidgetIndex(bClaimable and 1 or 0)
      end
      if ItemWidget.Panel_InportantClaim then
        ItemWidget.Panel_InportantClaim:SetVisibility(bClaimable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      end
      if ItemWidget.Fx_Img_Glod then
        ItemWidget.Fx_Img_Glod:SetVisibility(bClaimable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      end
      if ItemWidget.Panel_FrontDeco then
        ItemWidget.Panel_FrontDeco:SetVisibility(bClaimed and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    if ItemWidget.Vx_Normal_Bg then
      ItemWidget.Vx_Normal_Bg:SetVisibility(ItemData.bJackpot and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      if ItemWidget.Switch_NoramlBtnBg then
        ItemWidget.Switch_NoramlBtnBg:SetActiveWidgetIndex(bClaimable and 1 or 0)
      end
      if ItemWidget.Panel_NormalClaim then
        ItemWidget.Panel_NormalClaim:SetVisibility(bClaimable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      end
      if ItemWidget.Fx_Img_Glod_1 then
        ItemWidget.Fx_Img_Glod_1:SetVisibility(bClaimable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      end
    end
    if ItemWidget.Btn_Click then
      ItemWidget.Btn_Click:SetVisibility(bClaimable and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
    end
    if ItemWidget.Overlay_InputPrompt then
      ItemWidget.Overlay_InputPrompt:SetVisibility(bClaimable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
    if ItemWidget.TextColor and ItemWidget.Text_State and ItemWidget.TextColor:ToTable() then
      local TextColorAry = ItemWidget.TextColor:ToTable()
      local TextColor = bClaimable and TextColorAry[2] or TextColorAry[1]
      local TempSlateColor = UE.FSlateColor()
      TempSlateColor.SpecifiedColor = TextColor
      ItemWidget.Text_State:SetColorAndOpacity(TempSlateColor)
    end
    if "Claimable" == ItemClaimState then
      ItemWidget.Img_Mask_Finished:SetVisibility(UE.ESlateVisibility.Collapsed)
      ItemWidget.Text_State:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1040500010))
    elseif "Claimed" == ItemClaimState then
      ItemWidget.Img_Mask_Finished:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemWidget.Text_State:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1040500011))
    elseif "PurchaseImmediate" == ItemClaimState then
      ItemWidget.Img_Mask_Finished:SetVisibility(UE.ESlateVisibility.Collapsed)
      ItemWidget.Text_State:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1040500006))
    elseif "Locked" == ItemClaimState then
      ItemWidget.Img_Mask_Finished:SetVisibility(UE.ESlateVisibility.Collapsed)
      local BtnText = self.CutSysUIData.bCanPurchase == false and string.format(_SP.MultiLanguageManager:GetLanguageTransData(1040500005), tostring((ItemData.Day or 0) - (self.CutSysUIData.AccumulatedDays or 0))) or _SP.MultiLanguageManager:GetLanguageTransData(1040500007)
      ItemWidget.Text_State:SetText(BtnText)
    else
      ItemWidget.Img_Mask_Finished:SetVisibility(UE.ESlateVisibility.Collapsed)
      ItemWidget.Text_State:SetText("")
    end
  end
end

function c_UMG_CumulativeSignGiftUI_Main:OnCumulativeSignGiftRenderModelChanged()
  self:_RefreshDisplays()
end

function c_UMG_CumulativeSignGiftUI_Main:OnCumulativeSignGiftPayResult(payRet)
  if payRet and 0 == payRet.ret and self.BuyGifting == true then
    self.BuyGifting = nil
    self:SwitchBuyButtonState(false)
  end
end

function c_UMG_CumulativeSignGiftUI_Main:BindEvent_UMG_Common_Btn_Buy_ButtonClickedEvent()
  local CutSysUIData = self.CutSysUIData or {}
  if CutSysUIData.bSystemDisable then
    if self.PopupModule then
      self.PopupModule:ShowToastWidgetByID(1011220083)
    end
    return
  end
  if self.CumulativeSignGiftStoreUI and CutSysUIData.GiftID then
    self.BuyGifting = true
    self.CumulativeSignGiftStoreUI:RequestPurchase(CutSysUIData.GiftID)
  end
end

function c_UMG_CumulativeSignGiftUI_Main:OnBtnRewardClick()
  if self.CumulativeSignGiftStoreUI and self.CutSysUIData then
    self.CumulativeSignGiftStoreUI:RequestClaimAll(self.CutSysUIData.GiftID)
  end
end

function c_UMG_CumulativeSignGiftUI_Main:OnPropBtnClick(_, PropIndex)
  if self.CumulativeSignGiftStoreUI and self.CutSysUIData and PropIndex then
    local itemIndex = 0 == PropIndex % 2 and 2 or 1
    self.CumulativeSignGiftStoreUI:OpenRewardItemPreview(math.ceil(PropIndex / 2), itemIndex)
  end
end

function c_UMG_CumulativeSignGiftUI_Main:SwitchBuyButtonState(TargetState)
  if nil == TargetState then
    TargetState = true
  end
  local CanClick = TargetState
  local CutSysUIData = self.CutSysUIData or {}
  if TargetState then
    TargetState = CutSysUIData.bCanPurchase == true
    if TargetState and true == CutSysUIData.bSystemDisable then
      TargetState = false
      CanClick = true
    end
  end
  local BtnBuyText = CutSysUIData.bCanPurchase and _SP.MultiLanguageManager:GetLanguageTransData(1040500008) or _SP.MultiLanguageManager:GetLanguageTransData(1040500009)
  self:SetWidgetLuaBindingValue("UMG_Common_Btn_Buy_Text_Info_Text", BtnBuyText)
  local BtnVisibility = CanClick and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed
  local InputPromptVisibility = CanClick and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  if self.WidgetBP and self.WidgetBP.UMG_Common_Btn_Buy then
    self.WidgetBP.UMG_Common_Btn_Buy:WBPSetDisable(not TargetState)
    if self.WidgetBP.UMG_Common_Btn_Buy.Overlay_InputPrompt then
      self.WidgetBP.UMG_Common_Btn_Buy.Overlay_InputPrompt:SetVisibility(InputPromptVisibility)
    end
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Btn_Buy_bDisable", not TargetState)
  self:SetWidgetLuaBindingValue("UMG_Common_Btn_Buy_Btn_ClickArea_Visibility", BtnVisibility)
end

function c_UMG_CumulativeSignGiftUI_Main:RefreshDiscountText()
  local DiscountLabel = self.CutSysUIData and self.CutSysUIData.DiscountLabel
  local DiscountText = ""
  if type(DiscountLabel) == "number" and DiscountLabel > 0 then
    DiscountText = _SP.MultiLanguageManager:GetLanguageTransData(DiscountLabel) or ""
  end
  self:SetWidgetLuaBindingValue("UMG_ValueTag_Text_Greatvalue_Text", DiscountText)
  self:SetWidgetLuaBindingValue("UMG_ValueTag_Visibility", "" ~= DiscountText and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_CumulativeSignGiftUI_Main:TranslateText()
  self:RefreshDiscountText()
  local CutSysUIData = self.CutSysUIData or {}
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", CutSysUIData.Title or "")
  self:SetWidgetLuaBindingLocalizedText("Text_Explain_Text", CutSysUIData.SubTitle or "")
  local RemainTimeHintText = ""
  local TimeText = ""
  if CutSysUIData.bPermanent == true then
    TimeText = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.UtilLocalizationText.Permanent)
  else
    RemainTimeHintText = CutSysUIData.PurchaseState == "Unpurchased" and _SP.MultiLanguageManager:GetLanguageTransData(1040500003) or _SP.MultiLanguageManager:GetLanguageTransData(1040500004)
    if CutSysUIData.RemainingSeconds ~= nil then
      TimeText = _SP.GameTimeClockSystem:GetRemainingTimeShowStringByRestTime(CutSysUIData.RemainingSeconds, 1) or ""
    end
  end
  self:SetWidgetLuaBindingValue("Text_RemainTime_Visibility", CutSysUIData.bPermanent == true and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UMG_Common_Countdown_Txt_Time_Text", TimeText or "")
  self:SetWidgetLuaBindingValue("UMG_Price_Text_CurrencyNumber_Text", CutSysUIData.PriceNumber or "")
  self:SetWidgetLuaBindingValue("Text_RemainTime_Text", RemainTimeHintText)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Buy_Key_Console_Txt_Key_Text", 1000001004)
end

return c_UMG_CumulativeSignGiftUI_Main

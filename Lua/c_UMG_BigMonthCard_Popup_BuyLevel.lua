local c_UMG_BigMonthCard_Popup_BuyLevel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_Popup_BuyLevel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_BuyTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeQuantity_Num_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeQuantity_Num_Text_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Function_Tip_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self:GetSubModuleSystem("System")
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.QuantityController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_ChangeQuantity)
  if not self.QuantityController then
    _SP.Logger.LogError("c_UMG_BigMonthCard_Popup_BuyLevel:OnInitialize QuantityController is nil")
    return
  end
  self.RewardPreviewList = {}
  self.RewardPreviewIDList = {}
  self.BuyLevelItemID, self.BuyLevelItemCount = self.UISystem:GetBuyLevelItemInfo()
  self.BuyLevelMoneyType = 0
  self.BindBuyLevelMoneyChanged = nil
  self.BindDiamondSum = 0
  self.Original = nil
  self.bIsMoneyEnough = true
  self:InitMoneyInfo()
  self:BindSliderEvents()
  self:RegisterDelegateEvents()
  self:UpdateCurrencyList()
end

function c_UMG_BigMonthCard_Popup_BuyLevel:OnUnInitialize()
  self:UnRegisterDelegateEvents()
  self:UnBindSliderEvents()
end

function c_UMG_BigMonthCard_Popup_BuyLevel:OnShow()
  self:SetMainPageTabShortcutKeyEnable(false)
  self.UISystem:TrackDataReport_BigMonthCard_BuyLevel()
  self:UpdateCurrencyList()
  self:InitBaseInfo()
end

function c_UMG_BigMonthCard_Popup_BuyLevel:OnHidden()
  self:SetMainPageTabShortcutKeyEnable(true)
end

function c_UMG_BigMonthCard_Popup_BuyLevel:SetOpenOriginal(original)
  self.Original = original
end

function c_UMG_BigMonthCard_Popup_BuyLevel:SetMainPageTabShortcutKeyEnable(bEnable)
  local Main_Lua = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard")
  if Main_Lua then
    Main_Lua:SetTabShortcutKeyEnable(bEnable)
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_BigMonthCard_Popup_BuyLevel:OnQuantityChanged(Value)
  self:RefreshLevelUpRewardPreview(Value)
end

function c_UMG_BigMonthCard_Popup_BuyLevel:OnClickedRewardPreview(DelegateID, RewardIndex)
  local Args = {
    ItemListIds = self.RewardPreviewIDList,
    CurClickIndex = RewardIndex,
    isShowJumpLocked = false
  }
  if self.PopupModule then
    self.PopupModule:OnShowPropsTips(Args, "BigMonthCardUI")
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:OnLoadIcon(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:OnBigMonthCardLevelChange(OldLevel, NewLevel)
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BigMonthCard_Popup_BuyLevel:InitQuantityControllerParams()
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  if not BigMonthCardInfo then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Popup_BuyLevel InitQuantityControllerParams BigMonthCardInfo is nil")
    return
  end
  local Level = BigMonthCardInfo.level
  if Level <= self.MaxBigMonthCardLevel then
    local Params = {
      CurCount = 1,
      MaxCount = self.MaxBigMonthCardLevel - Level,
      MinCount = 1
    }
    self.QuantityController:SetParams(Params)
  end
  self:OnQuantityChanged(1)
end

function c_UMG_BigMonthCard_Popup_BuyLevel:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_WBPText", 1951000029)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_WBPText", 1951000030)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1010700163)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Function_Tip_WBPText", 1010700046)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Function_Tip_Text_Limit_Text", 1010700046)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText", 1000001001)
end

function c_UMG_BigMonthCard_Popup_BuyLevel:InitBaseInfo()
  self.MaxBigMonthCardLevel = self.UISystem:GetMaxBigMonthCardLevel()
  self:InitTransText()
  self:InitQuantityControllerParams()
  self.WidgetBP.UMG_Common_Function_Tip:WBPSetState(1)
end

function c_UMG_BigMonthCard_Popup_BuyLevel:BindEvent_UniFallView_Single_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if EntryController then
    local RewardPreview = self.RewardPreviewList[Index + 1]
    if RewardPreview then
      EntryController:SetItemID(RewardPreview.item_id, RewardPreview.item_count)
      EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedRewardPreview, Index + 1)
    end
  else
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Popup_BuyLevel BindEvent_UniFallView_Single_BP_OnEntryInitialized EntryController is nil Index:%s", Index)
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:BindEvent_UniFallView_Single_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if EntryController then
    EntryController:UnBindClickedEvent_Btn_ClickArea()
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BigMonthCard_Popup_BuyLevel:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BigMonthCard_Popup_BuyLevel:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  if not BigMonthCardInfo then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Popup_BuyLevel:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent BigMonthCardInfo is nil")
    return
  end
  if not self.bIsMoneyEnough then
    local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Frame_Popup.UMG_Common_TopInfo_Group)
    if not CurrencyController then
      _SP.Logger.LogWarn("c_UMG_BigMonthCard_Popup_BuyLevel:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent CurrencyController is nil!!!")
      return
    end
    CurrencyController:OnClickedBindDiamondAdd()
    return
  end
  local CurCount = self.QuantityController and self.QuantityController.CurCount or 1
  local Level = BigMonthCardInfo.level
  if Level then
    local TargetLevel = Level + CurCount
    local original = self.Original or 0
    local bSendSuccess = self.UISystem:ReqBigMonthCardDataBuyLevel(TargetLevel, original)
    if bSendSuccess then
      self.ViewModel:CloseWidget(self.WidgetName)
    end
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:InitMoneyInfo()
  if self.ItemTableReader then
    self.BuyLevelMoneyType = self.ItemTableReader:GetMoneyTypeByItemID(self.BuyLevelItemID)
    self.BindDiamondSum = _SP.NetWork:GetMoneyAmount(self.BuyLevelMoneyType)
    local BuyLevelItemInfo = self.ItemTableReader:GetItemInfoById(self.BuyLevelItemID)
    if BuyLevelItemInfo then
      local IconLoader = self:GetIconLoader()
      IconLoader:LoadIcon(BuyLevelItemInfo.Icon, self, self.OnLoadIcon, self.WidgetBP.ChangeQuantity_Num.Icon_Currency)
    end
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:OnBuyLevelMoneyChanged(CurrentAmount, OldAmount, MoneyType)
  self.BindDiamondSum = _SP.NetWork:GetMoneyAmount(MoneyType or self.BuyLevelMoneyType)
  self:RefreshLevelUpRewardPreview(self.QuantityController and self.QuantityController.CurCount or 1)
end

function c_UMG_BigMonthCard_Popup_BuyLevel:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  if self.BuyLevelMoneyType and 0 ~= self.BuyLevelMoneyType then
    local MoneyDelegate = _SP.NetWork:GetMoneyDelegate(self.BuyLevelMoneyType)
    if MoneyDelegate then
      self.BindBuyLevelMoneyChanged = MoneyDelegate:Register(self, self.OnBuyLevelMoneyChanged)
    end
  end
  if self.BigMonthCardModule and not self.OnBigMonthCardLevelChangeBindID then
    self.OnBigMonthCardLevelChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardLevelChangeDelegate(self, self.OnBigMonthCardLevelChange)
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:UnRegisterDelegateEvents()
  if self.BindBuyLevelMoneyChanged and self.BuyLevelMoneyType and 0 ~= self.BuyLevelMoneyType then
    local MoneyDelegate = _SP.NetWork:GetMoneyDelegate(self.BuyLevelMoneyType)
    if MoneyDelegate then
      MoneyDelegate:UnRegister(self.BindBuyLevelMoneyChanged)
    end
    self.BindBuyLevelMoneyChanged = nil
  end
  if self.BigMonthCardModule and self.OnBigMonthCardLevelChangeBindID then
    self.BigMonthCardModule:UnRegisterBigMonthCardLevelChangeDelegate(self.OnBigMonthCardLevelChangeBindID)
    self.OnBigMonthCardLevelChangeBindID = nil
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:BindSliderEvents()
  if self.QuantityController then
    self.QuantityController:BindChangeValueEvent(self, self.OnQuantityChanged)
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:UnBindSliderEvents()
  if self.QuantityController then
    self.QuantityController:UnBindChangeValueEvent()
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:RefreshLevelUpRewardPreview(ChangedLevel)
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  if BigMonthCardInfo then
    local Level = BigMonthCardInfo.level
    if not Level then
      _SP.Logger.LogWarn("c_UMG_BigMonthCard_Popup_BuyLevel RefreshLevelUpRewardPreview Level is nil")
      return
    end
    ChangedLevel = ChangedLevel or 0
    local TargetLevel = Level + ChangedLevel
    local RewardPreviewList, RewardPreviewIDList = self.UISystem:GetLevelUpRewardPreviewList(TargetLevel)
    local BuyLevelCost = ChangedLevel * self.BuyLevelItemCount
    self.bIsMoneyEnough = BuyLevelCost <= self.BindDiamondSum
    local NotEnoughTipsVisibility = not self.bIsMoneyEnough and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    self.RewardPreviewList = RewardPreviewList
    self.RewardPreviewIDList = RewardPreviewIDList
    self.WidgetBP.UniFallView_Single:BP_ResetItems(_SP.SPUtil.CountTableNum(RewardPreviewList))
    self:SetWidgetLuaBindingValue("ChangeQuantity_Num_Text_Num_Text", string.format("%s:%s", _SP.MultiLanguageManager:GetLanguageTransData(1010700163), ChangedLevel))
    self:SetWidgetLuaBindingValue("ChangeQuantity_Num_Text_Price_Text", BuyLevelCost)
    self:SetWidgetLuaBindingLocalizedText("RichText_BuyTips_Text", 1010700293, nil, TargetLevel)
    self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Visibility", NotEnoughTipsVisibility)
  end
end

function c_UMG_BigMonthCard_Popup_BuyLevel:UpdateCurrencyList()
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Frame_Popup.UMG_Common_TopInfo_Group)
  if not CurrencyController then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Popup_BuyLevel:UpdateCurrencyList CurrencyController is nil!!!")
    return
  end
  local CurrencyInfoList = {
    {
      ItemID = self.BuyLevelItemID,
      bShowAddButton = true
    }
  }
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

return c_UMG_BigMonthCard_Popup_BuyLevel

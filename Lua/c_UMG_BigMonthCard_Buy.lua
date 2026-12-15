local c_UMG_BigMonthCard_Buy = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local Max_Motive_Count = 6
local BuyOpenPollInterval = 1

function c_UMG_BigMonthCard_Buy:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_MoneyTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HighTipsPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Normal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NormalTipsPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_BuyHigh_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_BuyHigh_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Money_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_BuyNormal_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_BuyNormal_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_HighDetail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_HighTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NormalTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_BuyTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_High_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ImgMoneyBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_BuyNormal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_BuyHigh_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_HighTipsAll_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self:GetSubModuleSystem("System")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.PaymentModule = self:GetOtherSubModule("Payment")
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self.SMC = self.ParentSubModule.SubModuleConfig
  self:InitTransText()
  self:InitGamepadContentID()
  self:RegisterDelegateEvents()
  self.BuyOpenPollTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.BuyOpenPollTimer:Bind(self, self.OnBuyOpenPoll)
end

function c_UMG_BigMonthCard_Buy:OnUnInitialize()
  self:UnRegisterDelegateEvents()
  self:UnRegisterCoreTickHandle()
  if self.BuyOpenPollTimer then
    self.BuyOpenPollTimer:UnBind()
    self.BuyOpenPollTimer = nil
  end
end

function c_UMG_BigMonthCard_Buy:OnShow()
  self:_SetMainPageTabShortcutKeyEnable(false)
  self.UISystem:TrackSystemClearBigMonthCardBuyActionID()
  self.UISystem:TrackDataReport_BigMonthCard_EnterBuyBattlePass()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Visible)
  self:RefreshTitle()
  self:RefreshPreviewMotive()
  self:RefreshPreviewReward()
  self:RefreshBtnShow()
  self:RegisterCoreTickHandle()
  self.BuyOpenPollTimer:Reset()
  self.BuyOpenPollTimer:Start(true, BuyOpenPollInterval)
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_BigMonthCard_Buy:OnHidden()
  self:_SetMainPageTabShortcutKeyEnable(true)
  self.UISystem:TrackSystemClearBigMonthCardBuyActionID()
  self.BuyOpenPollTimer:Pause()
  self:UnRegisterCoreTickHandle()
end

function c_UMG_BigMonthCard_Buy:RegisterCoreTickHandle()
  self:UnRegisterCoreTickHandle()
  if not self.OnCoreTickHandle then
    self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function c_UMG_BigMonthCard_Buy:UnRegisterCoreTickHandle()
  if self.OnCoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_BigMonthCard_Buy:OnCoreTick(DeltaTime)
  if self.BuyOpenPollTimer then
    self.BuyOpenPollTimer:TickEvent(DeltaTime)
  end
end

function c_UMG_BigMonthCard_Buy:OnBuyOpenPoll()
  if not self.UISystem:GetBigMonthCardBuyOpen() then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

function c_UMG_BigMonthCard_Buy:OnLoadIcon(Texture, Widget, IconIndex)
  if Texture and Widget then
    local Material = Widget:GetDynamicMaterial()
    if Material then
      Material:SetTextureParameterValue("BaseColorTexture", Texture)
      if IconIndex and 1 == IconIndex then
        local FirstMotiveWidget = self.WidgetBP[string.format("Weapon%s", IconIndex)]
        if FirstMotiveWidget then
          FirstMotiveWidget:PlayAnimation(FirstMotiveWidget.Card_In)
        end
      end
    end
  end
end

function c_UMG_BigMonthCard_Buy:OnRewardItemClicked(DelegateID, RewardType, ItemID, ItemIndex)
  local SMC = self.SMC
  local ObtainRewardIDList
  if RewardType == SMC.EPreviewRewardType.Normal then
    _, ObtainRewardIDList = self.UISystem:GetNormalValuePaidRewardInfoList()
  elseif RewardType == SMC.EPreviewRewardType.High then
    _, ObtainRewardIDList = self.UISystem:GetHighValuePaidRewardInfoList()
  end
  if not ObtainRewardIDList then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Buy OnRewardItemClicked RewardType == %s\230\151\182, \230\151\160\229\175\185\229\186\148\229\165\150\229\138\177\233\129\147\229\133\183\229\136\151\232\161\168\230\149\176\230\141\174", RewardType)
    return
  end
  if _SP.SPUtil.CountTableNum(ObtainRewardIDList) > 0 then
    local Args = {
      ItemListIds = ObtainRewardIDList,
      CurClickIndex = ItemIndex,
      isShowJumpLocked = false
    }
    if not self.PopupModule then
      _SP.Logger.LogWarn("c_UMG_BigMonthCard_Buy OnRewardItemClicked PopupModule is nil")
    else
      self.PopupModule:OnShowPropsTips(Args, "BigMonthCardUI")
    end
  end
end

function c_UMG_BigMonthCard_Buy:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("Btn_BuyHigh_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("Btn_BuyNormal_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("NormalTipsPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("HighTipsPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("Text_NormalTitle_Text", 1010700169)
  self:SetWidgetLuaBindingLocalizedText("Text_HighTitle_Text", 1010700170)
  self:SetWidgetLuaBindingLocalizedText("Text_Normal_Text", 1010700171)
  self:SetWidgetLuaBindingLocalizedText("Text_High_Text", 1010700174)
  self:SetWidgetLuaBindingLocalizedText("Text_HighTipsAll_Text", 1010700171)
  self:SetWidgetLuaBindingLocalizedText("RichText_BuyTips_Text", 1010700176)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("Text_MoneyTips_Text", 1010700157)
  self:SetWidgetLuaBindingValue("Text_HighDetail_Text", string.format([[
%s
%s]], _SP.MultiLanguageManager:GetLanguageTransData(1010700172), _SP.MultiLanguageManager:GetLanguageTransData(1010700173)))
end

function c_UMG_BigMonthCard_Buy:InitGamepadContentID()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_BuyNormal, 1)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_BuyHigh, 1)
end

function c_UMG_BigMonthCard_Buy:RegisterDelegateEvents()
  if self.BigMonthCardModule and not self.OnBigMonthCardGradeChangeBindID then
    self.OnBigMonthCardGradeChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardGradeChangeDelegate(self, self.OnBigMonthCardGradeChange)
  end
  if not self.OnBigMonthCardBuyEnableDelegateID then
    self.OnBigMonthCardBuyEnableDelegateID = _SP.SystemFunctionController:RegisterOnSystemFunctionEnable(self, self.OnBigMonthCardBuyEnable)
  end
  if not self.OnBigMonthCardBuyUnlockDelegateID then
    self.OnBigMonthCardBuyUnlockDelegateID = _SP.SystemFunctionController:RegisterOnSystemFunctionUnlock(self, self.OnBigMonthCardBuyUnlock)
  end
end

function c_UMG_BigMonthCard_Buy:UnRegisterDelegateEvents()
  if self.BigMonthCardModule and self.OnBigMonthCardGradeChangeBindID then
    self.BigMonthCardModule:UnRegisterBigMonthCardGradeChangeDelegate(self.OnBigMonthCardGradeChangeBindID)
    self.OnBigMonthCardGradeChangeBindID = nil
  end
  if self.OnBigMonthCardBuyEnableDelegateID then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(self.OnBigMonthCardBuyEnableDelegateID)
    self.OnBigMonthCardBuyEnableDelegateID = nil
  end
  if self.OnBigMonthCardBuyUnlockDelegateID then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionUnlock(self.OnBigMonthCardBuyUnlockDelegateID)
    self.OnBigMonthCardBuyUnlockDelegateID = nil
  end
end

function c_UMG_BigMonthCard_Buy:OnBigMonthCardGradeChange(OldGrade, NewGrade)
  if OldGrade ~= NewGrade then
    self:RefreshBtnShow(NewGrade)
  end
end

function c_UMG_BigMonthCard_Buy:OnBigMonthCardBuyEnable(FunctionType, IsEnable, Params)
  self:RefreshBuyBtnDisable(self.UISystem:GetBigMonthCardBuyDisable())
end

function c_UMG_BigMonthCard_Buy:OnBigMonthCardBuyUnlock(FunctionType, IsUnlock, Params)
  self:RefreshBuyBtnDisable(self.UISystem:GetBigMonthCardBuyDisable())
end

function c_UMG_BigMonthCard_Buy:RefreshBuyBtnDisable(bBuyDisable)
  self.bLastBuyDisable = bBuyDisable
  self.WidgetBP.Btn_BuyNormal:WBPSetDisable(true == bBuyDisable)
  self.WidgetBP.Btn_BuyHigh:WBPSetDisable(true == bBuyDisable)
end

function c_UMG_BigMonthCard_Buy:RefreshTitle()
  local CommonTopController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if CommonTopController then
    CommonTopController:SetCommonTitle(nil, nil, 1010700158)
  end
end

function c_UMG_BigMonthCard_Buy:RefreshPreviewMotive()
  local IconLoader = self:GetIconLoader()
  local PreviewMotiveIDList = self.UISystem:GetPreviewMotiveIDList()
  for i = 1, Max_Motive_Count do
    local WidgetName = string.format("Weapon%s", i)
    local PanelName = string.format("Panel_Card%s", i)
    local MotiveWidget = self.WidgetBP[WidgetName]
    local PanelWidget = self.WidgetBP[PanelName]
    local MotiveID = PreviewMotiveIDList[i]
    if PanelWidget then
      if not MotiveID then
        PanelWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        PanelWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        if IconLoader then
          local MotiveSurfacePath = self.UISystem:GetMotiveSurfacePath(MotiveID)
          if MotiveSurfacePath and MotiveWidget then
            IconLoader:LoadIcon(MotiveSurfacePath, self, self.OnLoadIcon, MotiveWidget.Img_Card, i)
          end
        end
      end
    end
  end
end

function c_UMG_BigMonthCard_Buy:RefreshPreviewReward()
  local _, FreeObtainRewardIDList = self.UISystem:GetNormalValuePaidRewardInfoList()
  local _, PayObtainRewardIDList = self.UISystem:GetHighValuePaidRewardInfoList()
  self.WidgetBP.UniFallView_Normal:BP_SetListItems(_SP.SPUtil.CountTableNum(FreeObtainRewardIDList))
  self.WidgetBP.UniFallView_High:BP_SetListItems(_SP.SPUtil.CountTableNum(PayObtainRewardIDList))
  self.WidgetBP.UniFallView_RewardAll:BP_SetListItems(_SP.SPUtil.CountTableNum(FreeObtainRewardIDList))
end

function c_UMG_BigMonthCard_Buy:RefreshBtnShow(Grade)
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  Grade = Grade or (BigMonthCardInfo or {}).grade
  local NormalBtnText = self:_GetPriceText(_SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Low)
  local HighBtnText, FakeOriginPriceText = self:_GetPriceText(_SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.High)
  local FakeOriginPriceVisibility = UE.ESlateVisibility.SelfHitTestInvisible
  if Grade ~= self.SMC.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_NONE then
    NormalBtnText = _SP.MultiLanguageManager:GetLanguageTransData(1040500009)
    FakeOriginPriceVisibility = UE.ESlateVisibility.Collapsed
  end
  if Grade == self.SMC.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID then
    HighBtnText, FakeOriginPriceText = self:_GetPriceText(_SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Upgrade)
  elseif Grade == self.SMC.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PRIME then
    HighBtnText = _SP.MultiLanguageManager:GetLanguageTransData(1040500009)
    FakeOriginPriceText = ""
  end
  if nil == FakeOriginPriceText or "" == FakeOriginPriceText then
    FakeOriginPriceVisibility = UE.ESlateVisibility.Collapsed
  end
  self:SetWidgetLuaBindingValue("Btn_BuyNormal_WBPText", NormalBtnText or "")
  self:SetWidgetLuaBindingValue("Btn_BuyHigh_WBPText", HighBtnText or "")
  self:SetWidgetLuaBindingValue("RichText_Money_Text", FakeOriginPriceText or "")
  self:SetWidgetLuaBindingValue("ImgMoneyBg_Visibility", FakeOriginPriceVisibility)
  self:RefreshBuyBtnDisable(self.UISystem:GetBigMonthCardBuyDisable())
end

function c_UMG_BigMonthCard_Buy:_GetGradePrice(Grade)
  if not self.BigMonthCardModule then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Buy:_GetGradePrice is nil!")
    return "", ""
  end
  local OriginalPrice, FakeOriginalPrice = self.BigMonthCardModule:GetBigMonthCardPrice(Grade)
  return OriginalPrice, FakeOriginalPrice
end

function c_UMG_BigMonthCard_Buy:_GetPriceSymbol()
  local ShowSymbol, Currency = "", ""
  if self.PaymentModule then
    local CurrencySymbol = self.PaymentModule:GetCurrencySymbol()
    if CurrencySymbol then
      ShowSymbol = CurrencySymbol.ShowSymbol
      Currency = CurrencySymbol.Currency
    end
  end
  return ShowSymbol, Currency
end

function c_UMG_BigMonthCard_Buy:_GetPriceText(Grade)
  local OriginalPrice, FakeOriginalPrice = self:_GetGradePrice(Grade)
  local ValidPriceText = string.format("%s", OriginalPrice)
  local FakeOriginPriceText = "" ~= FakeOriginalPrice and string.format("<s>%s</>", FakeOriginalPrice) or nil
  return ValidPriceText, FakeOriginPriceText
end

function c_UMG_BigMonthCard_Buy:_RefreshPreviewRewardItem(Index, Widget, EntryWidgetControllerID, RewardType)
  local SMC = self.SMC
  local FuncNameForLog = "_RefreshPreviewRewardItem"
  if RewardType == SMC.EPreviewRewardType.Normal then
    FuncNameForLog = "BindEvent_UniFallView_Normal_BP_OnEntryInitialized"
  elseif RewardType == SMC.EPreviewRewardType.High then
    FuncNameForLog = "BindEvent_UniFallView_High_BP_OnEntryInitialized"
  end
  if not Index then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Buy %s Index is nil", FuncNameForLog)
    return
  end
  local ItemIndex = Index + 1
  local ItemController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if not ItemController then
    _SP.Logger.LogWarn("c_UMG_BattlePass_Buy %s \229\143\150\228\184\141\229\136\176\229\175\185\229\186\148ItemController, \231\180\162\229\188\149\228\184\186:%s, EntryWidgetControllerID\228\184\186:%s", FuncNameForLog, Index, EntryWidgetControllerID)
    return
  end
  ItemController:InitView()
  local ObtainRewardInfoList = {}
  if RewardType == SMC.EPreviewRewardType.Normal then
    ObtainRewardInfoList, _ = self.UISystem:GetNormalValuePaidRewardInfoList()
  elseif RewardType == SMC.EPreviewRewardType.High then
    ObtainRewardInfoList, _ = self.UISystem:GetHighValuePaidRewardInfoList()
  end
  local RewardInfo = ObtainRewardInfoList[ItemIndex]
  if not RewardInfo then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Buy %s RewardInfo is nil, ItemIndex = %s", FuncNameForLog, ItemIndex)
    return
  end
  local ItemInfo = self.ItemTableReader:GetItemInfoById(RewardInfo.item_id)
  if not ItemInfo then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Buy %s ItemInfo\228\184\186nil, ItemID\228\184\186%s", FuncNameForLog, RewardInfo.item_id)
    return
  end
  ItemController:SetItemID(RewardInfo.item_id, RewardInfo.count)
  ItemController:BindClickedEvent_Btn_ClickArea(self, self.OnRewardItemClicked, 0, RewardType, RewardInfo.item_id, ItemIndex)
  _SP.UIManager:SetNavigationContextId(Widget, 1)
end

function c_UMG_BigMonthCard_Buy:_SetMainPageTabShortcutKeyEnable(bEnable)
  local Main_Lua = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard")
  if Main_Lua then
    Main_Lua:SetTabShortcutKeyEnable(bEnable)
  end
end

function c_UMG_BigMonthCard_Buy:_ReleaseEntry(Index, Widget, EntryWidgetControllerID)
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if EntryController then
    EntryController:UnBindClickedEvent_Btn_ClickArea()
  end
end

function c_UMG_BigMonthCard_Buy:BindEvent_UniFallView_Normal_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
  self:_ReleaseEntry(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_BigMonthCard_Buy:BindEvent_UniFallView_Normal_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  self:_RefreshPreviewRewardItem(Index, Widget, EntryWidgetControllerID, self.SMC.EPreviewRewardType.Normal)
end

function c_UMG_BigMonthCard_Buy:BindEvent_UniFallView_High_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
  self:_ReleaseEntry(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_BigMonthCard_Buy:BindEvent_UniFallView_High_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  self:_RefreshPreviewRewardItem(Index, Widget, EntryWidgetControllerID, self.SMC.EPreviewRewardType.High)
end

function c_UMG_BigMonthCard_Buy:BindEvent_UniFallView_RewardAll_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
  self:_ReleaseEntry(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_BigMonthCard_Buy:BindEvent_UniFallView_RewardAll_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  self:_RefreshPreviewRewardItem(Index, Widget, EntryWidgetControllerID, self.SMC.EPreviewRewardType.Normal)
end

function c_UMG_BigMonthCard_Buy:BindEvent_UMG_Common_Btn_CircleL_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
  if self.UISystem then
    self.UISystem:BroadcastCarouselClickedEvent()
    self.UISystem:SetWeaponCheckSourceWidgetName(self.WidgetName)
  end
end

function c_UMG_BigMonthCard_Buy:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local PrevTabIndex, CurrTabIndex = self.UISystem:GetCurrTabIndex()
  local Main_Lua = self.ViewModel:GetWidgetLuaObject("UMG_BigMonthCard")
  if Main_Lua and Main_Lua.TabController then
    local TargetTabIndex = CurrTabIndex
    if CurrTabIndex == self.SMC.EPageType.WeaponCheck and PrevTabIndex > 0 then
      TargetTabIndex = PrevTabIndex
    end
    Main_Lua.TabController:SelectTabByIndex(TargetTabIndex)
    Main_Lua.TabController.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BigMonthCard_Buy:BindEvent_Btn_BuyNormal_ButtonClickedEvent()
  if self.bLastBuyDisable == true then
    _SP.Logger.LogFormat("c_UMG_BigMonthCard_Buy:BindEvent_Btn_BuyNormal_ButtonClickedEvent bLastBuyDisable is true")
    if self.PopupModule then
      self.PopupModule:ShowToastWidgetByID(1011220083)
    end
    return
  end
  self.UISystem:ReqBuyBigMonthCard(_SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Low)
end

function c_UMG_BigMonthCard_Buy:BindEvent_Btn_BuyHigh_ButtonClickedEvent()
  if self.bLastBuyDisable == true then
    _SP.Logger.LogFormat("c_UMG_BigMonthCard_Buy:BindEvent_Btn_BuyHigh_ButtonClickedEvent bLastBuyDisable is true")
    if self.PopupModule then
      self.PopupModule:ShowToastWidgetByID(1011220083)
    end
    return
  end
  local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
  if BigMonthCardInfo then
    local Grade, BuyGrade = BigMonthCardInfo.grade, _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.High
    if Grade == self.SMC.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID then
      BuyGrade = _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Upgrade
    end
    self.UISystem:ReqBuyBigMonthCard(BuyGrade)
  end
end

function c_UMG_BigMonthCard_Buy:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

return c_UMG_BigMonthCard_Buy

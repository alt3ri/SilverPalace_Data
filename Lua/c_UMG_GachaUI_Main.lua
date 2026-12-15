local UMG_GachaUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function UMG_GachaUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Shop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Shop_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_GachaTrail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_GachaTrail_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_DrawProgressTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Shop_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_BottomLeftBtns_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DrawOne_New_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DrawOne_New_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DrawOne_New_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DrawTen_New_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DrawTen_New_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DrawTen_New_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_0_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DrawOne_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_GachaUI_Newbie_OptionalItem_Text_DrawProgressTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Newbie_OptionalItem_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DrawTen_New_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Corner_Discount_Text_Discount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DrawTen_New_SizeBox_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Corner_Discount_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_GachaUI_Newbie_OptionalItem_Text_Num_Rate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Newbie_OptionalItem_Text_Rate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Newbie_OptionalItem_VerticalBox_76_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_GachaUI_Newbie_OptionalItem_SizeBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_GachaUI_Newbie_OptionalItem_Ol_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_GachaUI_Newbie_OptionalCharacter_Text_DrawProgressTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Newbie_OptionalCharacter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_GachaUI_Newbie_OptionalItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_GachaUI_Newbie_OptionalCharacter_Input_Prompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_GachaUI_Newbie_OptionalItem_Input_Prompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Limit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_DrawProgressTitle_General_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_DrawProgressTitle_General_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GachaModule = self.ParentSubModule:GetOtherSubModule("Gacha")
  if not self.GachaModule then
    _SP.Logger.LogError("UMG_GachaUI_Main:OnInitialize GachaModule is nil")
    return
  end
  self.GachaUISystem = self.ParentSubModule:GetGachaUISystem()
  if not self.GachaUISystem then
    _SP.Logger.LogError("UMG_GachaUI_Main:OnInitialize GachaUISystem is nil!")
    return
  end
  self.ItemExchangeModule = self:GetOtherSubModule("ItemExchange")
  if not self.ItemExchangeModule then
    _SP.Logger.LogError("UMG_GachaUI_Main:OnInitialize ItemExchange is nil!")
    return
  end
  self._PendingExchange = nil
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogError("UMG_GachaUI_Main:OnInitialize PopupModule is nil!")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("UMG_GachaUI_Main:OnInitialize PlayerDetailDataModule is nil!")
    return
  end
  self.JumpShopID = self.GachaUISystem:GetJumpShopID()
  self.JumpActivityID = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._OpepartionPromptEntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tab.BP_OnEntryInitialized, self, self.OnOpepartionPromptInitialized)
  self._OpepartionPromptEntryReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tab.BP_OnEntryReleased, self, self.OnOpepartionPromptReleased)
  self._OpepartionPromptEntryFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Tab.BP_OnListInitFinished, self, self.OnOpepartionPromptFinished)
  self._GiftBtnClickHandle = {}
  self._InPanelFlagList = {}
  self.CurIndex = 0
  self.ValidPoolList = {}
  self.CurPoolID = 0
  self.ClickTimeLast = nil
  self.ClickCDTime = self.GachaUISystem:GetGachaCD() or 1
  self.bInClickCD = false
  self.ShowPreviewBtn = self.GachaUISystem:GetShowPreviewBtn()
  self._BindID_OnGachaPerformStateChanged = self.GachaUISystem:RegisterOnGachaPerformStateChangedDelegate(self, self._OnGachaPerformStateChanged)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogError("UMG_GachaUI_Main:OnInitialize RedDotUIModule is nil")
  end
  self.TabRedDotRegIDList = {}
  self:SetWidgetLuaBindingLocalizedText("Btn_Shop_UMG_InputPrompt_Txt_Key_Text", 1000001009)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_BottomLeftBtns_Txt_Key_Text", 1000001010)
  self:SetWidgetLuaBindingLocalizedText("Btn_DrawOne_New_Key_Console_Txt_Key_Text", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_DrawTen_New_Key_Console_Txt_Key_Text", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Newbie_OptionalCharacter_Input_Prompt_WBPText", 1000001029)
  self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Newbie_OptionalItem_Input_Prompt_WBPText", 1000001030)
  self:SetWidgetLuaBindingLocalizedText("Txt_Limit_Text", 1971000015)
  self:SetWidgetLuaBindingLocalizedText("Txt_Tip_Text", 1970000036)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.ParentSubModule.SubModuleConfig.LocID.GachaUIMain_Title)
  self:SetWidgetLuaBindingLocalizedText("Btn_Shop_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.ShopExchange_Btn)
  self:SetWidgetLuaBindingLocalizedText("Btn_GachaTrail_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.CharacterTrail_Btn)
  self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Newbie_OptionalItem_Text_Rate_Text", 1971000021)
  self.OptionalItemClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_GachaUI_Newbie_OptionalItem.Btn_Click.OnClicked, self, self.OptionalItemClick)
  self.OptionalItemRedDotRegID = nil
  self.SelfSelectClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_GachaUI_Newbie_OptionalCharacter.Btn_Click.OnClicked, self, self.SelfSelectClick)
  self.SelfSelectRedDotRegID = nil
  self.WidgetBinding.Panel_Limit_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.CanExit = true
end

function UMG_GachaUI_Main:OnUnInitialize()
  self:_RestoreWorldRenderingOnClose("OnUnInitialize")
  self.GachaModule = nil
  self:_ClearPendingExchange()
  self.ItemExchangeModule = nil
  self.PopupModule = nil
  self.PlayerDetailDataModule = nil
  self.JumpShopID = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self._OpepartionPromptEntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryInitHandle)
    self._OpepartionPromptEntryInitHandle = nil
  end
  if self._OpepartionPromptEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryReleasedHandle)
    self._OpepartionPromptEntryReleasedHandle = nil
  end
  if self._OpepartionPromptEntryFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._OpepartionPromptEntryFinishedHandle)
    self._OpepartionPromptEntryFinishedHandle = nil
  end
  self._GiftBtnClickHandle = nil
  self._InPanelFlagList = nil
  self.CurIndex = nil
  self.ValidPoolList = nil
  self.CurPoolID = nil
  self.ClickCDTime = nil
  self.bInClickCD = nil
  self.ShowPreviewBtn = nil
  if self._BindID_OnGachaPerformStateChanged and self.GachaUISystem then
    self.GachaUISystem:UnRegisterOnGachaPerformStateChangedDelegate(self._BindID_OnGachaPerformStateChanged)
    self._BindID_OnGachaPerformStateChanged = nil
  end
  self.RedDotUIModule = nil
  self.TabRedDotRegIDList = nil
  self.GachaUISystem = nil
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OptionalItemClickHandle)
  self.OptionalItemClickHandle = nil
  _SP.DelegateEntry:UnRegisterCppDelegate(self.SelfSelectClickHandle)
  self.SelfSelectClickHandle = nil
  self.OptionalItemRedDotRegID = nil
  self.SelfSelectRedDotRegID = nil
  self.CanExit = true
end

function UMG_GachaUI_Main:OnShow()
  if _SP.OwningGameInstance ~= nil then
    _SP.OwningGameInstance:DisableWorldRendering()
    self.bWorldRenderingCloseHandled = false
    _SP.Logger.LogWithGFrameNumber("[Gacha][WorldRendering] Action=Disable Widget=%s", tostring(self.WidgetName))
  end
  self.CanExit = true
  self.CurPoolID = self.GachaUISystem:GetCurrentPoolID()
  self.PoolData = self.GachaModule:GetGachaPoolData(self.CurPoolID)
  self.ValidPoolList = self.GachaUISystem:GetValidPoolList()
  self.WidgetBP.List_Tab:BP_SetListItems(#self.ValidPoolList)
  self.ListTabInitialized = false
  self.UMG_Common_Top = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if self.UMG_Common_Top then
    self.UMG_Common_Top:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  else
    _SP.Logger.LogWarn("UMG_GachaUI_Main:OnShow UMG_Common_Top is nil!")
  end
  local canExecute = _SP.SystemFunctionController:CanExecuteSystemJump(self.JumpShopID)
  if canExecute then
    self.WidgetBinding.Btn_Shop_Visibility = UE.ESlateVisibility.Visible
  else
    self.WidgetBinding.Btn_Shop_Visibility = UE.ESlateVisibility.Collapsed
  end
  self.OnRecvPoolListDelegateID = self.GachaUISystem:RegisterOnPoolListUpdateDelegate(self, self.PoolInfoChange)
  self.OnRecvRebateClaimDelegateID = self.GachaModule:RegisterOnGachaRebateClaimDelegate(self, self.PoolInfoChange)
end

function UMG_GachaUI_Main:_RestoreWorldRenderingOnClose(Reason)
  if self.bWorldRenderingCloseHandled ~= false or _SP.OwningGameInstance == nil then
    return
  end
  _SP.OwningGameInstance:EnableWorldRendering()
  self.bWorldRenderingCloseHandled = true
  _SP.Logger.LogWithGFrameNumber("[Gacha][WorldRendering] Action=Enable Reason=%s Widget=%s", Reason, tostring(self.WidgetName))
end

function UMG_GachaUI_Main:OnHidden()
  self:_RestoreWorldRenderingOnClose("OnHidden")
  self:_ClearPendingExchange()
  self.CanExit = true
  if self.CountDownHandle then
    self.ViewModel:ClearTimer(self.CountDownHandle)
    self.CountDownHandle = nil
  end
  self:ClearCurrencyWidget()
  for k, v in pairs(self._GiftBtnClickHandle) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    self._GiftBtnClickHandle[k] = nil
  end
  if self.RedDotUIModule then
    for k, v in pairs(self.TabRedDotRegIDList) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(v)
      self.TabRedDotRegIDList[k] = nil
    end
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.OptionalItemRedDotRegID)
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.SelfSelectRedDotRegID)
  end
  for k, v in pairs(self._InPanelFlagList) do
    self._InPanelFlagList[k] = false
  end
  self.UMG_Common_CurrencyList = nil
  if self.OnRecvPoolListDelegateID then
    self.GachaUISystem:UnRegisterOnPoolListUpdateDelegate(self.OnRecvPoolListDelegateID)
    self.OnRecvPoolListDelegateID = nil
  end
  if self.OnRecvRebateClaimDelegateID then
    self.GachaModule:UnRegisterOnGachaRebateClaimDelegate(self.OnRecvRebateClaimDelegateID)
    self.OnRecvRebateClaimDelegateID = nil
  end
  if 0 ~= self.CurIndex then
    self.CurIndex = 0
  end
  for i = 1, #self.ValidPoolList do
    local Widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(i - 1)
    if Widget then
      Widget.IsSelected = false
      local args = {WidgetBP = Widget, AnimationName = "Unselect"}
      self:PlayUserWidgetAnimation(args)
    end
  end
  self.ClickTimeLast = nil
end

function UMG_GachaUI_Main:RefreshServerDrawData()
  if not self.PoolData then
    return
  end
  local PoolData = self.PoolData
  local PoolType = self.GachaUISystem:GetPoolType(PoolData.PoolID)
  local GachaType = self.GachaUISystem:GetGachaTypeShare(PoolData.PoolID)
  local IsNewbiePool = GachaType == _SP.DataManager.DataEnumTypeConfig.GachaType.Newbie
  if not IsNewbiePool then
    local LocID_Hint_DrawLeft, LocID_Hint_GuaranteedDrawLeft
    local IsGuaranteedDrawLeft = PoolData.SSRGuaranteedDrawLeft > 0
    local IsDrawLeft = PoolData.SSRDrawLeft > 0
    local BGWhite = 1 == self.GachaUISystem:GetBGWhite(PoolData.PoolID)
    if PoolType == self.ParentSubModule.SubModuleConfig.EPoolType.Character then
      if BGWhite then
        LocID_Hint_DrawLeft = self.ParentSubModule.SubModuleConfig.LocID.GetCharacterHint_White_View
        LocID_Hint_GuaranteedDrawLeft = self.ParentSubModule.SubModuleConfig.LocID.GetUpCharacterHint_White_View
      else
        LocID_Hint_DrawLeft = self.ParentSubModule.SubModuleConfig.LocID.GetCharacterHint_Black_View
        LocID_Hint_GuaranteedDrawLeft = self.ParentSubModule.SubModuleConfig.LocID.GetUpCharacterHint_Black_View
      end
    elseif PoolType == self.ParentSubModule.SubModuleConfig.EPoolType.Motive then
      if BGWhite then
        LocID_Hint_DrawLeft = self.ParentSubModule.SubModuleConfig.LocID.GetMotiveHint_White_View
        LocID_Hint_GuaranteedDrawLeft = self.ParentSubModule.SubModuleConfig.LocID.GetUpMotiveHint_White_View
      else
        LocID_Hint_DrawLeft = self.ParentSubModule.SubModuleConfig.LocID.GetMotiveHint_Black_View
        LocID_Hint_GuaranteedDrawLeft = self.ParentSubModule.SubModuleConfig.LocID.GetUpMotiveHint_Black_View
      end
    end
    if IsDrawLeft then
      self.WidgetBinding.Text_DrawProgressTitle_General_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      if LocID_Hint_DrawLeft then
        self:SetWidgetLuaBindingLocalizedText("Text_DrawProgressTitle_General_Text", LocID_Hint_DrawLeft, nil, PoolData.SSRDrawLeft)
      else
        _SP.Logger.LogWarn("UMG_GachaUI_Main:RefreshServerDrawData LocID_Hint_DrawLeft is nil!")
      end
    else
      self.WidgetBinding.Text_DrawProgressTitle_General_Visibility = UE.ESlateVisibility.Collapsed
      _SP.Logger.LogWarn("UMG_GachaUI_Main:RefreshServerDrawData PoolData.SSRDrawLeft <= 0! PoolData.PoolID %s" .. tostring(PoolData.PoolID))
    end
    if IsGuaranteedDrawLeft then
      self.WidgetBinding.HorizontalBox_0_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      if LocID_Hint_GuaranteedDrawLeft then
        self:SetWidgetLuaBindingLocalizedText("Text_DrawProgressTitle_Text", LocID_Hint_GuaranteedDrawLeft, nil, PoolData.SSRGuaranteedDrawLeft)
        if PoolData.SSRDrawLeft >= PoolData.SSRGuaranteedDrawLeft then
          self.WidgetBinding.Text_DrawProgressTitle_General_Visibility = UE.ESlateVisibility.Collapsed
        end
      else
        _SP.Logger.LogWarn("UMG_GachaUI_Main:RefreshServerDrawData LocID_Hint_GuaranteedDrawLeft is nil!")
      end
    else
      self.WidgetBinding.HorizontalBox_0_Visibility = UE.ESlateVisibility.Collapsed
    end
  else
    self.WidgetBinding.HorizontalBox_0_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Text_DrawProgressTitle_General_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function UMG_GachaUI_Main:RefreshClientDrawData()
  if not self.PoolData then
    return
  end
  local PoolData = self.PoolData
  local GachaType = self.GachaUISystem:GetGachaTypeShare(PoolData.PoolID)
  local IsNewbiePool = GachaType == _SP.DataManager.DataEnumTypeConfig.GachaType.Newbie
  local DrawOneVisibility = IsNewbiePool and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Btn_DrawOne_New_Visibility = DrawOneVisibility
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if ItemTableReader then
    local itemData = ItemTableReader:GetItemInfoById(PoolData.CurrencyID)
    if itemData then
      self.WidgetBP.Btn_DrawOne_New.Icon_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Btn_DrawTen_New.Icon_Currency:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.IconLoader:LoadIcon(itemData.Icon, self, self.OnLoadIconFinish, self.WidgetBP.Btn_DrawOne_New.Icon_Currency)
      self.IconLoader:LoadIcon(itemData.Icon, self, self.OnLoadIconFinish, self.WidgetBP.Btn_DrawTen_New.Icon_Currency)
    end
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_DrawOne_New_Text_Currency_Text", self.ParentSubModule.SubModuleConfig.LocID.CommonCost_View, nil, PoolData.SingleCost)
  self:SetWidgetLuaBindingLocalizedText("Btn_DrawTen_New_Text_Currency_Text", self.ParentSubModule.SubModuleConfig.LocID.CommonCost_View, nil, PoolData.MultiCost)
  self:SetWidgetLuaBindingLocalizedText("Btn_DrawOne_New_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.DrawCard_Btn, nil, self.ParentSubModule.SubModuleConfig.EPoolDrawCount.Single)
  self:SetWidgetLuaBindingLocalizedText("Btn_DrawTen_New_Text_Info_Text", self.ParentSubModule.SubModuleConfig.LocID.DrawCard_Btn, nil, self.ParentSubModule.SubModuleConfig.EPoolDrawCount.Multi)
  self:_UpdatePoolBgm(PoolData.PoolID)
  if IsNewbiePool then
    local CurrentDrawCount = tonumber(PoolData.AccumulateDrawCount) or 0
    local MaxDrawCount = tonumber(PoolData.MaxDrawCount) or 0
    if CurrentDrawCount >= MaxDrawCount then
      self.WidgetBP.Btn_DrawTen_New:WBPSetDisable(true)
      self:SetWidgetLuaBindingLocalizedText("Btn_DrawTen_New_Text_Info_Text", 1971000017)
      self.WidgetBinding.Btn_DrawTen_New_SizeBox_Currency_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.Corner_Discount_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.Btn_DrawTen_New_Btn_ClickArea_Visibility = UE.ESlateVisibility.Collapsed
    else
      self.WidgetBP.Btn_DrawTen_New:WBPSetDisable(false)
      self.WidgetBinding.Btn_DrawTen_New_SizeBox_Currency_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.Corner_Discount_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      local Discount = (1 - PoolData.MultiCost / self.ParentSubModule.SubModuleConfig.EPoolDrawCount.Multi) * 100
      self.WidgetBinding.Corner_Discount_Text_Discount_Text = string.format("-%.0f", Discount)
      self.WidgetBP.Corner_Discount.Text_Percen:SetText("%")
      self.WidgetBinding.Btn_DrawTen_New_Btn_ClickArea_Visibility = UE.ESlateVisibility.Visible
    end
  else
    self.WidgetBP.Btn_DrawTen_New:WBPSetDisable(false)
    self.WidgetBinding.Btn_DrawTen_New_SizeBox_Currency_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Corner_Discount_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_DrawTen_New_Btn_ClickArea_Visibility = UE.ESlateVisibility.Visible
  end
  if PoolData:HasRebate() then
    if self.RedDotUIModule then
      if self.OptionalItemRedDotRegID then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.OptionalItemRedDotRegID)
        self.OptionalItemRedDotRegID = nil
      end
      self.OptionalItemRedDotRegID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Gacha_Rebate, self.WidgetBP.UMG_GachaUI_Newbie_OptionalItem.UMG_Common_RedDot, PoolData.PoolID)
    end
    self.WidgetBinding.UMG_GachaUI_Newbie_OptionalItem_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local MaxRebateCountTrigger = self.GachaModule:GetMaxRebateCountTrigger(PoolData.PoolID)
    if MaxRebateCountTrigger <= PoolData.AccumulateDrawCount then
      self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Newbie_OptionalItem_Text_DrawProgressTitle_Text", 1971000023)
      self.WidgetBinding.UMG_GachaUI_Newbie_OptionalItem_VerticalBox_76_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.UMG_GachaUI_Newbie_OptionalItem_SizeBox_Visibility = UE.ESlateVisibility.Collapsed
      self.WidgetBinding.UMG_GachaUI_Newbie_OptionalItem_Ol_Num_Visibility = UE.ESlateVisibility.Collapsed
    else
      self.WidgetBinding.UMG_GachaUI_Newbie_OptionalItem_VerticalBox_76_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.UMG_GachaUI_Newbie_OptionalItem_SizeBox_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      self.WidgetBinding.UMG_GachaUI_Newbie_OptionalItem_Ol_Num_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      local RebateTierList = self.GachaModule:GetRebateTierList(PoolData.PoolID) or {}
      local ItemID, ItemCount, NextCountTrigger
      local CurrentRebateProgress = 0
      for i = 1, #RebateTierList do
        if PoolData.AccumulateDrawCount < RebateTierList[i].CountTrigger and RebateTierList[i].Rewards and RebateTierList[i].Rewards[1] then
          ItemID = RebateTierList[i].Rewards[1].ItemID
          ItemCount = RebateTierList[i].Rewards[1].ItemCount
          NextCountTrigger = RebateTierList[i].CountTrigger
          break
        end
      end
      for i = 1, #RebateTierList do
        if PoolData:IsRebateTierClaimed(RebateTierList[i].CountTrigger) then
          CurrentRebateProgress = CurrentRebateProgress + 1
        else
          break
        end
      end
      if ItemID then
        self.WidgetBinding.UMG_GachaUI_Newbie_OptionalItem_Text_Num_Text = string.format("x%.0f", ItemCount)
        self.WidgetBP.UMG_GachaUI_Newbie_OptionalItem.Img_Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
        local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
        local ItemConfig = nil ~= ItemTableReader and ItemTableReader:GetItemUIConfig(ItemID) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, ItemID)
        if ItemConfig and ItemConfig.Icon then
          self.IconLoader:LoadIcon(ItemConfig.Icon, self, self.OnLoadIconFinish, self.WidgetBP.UMG_GachaUI_Newbie_OptionalItem.Img_Icon)
        end
        self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Newbie_OptionalItem_Text_Num_Rate_Text", 1971000020, nil, CurrentRebateProgress, #RebateTierList)
        self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Newbie_OptionalItem_Text_DrawProgressTitle_Text", 1971000022, nil, NextCountTrigger - PoolData.AccumulateDrawCount)
      end
      local IsClaimable = 0 ~= PoolData:GetMaxClaimableRebateCount()
      local args = {
        WidgetBP = self.WidgetBP.UMG_GachaUI_Newbie_OptionalItem,
        AnimationName = "Receive",
        AnimationParams = {
          PlayMode = IsClaimable and 0 or 1
        }
      }
      self:PlayUserWidgetAnimation(args)
    end
  else
    self.WidgetBinding.UMG_GachaUI_Newbie_OptionalItem_Visibility = UE.ESlateVisibility.Collapsed
    if self.RedDotUIModule and self.OptionalItemRedDotRegID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.OptionalItemRedDotRegID)
      self.OptionalItemRedDotRegID = nil
    end
  end
  if PoolData:HasSelfSelect() and not PoolData:IsSelfSelectClaimed() then
    if self.RedDotUIModule then
      if self.SelfSelectRedDotRegID then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.SelfSelectRedDotRegID)
        self.SelfSelectRedDotRegID = nil
      end
      self.SelfSelectRedDotRegID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Gacha_SelfSelect, self.WidgetBP.UMG_GachaUI_Newbie_OptionalCharacter.UMG_Common_RedDot, PoolData.PoolID)
    end
    self.WidgetBinding.UMG_GachaUI_Newbie_OptionalCharacter_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    local IsSelfSelectClaimable = PoolData:IsSelfSelectClaimable()
    if IsSelfSelectClaimable then
      self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Newbie_OptionalCharacter_Text_DrawProgressTitle_Text", 1971000031)
    else
      self:SetWidgetLuaBindingLocalizedText("UMG_GachaUI_Newbie_OptionalCharacter_Text_DrawProgressTitle_Text", 1971000027, nil, PoolData.TakeSelfSelectDraws - PoolData.AccumulateDrawCount)
    end
    local args = {
      WidgetBP = self.WidgetBP.UMG_GachaUI_Newbie_OptionalCharacter,
      AnimationName = "Receive",
      AnimationParams = {
        PlayMode = IsSelfSelectClaimable and 0 or 1
      }
    }
    self:PlayUserWidgetAnimation(args)
  else
    self.WidgetBinding.UMG_GachaUI_Newbie_OptionalCharacter_Visibility = UE.ESlateVisibility.Collapsed
    if self.RedDotUIModule and self.SelfSelectRedDotRegID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.SelfSelectRedDotRegID)
      self.SelfSelectRedDotRegID = nil
    end
  end
end

function UMG_GachaUI_Main:RefPoolContent()
  self.CurPoolID = self.GachaUISystem:GetCurrentPoolID()
  self.PoolData = self.GachaModule:GetGachaPoolData(self.CurPoolID)
  if not self.PoolData then
    return
  end
  self:RefreshServerDrawData()
  self:RefreshClientDrawData()
end

function UMG_GachaUI_Main:PoolInfoChange()
  self:RefPoolContent()
end

function UMG_GachaUI_Main:UpdateCurrencyList()
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if not CurrencyController then
    _SP.Logger.LogWarn("UMG_GachaUI_Main:UpdateCurrencyList CurrencyController is nil!")
    return
  end
  local CurrencyItemList = self:_BuildCurrencyItemList()
  CurrencyController:SetCurrencyInfoList(CurrencyItemList)
end

function UMG_GachaUI_Main:_BuildCurrencyItemList()
  local CurrencyItemList = {}
  local CurrencyItemIDs = {}
  local AddedItemIDs = {}
  local BindDiamondID = _SP.DataManager.DataEnumTypeConfig.CurrencyType.BindDiamond
  local PaidDiamondID = _SP.DataManager.DataEnumTypeConfig.CurrencyType.RMBDiamond
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogError("UMG_GachaUI_Main:_BuildCurrencyItemList ItemTableReader is nil")
    return CurrencyItemList, CurrencyItemIDs
  end
  local CurrencyIDs = self.PoolData and self.PoolData.CurrencyIDs or {}
  for _, CurrencyID in ipairs(CurrencyIDs) do
    CurrencyID = tonumber(CurrencyID) or 0
    if CurrencyID ~= BindDiamondID and CurrencyID ~= PaidDiamondID then
      self:_AppendCurrencyItem(CurrencyItemList, CurrencyItemIDs, AddedItemIDs, ItemTableReader, CurrencyID, false)
    end
  end
  self:_AppendCurrencyItem(CurrencyItemList, CurrencyItemIDs, AddedItemIDs, ItemTableReader, BindDiamondID, true)
  self:_AppendCurrencyItem(CurrencyItemList, CurrencyItemIDs, AddedItemIDs, ItemTableReader, PaidDiamondID, true, self.OnGoToRecharge)
  return CurrencyItemList, CurrencyItemIDs
end

function UMG_GachaUI_Main:_AppendCurrencyItem(CurrencyItemList, CurrencyItemIDs, AddedItemIDs, ItemTableReader, CurrencyID, bShowAdd, Callback)
  CurrencyID = tonumber(CurrencyID) or 0
  if CurrencyID <= 0 or AddedItemIDs[CurrencyID] then
    return
  end
  if not ItemTableReader:GetItemInfoById(CurrencyID) then
    _SP.Logger.LogError("UMG_GachaUI_Main:_AppendCurrencyItem item data is invalid! CurrencyID:%s", tostring(CurrencyID))
    return
  end
  local Index = #CurrencyItemIDs + 1
  CurrencyItemIDs[Index] = CurrencyID
  CurrencyItemList[Index] = {
    ItemID = CurrencyID,
    bShowAddButton = bShowAdd,
    LuaObject = self,
    ButtonCallback = Callback
  }
  AddedItemIDs[CurrencyID] = true
end

function UMG_GachaUI_Main:ClearCurrencyWidget()
  if self.PopupModule == nil or nil == self.CurrencyCreateHandle then
    return
  end
  if self.UMG_Common_CurrencyList then
    _SP.UIManager:RemoveSelfFocusObserverView(self.WidgetBP.BottomLeft_Btns, self.UMG_Common_CurrencyList.WidgetBP.SPRichTextKey)
  end
  self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
  self.CurrencyCreateHandle = nil
  self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
end

function UMG_GachaUI_Main:OnClickAddCoin(ParamTab)
  if not self:CheckPoolValid() then
    return
  end
  local _, CurrencyItemIDs = self:_BuildCurrencyItemList()
  local args = {
    ItemListIds = CurrencyItemIDs,
    CurClickIndex = ParamTab.Index
  }
  self.PopupModule:OnShowPropsTips(args)
end

function UMG_GachaUI_Main:_UpdatePoolBgm(PoolID)
  local GachaTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_GachaTable, PoolID)
  if not GachaTableRow then
    _SP.Logger.LogCfgError("C_GachaTable", PoolID, nil, "UMG_GachaUI_Main:_UpdatePoolBgm C_GachaTable row not found! PoolID:%s", tostring(PoolID))
    return
  end
  local PoolAudioIDs = {}
  for _, AudioId in ipairs(GachaTableRow.AudioIDs or {}) do
    if AudioId and AudioId > 0 then
      table.insert(PoolAudioIDs, AudioId)
    end
  end
  if 0 == #PoolAudioIDs then
    _SP.Logger.LogWarn("UMG_GachaUI_Main:_UpdatePoolBgm C_GachaTable AudioIDs empty, use default. PoolID:%s", tostring(PoolID))
  end
  _SP.UIAudioManager:SetDetail("UMG_GachaUI_Main", PoolAudioIDs)
end

function UMG_GachaUI_Main:_OnGachaPerformStateChanged(bStart)
  if bStart then
    return
  end
  self:_UpdatePoolBgm(self.CurPoolID)
end

function UMG_GachaUI_Main:SetIndex(Index)
  local TargetPoolData = self.ValidPoolList[Index]
  if not TargetPoolData then
    _SP.Logger.LogWarn("[GachaUI] UMG_GachaUI_Main:SetIndex invalid Index:%s, CurIndex:%s", tostring(Index), tostring(self.CurIndex))
    return false
  end
  if not self.GachaUISystem:SetCurrentPoolID(TargetPoolData.PoolID) then
    _SP.Logger.LogFormat("[GachaUI] UMG_GachaUI_Main:SetIndex pool switch rejected Index:%s, PoolID:%s, CurPoolID:%s", tostring(Index), tostring(TargetPoolData.PoolID), tostring(self.CurPoolID))
    return false
  end
  if self.CurIndex ~= Index then
    local PrevPoolData = self.ValidPoolList[self.CurIndex]
    if PrevPoolData then
      local PoolID = PrevPoolData.PoolID
      local BGUMGName = self.GachaUISystem:GetUIBGUMGName(PoolID)
      local BGUMGNameLuaObject = self.ViewModel:GetWidgetLuaObject(BGUMGName)
      if BGUMGNameLuaObject then
        self.ViewModel:CloseWidget(BGUMGName)
        _SP.UIUtil.RemoveChildFromPanel(self.WidgetBP.Slot_PoolBg, BGUMGNameLuaObject.WidgetBP, BGUMGNameLuaObject.ControllerID)
        self._InPanelFlagList[self.CurIndex] = false
        local Widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(self.CurIndex - 1)
        if Widget then
          Widget.IsSelected = false
          local args = {
            WidgetBP = Widget,
            AnimationName = "Select2Unselect"
          }
          self:StopUserWidgetAnimation(Widget, "Unselect2Select")
          self:StopUserWidgetAnimation(Widget, "Select2Unselect")
          self:PlayUserWidgetAnimation(args)
        end
      else
        _SP.Logger.LogError("[GachaUI] UMG_GachaUI_Main:SetIndex BGUMGNameLuaObject is nil! BGUMGName: %s", tostring(BGUMGName))
      end
    end
    local bFirstOpen = 0 == self.CurIndex
    self.CurIndex = Index
    if self.ValidPoolList[self.CurIndex] then
      local PoolID = self.ValidPoolList[self.CurIndex].PoolID
      local BGUMGName = self.GachaUISystem:GetUIBGUMGName(PoolID)
      self.JumpActivityID = self.GachaUISystem:GetJumpActivityID(PoolID)
      if self.JumpActivityID then
        self.WidgetBinding.Btn_GachaTrail_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
      else
        self.WidgetBinding.Btn_GachaTrail_Visibility = UE.ESlateVisibility.Collapsed
      end
      local BGUMGNameLuaObject = self.ViewModel:GetWidgetLuaObject(BGUMGName)
      if BGUMGNameLuaObject then
        if not self._InPanelFlagList[self.CurIndex] then
          _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_PoolBg, self.WidgetBP, self.ControllerID, BGUMGNameLuaObject.WidgetBP, BGUMGNameLuaObject.ControllerID)
          self._InPanelFlagList[self.CurIndex] = true
        end
        BGUMGNameLuaObject:BindParentBP(self.WidgetBP)
        self.ViewModel:OpenWidget(BGUMGName)
        local Widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(self.CurIndex - 1)
        if Widget then
          Widget.IsSelected = true
          local args = {
            WidgetBP = Widget,
            AnimationName = "Unselect2Select"
          }
          self:StopUserWidgetAnimation(Widget, "Unselect2Select")
          self:StopUserWidgetAnimation(Widget, "Select2Unselect")
          self:PlayUserWidgetAnimation(args)
        end
      else
        _SP.Logger.LogError("[GachaUI] UMG_GachaUI_Main:SetIndex BGUMGNameLuaObject is nil! BGUMGName: %s", tostring(BGUMGName))
      end
      self:RefPoolContent()
      self:PlayAnimation("Swtich")
      if self.RedDotUIModule and not bFirstOpen then
        if PrevPoolData then
          self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Gacha_Tab, {
            PrevPoolData.PoolID
          })
        end
        self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Gacha_Tab, {PoolID})
      end
    end
    if self.CurIndex > 0 then
      self.WidgetBP.List_Tab:BP_SetSelectedItem(self.CurIndex - 1)
    end
    if bFirstOpen then
      _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
      _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_GachaTrail, 3, false)
    end
    self:UpdateCurrencyList()
  end
  return true
end

function UMG_GachaUI_Main:OnOpepartionPromptFinished()
  self.ListTabInitialized = true
  _SP.Logger.Log("UMG_GachaUI_Main:OnOpepartionPromptFinished CurIndex: %s", tostring(self.CurIndex))
  if self.CurIndex and self.CurIndex > 0 then
    self.WidgetBP.List_Tab:BP_SetSelectedItem(self.CurIndex - 1)
    _SP.UIManager:SwitchFocus(self.WidgetBP.List_Tab:GetEntryWidgetFromItem(self.CurIndex - 1))
  end
end

function UMG_GachaUI_Main:OnOpepartionPromptReleased(DeleID, Index, Widget)
  Index = Index + 1
  if self.RedDotUIModule and self.TabRedDotRegIDList[Index] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TabRedDotRegIDList[Index])
    self.TabRedDotRegIDList[Index] = nil
  end
  self:StopUserWidgetAnimation(Widget, "Loop")
end

function UMG_GachaUI_Main:OnOpepartionPromptInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogError("UMG_GachaUI_Main:OnOpepartionPromptInitialized Widgetis nil Index: %s", Index)
    return
  end
  if not self.ValidPoolList[Index] then
    _SP.Logger.LogError("UMG_GachaUI_Main:OnOpepartionPromptInitialized Widgetis nil Index: %s", Index)
    return
  end
  local PoolID = self.ValidPoolList[Index].PoolID
  local PageBgImg = self.GachaUISystem:GetPageBgImg(PoolID)
  local PageImg = self.GachaUISystem:GetPageImg(PoolID)
  local IsPermanent = self.GachaUISystem:GetIsPermanent(PoolID)
  local GachaType = self.GachaUISystem:GetGachaTypeShare(PoolID)
  if PageBgImg then
    Widget.Img_TabBg:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.IconLoader:LoadIcon(PageBgImg, self, self.OnLoadIconFinish, Widget.Img_TabBg)
  end
  if PageImg then
    Widget.Img_TabPortrait:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.IconLoader:LoadIcon(PageImg, self, self.OnLoadIconFinish, Widget.Img_TabPortrait)
  end
  if GachaType == _SP.DataManager.DataEnumTypeConfig.GachaType.LimitCharacter or GachaType == _SP.DataManager.DataEnumTypeConfig.GachaType.LimitMotive then
    Widget.Slot_TabNote:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_TabNote:SetActiveByTag("Normal")
    local TagWidget = Widget.Slot_TabNote:GetActiveChildWidget()
    if TagWidget and TagWidget.Text_TagName then
      TagWidget.Text_TagName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ActiveTag_View))
    end
  elseif GachaType == _SP.DataManager.DataEnumTypeConfig.GachaType.Newbie then
    Widget.Slot_TabNote:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_TabNote:SetActiveByTag("Newbie")
    local TagWidget = Widget.Slot_TabNote:GetActiveChildWidget()
    if TagWidget and TagWidget.Text_TagName then
      TagWidget.Text_TagName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.NewbieTag_View))
    end
  else
    Widget.Slot_TabNote:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self._GiftBtnClickHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._GiftBtnClickHandle[Index])
  end
  self._GiftBtnClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
    if not self.GachaUISystem:CheckPoolUnlocked(PoolID) then
      return
    end
    if self.PoolData and self.GachaUISystem:IsPoolUnlocked(self.CurPoolID) and not self:CheckPoolValid() then
      return
    end
    if not self.ListTabInitialized then
      _SP.Logger.LogWarn("UMG_GachaUI_Main:OnOpepartionPromptInitialized ListTabInitialized is false, ignore click")
      return
    end
    self:SetIndex(Index)
  end)
  if self.RedDotUIModule then
    if self.TabRedDotRegIDList[Index] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TabRedDotRegIDList[Index])
      self.TabRedDotRegIDList[Index] = nil
    end
    self.TabRedDotRegIDList[Index] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Gacha_Tab, Widget.UMG_Common_RedDot, PoolID)
  end
  if Index == #self.ValidPoolList then
    for i = 1, #self.ValidPoolList do
      if self.ValidPoolList[i].PoolID == self.CurPoolID then
        self:SetIndex(i)
        break
      end
    end
  end
end

function UMG_GachaUI_Main:OnLoadIconFinish(Texture, Widget)
  if not Texture then
    return
  end
  Widget:SetBrushFromTexture(Texture)
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function UMG_GachaUI_Main:DisableExitProcess()
  _SP.Logger.LogFormat("[Gacha] UMG_GachaUI_Main:DisableExitProcess")
  self.CanExit = false
  if self.CountDownHandle then
    self.ViewModel:ClearTimer(self.CountDownHandle)
    self.CountDownHandle = nil
  end
  self.CountDownHandle = self.ViewModel:StartTimer_Callback(self.ClickCDTime, self, self.EnableExitProcess, {})
end

function UMG_GachaUI_Main:EnableExitProcess()
  _SP.Logger.LogFormat("[Gacha] UMG_GachaUI_Main:EnableExitProcess")
  self.CanExit = true
end

function UMG_GachaUI_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  if not self.CanExit then
    _SP.Logger.LogFormat("[Gacha] UMG_GachaUI_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent \230\173\163\229\156\168\231\173\137\230\156\141\229\138\161\229\153\168\229\155\158\229\140\133\239\188\140\228\184\141\229\143\175\233\128\128\229\135\186")
    return
  end
  if self.RedDotUIModule and self.CurIndex > 0 and self.ValidPoolList[self.CurIndex] then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Gacha_Tab, {
      self.ValidPoolList[self.CurIndex].PoolID
    })
  end
  self.GachaUISystem:TryExitSystem()
end

function UMG_GachaUI_Main:CanOperate()
  return true
end

function UMG_GachaUI_Main:BindEvent_Btn_Shop_ButtonClickedEvent()
  if not self:CanOperate() then
    _SP.Logger.LogFormat("[Gacha] UMG_GachaUI_Main:BindEvent_Btn_Shop_ButtonClickedEvent CanOperate is false")
    return
  end
  if not self:CheckPoolValid() then
    return
  end
  self.GachaUISystem:TrackDataReport_Gacha_EnterByproductShop({
    gacha_id = self.CurPoolID,
    gacha_type = self.GachaUISystem:GetGachaTypeShare(self.CurPoolID)
  })
  _SP.SystemFunctionController:ExecuteSystemJump(self.JumpShopID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function UMG_GachaUI_Main:BindEvent_Btn_GachaDetail_ButtonClickedEvent()
  if not self:CanOperate() then
    _SP.Logger.LogFormat("[Gacha] UMG_GachaUI_Main:BindEvent_Btn_GachaDetail_ButtonClickedEvent CanOperate is false")
    return
  end
  if not self:CheckPoolValid() then
    return
  end
  self.GachaUISystem:TrackDataReport_Gacha_GachaDesc({
    gacha_id = self.CurPoolID,
    gacha_type = self.GachaUISystem:GetGachaTypeShare(self.CurPoolID)
  })
  self.ViewModel:OpenWidget("UMG_GachaUI_PoolDetail_Popup")
end

function UMG_GachaUI_Main:BindEvent_Btn_GachaHistory_ButtonClickedEvent()
  if not self:CheckPoolValid() then
    return
  end
  self.ViewModel:OpenWidget("UMG_GachaUI_DrawRecord_Popup")
end

function UMG_GachaUI_Main:OnGachaRecordURLReady(URL)
end

function UMG_GachaUI_Main:_CancelGachaRecordURLRequest()
end

function UMG_GachaUI_Main:BindEvent_Btn_GachaTrail_ButtonClickedEvent()
  if not self:CheckPoolValid() then
    return
  end
  if self.JumpActivityID and _SP.SystemFunctionController:CanExecuteSystemJump(self.JumpActivityID) then
    self.GachaUISystem:TrackDataReport_Gacha_TrialCharacter({
      gacha_id = self.CurPoolID,
      gacha_type = self.GachaUISystem:GetGachaTypeShare(self.CurPoolID),
      trial_character_id = -1
    })
    _SP.SystemFunctionController:ExecuteSystemJump(self.JumpActivityID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  else
    local popUpSubModule = self:GetOtherSubModule("Popup")
    if not popUpSubModule then
      _SP.Logger.LogError("UMG_GachaUI_Main:BindEvent_Btn_GachaTrail_ButtonClickedEvent popUpSubModule is nil")
      return
    end
    popUpSubModule:ShowToastWidgetByID(1971000042)
  end
end

function UMG_GachaUI_Main:BindEvent_Btn_DrawOne_New_ButtonClickedEvent()
  if not self:CanOperate() then
    _SP.Logger.LogFormat("[Gacha] UMG_GachaUI_Main:BindEvent_Btn_DrawOne_New_ButtonClickedEvent CanOperate is false")
    return
  end
  if not self.GachaUISystem:CheckPoolUnlocked(self.CurPoolID) then
    return
  end
  self.IsSingleCost = true
  local bDebt = self.GachaUISystem:CheckDebt()
  if bDebt then
    return
  end
  if not self:CheckPoolValid() then
    return
  end
  self:DrawCard()
end

function UMG_GachaUI_Main:BindEvent_Btn_DrawTen_New_ButtonClickedEvent()
  if not self:CanOperate() then
    _SP.Logger.LogFormat("[Gacha] UMG_GachaUI_Main:BindEvent_Btn_DrawTen_New_ButtonClickedEvent CanOperate is false")
    return
  end
  if not self.GachaUISystem:CheckPoolUnlocked(self.CurPoolID) then
    return
  end
  self.IsSingleCost = false
  local bDebt = self.GachaUISystem:CheckDebt()
  if bDebt then
    return
  end
  if not self:CheckPoolValid() then
    return
  end
  self:DrawCard()
end

function UMG_GachaUI_Main:Cancel()
  self:_ClearPendingExchange()
end

function UMG_GachaUI_Main:_ClearItemExchangeDelegate()
  if self.BindID_OnExchangeItemCompleted and self.ItemExchangeModule then
    self.ItemExchangeModule:UnRegisterOnItemExchangeCompleteDelegate(self.BindID_OnExchangeItemCompleted)
  end
  self.BindID_OnExchangeItemCompleted = nil
end

function UMG_GachaUI_Main:_ClearPendingExchange()
  self:_ClearItemExchangeDelegate()
  if self.GachaUISystem then
    self.GachaUISystem:UnblockExchangePopup()
  end
  self._PendingExchange = nil
end

function UMG_GachaUI_Main:_SetPendingExchange(Stage, SourceItemID, SourceItemCount, TargetItemID, TargetItemCount, DrawCount)
  self:_ClearPendingExchange()
  self._PendingExchange = {
    Stage = Stage,
    SourceItemID = SourceItemID,
    SourceItemCount = SourceItemCount,
    TargetItemID = TargetItemID,
    TargetItemCount = TargetItemCount,
    DrawCount = DrawCount
  }
end

function UMG_GachaUI_Main:_TryStartPendingExchange()
  local Context = self._PendingExchange
  if not Context or not self.ItemExchangeModule then
    _SP.Logger.LogError("UMG_GachaUI_Main:_TryStartPendingExchange pending context or ItemExchangeModule is nil")
    return false
  end
  self:_ClearItemExchangeDelegate()
  self.BindID_OnExchangeItemCompleted = self.ItemExchangeModule:RegisterOnItemExchangeCompleteDelegate(self, self.OnItemExchangeCompleted)
  local bSent = self.ItemExchangeModule:TryExchangeItem(Context.TargetItemID, Context.TargetItemCount, Context.SourceItemID, true)
  if not bSent then
    _SP.Logger.LogError("UMG_GachaUI_Main:_TryStartPendingExchange failed! Stage:%s SourceItemID:%s SourceItemCount:%s TargetItemID:%s TargetItemCount:%s", tostring(Context.Stage), tostring(Context.SourceItemID), tostring(Context.SourceItemCount), tostring(Context.TargetItemID), tostring(Context.TargetItemCount))
    self:_ClearPendingExchange()
    return false
  end
  self:DisableExitProcess()
  return true
end

function UMG_GachaUI_Main:_GetLocalizedItemName(ItemID)
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogError("UMG_GachaUI_Main:_GetLocalizedItemName ItemTableReader is nil! ItemID:%s", tostring(ItemID))
    return nil
  end
  local ItemData = ItemTableReader:GetItemInfoById(ItemID)
  local ItemNameID = ItemData and (ItemData.NameID or ItemData.Name)
  if not ItemNameID then
    _SP.Logger.LogError("UMG_GachaUI_Main:_GetLocalizedItemName item data or name is invalid! ItemID:%s", tostring(ItemID))
    return nil
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(ItemNameID)
end

function UMG_GachaUI_Main:_ShowBindDiamondNotEnoughFallback()
  self:_ClearPendingExchange()
  if not self.PopupModule then
    _SP.Logger.LogError("UMG_GachaUI_Main:_ShowBindDiamondNotEnoughFallback PopupModule is nil")
    return
  end
  self.PopupModule:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.Cash_Title),
    content = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.BindDiamondNotEnough_View),
    confirmCallBack = self.Cancel,
    closeCallBack = self.Cancel,
    luaObject = self
  })
end

function UMG_GachaUI_Main:_ShowPaidDiamondExchangeConfirm(BindDiamondShortage, DrawCount)
  local CurrencyType = _SP.DataManager.DataEnumTypeConfig.CurrencyType
  local bHasConfig, ExchangeData = self.ItemExchangeModule:GetExchangeItemCost(CurrencyType.BindDiamond)
  local BatchTargetCount = ExchangeData and (tonumber(ExchangeData.TargetItemCount) or 0) or 0
  local BatchCostCount = ExchangeData and (tonumber(ExchangeData.CostItemCount) or 0) or 0
  if not (bHasConfig and ExchangeData) or ExchangeData.TargetItemID ~= CurrencyType.BindDiamond or ExchangeData.CostItemID ~= CurrencyType.RMBDiamond or BatchTargetCount <= 0 or BatchCostCount <= 0 then
    _SP.Logger.LogError("UMG_GachaUI_Main:_ShowPaidDiamondExchangeConfirm invalid exchange config! TargetItemID:%s CostItemID:%s TargetItemCount:%s CostItemCount:%s", tostring(ExchangeData and ExchangeData.TargetItemID), tostring(ExchangeData and ExchangeData.CostItemID), tostring(ExchangeData and ExchangeData.TargetItemCount), tostring(ExchangeData and ExchangeData.CostItemCount))
    self:_ShowBindDiamondNotEnoughFallback()
    return
  end
  local ExchangeTimes = math.ceil(BindDiamondShortage / BatchTargetCount)
  local TargetBindDiamondCount = ExchangeTimes * BatchTargetCount
  local RequiredPaidDiamondCount = ExchangeTimes * BatchCostCount
  local BindDiamondName = self:_GetLocalizedItemName(CurrencyType.BindDiamond)
  local PaidDiamondName = self:_GetLocalizedItemName(CurrencyType.RMBDiamond)
  if not BindDiamondName or not PaidDiamondName then
    self:_ShowBindDiamondNotEnoughFallback()
    return
  end
  self:_SetPendingExchange(self.ParentSubModule.SubModuleConfig.ExchangeStage.PaidToBindDiamond, CurrencyType.RMBDiamond, RequiredPaidDiamondCount, CurrencyType.BindDiamond, TargetBindDiamondCount, DrawCount)
  local ContentTemplate = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.PaidToBindDiamondConfirm_View)
  local ContentText = UE.USPFunctionLibrary.FormatText_CPP(ContentTemplate, BindDiamondName, RequiredPaidDiamondCount, PaidDiamondName, TargetBindDiamondCount, BindDiamondName)
  self.PopupModule:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.Cash_Title),
    content = ContentText,
    confirmCallBack = self.OnConfirmPaidDiamondExchange,
    cancelCallBack = self.Cancel,
    closeCallBack = self.Cancel,
    luaObject = self
  })
end

function UMG_GachaUI_Main:_ShowRechargeConfirm()
  local PaidDiamondID = _SP.DataManager.DataEnumTypeConfig.CurrencyType.RMBDiamond
  local PaidDiamondName = self:_GetLocalizedItemName(PaidDiamondID)
  self:_ClearPendingExchange()
  if not PaidDiamondName then
    return
  end
  local ContentTemplate = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.PaidDiamondRechargeConfirm_View)
  local ContentText = UE.USPFunctionLibrary.FormatText_CPP(ContentTemplate, PaidDiamondName)
  self.PopupModule:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.Cash_Title),
    content = ContentText,
    confirmCallBack = self.OnGoToRecharge,
    cancelCallBack = self.Cancel,
    closeCallBack = self.Cancel,
    luaObject = self
  })
end

function UMG_GachaUI_Main:OnConfirmPaidDiamondExchange()
  local Context = self._PendingExchange
  if not Context or Context.Stage ~= self.ParentSubModule.SubModuleConfig.ExchangeStage.PaidToBindDiamond then
    _SP.Logger.LogError("UMG_GachaUI_Main:OnConfirmPaidDiamondExchange pending context is invalid")
    self:_ClearPendingExchange()
    return
  end
  if not self.GachaUISystem:CheckPoolUnlocked(self.CurPoolID) then
    self:_ClearPendingExchange()
    return
  end
  local CurrentPaidDiamondCount = tonumber(self.PlayerDetailDataModule:GetItemCount(Context.SourceItemID)) or 0
  if CurrentPaidDiamondCount < Context.SourceItemCount then
    self:_ShowRechargeConfirm()
    return
  end
  self:_TryStartPendingExchange()
end

function UMG_GachaUI_Main:OnGoToRecharge()
  self:_ClearPendingExchange()
  _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
    _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney,
    nil
  }, false)
end

function UMG_GachaUI_Main:_GetTotalGachaCurrencyCount(CurrencyIDs)
  if type(CurrencyIDs) ~= "table" then
    return 0
  end
  local TotalCurrencyCount = 0
  local CheckedItemIDs = {}
  for _, CurrencyID in ipairs(CurrencyIDs) do
    CurrencyID = tonumber(CurrencyID) or 0
    if CurrencyID > 0 and not CheckedItemIDs[CurrencyID] then
      CheckedItemIDs[CurrencyID] = true
      local ItemCount = math.max(tonumber(self.PlayerDetailDataModule:GetItemCount(CurrencyID)) or 0, 0)
      TotalCurrencyCount = TotalCurrencyCount + ItemCount
    end
  end
  return TotalCurrencyCount
end

function UMG_GachaUI_Main:DrawCard()
  if not self.GachaUISystem:CheckPoolUnlocked(self.CurPoolID) then
    return
  end
  if self.ClickTimeLast then
    local ClickTimeDiff = os.time() - self.ClickTimeLast
    if ClickTimeDiff < self.ClickCDTime then
      self.bInClickCD = true
    else
      self.bInClickCD = false
      self.ClickTimeLast = os.time()
    end
  else
    self.ClickTimeLast = os.time()
    self.bInClickCD = false
  end
  if self.bInClickCD then
    self.PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.GachaCD)
    _SP.Logger.LogWarn("[Gacha] UMG_GachaUI_Main:DrawCard is in click CD!")
    return
  end
  if self.PoolData then
    self.bInClickCD = true
    self.GachaUISystem:TrackDataReport_Gacha_Gacha({
      gacha_id = self.CurPoolID,
      gacha_type = self.GachaUISystem:GetGachaTypeShare(self.CurPoolID)
    })
    local DrawCount = self.IsSingleCost and 1 or 10
    local DrawCost = self.IsSingleCost and self.PoolData.SingleCost or self.PoolData.MultiCost
    local bCanDoGacha, GachaCheckResult = self.GachaModule:CanDoGacha(self.CurPoolID, DrawCount)
    if not bCanDoGacha then
      if GachaCheckResult == _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.CostNotEnough then
        local GachaMoneyCount = self:_GetTotalGachaCurrencyCount(self.PoolData.CurrencyIDs)
        local RealNeedGachaMoneyCount = DrawCost - GachaMoneyCount
        if RealNeedGachaMoneyCount <= 0 then
          _SP.Logger.LogError("UMG_GachaUI_Main:DrawCard RealNeedGachaMoneyCount invalid! RealNeedGachaMoneyCount:%s", tostring(RealNeedGachaMoneyCount))
          return
        end
        local bHasConfig, ExchangeData = self.ItemExchangeModule:GetExchangeItemCost(self.PoolData.CurrencyID)
        local BatchTargetCount = ExchangeData and (tonumber(ExchangeData.TargetItemCount) or 0) or 0
        local BatchCostCount = ExchangeData and (tonumber(ExchangeData.CostItemCount) or 0) or 0
        local BindDiamondID = _SP.DataManager.DataEnumTypeConfig.CurrencyType.BindDiamond
        if not (bHasConfig and ExchangeData) or ExchangeData.TargetItemID ~= self.PoolData.CurrencyID or ExchangeData.CostItemID ~= BindDiamondID or BatchTargetCount <= 0 or BatchCostCount <= 0 then
          _SP.Logger.LogError("UMG_GachaUI_Main:DrawCard invalid ticket exchange config! TargetItemID:%s CostItemID:%s TargetItemCount:%s CostItemCount:%s", tostring(ExchangeData and ExchangeData.TargetItemID), tostring(ExchangeData and ExchangeData.CostItemID), tostring(ExchangeData and ExchangeData.TargetItemCount), tostring(ExchangeData and ExchangeData.CostItemCount))
          return
        end
        local ExchangeTimes = math.ceil(RealNeedGachaMoneyCount / BatchTargetCount)
        local NeedGachaMoneyCount = ExchangeTimes * BatchTargetCount
        local NeedBindDiamondCount = ExchangeTimes * BatchCostCount
        local GachaMoneyName = self:_GetLocalizedItemName(self.PoolData.CurrencyID)
        local BindDiamondName = self:_GetLocalizedItemName(BindDiamondID)
        if not GachaMoneyName or not BindDiamondName then
          return
        end
        self:_SetPendingExchange(self.ParentSubModule.SubModuleConfig.ExchangeStage.GachaTicket, BindDiamondID, NeedBindDiamondCount, self.PoolData.CurrencyID, NeedGachaMoneyCount, DrawCount)
        local ContentTemplate = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.CurrencyNotEnough_View)
        local ContentText = UE.USPFunctionLibrary.FormatText_CPP(ContentTemplate, GachaMoneyName, NeedBindDiamondCount, BindDiamondName, NeedGachaMoneyCount, GachaMoneyName)
        self.PopupModule:OnOpenDialog({
          title = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.Cash_Title),
          content = ContentText,
          confirmCallBack = self.CashCurrency,
          cancelCallBack = self.Cancel,
          closeCallBack = self.Cancel,
          luaObject = self
        })
      elseif GachaCheckResult == _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.BagSlotNotEnough then
        self.GachaUISystem:TrackDataReport_BagLimitIntercept()
        self.PopupModule:OnOpenDialog({
          title = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.BagFull_Title) or "",
          content = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.BagFull_Content) or "",
          isNotShowClose = true
        })
      elseif GachaCheckResult == _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.MaxDrawCountExceeded then
        _SP.Logger.LogFormat("UMG_GachaUI_Main:DrawCard max draw count exceeded! PoolID: %s, DrawCount: %s, AccumulateDrawCount: %s, MaxDrawCount: %s", self.CurPoolID, DrawCount, self.PoolData.AccumulateDrawCount, self.PoolData.MaxDrawCount)
      else
        _SP.Logger.LogWarn("UMG_GachaUI_Main:DrawCard unhandled GachaCheckResult: %s, PoolID: %s, DrawCount: %s", GachaCheckResult, self.CurPoolID, DrawCount)
      end
    else
      local bSuccess = self.GachaUISystem:TryStartDrawCard(self.CurPoolID, DrawCount)
      if bSuccess then
        self:DisableExitProcess()
      end
    end
  else
    _SP.Logger.LogError("UMG_GachaUI_Main:DrawCard self.PoolData is nil!")
  end
end

function UMG_GachaUI_Main:CashCurrency()
  local Context = self._PendingExchange
  if not Context or Context.Stage ~= self.ParentSubModule.SubModuleConfig.ExchangeStage.GachaTicket then
    _SP.Logger.LogError("UMG_GachaUI_Main:CashCurrency pending context is invalid")
    self:_ClearPendingExchange()
    return
  end
  if not self.GachaUISystem:CheckPoolUnlocked(self.CurPoolID) then
    self:_ClearPendingExchange()
    return
  end
  local CurrentBindDiamondCount = tonumber(self.PlayerDetailDataModule:GetItemCount(Context.SourceItemID)) or 0
  if CurrentBindDiamondCount < Context.SourceItemCount then
    self:_ShowPaidDiamondExchangeConfirm(Context.SourceItemCount - CurrentBindDiamondCount, Context.DrawCount)
    return
  end
  local CurrentTicketID = self.PoolData and tonumber(self.PoolData.CurrencyID) or 0
  local TargetTicketID = tonumber(Context.TargetItemID) or 0
  local bShouldBlockExchangePopup = CurrentTicketID > 0 and TargetTicketID == CurrentTicketID
  if bShouldBlockExchangePopup then
    self.GachaUISystem:BlockExchangePopup()
  end
  self:_TryStartPendingExchange()
end

function UMG_GachaUI_Main:OnItemExchangeCompleted(Result, SourceItemID, SourceItemCount, TargetItemID, TargetItemCount)
  _SP.Logger.LogWarn("UMG_GachaUI_Main:OnItemExchangeCompleted Result: %s, SourceItemID: %s, SourceItemCount: %s, TargetItemID: %s, TargetItemCount: %s", Result, SourceItemID, SourceItemCount, TargetItemID, TargetItemCount)
  local Context = self._PendingExchange
  if not Context or SourceItemID ~= Context.SourceItemID or SourceItemCount ~= Context.SourceItemCount or TargetItemID ~= Context.TargetItemID or TargetItemCount ~= Context.TargetItemCount then
    _SP.Logger.LogWarn("UMG_GachaUI_Main:OnItemExchangeCompleted param invalid!")
    return
  end
  local Stage = Context.Stage
  local DrawCount = Context.DrawCount
  self:_ClearPendingExchange()
  if Stage == self.ParentSubModule.SubModuleConfig.ExchangeStage.GachaTicket then
    if 0 ~= Result then
      return
    end
    local bSuccess = self.GachaUISystem:TryStartDrawCard(self.CurPoolID, DrawCount)
    if bSuccess then
      self:DisableExitProcess()
    end
  elseif 0 == Result and Stage == self.ParentSubModule.SubModuleConfig.ExchangeStage.PaidToBindDiamond then
    _SP.SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", {
      {id = TargetItemID, num = TargetItemCount}
    }, "ObtainItemsUI")
  end
end

function UMG_GachaUI_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function UMG_GachaUI_Main:CheckPoolValid()
  if not self.PoolData then
    _SP.Logger.LogError("UMG_GachaUI_Main:CheckPoolValid self.PoolData is nil!")
    return false
  end
  if not self.GachaUISystem:CheckPoolUnlocked(self.CurPoolID) then
    return false
  end
  local GachaType = self.GachaUISystem:GetGachaTypeShare(self.PoolData.PoolID)
  local IsNewbiePool = GachaType == _SP.DataManager.DataEnumTypeConfig.GachaType.Newbie
  if IsNewbiePool then
    return true
  end
  local DrawCount = self.IsSingleCost and 1 or 10
  local bCanDoGacha, GachaCheckResult = self.GachaModule:CanDoGacha(self.CurPoolID, DrawCount)
  if not bCanDoGacha and (GachaCheckResult == _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.PoolExpired or GachaCheckResult == _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.PoolInvalid or GachaCheckResult == _SP.DataManager.DataEnumTypeConfig.GachaCheckResult.PoolNotExist) then
    self.PopupModule:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.LocID.PoolInfoChanged)
    self.GachaUISystem:OnRecvPoolList()
    if self.ValidPoolList[self.CurIndex] then
      local PoolID = self.ValidPoolList[self.CurIndex].PoolID
      local BGUMGName = self.GachaUISystem:GetUIBGUMGName(PoolID)
      local BGUMGNameLuaObject = self.ViewModel:GetWidgetLuaObject(BGUMGName)
      if BGUMGNameLuaObject then
        self.ViewModel:CloseWidget(BGUMGName)
        _SP.UIUtil.RemoveChildFromPanel(self.WidgetBP.Slot_PoolBg, BGUMGNameLuaObject.WidgetBP, BGUMGNameLuaObject.ControllerID)
        self._InPanelFlagList[self.CurIndex] = false
        local Widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(self.CurIndex - 1)
        if Widget then
          Widget.IsSelected = false
          local args = {
            WidgetBP = Widget,
            AnimationName = "Select2Unselect"
          }
          self:StopUserWidgetAnimation(Widget, "Unselect2Select")
          self:StopUserWidgetAnimation(Widget, "Select2Unselect")
          self:PlayUserWidgetAnimation(args)
        end
      else
        _SP.Logger.LogError("[GachaUI] UMG_GachaUI_Main:CheckPoolValid BGUMGNameLuaObject is nil! BGUMGName: %s", tostring(BGUMGName))
      end
    end
    self.CurIndex = 0
    self.ValidPoolList = self.GachaUISystem:GetValidPoolList()
    local DefaultPoolID = self.GachaUISystem:GetDefaultPoolID()
    if DefaultPoolID > 0 then
      self.GachaUISystem:SetCurrentPoolID(DefaultPoolID)
    end
    self:RefPoolContent()
    self.WidgetBP.List_Tab:BP_ResetItems(#self.ValidPoolList)
    return false
  end
  return true
end

function UMG_GachaUI_Main:OptionalItemClick()
  self.ViewModel:OpenWidget("UMG_GachaUI_DrawRewards_Popup")
end

function UMG_GachaUI_Main:SelfSelectClick()
  self.GachaUISystem:OpenSelfSelectGift(self.CurPoolID)
end

return UMG_GachaUI_Main

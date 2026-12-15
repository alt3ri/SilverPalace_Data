local c_UMG_WP_Hilbert_Souvenir_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_Hilbert_Souvenir_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Empty2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.ViewBuildEntry = self:GetSubModuleSystem("ViewBuildEntry")
  self.WantedPosterUIDispatcherModule = self.ParentSubModule:GetOtherSubModule("WantedPosterUIDispatcher")
  self.WidgetBP.UMG_Tab_PC.List_Tab:ClearItems()
  self.WidgetBP.UMG_Tab_Moblie.List_Tab:ClearItems()
  self.TabList = self.WidgetBP.UMG_Tab_PC.List_Tab
  self.TabIcons = {}
  self.TabIconBindings = {}
  self.TabIconBindEvents = {}
  self.TabAmount = #self.ParentSubModule.SubModuleConfig.TabIconPath
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TabListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryInitialized, self, self.OnTabListEntryInitialized)
  self.TabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryReleased, self, self.OnTabListEntryReleased)
  self.TabListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabList.BP_OnListInitFinished, self, self.OnTabListInitFinished)
  self.ListCurrencyInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Bless.BP_OnEntryInitialized, self, self.OnListBlessEntryInitialized)
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.CurrencyCreateHandle = nil
  self.BlessingItemList = self.WidgetBP.List_Bless
  self.ImgTable = {}
  self.PlayerRelicIDList = {}
  self.BlessingItemListBindEvents = {}
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if not self.PlatformUIModule then
    _SP.Logger.LogWarn("c_UMG_WP_Hilbert_Souvenir_V2 : PlatformUIModule is nil")
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListCurrencyInitHandle)
  self:UnRegisterUniFallViewHandles()
  self:UnRegisterTabIconBindings()
  self:ClearBlessingItemListEvents()
  self.WidgetBP.List_Bless:ClearItems()
  for k, v in pairs(self.ImgTable) do
    _SP.LoadManager:ReleaseLoadHandle(v)
  end
  self.ImgTable = {}
  self.PlayerRelicIDList = {}
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnShow()
  if self.TabAmount > 0 then
    self.TabList:BP_SetListItems(self.TabAmount)
  end
  self:CreateCurrencyWidget()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnHidden()
  self:ClearCurrencyWidget()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnTabListEntryInitialized(delegateID, Index, Widget)
  local TabIndex = Index + 1
  local TabIconPaths = self.ParentSubModule.SubModuleConfig.TabIconPath
  local IconPath = TabIconPaths[TabIndex]
  if not IconPath then
    return
  end
  Widget:PlayAnimation(Widget.Select_Out, Widget.Select_Out:GetEndTime())
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadTabIcon, TabIndex)
  self:BindTabIconEvent(TabIndex, Widget)
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnTabListEntryReleased(delegateID, Index, Widget)
  local TabIndex = Index + 1
  self:ClearTabIconBindEvent(TabIndex)
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnTabListInitFinished()
  local SelectedTabIndex = self.ViewBuildEntry:GetSelectedTabIndex()
  local StartUpArgs = self.ViewBuildEntry:GetStartUpArgs()
  local StartUpTab = math.max(StartUpArgs.Page or 1, 1)
  if SelectedTabIndex < 0 then
    self:DoClickTab(StartUpTab, false)
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnLoadTabIcon(Texture, IconIndex)
  local Widget = self.TabList:GetEntryWidgetFromItem(IconIndex - 1)
  Widget:WBPSetIcon(Texture)
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnTabClicked(delegateID, Index)
  self:DoClickTab(Index, true)
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnTabHovered(delegateID, Index)
  local SelectedTabIndex = self.ViewBuildEntry:GetSelectedTabIndex()
  if SelectedTabIndex == Index then
    return
  end
  local TabItem = self.TabList:GetEntryWidgetFromItem(Index - 1)
  TabItem:PlayAnimation(TabItem.Hover)
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnTabUnHovered(delegateID, Index)
  local SelectedTabIndex = self.ViewBuildEntry:GetSelectedTabIndex()
  if SelectedTabIndex == Index then
    return
  end
  local TabItem = self.TabList:GetEntryWidgetFromItem(Index - 1)
  TabItem:PlayAnimation(TabItem.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
end

function c_UMG_WP_Hilbert_Souvenir_V2:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewBuildEntry:TryExitSystem()
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnCurrencyWidgetClicked(args)
  local Popup = self:GetOtherSubModule("Popup")
  if not (Popup and args) or not args.ItemID then
    _SP.Logger.LogWarn("c_UMG_BagConsumeItemPop : Popup is nil")
    return
  end
  local ItemListIds = {
    args.ItemID
  }
  local PopupArgs = {ItemListIds = ItemListIds, CurClickIndex = 1}
  Popup:OnShowPropsTips(PopupArgs)
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnShowCurrencyWidget()
  local UMG_Common_CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  local WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if not UMG_Common_CurrencyList or not WantedPosterGameplayModule then
    return
  end
  local CurrencyID = WantedPosterGameplayModule:GetWPCurrencyID()
  if not CurrencyID then
    return
  end
  local currencyItemList = {}
  currencyItemList[1] = {
    currencyID = CurrencyID,
    isShowAdd = false,
    luaObject = self,
    Callback = self.OnCurrencyWidgetClicked,
    args = {ItemID = CurrencyID}
  }
  UMG_Common_CurrencyList:OnShowListCurrencyByItemIDs(currencyItemList)
  UMG_Common_CurrencyList.WidgetBP.ListCurrency.bEnableLeftClickScrolling = false
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Slot_Currency_1, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
end

function c_UMG_WP_Hilbert_Souvenir_V2:CreateCurrencyWidget()
  if self.PopupModule then
    self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
    self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_WP_Hilbert_Souvenir_V2:OnShow popup is nil")
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:ClearTabIconBindEvents()
  for TabIndex, _ in pairs(self.TabIconBindEvents) do
    self:ClearTabIconBindEvent(TabIndex)
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:ClearTabIconBindEvent(TabIndex)
  local TabIconBindEvent = self.TabIconBindEvents[TabIndex]
  if _SP.SPUtil.CountTableNum(TabIconBindEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabIconBindEvent.OnIconClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabIconBindEvent.OnIconHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabIconBindEvent.OnIconUnHovered)
  end
  self.TabIconBindEvents[TabIndex] = nil
end

function c_UMG_WP_Hilbert_Souvenir_V2:BindTabIconEvent(TabIndex, Widget)
  self:ClearTabIconBindEvent(TabIndex)
  if not self.TabIconBindEvents[TabIndex] then
    self.TabIconBindEvents[TabIndex] = {}
  end
  self.TabIconBindEvents[TabIndex] = {
    OnIconClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabClicked, TabIndex),
    OnIconHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnTabHovered, TabIndex),
    OnIconUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, self.OnTabUnHovered, TabIndex)
  }
end

function c_UMG_WP_Hilbert_Souvenir_V2:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:RegisterUniFallViewHandles()
  self.TabListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryInitialized, self, self.OnTabListEntryInitialized)
  self.TabListReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabList.BP_OnEntryReleased, self, self.OnTabListEntryReleased)
end

function c_UMG_WP_Hilbert_Souvenir_V2:UnRegisterUniFallViewHandles()
  if self.TabListHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListHandle)
    self.TabListHandle = nil
  end
  if self.TabListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListReleaseHandle)
    self.TabListReleaseHandle = nil
  end
  if self.TabListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListInitFinishedHandle)
    self.TabListInitFinishedHandle = nil
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:UnRegisterTabIconBindings()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:ClearTabIconBindEvents()
end

function c_UMG_WP_Hilbert_Souvenir_V2:ClearTabIconCache()
  self.TabIcons = {}
end

function c_UMG_WP_Hilbert_Souvenir_V2:RestoreTabIconBindingRecords()
  self.TabIconBindings = {}
  self.TabIconBindEvents = {}
end

function c_UMG_WP_Hilbert_Souvenir_V2:DoClickTab(Index, bPlayAudio)
  if bPlayAudio then
  end
  local selectedTabIndex = self.ViewBuildEntry:GetSelectedTabIndex()
  if selectedTabIndex and selectedTabIndex >= 0 and selectedTabIndex ~= Index then
    local preSelectTab = self.TabList:GetEntryWidgetFromItem(selectedTabIndex - 1)
    if preSelectTab then
      preSelectTab:WBPSetSelect(false)
    end
  end
  local currSelectTab = self.TabList:GetEntryWidgetFromItem(Index - 1)
  if currSelectTab then
    currSelectTab:WBPSetSelect(true)
  end
  self.ViewBuildEntry:SetSelectedTabIndex(Index)
  local PageInfo = self.ViewBuildEntry:GetSubPageInfo(Index)
  local PageName = PageInfo and PageInfo.PageName or nil
  if nil ~= PageName then
    if type(PageName) == "string" then
      self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", PageName)
    elseif type(PageName) == "number" then
      self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", PageName)
    end
  end
  if 1 == Index then
    self:ShowPlayerBlessing()
  elseif 2 == Index then
    self:ShowBlessingBuild_Relic()
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
    return self:TryChangeTabIndex(-1)
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB then
    return self:TryChangeTabIndex(1)
  end
  return false
end

function c_UMG_WP_Hilbert_Souvenir_V2:TryChangeTabIndex(Delta)
  local NowIndex = self.ViewBuildEntry:GetSelectedTabIndex()
  local NewIndex = NowIndex + Delta
  if NewIndex < 1 then
    NewIndex = 1
  elseif NewIndex > self.TabAmount then
    NewIndex = self.TabAmount
  end
  if NewIndex == NowIndex then
    return false
  else
    self:DoClickTab(NewIndex, true)
    return true
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
  else
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:ShowBlessingBuild_Relic()
  self.WidgetBP.SPTextBlock_Empty2:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000107))
  self:CheckShowListCurrency()
end

function c_UMG_WP_Hilbert_Souvenir_V2:CheckShowListCurrency()
  self.PlayerRelicIDList = self.ViewBuildEntry:GetPlayerRelicIDList()
  local SwitchIndex = #self.PlayerRelicIDList > 0 and 0 or 1
  self.WidgetBP.WidgetSwitcher_State:SetActiveWidgetIndex(SwitchIndex)
  if #self.PlayerRelicIDList > 0 then
    self.WidgetBP.List_Bless:BP_SetListItems(#self.PlayerRelicIDList)
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnLoadRelicImage(DeleID, Image, Widget, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_BW_WPUI_blessingBuild_Relic:OnLoadRelicImage load failed, DelegateID=%s, ErrorCode=%s", tostring(DeleID), tostring(ErrorCode))
    return
  end
  if Widget and Image then
    Widget:SetBrushFromTexture(Image)
  else
    _SP.Logger.LogError("c_UMG_BW_WPUI_blessingBuild_Relic:OnLoadRelicImage Widget or Image is nil, DelegateID=%s", tostring(DeleID))
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnListBlessEntryInitialized(delegateID, Index, Widget)
  local selectedTabIndex = self.ViewBuildEntry:GetSelectedTabIndex()
  Widget.Img_Bg_4:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Image_BondIcon:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Focus:WBPSetFocusState(false)
  Widget.WP_Icon.Btn_Click:SetIsEnabled(false)
  if 2 == selectedTabIndex then
    local RelicID = self.PlayerRelicIDList[Index + 1].RelicID
    local RelicInfo, InfoState = self.ViewBuildEntry:GetRelicInfo(RelicID)
    if InfoState then
      Widget.SPTextBlock_BlessingTitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(RelicInfo.NameID))
      Widget.SPRichTextBlock_ContenBigTips:SetText(RelicInfo.DescText)
    end
    if self.PlatformUIModule ~= nil then
      self.PlatformUIModule:GetWidgetController("WantedPoster_RelicItem", Widget.WP_Icon, RelicID)
    end
  elseif 1 == selectedTabIndex then
    self:BindBlessingItemListEvent(Index, Widget)
    local CurrSelectedBondBlessingData = self.ViewBuildEntry:GetPlayerBlessingDataList()
    local BlessingDataList = CurrSelectedBondBlessingData.BlessingDataList
    local BlessingData = BlessingDataList[Index + 1]
    Widget.SPTextBlock_BlessingTitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(BlessingData.NameID))
    Widget.SPRichTextBlock_ContenBigTips:SetText(BlessingData.DescText)
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:ShowPlayerBlessing()
  local PlayerBlessingIDList = self.ViewBuildEntry:GetPlayerBlessingInfo()
  local PlayerBlessingAmount = _SP.SPUtil.CountTableNum(PlayerBlessingIDList)
  local ActiveIndex = 0
  self:RefreshBlessingItemList(PlayerBlessingAmount)
  ActiveIndex = PlayerBlessingAmount > 0 and 0 or 1
  self.WidgetBP.WidgetSwitcher_State:SetActiveWidgetIndex(ActiveIndex)
  local BondBlessingDataList = self.ViewBuildEntry:GetBondBlessingDataList()
  local BondAmount = _SP.SPUtil.CountTableNum(BondBlessingDataList) + 1
  self.WidgetBP.SPTextBlock_Empty2:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000106))
end

function c_UMG_WP_Hilbert_Souvenir_V2:RefreshBlessingItemList(BlessingAmount)
  if self.BlessingItemList:GetEntryListNum() ~= BlessingAmount then
    self.BlessingItemList:BP_SetListItems(BlessingAmount)
  else
    self.BlessingItemList:BP_ResetItems(BlessingAmount)
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:ClearBlessingItemListEvents()
  for ItemIndex, _ in pairs(self.BlessingItemListBindEvents) do
    self:ClearBlessingItemListEvent(ItemIndex)
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:ClearBlessingItemListEvent(ItemIndex)
  local BlessingItemBindEvent = self.BlessingItemListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(BlessingItemBindEvent) > 0 then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingItemBindEvent.ItemMainIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingItemBindEvent.BondBGPath)
    if BlessingItemBindEvent.BondIcon then
      _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingItemBindEvent.BondIcon)
    end
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BlessingItemBindEvent.OnBtnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BlessingItemBindEvent.OnBtnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BlessingItemBindEvent.OnBtnUnHovered)
  end
  self.BlessingItemListBindEvents[ItemIndex] = nil
end

function c_UMG_WP_Hilbert_Souvenir_V2:BindBlessingItemListEvent(ItemIndex, Widget)
  self:ClearBlessingItemListEvent(ItemIndex)
  if not self.BlessingItemListBindEvents[ItemIndex] then
    self.BlessingItemListBindEvents[ItemIndex] = {}
  end
  local CurrSelectedBondBlessingData = self.ViewBuildEntry:GetPlayerBlessingDataList()
  local BlessingDataList = CurrSelectedBondBlessingData.BlessingDataList
  local BlessingData = BlessingDataList[ItemIndex + 1]
  if self.PlatformUIModule ~= nil then
    self.PlatformUIModule:GetWidgetController("WantedPoster_BlessItem", Widget.WP_Icon, BlessingData.BlessingID)
  end
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnBlessingItemClicked(DelegateID, ItemIndex)
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnBlessingItemHovered(DelegateID, ItemIndex)
end

function c_UMG_WP_Hilbert_Souvenir_V2:OnBlessingItemUnHovered(DelegateID, ItemIndex)
end

return c_UMG_WP_Hilbert_Souvenir_V2

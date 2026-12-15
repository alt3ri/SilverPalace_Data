local c_UMG_BW_WPUI_Up_Tab = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_Up_Tab:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Gamepad_Vis_Tip = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  local InputBindingList = {
    {
      LogicKey = "LK_Gamepad_LB",
      TriggerType = UE.ESPUIInputTriggerType.Click
    },
    {
      LogicKey = "LK_Gamepad_RB",
      TriggerType = UE.ESPUIInputTriggerType.Click
    }
  }
  _SP.UIManager:RegisterUIInputBindingList(self.ControllerID, InputBindingList, false)
  self.ViewBuildEntry = self:GetSubModuleSystem("ViewBuildEntry")
  self.WidgetBP.Tab_List_PC.UniFallView_List:ClearItems()
  self.WidgetBP.Tab_Mobile.List_Mobile:ClearItems()
  self.TabList = self.WidgetBP.Tab_List_PC.UniFallView_List
  self.TabIcons = {}
  self.TabIconBindings = {}
  self.TabIconBindEvents = {}
  self.TabAmount = #self.ParentSubModule.SubModuleConfig.TabIconPath
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TabListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryInitialized, self, self.OnTabListEntryInitialized)
  self.TabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryReleased, self, self.OnTabListEntryReleased)
  self.TabListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabList.BP_OnListInitFinished, self, self.OnTabListInitFinished)
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.CurrencyCreateHandle = nil
end

function c_UMG_BW_WPUI_Up_Tab:OnUnInitialize()
  self:UnRegisterUniFallViewHandles()
  self:UnRegisterTabIconBindings()
end

function c_UMG_BW_WPUI_Up_Tab:OnShow()
  if self.TabAmount > 0 then
    self.TabList:BP_SetListItems(self.TabAmount)
  end
  self:CreateCurrencyWidget()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_BW_WPUI_Up_Tab:OnHidden()
  self:ClearCurrencyWidget()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_BW_WPUI_Up_Tab:OnTabListEntryInitialized(delegateID, Index, Widget)
  local TabIndex = Index + 1
  local TabIconPaths = self.ParentSubModule.SubModuleConfig.TabIconPath
  local IconPath = TabIconPaths[TabIndex]
  if not IconPath then
    return
  end
  Widget:PlayAnimation(Widget.Anim_Tab_Panel_Disperse, Widget.Anim_Tab_Panel_Disperse:GetEndTime())
  Widget:PlayAnimation(Widget.Anim_Tab_Panel_UnSelect, Widget.Anim_Tab_Panel_UnSelect:GetEndTime())
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadTabIcon, TabIndex)
  self:BindTabIconEvent(TabIndex, Widget)
end

function c_UMG_BW_WPUI_Up_Tab:OnTabListEntryReleased(delegateID, Index, Widget)
  local TabIndex = Index + 1
  self:ClearTabIconBindEvent(TabIndex)
end

function c_UMG_BW_WPUI_Up_Tab:OnTabListInitFinished()
  local SelectedTabIndex = self.ViewBuildEntry:GetSelectedTabIndex()
  local StartUpArgs = self.ViewBuildEntry:GetStartUpArgs()
  local StartUpTab = math.max(StartUpArgs.Page or 1, 1)
  if SelectedTabIndex < 0 then
    self:DoClickTab(StartUpTab, false)
  end
end

function c_UMG_BW_WPUI_Up_Tab:OnLoadTabIcon(Texture, IconIndex)
  local Widget = self.TabList:GetEntryWidgetFromItem(IconIndex - 1)
  if Texture and Widget then
    Widget.Img_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_BW_WPUI_Up_Tab:OnTabClicked(delegateID, Index)
  self:DoClickTab(Index, true)
end

function c_UMG_BW_WPUI_Up_Tab:OnTabHovered(delegateID, Index)
  local SelectedTabIndex = self.ViewBuildEntry:GetSelectedTabIndex()
  if SelectedTabIndex == Index then
    return
  end
  local TabItem = self.TabList:GetEntryWidgetFromItem(Index - 1)
  TabItem:PlayAnimation(TabItem.Anim_Tab_Panel_Focus)
end

function c_UMG_BW_WPUI_Up_Tab:OnTabUnHovered(delegateID, Index)
  local SelectedTabIndex = self.ViewBuildEntry:GetSelectedTabIndex()
  if SelectedTabIndex == Index then
    return
  end
  local TabItem = self.TabList:GetEntryWidgetFromItem(Index - 1)
  TabItem:PlayAnimation(TabItem.Anim_Tab_Panel_Focus, 0, 1, UE.EUMGSequencePlayMode.Reverse)
end

function c_UMG_BW_WPUI_Up_Tab:Close_Btn_OnButtonClicked()
  self.ViewBuildEntry:TryExitSystem()
end

function c_UMG_BW_WPUI_Up_Tab:OnCurrencyWidgetClicked(args)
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

function c_UMG_BW_WPUI_Up_Tab:OnShowCurrencyWidget()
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
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Overlay_CurrencyList, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
end

function c_UMG_BW_WPUI_Up_Tab:CreateCurrencyWidget()
  if self.PopupModule then
    self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
    self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
  else
    _SP.Logger.LogError("c_UMG_BW_WPUI_Up_Tab:OnShow popup is nil")
  end
end

function c_UMG_BW_WPUI_Up_Tab:ClearTabIconBindEvents()
  for TabIndex, _ in pairs(self.TabIconBindEvents) do
    self:ClearTabIconBindEvent(TabIndex)
  end
end

function c_UMG_BW_WPUI_Up_Tab:ClearTabIconBindEvent(TabIndex)
  local TabIconBindEvent = self.TabIconBindEvents[TabIndex]
  if _SP.SPUtil.CountTableNum(TabIconBindEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabIconBindEvent.OnIconClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabIconBindEvent.OnIconHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabIconBindEvent.OnIconUnHovered)
  end
  self.TabIconBindEvents[TabIndex] = nil
end

function c_UMG_BW_WPUI_Up_Tab:BindTabIconEvent(TabIndex, Widget)
  self:ClearTabIconBindEvent(TabIndex)
  if not self.TabIconBindEvents[TabIndex] then
    self.TabIconBindEvents[TabIndex] = {}
  end
  self.TabIconBindEvents[TabIndex] = {
    OnIconClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnTabClicked, TabIndex),
    OnIconHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnHovered, self, self.OnTabHovered, TabIndex),
    OnIconUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnUnhovered, self, self.OnTabUnHovered, TabIndex)
  }
end

function c_UMG_BW_WPUI_Up_Tab:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_BW_WPUI_Up_Tab:RegisterUniFallViewHandles()
  self.TabListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryInitialized, self, self.OnTabListEntryInitialized)
  self.TabListReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabList.BP_OnEntryReleased, self, self.OnTabListEntryReleased)
end

function c_UMG_BW_WPUI_Up_Tab:UnRegisterUniFallViewHandles()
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

function c_UMG_BW_WPUI_Up_Tab:UnRegisterTabIconBindings()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:ClearTabIconBindEvents()
end

function c_UMG_BW_WPUI_Up_Tab:ClearTabIconCache()
  self.TabIcons = {}
end

function c_UMG_BW_WPUI_Up_Tab:RestoreTabIconBindingRecords()
  self.TabIconBindings = {}
  self.TabIconBindEvents = {}
end

function c_UMG_BW_WPUI_Up_Tab:DoClickTab(Index, bPlayAudio)
  if bPlayAudio then
  end
  local selectedTabIndex = self.ViewBuildEntry:GetSelectedTabIndex()
  if selectedTabIndex and selectedTabIndex >= 0 and selectedTabIndex ~= Index then
    local preSelectTab = self.TabList:GetEntryWidgetFromItem(selectedTabIndex - 1)
    if preSelectTab then
      preSelectTab:StopAnimation(preSelectTab.Anim_Tab_Panel_Select)
      preSelectTab:PlayAnimation(preSelectTab.Anim_Tab_Panel_UnSelect)
    end
  end
  local currSelectTab = self.TabList:GetEntryWidgetFromItem(Index - 1)
  if currSelectTab then
    currSelectTab:StopAnimation(currSelectTab.Anim_Tab_Panel_UnSelect)
    currSelectTab:PlayAnimation(currSelectTab.Anim_Tab_Panel_Select)
  end
  local PageInfo = self.ViewBuildEntry:GetSubPageInfo(Index)
  local PageName = PageInfo and PageInfo.PageName or nil
  if nil ~= PageName then
    if type(PageName) == "string" then
      self:SetWidgetLuaBindingValue("Title", PageName)
    elseif type(PageName) == "number" then
      self:SetWidgetLuaBindingLocalizedText("Title", PageName)
    end
  end
  self.ViewBuildEntry:SwitchTab(Index)
end

function c_UMG_BW_WPUI_Up_Tab:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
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

function c_UMG_BW_WPUI_Up_Tab:TryChangeTabIndex(Delta)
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

function c_UMG_BW_WPUI_Up_Tab:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:SetWidgetLuaBindingValue("Gamepad_Vis_Tip", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Gamepad_Vis_Tip", UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_BW_WPUI_Up_Tab

local c_UMG_Profile_Personalized_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_Personalized_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Confirm_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Preview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerHead_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerHead_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.EditUI = self:GetSubModuleSystem("EditUI")
  self.UtilFuncs = self:GetSubModuleSystem("UtilFuncs")
  self.GetMethodLuaObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GetMethod)
  if not self.GetMethodLuaObject then
    _SP.Logger.LogWarn("c_UMG_Profile_Personalized_Popup:GetMethodLuaObject is nil")
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Profile_Personalized_Popup:OnUnInitialize()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_Profile_Personalized_Popup:OnShow()
  self.IconLoader = _SP.UIManager:CreateIconLoader("ProfileEditCustomView")
  self.TabClickHandles = {}
  self.TabRedDotHandleMap = {}
  self.CustomClickHandles = {}
  self.CustomHoverHandles = {}
  self.CustomUnHoverHandles = {}
  self.CustomPressHandles = {}
  self.CustomReleaseHandles = {}
  self.CustomEntryWidgets = {}
  self.CustomRedDotHandleMap = {}
  self.CurSelectEntryWidget = nil
  self.CurTabIndex = 1
  self.CurTabWidget = nil
  self._bChangeRequestInFlight = false
  self.IsShowJumpLocked = false
  if nil == self.EditUI then
    _SP.Logger.LogWarn("c_UMG_Profile_Personalized_Popup:OnShow self.EditUI == nil")
    return
  end
  self:SetWidgetLuaBindingValue("UMG_Popup_Top_TextBlock_Title_Text", self.EditUI:localizationTextByKey("PersonalizedContent"))
  self:SetWidgetLuaBindingValue("WidgetSwitcher_State_Visibility", UE.ESlateVisibility.HitTestInvisible)
  self:SetWidgetLuaBindingValue("PlayerHead_Text_Title_Text", "LV.")
  self:RefreshPlayerHeadLevel()
  self.CurTabIndex = self.EditUI:GetTabIndex()
  self.CustomViewEntryInitFunc = {
    HeadIcon = self.InitHeadIconEntry,
    HeadFrame = self.InitHeadFrameEntry,
    Title = self.InitTitleEntry,
    Decoration = self.InitDecorationEntry
  }
  self:InitTabSwitch()
  local CustomList = self.WidgetBP.CustomView_List
  if nil ~= CustomList then
    self.InitCustomView_ListBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(CustomList.BP_OnEntryInitialized, self, self.OnCustomEntryInitialized)
    self.ReleaseCustomView_ListBindID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(CustomList.BP_OnEntryReleased, self, self.OnCustomEntryReleased)
  end
  self.ChangeRequestFinishedHandle = self.EditUI:RegisterChangeRequestFinishedDelegate(self, self.OnChangeRequestFinished)
  self._ChangeReqPrevEquippedItemID = nil
  self._bChangeRequestInFlight = self.EditUI:IsChangeRequestInFlight()
  self:SetWidgetLuaBindingValue("Text_Time_Visibility", UE.ESlateVisibility.Collapsed)
  self:RegisterUnlockDelegate()
  self:RefreshCustomViewList()
  self:RefreshConfirmButton()
  self:RefreshPreview()
  if self.WidgetBP and self.WidgetBP.Btn_Confirm then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Confirm, 3, false)
  end
end

function c_UMG_Profile_Personalized_Popup:OnHidden()
  self:ClearTabEntries()
  self:UnRegisterCustomViewDelegate()
  self:ClearCustomViewEntries(true)
  self:UnRegisterUnlockDelegate()
  self:ReleaseIconLoader()
  if self.ChangeRequestFinishedHandle ~= nil and nil ~= self.EditUI then
    self.EditUI:UnRegisterChangeRequestFinishedDelegate(self.ChangeRequestFinishedHandle)
    self.ChangeRequestFinishedHandle = nil
  end
  self._bChangeRequestInFlight = false
  self._ChangeReqPrevEquippedItemID = nil
end

function c_UMG_Profile_Personalized_Popup:RegisterUnlockDelegate()
  if self.EditUI == nil then
    return
  end
  self.BindHeadIconUnlock = self.EditUI:RegisterPlayerHeadIconUnlockedDelegate(self, self.OnElementUnlockedNotify)
  self.BindHeadFrameUnlock = self.EditUI:RegisterPlayerHeadFrameUnlockedDelegate(self, self.OnElementUnlockedNotify)
  self.BindTitleUnlock = self.EditUI:RegisterPlayerTitleUnlockedDelegate(self, self.OnElementUnlockedNotify)
  self.BindDecorationUnlock = self.EditUI:RegisterPlayerDecorationUnlockedDelegate(self, self.OnElementUnlockedNotify)
end

function c_UMG_Profile_Personalized_Popup:UnRegisterUnlockDelegate()
  if self.EditUI == nil then
    return
  end
  if nil ~= self.BindHeadIconUnlock then
    self.EditUI:UnRegisterPlayerHeadIconUnlockedDelegate(self.BindHeadIconUnlock)
    self.BindHeadIconUnlock = nil
  end
  if nil ~= self.BindHeadFrameUnlock then
    self.EditUI:UnRegisterPlayerHeadFrameUnlockedDelegate(self.BindHeadFrameUnlock)
    self.BindHeadFrameUnlock = nil
  end
  if nil ~= self.BindTitleUnlock then
    self.EditUI:UnRegisterPlayerTitleUnlockedDelegate(self.BindTitleUnlock)
    self.BindTitleUnlock = nil
  end
  if nil ~= self.BindDecorationUnlock then
    self.EditUI:UnRegisterPlayerDecorationUnlockedDelegate(self.BindDecorationUnlock)
    self.BindDecorationUnlock = nil
  end
end

function c_UMG_Profile_Personalized_Popup:ReleaseIconLoader()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Profile_Personalized_Popup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  local Keys = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local Key = UIInputEvent.InputLogicKey
  if Key ~= Keys.LK_Gamepad_LT and Key ~= Keys.LK_Gamepad_RT then
    return false
  end
  if bIsTrigger and self.CurTabWidget then
    local TabCount = #self.ParentSubModule.SubModuleConfig.EditTabList
    if TabCount > 1 then
      local Step = Key == Keys.LK_Gamepad_RT and 1 or -1
      local NextIndex = (self.CurTabIndex - 1 + Step) % TabCount + 1
      local TabList = self.WidgetBP.TabSwitch.List_Tab
      local TargetTab = TabList and TabList:GetItemByIndex(NextIndex - 1)
      local Button = TargetTab and TargetTab.Btn_ClickArea
      if Button and Button.OnClicked then
        Button.OnClicked:Broadcast()
      else
        self:OnTabSwitchClicked(0, NextIndex)
      end
    end
  end
  return true
end

function c_UMG_Profile_Personalized_Popup:GetNavigationCustomDefaultFocus()
  local TabSwitch = self.WidgetBP and self.WidgetBP.TabSwitch
  local TabList = TabSwitch and TabSwitch.List_Tab
  if TabList and self.CurTabIndex and self.CurTabWidget then
    return TabList:GetItemByIndex(self.CurTabIndex - 1)
  end
  return nil
end

function c_UMG_Profile_Personalized_Popup:InitTabSwitch()
  self:ClearTabEntries()
  local TabList = self.WidgetBP.TabSwitch.List_Tab
  if nil == TabList then
    return
  end
  local EditTabList = self.ParentSubModule.SubModuleConfig.EditTabList
  local TabCount = _SP.SPUtil.CountTableNum(EditTabList)
  if TabCount <= 0 then
    return
  end
  TabList:SetItemsNum(TabCount)
  for i = 1, TabCount do
    local Widget = TabList:GetItemByIndex(i - 1)
    if nil ~= Widget then
      self:RefreshTabSwitchItem(i, Widget)
    else
      _SP.Logger.LogWarn("[c_UMG_Profile_Personalized_Popup:InitTabSwitch] widget nil, index=%s", tostring(i - 1))
    end
  end
end

function c_UMG_Profile_Personalized_Popup:RefreshTabSwitchItem(Index, Widget)
  local EditTabList = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.EditTabList
  local TabConfig = EditTabList and EditTabList[Index]
  if nil == TabConfig then
    return
  end
  if Widget.Txt_Title then
    Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.Title))
  end
  local bSelected = self.CurTabIndex == Index
  Widget:NativeSetSelect(bSelected)
  if bSelected then
    self.CurTabWidget = Widget
  end
  if self.TabClickHandles[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabClickHandles[Index])
  end
  self.TabClickHandles[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ButtonClickedEvent, self, self.OnTabSwitchClicked, Index)
  if self.TabRedDotHandleMap[Index] then
    self.UtilFuncs:UnRegisterRedDotWidget(self.TabRedDotHandleMap[Index])
    self.TabRedDotHandleMap[Index] = nil
  end
  if nil ~= TabConfig.RedDotType and nil ~= Widget.UMG_Common_RedDot then
    self.TabRedDotHandleMap[Index] = self.UtilFuncs:RegisterTabRedDotWidget(TabConfig.RedDotType, Widget.UMG_Common_RedDot)
  end
end

function c_UMG_Profile_Personalized_Popup:OnTabSwitchClicked(DelegateID, Index)
  if self.CurTabIndex == Index then
    return
  end
  local TabList = self.WidgetBP.TabSwitch.List_Tab
  local CurWidget = nil ~= TabList and TabList:GetItemByIndex(Index - 1) or nil
  if nil ~= CurWidget then
    local PrevWidget = self.CurTabWidget
    if nil ~= PrevWidget and PrevWidget ~= CurWidget then
      PrevWidget:NativeSetSelect(false)
    end
    CurWidget:NativeSetSelect(true)
    self.CurTabWidget = CurWidget
  end
  self.CurTabIndex = Index
  if nil ~= self.EditUI then
    self.EditUI:SetTabIndex(Index)
    self.EditUI:SetSelectItemID(nil)
  end
  self:RefreshCustomViewList()
  self:RefreshConfirmButton()
  self:RefreshPreview()
end

function c_UMG_Profile_Personalized_Popup:RefreshPreviewButtonVisibility()
  local TabKey = self.EditUI:GetCurrentTabKey()
  local bShow = "Title" == TabKey or "Decoration" == TabKey
  self:SetWidgetLuaBindingValue("Overlay_Preview_Visibility", bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Profile_Personalized_Popup:ReleaseTabEntry(Index)
  if self.TabClickHandles and self.TabClickHandles[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabClickHandles[Index])
    self.TabClickHandles[Index] = nil
  end
  if self.TabRedDotHandleMap and self.TabRedDotHandleMap[Index] then
    self.UtilFuncs:UnRegisterRedDotWidget(self.TabRedDotHandleMap[Index])
    self.TabRedDotHandleMap[Index] = nil
  end
end

function c_UMG_Profile_Personalized_Popup:ClearTabEntries()
  for Index in pairs(self.TabClickHandles or {}) do
    self:ReleaseTabEntry(Index)
  end
  self.TabClickHandles = {}
  for Index in pairs(self.TabRedDotHandleMap or {}) do
    self:ReleaseTabEntry(Index)
  end
  self.TabRedDotHandleMap = {}
  self.CurTabWidget = nil
end

function c_UMG_Profile_Personalized_Popup:RefreshPreview(Row)
  if self.EditUI == nil then
    return
  end
  if nil == Row then
    Row = self.EditUI:GetRowByCurrentTab(self.EditUI:GetSelectItemID())
  end
  if nil == Row then
    return
  end
  local TabConfig = self.EditUI:GetCurrentTabConfig()
  if nil == TabConfig then
    return
  end
  local WidgetSwitcher = self.WidgetBP and self.WidgetBP.WidgetSwitcher_State
  if nil ~= WidgetSwitcher then
    WidgetSwitcher:SetActiveWidgetIndex(TabConfig.SwitcherIndex or 0)
  end
  local TabKey = TabConfig.TabKey
  local PlayerHead = self.WidgetBP and self.WidgetBP.PlayerHead
  if "HeadIcon" == TabKey then
    self.UtilFuncs:SetHeadIcon(self.IconLoader, self, Row, PlayerHead)
    local EquippedFrameRow = self.EditUI:GetEquippedRowByTabKey("HeadFrame")
    if nil ~= EquippedFrameRow then
      self.UtilFuncs:SetHeadFrame(self.IconLoader, self, EquippedFrameRow, PlayerHead)
    end
  elseif "HeadFrame" == TabKey then
    self.UtilFuncs:SetHeadFrame(self.IconLoader, self, Row, PlayerHead)
    local EquippedIconRow = self.EditUI:GetEquippedRowByTabKey("HeadIcon")
    if nil ~= EquippedIconRow then
      self.UtilFuncs:SetHeadIcon(self.IconLoader, self, EquippedIconRow, PlayerHead)
    end
  elseif "Title" == TabKey then
    local PlayerTitle = self.WidgetBP and self.WidgetBP.PlayerTitle
    self.UtilFuncs:SetTitle(self.IconLoader, self, Row, PlayerTitle)
  elseif "Decoration" == TabKey then
    self.UtilFuncs:SetDecoration(self.IconLoader, self, Row, self.WidgetBP)
  end
  self.UtilFuncs:SetCurReviewContent(self, Row, self.IsShowJumpLocked, "BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent")
  local GetMethodLuaObject = self.GetMethodLuaObject
  local IsExistMethod = nil ~= GetMethodLuaObject and GetMethodLuaObject:IsExistMethod() or false
  self:SetWidgetLuaBindingValue("GetMethod_Visibility", IsExistMethod and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local ScrollBox = self.WidgetBP.ScrollBox and self.WidgetBP.ScrollBox.SPScrollBox
  local bCanScroll = nil ~= ScrollBox and ScrollBox:GetScrollOffsetOfEnd() > 0
  local NavigationContextID = 1
  if bCanScroll and IsExistMethod then
    NavigationContextID = 0
  elseif IsExistMethod then
    NavigationContextID = 2
  end
  if self.CurNavigationContextID ~= NavigationContextID then
    self.CurNavigationContextID = NavigationContextID
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, NavigationContextID, false)
    self:RestoreCustomListSelection()
  end
  self:RefreshPreviewButtonVisibility()
  self:RefreshItemName(Row)
end

function c_UMG_Profile_Personalized_Popup:RefreshItemName(Row)
  local ItemUIInfo
  if nil ~= Row and type(Row.ID) == "number" and Row.ID > 0 then
    ItemUIInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, Row.ID)
  end
  if nil ~= ItemUIInfo and nil ~= ItemUIInfo.Name then
    self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", ItemUIInfo.Name)
  else
    self:SetWidgetLuaBindingValue("Text_Name_Text", "")
  end
end

function c_UMG_Profile_Personalized_Popup:BindEvent_Btn_Preview_ButtonClickedEvent()
  if self.EditUI ~= nil then
    self.EditUI:OpenPreviewUI()
  end
end

function c_UMG_Profile_Personalized_Popup:RefreshPlayerHeadLevel()
  if self.EditUI == nil then
    return
  end
  local Level = self.EditUI:GetPlayerLevel()
  self:SetWidgetLuaBindingValue("PlayerHead_Text_Level_Text", tostring(Level))
end

function c_UMG_Profile_Personalized_Popup:RefreshConfirmButton()
  local BtnConfirm = self.WidgetBP and self.WidgetBP.Btn_Confirm
  if nil == BtnConfirm then
    return
  end
  if self._bChangeRequestInFlight then
    BtnConfirm:WBPSetDisable(true)
    BtnConfirm:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    self:UpdateConsoleKeyVisibility()
    return
  end
  local TabKey = self.EditUI:GetCurrentTabKey()
  local Row = self.EditUI:GetRowByCurrentTab(self.EditUI:GetSelectItemID())
  local bUnlocked = self.EditUI:IsCurrentTabElementUnlocked(Row)
  local bEquipped = self.EditUI:IsCurrentEquipped(Row)
  local bIsTitle = "Title" == TabKey
  local bEnabled = false
  local text = ""
  if nil == Row then
    text = self:GetConfirmButtonText("Use")
  elseif not bUnlocked then
    text = self:GetConfirmButtonText("Locked")
  elseif bEquipped and not bIsTitle then
    text = self:GetConfirmButtonText("Equipped")
  elseif bEquipped and bIsTitle then
    bEnabled = true
    text = self:GetConfirmButtonText("Unequip")
  else
    bEnabled = true
    text = self:GetConfirmButtonText("Use")
  end
  self:SetWidgetLuaBindingValue("Btn_Confirm_bDisable", not bEnabled)
  BtnConfirm:WBPSetDisable(not bEnabled)
  BtnConfirm:SetVisibility(bEnabled and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.HitTestInvisible)
  self:SetWidgetLuaBindingValue("Btn_Confirm_Text_Info_Text", text)
  self:UpdateConsoleKeyVisibility()
end

function c_UMG_Profile_Personalized_Popup:OnInputDeviceChanged(InputDevice)
  self.bIsGamepadDevice = 2 == InputDevice
  self:UpdateConsoleKeyVisibility()
end

function c_UMG_Profile_Personalized_Popup:UpdateConsoleKeyVisibility()
  local BtnConfirm = self.WidgetBP and self.WidgetBP.Btn_Confirm
  if nil == BtnConfirm or nil == BtnConfirm.Key_Console then
    return
  end
  local bDisabled = nil ~= self.WidgetBinding and self.WidgetBinding.Btn_Confirm_bDisable or self._bChangeRequestInFlight
  if BtnConfirm.WBPSetDisableNotHit then
    BtnConfirm:WBPSetDisableNotHit(bDisabled)
  end
end

function c_UMG_Profile_Personalized_Popup:BindEvent_Btn_Confirm_ButtonClickedEvent()
  if self.WidgetBinding and self.WidgetBinding.Btn_Confirm_bDisable then
    return
  end
  if self.EditUI == nil or self._bChangeRequestInFlight then
    return
  end
  local TabKey = self.EditUI:GetCurrentTabKey()
  local item_id = self.EditUI:GetSelectItemID()
  if type(item_id) ~= "number" or item_id <= 0 then
    return
  end
  if "Title" == TabKey and item_id == self.EditUI:GetPlayerTitleID() then
    item_id = 0
  end
  self._ChangeReqPrevEquippedItemID = self.EditUI:GetEquippedItemID()
  self:MarkCustomEntryRedDotRead(self.EditUI:GetRowByCurrentTab(item_id))
  if not self.EditUI:Request_ChangeElement(TabKey, item_id) then
    self._ChangeReqPrevEquippedItemID = nil
    return
  end
  self:SetConfirmButtonWaiting(true)
end

function c_UMG_Profile_Personalized_Popup:SetConfirmButtonWaiting(bWaiting)
  self._bChangeRequestInFlight = bWaiting
  local BtnConfirm = self.WidgetBP and self.WidgetBP.Btn_Confirm
  if nil ~= BtnConfirm then
    BtnConfirm:WBPSetDisable(bWaiting)
    BtnConfirm:SetVisibility(bWaiting and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:UpdateConsoleKeyVisibility()
end

function c_UMG_Profile_Personalized_Popup:OnChangeRequestFinished()
  self._bChangeRequestInFlight = false
  local NewEquippedID = self.EditUI ~= nil and self.EditUI:GetEquippedItemID() or nil
  self:SwitchEquippedEntryState(self._ChangeReqPrevEquippedItemID, NewEquippedID)
  self._ChangeReqPrevEquippedItemID = nil
  self:RefreshConfirmButton()
end

function c_UMG_Profile_Personalized_Popup:SwitchEquippedEntryState(PrevItemID, NewItemID)
  local function bIsEquippedID(ItemID)
    return nil ~= ItemID and ItemID > 0 and (ItemID == PrevItemID or ItemID == NewItemID)
  end
  
  for ItemIndex, Widget in pairs(self.CustomEntryWidgets or {}) do
    local Row = self.CustomViewDataList and self.CustomViewDataList[ItemIndex]
    if nil ~= Row and bIsEquippedID(Row.ID) then
      local bEquipped = self.EditUI:IsCurrentEquipped(Row)
      if nil ~= Widget.Img_Current then
        Widget.Img_Current:SetVisibility(bEquipped and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_Profile_Personalized_Popup:GetConfirmButtonText(key)
  local Config = self.ParentSubModule.SubModuleConfig.EditConfirmButtonText
  local text_id = Config and Config[key] or nil
  return nil ~= text_id and _SP.MultiLanguageManager:GetLanguageTransData(text_id) or ""
end

function c_UMG_Profile_Personalized_Popup:RestoreCustomListSelection()
  local CustomList = self.WidgetBP.CustomView_List
  local SelectedID = self.EditUI:GetSelectItemID()
  if nil == CustomList or nil == SelectedID then
    return
  end
  for Index, Row in ipairs(self.CustomViewDataList or {}) do
    if Row.ID == SelectedID then
      CustomList:BP_SetSelectedItem(Index - 1)
      return
    end
  end
end

function c_UMG_Profile_Personalized_Popup:OnElementUnlockedNotify(unlocked_id_list)
  self:RefreshCustomViewList(true)
end

function c_UMG_Profile_Personalized_Popup:RefreshCustomViewList(bOnlyRefreshData)
  self.CustomViewDataList = self.EditUI:BuildCurrentTabRowList()
  self:EnsureDefaultSelectItemID()
  if not bOnlyRefreshData then
    self.CurSelectEntryWidget = nil
    self.CustomEntryWidgets = {}
  end
  local CustomList = self.WidgetBP.CustomView_List
  if nil ~= CustomList then
    CustomList:SetEntryList(self:BuildEntryClassList())
    if bOnlyRefreshData then
      self:RefreshCustomEntryStateList()
    else
      self:RestoreCustomListSelection()
    end
  end
  self:RefreshUnlockCount()
end

function c_UMG_Profile_Personalized_Popup:BuildEntryClassList()
  local TabConfig = self.EditUI and self.EditUI:GetCurrentTabConfig()
  local ClassIndex = TabConfig and TabConfig.ClassIndex or 0
  local EntryClassList = {}
  local Count = 0
  for _, _ in ipairs(self.CustomViewDataList or {}) do
    Count = Count + 1
    EntryClassList[Count] = ClassIndex
  end
  return EntryClassList
end

function c_UMG_Profile_Personalized_Popup:EnsureDefaultSelectItemID()
  if self.EditUI == nil then
    return
  end
  if nil ~= self.EditUI:GetSelectItemID() then
    return
  end
  local EquippedID = self.EditUI:GetEquippedItemID()
  if type(EquippedID) == "number" and EquippedID > 0 and nil ~= self.EditUI:GetRowByCurrentTab(EquippedID) then
    self.EditUI:SetSelectItemID(EquippedID)
    return
  end
  local FirstRow = self.CustomViewDataList and self.CustomViewDataList[1]
  if nil ~= FirstRow and "number" == type(FirstRow.ID) then
    self.EditUI:SetSelectItemID(FirstRow.ID)
  end
end

function c_UMG_Profile_Personalized_Popup:OnCustomEntryInitialized(DelegateID, Index, Widget)
  if nil == Index or nil == Widget then
    return
  end
  local EntryIndex = Index + 1
  local Row = self.CustomViewDataList and self.CustomViewDataList[EntryIndex]
  if nil == Row then
    return
  end
  self:ReleaseCustomEntry(EntryIndex)
  self.CustomEntryWidgets[EntryIndex] = Widget
  self:RefreshCustomEntry(Widget, Row, true)
  self.CustomClickHandles[EntryIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnCustomEntryClicked, EntryIndex, Widget)
  self.CustomHoverHandles[EntryIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, self.OnCustomEntryBtnHovered, EntryIndex)
  self.CustomUnHoverHandles[EntryIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, self.OnCustomEntryBtnUnHovered, EntryIndex)
  self.CustomPressHandles[EntryIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnPressed, self, self.OnCustomEntryBtnPressed, EntryIndex)
  self.CustomReleaseHandles[EntryIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnReleased, self, self.OnCustomEntryBtnReleased, EntryIndex)
  if self.CustomRedDotHandleMap[EntryIndex] then
    self.UtilFuncs:UnRegisterRedDotWidget(self.CustomRedDotHandleMap[EntryIndex])
    self.CustomRedDotHandleMap[EntryIndex] = nil
  end
  local TabConfig = nil ~= self.EditUI and self.EditUI:GetCurrentTabConfig() or nil
  if nil ~= TabConfig and nil ~= TabConfig.ListRedDotType then
    self.CustomRedDotHandleMap[EntryIndex] = self.UtilFuncs:RegisterItemRedDotWidget(TabConfig.ListRedDotType, Widget.UMG_Common_RedDot, Row.ID)
  end
end

function c_UMG_Profile_Personalized_Popup:OnCustomEntryReleased(DelegateID, Index)
  if nil ~= Index then
    local EntryIndex = Index + 1
    self:ReleaseCustomEntry(EntryIndex)
    if nil ~= self.CustomEntryWidgets then
      self.CustomEntryWidgets[EntryIndex] = nil
    end
  end
end

function c_UMG_Profile_Personalized_Popup:RefreshCustomEntry(Widget, Row, bSetIcon)
  local bEquipped = self.EditUI:IsCurrentEquipped(Row)
  Widget.Img_Current:SetVisibility(bEquipped and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local bSelect = self:IsEntrySelected(Row)
  if bSelect then
    Widget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget:WBPSetSelect(true)
    Widget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    self.CurSelectEntryWidget = Widget
    self:MarkCustomEntryRedDotRead(Row)
  else
    Widget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if bSetIcon then
    local TabKey = self.EditUI:GetCurrentTabKey()
    local InitFunc = TabKey and self.CustomViewEntryInitFunc and self.CustomViewEntryInitFunc[TabKey]
    if nil ~= InitFunc then
      InitFunc(self, Widget, Row)
    end
  end
  self:ApplyEntryOpacity(Widget, Row, bSelect, "Normal")
  self:ApplyEntryDisable(Widget, Row)
end

function c_UMG_Profile_Personalized_Popup:ReleaseCustomEntry(itemIndex)
  if self.CustomClickHandles and self.CustomClickHandles[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CustomClickHandles[itemIndex])
    self.CustomClickHandles[itemIndex] = nil
  end
  if self.CustomHoverHandles and self.CustomHoverHandles[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CustomHoverHandles[itemIndex])
    self.CustomHoverHandles[itemIndex] = nil
  end
  if self.CustomUnHoverHandles and self.CustomUnHoverHandles[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CustomUnHoverHandles[itemIndex])
    self.CustomUnHoverHandles[itemIndex] = nil
  end
  if self.CustomPressHandles and self.CustomPressHandles[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CustomPressHandles[itemIndex])
    self.CustomPressHandles[itemIndex] = nil
  end
  if self.CustomReleaseHandles and self.CustomReleaseHandles[itemIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CustomReleaseHandles[itemIndex])
    self.CustomReleaseHandles[itemIndex] = nil
  end
  if self.CustomRedDotHandleMap and self.CustomRedDotHandleMap[itemIndex] then
    self.UtilFuncs:UnRegisterRedDotWidget(self.CustomRedDotHandleMap[itemIndex])
    self.CustomRedDotHandleMap[itemIndex] = nil
  end
end

function c_UMG_Profile_Personalized_Popup:UnRegisterCustomViewDelegate()
  if self.InitCustomView_ListBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.InitCustomView_ListBindID)
    self.InitCustomView_ListBindID = nil
  end
  if self.ReleaseCustomView_ListBindID then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.ReleaseCustomView_ListBindID)
    self.ReleaseCustomView_ListBindID = nil
  end
end

function c_UMG_Profile_Personalized_Popup:ClearCustomViewEntries(bClearList)
  for itemIndex in pairs(self.CustomClickHandles or {}) do
    self:ReleaseCustomEntry(itemIndex)
  end
  for itemIndex in pairs(self.CustomRedDotHandleMap or {}) do
    self:ReleaseCustomEntry(itemIndex)
  end
  self.CustomClickHandles = nil
  self.CustomHoverHandles = nil
  self.CustomUnHoverHandles = nil
  self.CustomPressHandles = nil
  self.CustomReleaseHandles = nil
  self.CustomRedDotHandleMap = nil
  if bClearList then
    local CustomList = self.WidgetBP.CustomView_List
    if nil ~= CustomList then
      CustomList:ClearItems()
    end
  end
  self.CustomViewDataList = nil
  self.CustomEntryWidgets = nil
  self.CurSelectEntryWidget = nil
end

function c_UMG_Profile_Personalized_Popup:OnCustomEntryClicked(delegateID, itemIndex, WidgetBP)
  local Row = self.CustomViewDataList and self.CustomViewDataList[itemIndex]
  if nil == Row then
    _SP.Logger.LogWarn("[c_UMG_Profile_Personalized_Popup:OnCustomEntryClicked] row missing, itemIndex=%s", tostring(itemIndex))
    return
  end
  if nil ~= self.EditUI then
    self.EditUI:SetSelectItemID(Row.ID)
  end
  self:MarkCustomEntryRedDotRead(Row)
  self:SetCustomEntrySelected(WidgetBP)
  self:RefreshConfirmButton()
  self:RefreshPreview(Row)
end

function c_UMG_Profile_Personalized_Popup:MarkCustomEntryRedDotRead(Row)
  local TabConfig = self.EditUI ~= nil and self.EditUI:GetCurrentTabConfig() or nil
  local RedDotUI = nil ~= self.ParentSubModule and self.ParentSubModule.RedDotUI or nil
  if nil == Row or nil == TabConfig or nil == TabConfig.ListRedDotType or nil == RedDotUI then
    return
  end
  if RedDotUI:IsRedDotActive(TabConfig.ListRedDotType, Row.ID) then
    RedDotUI:MarkDynamicRedDotRead(TabConfig.ListRedDotType, {
      Row.ID
    })
  end
end

function c_UMG_Profile_Personalized_Popup:SetCustomEntrySelected(Widget)
  if nil == Widget then
    return
  end
  local PrevWidget = self.CurSelectEntryWidget
  if nil ~= PrevWidget and PrevWidget ~= Widget then
    Widget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    PrevWidget:WBPSetSelect(false)
    PrevWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self:ApplyEntryOpacity(PrevWidget, self:FindRowByEntryWidget(PrevWidget), false, "Normal")
  end
  Widget.Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget:WBPSetSelect(true)
  Widget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  self:ApplyEntryOpacity(Widget, self:FindRowByEntryWidget(Widget), true, "Normal")
  self.CurSelectEntryWidget = Widget
end

function c_UMG_Profile_Personalized_Popup:RefreshCustomEntryStateList()
  self.CurSelectEntryWidget = nil
  for itemIndex, Widget in pairs(self.CustomEntryWidgets or {}) do
    local Row = self.CustomViewDataList and self.CustomViewDataList[itemIndex]
    if nil ~= Row then
      self:RefreshCustomEntry(Widget, Row, false)
    end
  end
end

function c_UMG_Profile_Personalized_Popup:RefreshUnlockCount()
  local TextNumber = self.WidgetBP and self.WidgetBP.Text_Number
  if nil == TextNumber or nil == self.EditUI then
    return
  end
  local Count = 0
  local DataList = self.CustomViewDataList
  if type(DataList) == "table" then
    for _, Row in ipairs(DataList) do
      if nil ~= Row and self.EditUI:IsCurrentTabElementUnlocked(Row) then
        Count = Count + 1
      end
    end
  end
  local localLockText = self.EditUI:GetCurLockText() or ""
  self:SetWidgetLuaBindingValue("Text_Number_Text", localLockText .. Count)
end

function c_UMG_Profile_Personalized_Popup:ApplyEntryDisable(Widget, Row)
  if nil == Widget or nil == Row or nil == self.EditUI then
    return
  end
  local bUnlocked = self.EditUI:IsCurrentTabElementUnlocked(Row)
  Widget:WBPSetDisable(not bUnlocked)
end

function c_UMG_Profile_Personalized_Popup:OnCustomEntryBtnHovered(delegateID, itemIndex)
  self:ApplyEntryOpacityByState(itemIndex, "Hover")
end

function c_UMG_Profile_Personalized_Popup:OnCustomEntryBtnUnHovered(delegateID, itemIndex)
  self:ApplyEntryOpacityByState(itemIndex, "Normal")
end

function c_UMG_Profile_Personalized_Popup:OnCustomEntryBtnPressed(delegateID, itemIndex)
  self:ApplyEntryOpacityByState(itemIndex, "Press")
end

function c_UMG_Profile_Personalized_Popup:OnCustomEntryBtnReleased(delegateID, itemIndex)
  self:ApplyEntryOpacityByState(itemIndex, "Hover")
end

function c_UMG_Profile_Personalized_Popup:ApplyEntryOpacityByState(itemIndex, StateType)
  local Widget = self.CustomEntryWidgets and self.CustomEntryWidgets[itemIndex]
  local Row = self.CustomViewDataList and self.CustomViewDataList[itemIndex]
  if nil == Widget or nil == Row then
    return
  end
  self:ApplyEntryOpacity(Widget, Row, self:IsEntrySelected(Row), StateType)
end

function c_UMG_Profile_Personalized_Popup:ApplyEntryOpacity(Widget, Row, bSelected, StateType)
  if nil == Widget or nil == Row then
    return
  end
  local TabKey = nil ~= self.EditUI and self.EditUI:GetCurrentTabKey() or nil
  local OpacityConfig = self.ParentSubModule.SubModuleConfig.CustomViewEntryOpacityConfig
  local TabOpacity = OpacityConfig and OpacityConfig[TabKey] or nil
  if nil == TabOpacity or nil == TabOpacity.OverlayName then
    return
  end
  local Overlay = Widget[TabOpacity.OverlayName]
  if nil == Overlay or nil == Overlay.SetRenderOpacity then
    return
  end
  local bUnlocked = nil ~= self.EditUI and self.EditUI:IsCurrentTabElementUnlocked(Row) or false
  local OpacitySet
  if not bUnlocked then
    OpacitySet = TabOpacity.Locked
  elseif bSelected then
    OpacitySet = TabOpacity.Selected
  else
    OpacitySet = TabOpacity.Unlocked
  end
  if nil == OpacitySet then
    return
  end
  local Value = OpacitySet[StateType] or OpacitySet.Normal
  if nil ~= Value then
    Overlay:SetRenderOpacity(Value)
  end
end

function c_UMG_Profile_Personalized_Popup:IsEntrySelected(Row)
  if self.EditUI == nil or nil == Row then
    return false
  end
  return Row.ID == self.EditUI:GetSelectItemID()
end

function c_UMG_Profile_Personalized_Popup:FindRowByEntryWidget(Widget)
  if nil == Widget or nil == self.CustomEntryWidgets then
    return nil
  end
  for itemIndex, W in pairs(self.CustomEntryWidgets) do
    if W == Widget then
      return self.CustomViewDataList and self.CustomViewDataList[itemIndex] or nil
    end
  end
  return nil
end

function c_UMG_Profile_Personalized_Popup:InitHeadIconEntry(Widget, Row)
  if nil == Widget or nil == Row then
    return
  end
  self.UtilFuncs:SetHeadIcon(self.IconLoader, self, Row, Widget)
end

function c_UMG_Profile_Personalized_Popup:InitHeadFrameEntry(Widget, Row)
  if nil == Widget or nil == Row then
    return
  end
  self.UtilFuncs:SetHeadFrame(self.IconLoader, self, Row, Widget)
end

function c_UMG_Profile_Personalized_Popup:InitTitleEntry(Widget, Row)
  if nil == Widget or nil == Row or nil == Widget.PlayerTitle then
    return
  end
  self.UtilFuncs:SetTitle(self.IconLoader, self, Row, Widget.PlayerTitle)
end

function c_UMG_Profile_Personalized_Popup:InitDecorationEntry(Widget, Row)
  if nil == Widget or nil == Row then
    return
  end
  self.UtilFuncs:SetDecoration(self.IconLoader, self, Row, Widget)
end

function c_UMG_Profile_Personalized_Popup:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  if self.EditUI ~= nil then
    self.EditUI:TryExitSystem()
  end
end

return c_UMG_Profile_Personalized_Popup

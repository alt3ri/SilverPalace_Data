local c_UMG_BagMainNew = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BagMainNew:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Btn_Primary_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_ItemOrMotive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Primary_Light_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Equipment_GetMethod_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Basic_GetMethod_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_NoItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Short_Decompose_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Short_Decompose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_BagBottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemTooltip_Consumable_GetMethod_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Motive_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Motive_GetMethod_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Equipment_Core_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Equipment_Core_GetMethod_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ItemOrMotive_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    VerticalBox_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_BagList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TabSwitch_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TabSwitch_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TabSwitch_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ItemTooltip_Equipment_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BagShowSystem = self.ParentSubModule:GetSubModuleSystem("BagShow")
  self.Popup = self:GetOtherSubModule("Popup")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.BagDataSystem = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  self.StaminaExchangeModule = self:GetOtherSubModule("StaminaExchange")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.GameSettingSubModule = self:GetOtherSubModule("GameSettingSubModule")
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.FilterGroupController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Filter_Group)
  if not self.FilterGroupController then
    _SP.Logger.LogError("c_UMG_BagMainNew:OnInitialize FilterGroupController is nil")
  end
  self.UMG_Common_Top = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if self.UMG_Common_Top then
    self.UMG_Common_Top:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  end
  self.CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if not self.CurrencyController then
    _SP.Logger.LogError("c_UMG_BagMainNew:OnInitialize CurrencyController is nil")
  end
  self.UMG_Common_ItemTooltip_Basic = self.ViewModel:GetWidgetLuaObject("UMG_Common_ItemTooltip_Basic")
  self.UMG_Common_ItemTooltip_Consumable = self.ViewModel:GetWidgetLuaObject("UMG_Common_ItemTooltip_Consumable")
  self.UMG_Common_ItemTooltip_Equipment = self.ViewModel:GetWidgetLuaObject("Global_UMG_Common_ItemTooltip_Equipment")
  self.UMG_Common_ItemTooltip_Equipment_Core = self.ViewModel:GetWidgetLuaObject("UMG_Common_ItemTooltip_Equipment_Core")
  self.UMG_Common_ItemTooltip_Motive = self.ViewModel:GetWidgetLuaObject("UMG_Common_ItemTooltip_Motive")
  self.PrimaryTabData = {}
  self.PrimaryTabNewRedDotHandles = {}
  self.PrimaryTabTimedRedDotHandles = {}
  self.SubTabClickHandles = {}
  self.ItemControllerIDs = {}
  self.ItemRedDotHandles = {}
  self.ItemNewRedDotHandles = {}
  self.ItemTimedAlertRedDotHandles = {}
  self.ItemTimedWarnRedDotHandles = {}
  self.ItemTimedNormalRedDotHandles = {}
  self.ItemDataList = {}
  self.TimedItemByGroupKey = {}
  self.VisibleTimedEntryByGroupKey = {}
  self.GroupKeyByEntryKey = {}
  self.TimedItemConfig = self.ParentSubModule.SubModuleConfig.TimedItem
  self.TimedItemRedDotType = self.ParentSubModule.SubModuleConfig.TimedItemRedDotType
  if self.RedDotUIModule then
    self.TimedItemRedDotWidgetCreateOverHandle = self.RedDotUIModule:RegisterTimedItemRedDotWidgetCreateOver(self, self.OnTimedItemRedDotWidgetCreateOver)
  end
  self.PrimaryTabWidget = self.WidgetBP.UMG_Common_Tab_Primary_PC
  self.WidgetBP.UMG_Common_Tab_Primary_PC:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UMG_Common_Tab_Primary_Moblie:SetVisibility(UE.ESlateVisibility.Collapsed)
  if self.BagShowSystem then
    self.RefreshPanelDelegateHandle = self.BagShowSystem.RefreshPanelDelegate:Register(self, self.RefreshPanel)
  end
  self:SetWidgetLuaBindingLocalizedText("Button_Short_Decompose_Text_Info_Text", 1010700069)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Primary_Light_Key_Console_Txt_Key_Text", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Key_L_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("TabSwitch_Key_R_Txt_Key_Text", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1010700012)
  self:InitRightItemDetail()
end

function c_UMG_BagMainNew:OnUnInitialize()
  if self.RedDotUIModule and self.TimedItemRedDotWidgetCreateOverHandle then
    self.RedDotUIModule:UnRegisterTimedItemRedDotWidgetCreateOver(self.TimedItemRedDotWidgetCreateOverHandle)
    self.TimedItemRedDotWidgetCreateOverHandle = nil
  end
  self:ClearVisibleState()
  if self.PrimaryTabEntryInitializedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PrimaryTabEntryInitializedHandle)
    self.PrimaryTabEntryInitializedHandle = nil
  end
  if self.PrimaryTabEntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.PrimaryTabEntryReleasedHandle)
    self.PrimaryTabEntryReleasedHandle = nil
  end
  if self.BagShowSystem and self.RefreshPanelDelegateHandle then
    self.BagShowSystem.RefreshPanelDelegate:UnRegister(self.RefreshPanelDelegateHandle)
    self.RefreshPanelDelegateHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:ClearPendingCoreCollectionIconSearch()
  self:UnInitRightItemDetail()
  self.PrimaryTabData = nil
  self.ItemDataList = nil
  self.TimedItemByGroupKey = nil
  self.VisibleTimedEntryByGroupKey = nil
  self.GroupKeyByEntryKey = nil
  self.BagDataSystem = nil
  self.EquipmentSlotTable = nil
  self.ItemTableReader = nil
  self.PlayerDetailDataModule = nil
  self.BagShowSystem = nil
  self.UMG_Common_Top = nil
  self.CurrencyController = nil
  self.FilterGroupController = nil
  self.PrimaryTabController = nil
  self.PrimaryTabWidget = nil
end

function c_UMG_BagMainNew:OnShow()
  self.bTimedItemPageVisible = true
  self:_BindTimedItemDetails()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text", 1010700012)
  self:SetWidgetLuaBindingValue("Overlay_NoItem_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.UniFallView_BagList, self.WidgetBP.UMG_Common_Filter_Group, self.WidgetBP.Button_Short_Decompose, self.WidgetBP.UMG_Common_Btn_Primary_Light)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Btn_Primary_Light, 1, false)
  self:RegisterVisibleDelegates()
  self:BuildPrimaryTabList()
  if self.BagShowSystem ~= nil then
    local MainFilterID = self.BagShowSystem:OnGetMainFilterType()
    self.BagShowSystem:SetMainFilterType(MainFilterID)
    for _, FilterData in pairs(self.PrimaryTabData or {}) do
      local DefaultSortRuleID = FilterData.SortRule and FilterData.SortRule[1]
      local CurrentSortRuleID = self.BagShowSystem:GetFilterByFilterType(FilterData.ID)
      if DefaultSortRuleID and CurrentSortRuleID ~= DefaultSortRuleID then
        self.BagShowSystem:SetFilterSortRule(FilterData.ID, DefaultSortRuleID)
      end
    end
  end
  self:RefreshTitle()
  self:RefreshPanel()
end

function c_UMG_BagMainNew:OnHidden()
  self:ClearPendingCoreCollectionIconSearch()
  self:ClearVisibleState(true)
end

function c_UMG_BagMainNew:ClearPendingCoreCollectionIconSearch()
  local BagDataSystem = self.BagDataSystem
  if BagDataSystem then
    if self.OnItemUsedHandle then
      BagDataSystem.OnBagItemUsedEvent:UnRegister(self.OnItemUsedHandle)
    end
    if self.OnItemUseFailedHandle then
      BagDataSystem.OnBagItemUseFailedEvent:UnRegister(self.OnItemUseFailedHandle)
    end
  end
  self.OnItemUsedHandle = nil
  self.OnItemUseFailedHandle = nil
  self.PendingItemID = nil
  self.PendingFoundInstanceID = nil
  self.PendingTrackedID = nil
end

function c_UMG_BagMainNew:RegisterVisibleDelegates()
  if self.BagShowSystem and not self._TimedItemCountdownHandle then
    self._TimedItemCountdownHandle = self.BagShowSystem:RegisterTimedItemCountdownRefresh(self, self._OnTimedItemCountdownRefresh)
  end
  if not self.PlayerDetailDataModule then
    return
  end
  if self.OnLockMotiveDelegate then
    self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.OnLockMotiveDelegate)
  end
  self.OnLockMotiveDelegate = self.PlayerDetailDataModule:RegisterMotiveLockDelegate(self, self.OnUpdateItemLock)
  if self.OnLockEquipmentDelegate then
    self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.OnLockEquipmentDelegate)
  end
  self.OnLockEquipmentDelegate = self.PlayerDetailDataModule:RegisterEquipmentLockDelegate(self, self.OnUpdateItemLock)
  if self.Popup then
    if self.ItemCDChangedHandle then
      self.Popup:UnRegisterItemCDChanged(self.ItemCDChangedHandle)
    end
    self.ItemCDChangedHandle = self.Popup:RegisterItemCDChanged(self, self.OnNeedTick)
  end
end

function c_UMG_BagMainNew:ClearVisibleState(bKeepItemView)
  self.bTimedItemPageVisible = false
  if self.BagShowSystem then
    self.BagShowSystem:SetTimedItemCountdownEnabled(false)
    if self._TimedItemCountdownHandle then
      self.BagShowSystem:UnRegisterTimedItemCountdownRefresh(self._TimedItemCountdownHandle)
      self._TimedItemCountdownHandle = nil
    end
  end
  if self._BasicTimedItemDetail then
    self._BasicTimedItemDetail:ClearExternalCountdownDriver()
  end
  if self._ConsumableTimedItemDetail then
    self._ConsumableTimedItemDetail:ClearExternalCountdownDriver()
  end
  self._ActiveTimedItemDetail = nil
  _SP.UIManager:RemoveSelfFocusObserverView(self.WidgetBP.UniFallView_BagList, self.WidgetBP.UMG_Common_Filter_Group, self.WidgetBP.Button_Short_Decompose, self.WidgetBP.UMG_Common_Btn_Primary_Light)
  self:MarkCurrentItemRedDotRead()
  self:MarkCurrentPrimaryTabRedDotRead()
  self:ClearPrimaryTabEntries()
  self:ClearSubTabEntries(false)
  self:ClearItemEntries(false, bKeepItemView)
  if self.PlayerDetailDataModule then
    self.PlayerDetailDataModule:SetFilterRule(_SP.DataManager.DataEnumTypeConfig.FilterType.ConsumMaterial, {})
    if self.OnLockMotiveDelegate then
      self.PlayerDetailDataModule:UnRegisterMotiveLockDelegate(self.OnLockMotiveDelegate)
      self.OnLockMotiveDelegate = nil
    end
    if self.OnLockEquipmentDelegate then
      self.PlayerDetailDataModule:UnRegisterEquipmentLockDelegate(self.OnLockEquipmentDelegate)
      self.OnLockEquipmentDelegate = nil
    end
  end
  if self.Popup and self.ItemCDChangedHandle then
    if self.IsTickingItemCD then
      self.Popup:OnSetIsTickTime(false)
    end
    self.Popup:UnRegisterItemCDChanged(self.ItemCDChangedHandle)
    self.ItemCDChangedHandle = nil
  end
  self.IsTickingItemCD = false
  self.TimedItemByGroupKey = {}
  self.VisibleTimedEntryByGroupKey = {}
  self.GroupKeyByEntryKey = {}
end

function c_UMG_BagMainNew:RefreshPanel()
  if self.IsRefreshingPanel or not self.BagShowSystem then
    return
  end
  self.IsRefreshingPanel = true
  self:RefreshTitle()
  self:RefreshItemList()
  self:RefreshBottomArea()
  self:OnSetCurrencyWidget()
  self.IsRefreshingPanel = false
end

function c_UMG_BagMainNew:RefreshTitle()
  if not self.BagShowSystem or not self.UMG_Common_Top then
    return
  end
  local FilterID = self.BagShowSystem:OnGetMainFilterType()
  local FilterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable, FilterID)
  if FilterData and FilterData.FilterName then
    self.UMG_Common_Top:SetCommonTitle(nil, 1010700050, FilterData.FilterName)
  end
end

function c_UMG_BagMainNew:GetPrimaryTabController()
  if not self.PrimaryTabWidget then
    return nil
  end
  return self.ViewModel:GetWidgetLuaObjectByUserWidget(self.PrimaryTabWidget)
end

function c_UMG_BagMainNew:BuildPrimaryTabList()
  if not self.BagShowSystem then
    _SP.Logger.LogError("c_UMG_BagMainNew:BuildPrimaryTabList BagShowSystem is nil")
    return
  end
  self:ClearPrimaryTabEntries()
  self.PrimaryTabData = {}
  local IconPathList = {}
  local RedDotInfoList = {}
  local ItemFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable)
  for _, FilterData in pairs(ItemFilterTable) do
    if FilterData.Index then
      self.PrimaryTabData[FilterData.Index] = FilterData
      IconPathList[FilterData.Index] = FilterData.FilterIcon or ""
      RedDotInfoList[FilterData.Index] = {
        RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab,
        DynamicID = FilterData.FilterType
      }
      self.BagShowSystem:RegisterRedDotLayerByFilterType(FilterData.ID, FilterData.FilterType)
    end
  end
  local CurrentFilterID = self.BagShowSystem:OnGetMainFilterType()
  self.CurPrimaryTabIndex = nil
  for LuaIndex, FilterData in pairs(self.PrimaryTabData) do
    if FilterData.ID == CurrentFilterID then
      self.CurPrimaryTabIndex = LuaIndex
      break
    end
  end
  self.CurPrimaryTabIndex = self.CurPrimaryTabIndex or 1
  local PrimaryTabController = self:GetPrimaryTabController()
  if not PrimaryTabController or not PrimaryTabController.FormatView then
    _SP.Logger.LogError("c_UMG_BagMainNew:BuildPrimaryTabList PrimaryTabController is nil")
    return
  end
  self.PrimaryTabController = PrimaryTabController
  self:RegisterPrimaryTabEntryDelegates()
  PrimaryTabController:FormatView({
    IconPathList = IconPathList,
    SelectIndex = self.CurPrimaryTabIndex,
    OnTabSelected = function(Index)
      self:SelectPrimaryTab(Index, false)
    end,
    RedDotInfoList = RedDotInfoList
  })
end

function c_UMG_BagMainNew:RegisterPrimaryTabEntryDelegates()
  if self.PrimaryTabEntryInitializedHandle or self.PrimaryTabEntryReleasedHandle then
    return
  end
  local PrimaryTabList = self.PrimaryTabController and self.PrimaryTabController.WidgetBP and self.PrimaryTabController.WidgetBP.List_Tab
  if not PrimaryTabList then
    return
  end
  self.PrimaryTabEntryInitializedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(PrimaryTabList.BP_OnEntryInitialized, self, self.OnPrimaryTabEntryInitializedDelegate)
  self.PrimaryTabEntryReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(PrimaryTabList.BP_OnEntryReleased, self, self.OnPrimaryTabEntryReleasedDelegate)
end

function c_UMG_BagMainNew:OnPrimaryTabEntryInitializedDelegate(_, Index, Widget)
  self:OnPrimaryTabEntryInitialized(Index, Widget)
end

function c_UMG_BagMainNew:OnPrimaryTabEntryReleasedDelegate(_, Index)
  self:OnPrimaryTabEntryReleased(Index)
end

function c_UMG_BagMainNew:OnPrimaryTabEntryInitialized(Index, Widget)
  if nil == Index or not Widget then
    return
  end
  local LuaIndex = Index + 1
  local FilterData = self.PrimaryTabData and self.PrimaryTabData[LuaIndex]
  if not FilterData then
    _SP.Logger.LogError("c_UMG_BagMainNew:OnPrimaryTabEntryInitialized FilterData is nil, index=%s", tostring(LuaIndex))
    return
  end
  self:ReleasePrimaryTabEntry(LuaIndex)
  if self.RedDotUIModule and Widget.UMG_Common_RedDot then
    self.PrimaryTabNewRedDotHandles[LuaIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_New, Widget.UMG_Common_RedDot, FilterData.FilterType)
    self.PrimaryTabTimedRedDotHandles[LuaIndex] = self.RedDotUIModule:RegisterRedDotWidget(self.TimedItemRedDotType.Tab, Widget.UMG_Common_RedDot, FilterData.FilterType)
  end
end

function c_UMG_BagMainNew:OnPrimaryTabEntryReleased(Index)
  if nil ~= Index then
    self:ReleasePrimaryTabEntry(Index + 1)
  end
end

function c_UMG_BagMainNew:SelectPrimaryTab(LuaIndex, bForceRefresh)
  local FilterData = self.PrimaryTabData and self.PrimaryTabData[LuaIndex]
  if not FilterData or not self.BagShowSystem then
    return false
  end
  if self.CurPrimaryTabIndex == LuaIndex and not bForceRefresh then
    return false
  end
  local bHadItems = self.ItemDataList ~= nil and #self.ItemDataList > 0
  self:MarkCurrentPrimaryTabRedDotRead()
  self.CurPrimaryTabIndex = LuaIndex
  self.CurSubIndex = nil
  self.BagShowSystem:OnSetCurFilterType(FilterData.FilterType)
  self.BagShowSystem:SetMainFilterType(FilterData.ID)
  self.BagShowSystem:TrackDataReport_Bag_BagEnter({})
  self:RefreshTitle()
  if bForceRefresh then
    self:RefreshPanel()
  end
  self:RestoreContentNavigationAfterTabSwitch(bHadItems)
  return true
end

function c_UMG_BagMainNew:SelectPrimaryTabByFilterID(FilterID)
  for LuaIndex, FilterData in pairs(self.PrimaryTabData or {}) do
    if FilterData.ID == FilterID then
      if self.PrimaryTabController and self.PrimaryTabController.Data and self.PrimaryTabController.SelectTabByIndex then
        if self.PrimaryTabController.SelectIndex == LuaIndex then
          return self:SelectPrimaryTab(LuaIndex, false)
        end
        self.PrimaryTabController:SelectTabByIndex(LuaIndex, true)
        return self.PrimaryTabController.SelectIndex == LuaIndex
      end
      return self:SelectPrimaryTab(LuaIndex, false)
    end
  end
  return false
end

function c_UMG_BagMainNew:MarkCurrentPrimaryTabRedDotRead()
  if not (self.RedDotUIModule and self.CurPrimaryTabIndex) or not self.PrimaryTabData then
    return
  end
  local FilterData = self.PrimaryTabData[self.CurPrimaryTabIndex]
  if FilterData then
    self.RedDotUIModule:MarkAllDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_New, FilterData.FilterType)
  end
end

function c_UMG_BagMainNew:ReleasePrimaryTabEntry(LuaIndex)
  if self.RedDotUIModule and self.PrimaryTabNewRedDotHandles and self.PrimaryTabNewRedDotHandles[LuaIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.PrimaryTabNewRedDotHandles[LuaIndex])
    self.PrimaryTabNewRedDotHandles[LuaIndex] = nil
  end
  local TimedHandle = self.PrimaryTabTimedRedDotHandles and self.PrimaryTabTimedRedDotHandles[LuaIndex]
  if self.RedDotUIModule and TimedHandle then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(TimedHandle)
  end
  self.PrimaryTabTimedRedDotHandles[LuaIndex] = nil
end

function c_UMG_BagMainNew:ClearPrimaryTabEntries()
  local TabIndexSet = {}
  for LuaIndex in pairs(self.PrimaryTabNewRedDotHandles or {}) do
    TabIndexSet[LuaIndex] = true
  end
  for LuaIndex in pairs(self.PrimaryTabTimedRedDotHandles or {}) do
    TabIndexSet[LuaIndex] = true
  end
  for LuaIndex in pairs(TabIndexSet) do
    self:ReleasePrimaryTabEntry(LuaIndex)
  end
end

function c_UMG_BagMainNew:BindEvent_UMG_Common_Tab_Primary_PC_List_Tab_BP_OnEntryInitialized(Index, Widget)
  self:OnPrimaryTabEntryInitialized(Index, Widget)
end

function c_UMG_BagMainNew:BindEvent_UMG_Common_Tab_Primary_PC_List_Tab_BP_OnEntryReleased(Index)
  self:OnPrimaryTabEntryReleased(Index)
end

function c_UMG_BagMainNew:BindEvent_UMG_Common_Tab_Primary_Moblie_List_Tab_BP_OnEntryInitialized(Index, Widget)
  self:OnPrimaryTabEntryInitialized(Index, Widget)
end

function c_UMG_BagMainNew:BindEvent_UMG_Common_Tab_Primary_Moblie_List_Tab_BP_OnEntryReleased(Index)
  self:OnPrimaryTabEntryReleased(Index)
end

function c_UMG_BagMainNew:RestoreContentNavigationAfterTabSwitch(bHadItems)
  local bHasItems = self.ItemDataList ~= nil and #self.ItemDataList > 0
  if bHadItems == bHasItems or not _SP.UIManager.bUINavigationActive then
    return
  end
  local FocusTarget = bHasItems and self.WidgetBP.UniFallView_BagList or self.WidgetBP.UMG_Common_EmptyPlaceHolder
  local NavigationParent = UE.USPUIFunctionLibrary.FindWidgetByName(self.WidgetBP, "Overlay_0")
  if NavigationParent then
    _SP.UIManager:SetCurrentNavigationChild(NavigationParent, FocusTarget, true)
  end
  _SP.UIManager:SwitchFocus(FocusTarget)
end

function c_UMG_BagMainNew:RefreshItemList()
  if self.IsRefreshingItemList or not self.BagShowSystem then
    return
  end
  self.IsRefreshingItemList = true
  self.BagShowSystem:DoFilterBaseEquipData()
  local RestoreItemID = self.BagShowSystem:GetSelectedItemId()
  if not RestoreItemID and self.SelectData then
    RestoreItemID = self.SelectData.item_id
  end
  self:ClearItemEntries(false)
  self.WidgetBP.UniFallView_BagList:ClearItems()
  self.ItemDataList = self.BagShowSystem:GetShowItemList() or {}
  self:RebuildTimedItemIndex()
  local ItemCount = #self.ItemDataList
  self.SelectIndex = nil
  if RestoreItemID then
    for LuaIndex, ItemData in ipairs(self.ItemDataList) do
      if ItemData.item_id == RestoreItemID then
        self.SelectIndex = LuaIndex
        break
      end
    end
  end
  if ItemCount > 0 then
    self.SelectIndex = self.SelectIndex or 1
  end
  self:UpdateMainContentVisibility(ItemCount > 0)
  if ItemCount <= 0 then
    self.SelectData = nil
    self._ActiveTimedItemDetail = nil
    self:SetWidgetLuaBindingValue("UMG_Common_Btn_Primary_Light_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_ItemOrMotive_Visibility", UE.ESlateVisibility.Collapsed)
    self.IsRefreshingItemList = false
    self:OnNeedTick()
    self:_RequestTimedItemCountdownRefresh()
    return
  end
  self.WidgetBP.UniFallView_BagList:SetScrollOffset(0)
  self.WidgetBP.UniFallView_BagList:BP_ResetItems(ItemCount)
  self.WidgetBP.UniFallView_BagList:PlayAnimationByOrder(0.02)
  self:SelectBagItem(self.SelectIndex, false, true)
  self:OnNeedTick()
  self.IsRefreshingItemList = false
  self:_RequestTimedItemCountdownRefresh()
end

function c_UMG_BagMainNew:UpdateMainContentVisibility(bHasItems)
  local CurFilterType = self.BagShowSystem:OnGetCurFilterType()
  local ItemListLength = self.BagShowSystem:GetItemListLength(self.BagShowSystem:OnGetMainFilterType())
  self:SetWidgetLuaBindingValue("HorizontalBox_BagBottom_Visibility", ItemListLength > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_NoItem_Visibility", bHasItems and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Overlay_BagList_Visibility", bHasItems and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if not bHasItems then
    self.WidgetBP:PlayAnimation(self.WidgetBP.NoItem_SwitchIn)
  end
  if CurFilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Equip then
    local ShowNumTable = self.BagShowSystem:GetBagMaxCell(CurFilterType)
    local bShowSubTab = bHasItems or ShowNumTable and ShowNumTable.CurNum > 0
    self:SetWidgetLuaBindingValue("TabSwitch_Visibility", bShowSubTab and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if bShowSubTab and not self.CurSubIndex then
      self.CurSubIndex = self.BagShowSystem:OnGetCurSubIndex() or 1
      self:SetBaseEquipmentSlot()
    end
  else
    self:SetWidgetLuaBindingValue("TabSwitch_Visibility", UE.ESlateVisibility.Collapsed)
    self.CurSubIndex = nil
  end
  if self.CurFilterType and self.CurFilterType ~= CurFilterType and CurFilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Equip and self.WidgetBP.Tab_Switch then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Tab_Switch)
  end
  self.CurFilterType = CurFilterType
  self.BagShowSystem:OnSetCurSubIndex(self.CurSubIndex)
end

function c_UMG_BagMainNew:BindEvent_UniFallView_BagList_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not (nil ~= Index and EntryControllerID) or not self.ItemDataList then
    return
  end
  local LuaIndex = Index + 1
  local ItemData = self.ItemDataList[LuaIndex]
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not ItemData or not EntryController then
    return
  end
  self:ReleaseItemEntry(LuaIndex, self.ItemControllerIDs[LuaIndex])
  self.ItemControllerIDs[LuaIndex] = EntryControllerID
  EntryController:InitView()
  local ItemNum = ItemData.item_num or 0
  local BottomText = tostring(ItemNum)
  if ItemData.HoldLimit and ItemData.HoldLimit > 1 and ItemNum >= ItemData.HoldLimit then
    BottomText = "<S_Warn22>" .. BottomText .. "</>"
  end
  local MotiveData = ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive and ItemData.MotiveData or nil
  if ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Equipment then
    BottomText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(ItemData.EquipmentData and ItemData.EquipmentData.Level or 0)
  elseif ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.MainEquipment then
    BottomText = "1"
  elseif MotiveData then
    BottomText = _SP.MultiLanguageManager:GetLanguageTransData(1000012134) .. tostring(MotiveData.Level or 0)
  end
  if ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    EntryController:SetMotiveID(MotiveData.UniqueID, BottomText, MotiveData)
  else
    EntryController:SetItemID(ItemData.item_id, BottomText)
  end
  EntryController:BindClickedEvent_Btn_ClickArea(self, self.OnClickedBagItem, 0, ItemData, LuaIndex)
  local bSelected = self.SelectIndex == LuaIndex
  EntryController:SetSelect(bSelected)
  if ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyAttr or ItemData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyBuff then
    local ConsumablesItemWidget = EntryController:SetTag_Slot_CornerGroup("Consumables")
    if ConsumablesItemWidget and ConsumablesItemWidget.Img_Markers then
      ConsumablesItemWidget.Img_Markers:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local CornerIconPath = ItemData.AttrData and ItemData.AttrData.BuffIcon
      if CornerIconPath then
        self.IconLoader:LoadIcon(CornerIconPath, self, self.OnLoadConsumablesCornerIcon, LuaIndex, EntryControllerID, ItemData.item_id)
      end
    end
  end
  if self.RedDotUIModule then
    self.ItemNewRedDotHandles[LuaIndex] = {
      ControllerID = EntryControllerID,
      RegisterID = EntryController:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_New, ItemData.item_id)
    }
    self.ItemRedDotHandles[LuaIndex] = {
      ControllerID = EntryControllerID,
      RegisterID = EntryController:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item, ItemData.item_id)
    }
    self:RegisterTimedItemEntry(ItemData, LuaIndex, EntryControllerID, EntryController)
  end
  self:ApplyEquipmentEntryState(EntryController, ItemData)
  self:ApplyMotiveEntryState(EntryController, MotiveData, LuaIndex, EntryControllerID)
  if self.bTimedItemPageVisible and not self.IsRefreshingItemList then
    self:OnNeedTick()
  end
end

function c_UMG_BagMainNew:ApplyEquipmentEntryState(EntryController, ItemData)
  if ItemData.ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.Equipment and ItemData.ItemType ~= _SP.DataManager.DataEnumTypeConfig.ItemType.MainEquipment then
    return
  end
  local EquipData = ItemData.EquipmentData
  if not EquipData then
    return
  end
  local OwnerUID = EquipData.OwnerUID or 0
  local OwnerIcon = self.PlayerDetailDataModule:GetCharacterHeadIcon(OwnerUID)
  local RefineLevel, RefineMax
  local IsRefineFunctionUnlocked = self.PlayerDetailDataModule:IsMainEquipmentEnchantFunctionUnlocked() or self.PlayerDetailDataModule:IsSubEquipmentRefineFunctionUnlocked()
  if IsRefineFunctionUnlocked then
    local AttrNum = _SP.SPUtil.CountTableNum(EquipData.SubAttributes or {})
    RefineLevel = 0
    local MaxRefineLevel = EquipData.IsMainEquipment and self.PlayerDetailDataModule:GetMainEquipmentRefineLevelMax() or self.PlayerDetailDataModule:GetSubEquipmentRefineLevelMax()
    RefineMax = MaxRefineLevel and MaxRefineLevel * AttrNum
    for AttrIndex = 1, AttrNum do
      RefineLevel = RefineLevel + EquipData:GetRefineLevel(AttrIndex)
    end
  end
  EntryController:SetTag_Slot_CornerGroup("CharacterCoreEquipment", EquipData.LockState, OwnerIcon, RefineLevel, RefineMax)
end

function c_UMG_BagMainNew:ApplyMotiveEntryState(EntryController, MotiveData, LuaIndex, EntryControllerID)
  if not MotiveData then
    return
  end
  local MotiveItemWidget = EntryController:SetTag_Slot_CornerGroup("CharacterMotive")
  if not MotiveItemWidget then
    return
  end
  local OwnerInstID = MotiveData.OwnerInstID
  if OwnerInstID and 0 ~= OwnerInstID then
    MotiveItemWidget.OwenerHead:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local HeadIconPath = self.PlayerDetailDataModule:GetCharacterHeadIcon(OwnerInstID)
    if HeadIconPath then
      self.IconLoader:LoadIcon(HeadIconPath, self, self.OnLoadMotiveCornerIcon, LuaIndex, EntryControllerID, "Img_OwnerHead")
    end
  else
    MotiveItemWidget.OwenerHead:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local IdentityData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IdentityTable, MotiveData.Identity)
  if IdentityData and IdentityData.IconPath then
    self.IconLoader:LoadIcon(IdentityData.IconPath, self, self.OnLoadMotiveCornerIcon, LuaIndex, EntryControllerID, "Img_CharacterTypeIcon")
  end
  MotiveItemWidget.Txt_Num:SetText(MotiveData.Refine or 0)
  self:SetItemWidgetLockState(MotiveItemWidget, MotiveData.LockState)
  local isShowExtraBreak = MotiveData:IsBreakSkinClaimed() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  MotiveItemWidget.Img_CornerTag:SetVisibility(isShowExtraBreak)
end

function c_UMG_BagMainNew:SetItemWidgetLockState(ItemWidget, LockState)
  if not ItemWidget or not ItemWidget.ItemState then
    return
  end
  local IsLocked = true == LockState or 1 == LockState
  ItemWidget.ItemState:SetVisibility(IsLocked and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed)
  ItemWidget.ItemState:WBPSetActive(IsLocked)
end

function c_UMG_BagMainNew:OnLoadConsumablesCornerIcon(Image, LuaIndex, EntryControllerID, ItemID)
  if not Image or self.ItemControllerIDs[LuaIndex] ~= EntryControllerID then
    return
  end
  local ItemData = self.ItemDataList and self.ItemDataList[LuaIndex]
  if not ItemData or ItemData.item_id ~= ItemID then
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController or EntryController.TagName_Slot_CornerGroup ~= "Consumables" then
    return
  end
  local ConsumablesItemWidget = EntryController:GetNameSlotActiveWidget("Slot_CornerGroup")
  if ConsumablesItemWidget and ConsumablesItemWidget.Img_Markers then
    ConsumablesItemWidget.Img_Markers:SetBrushFromTexture(Image)
  end
end

function c_UMG_BagMainNew:OnLoadMotiveCornerIcon(Image, LuaIndex, EntryControllerID, IconName)
  if not Image or self.ItemControllerIDs[LuaIndex] ~= EntryControllerID then
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController or EntryController.TagName_Slot_CornerGroup ~= "CharacterMotive" then
    return
  end
  local MotiveItemWidget = EntryController:GetNameSlotActiveWidget("Slot_CornerGroup")
  if MotiveItemWidget and MotiveItemWidget[IconName] then
    MotiveItemWidget[IconName]:SetBrushFromTexture(Image)
  end
end

function c_UMG_BagMainNew:BindEvent_UniFallView_BagList_BP_OnEntryReleased(Index, _, EntryControllerID)
  if nil ~= Index then
    self:ReleaseItemEntry(Index + 1, EntryControllerID)
  end
end

function c_UMG_BagMainNew:ReleaseItemEntry(LuaIndex, EntryControllerID, bKeepItemView)
  if not LuaIndex then
    return
  end
  local CurrentControllerID = self.ItemControllerIDs and self.ItemControllerIDs[LuaIndex]
  EntryControllerID = EntryControllerID or CurrentControllerID
  if EntryControllerID then
    local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
    if EntryController then
      EntryController:UnBindClickedEvent_Btn_ClickArea()
      if not bKeepItemView then
        EntryController:InitView()
      end
    end
  end
  if self.RedDotUIModule then
    local RedDotHandle = self.ItemRedDotHandles and self.ItemRedDotHandles[LuaIndex]
    if RedDotHandle and RedDotHandle.ControllerID == EntryControllerID then
      if RedDotHandle.RegisterID then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle.RegisterID)
      end
      self.ItemRedDotHandles[LuaIndex] = nil
    end
    local NewRedDotHandle = self.ItemNewRedDotHandles and self.ItemNewRedDotHandles[LuaIndex]
    if NewRedDotHandle and NewRedDotHandle.ControllerID == EntryControllerID then
      if NewRedDotHandle.RegisterID then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(NewRedDotHandle.RegisterID)
      end
      self.ItemNewRedDotHandles[LuaIndex] = nil
    end
    self:ReleaseTimedItemEntry(LuaIndex, EntryControllerID)
  end
  if self.ItemControllerIDs and self.ItemControllerIDs[LuaIndex] == EntryControllerID then
    self.ItemControllerIDs[LuaIndex] = nil
  end
end

function c_UMG_BagMainNew:ClearItemEntries(bClearList, bKeepItemView)
  local IndexSet = {}
  for LuaIndex, EntryControllerID in pairs(self.ItemControllerIDs or {}) do
    IndexSet[LuaIndex] = EntryControllerID
  end
  for LuaIndex, HandleData in pairs(self.ItemRedDotHandles or {}) do
    IndexSet[LuaIndex] = IndexSet[LuaIndex] or HandleData.ControllerID
  end
  for LuaIndex, HandleData in pairs(self.ItemNewRedDotHandles or {}) do
    IndexSet[LuaIndex] = IndexSet[LuaIndex] or HandleData.ControllerID
  end
  for LuaIndex, HandleData in pairs(self.ItemTimedAlertRedDotHandles or {}) do
    IndexSet[LuaIndex] = IndexSet[LuaIndex] or HandleData.ControllerID
  end
  for LuaIndex, HandleData in pairs(self.ItemTimedWarnRedDotHandles or {}) do
    IndexSet[LuaIndex] = IndexSet[LuaIndex] or HandleData.ControllerID
  end
  for LuaIndex, HandleData in pairs(self.ItemTimedNormalRedDotHandles or {}) do
    IndexSet[LuaIndex] = IndexSet[LuaIndex] or HandleData.ControllerID
  end
  for LuaIndex, EntryControllerID in pairs(IndexSet) do
    self:ReleaseItemEntry(LuaIndex, EntryControllerID, bKeepItemView)
  end
  if bClearList and self.WidgetBP and self.WidgetBP.UniFallView_BagList then
    self.WidgetBP.UniFallView_BagList:ClearItems()
  end
end

function c_UMG_BagMainNew:RebuildTimedItemIndex()
  self.TimedItemByGroupKey = {}
  self.VisibleTimedEntryByGroupKey = {}
  self.GroupKeyByEntryKey = {}
  if not self.BagDataSystem then
    return
  end
  for _, ItemData in ipairs(self.ItemDataList or {}) do
    local GroupKey = self.BagDataSystem:GetTimedItemGroupKey(ItemData)
    local RemainingTime = GroupKey and self.BagDataSystem:GetItemRemainingTime(ItemData) or nil
    if RemainingTime and RemainingTime > self.TimedItemConfig.Zero then
      self.TimedItemByGroupKey[GroupKey] = ItemData
    end
  end
end

function c_UMG_BagMainNew:RegisterTimedItemEntry(itemData, luaIndex, entryControllerID, entryController)
  local GroupKey = self.BagDataSystem and self.BagDataSystem:GetTimedItemGroupKey(itemData) or nil
  local GroupID = self.BagDataSystem and self.BagDataSystem:GetTimedItemGroupID(itemData) or nil
  if not (GroupKey and GroupID) or not self.TimedItemByGroupKey[GroupKey] then
    return
  end
  local AlertRegisterID = entryController:RegisterRedDotWidget(self.TimedItemRedDotType.ItemAlert, GroupID)
  local WarnRegisterID = entryController:RegisterRedDotWidget(self.TimedItemRedDotType.ItemWarn, GroupID)
  local NormalRegisterID = entryController:RegisterRedDotWidget(self.TimedItemRedDotType.ItemNormal, GroupID)
  local AlertWidgetRegisterID = self.RedDotUIModule:GetWidgetRegisterId(AlertRegisterID)
  local WarnWidgetRegisterID = self.RedDotUIModule:GetWidgetRegisterId(WarnRegisterID)
  local NormalWidgetRegisterID = self.RedDotUIModule:GetWidgetRegisterId(NormalRegisterID)
  self.ItemTimedAlertRedDotHandles[luaIndex] = {
    GroupKey = GroupKey,
    ControllerID = entryControllerID,
    RegisterID = AlertRegisterID
  }
  self.ItemTimedWarnRedDotHandles[luaIndex] = {
    GroupKey = GroupKey,
    ControllerID = entryControllerID,
    RegisterID = WarnRegisterID
  }
  self.ItemTimedNormalRedDotHandles[luaIndex] = {
    GroupKey = GroupKey,
    ControllerID = entryControllerID,
    RegisterID = NormalRegisterID
  }
  self.GroupKeyByEntryKey[luaIndex] = GroupKey
  local VisibleEntryByKey = self.VisibleTimedEntryByGroupKey[GroupKey]
  if not VisibleEntryByKey then
    VisibleEntryByKey = {}
    self.VisibleTimedEntryByGroupKey[GroupKey] = VisibleEntryByKey
  end
  VisibleEntryByKey[luaIndex] = {
    GroupKey = GroupKey,
    EntryKey = luaIndex,
    ControllerID = entryControllerID,
    AlertWidgetRegisterID = AlertWidgetRegisterID,
    WarnWidgetRegisterID = WarnWidgetRegisterID,
    NormalWidgetRegisterID = NormalWidgetRegisterID
  }
  self:_RequestTimedItemCountdownRefresh()
end

function c_UMG_BagMainNew:ReleaseTimedItemEntry(luaIndex, entryControllerID)
  local AlertHandle = self.ItemTimedAlertRedDotHandles and self.ItemTimedAlertRedDotHandles[luaIndex]
  local WarnHandle = self.ItemTimedWarnRedDotHandles and self.ItemTimedWarnRedDotHandles[luaIndex]
  local NormalHandle = self.ItemTimedNormalRedDotHandles and self.ItemTimedNormalRedDotHandles[luaIndex]
  local GroupKey = self.GroupKeyByEntryKey and self.GroupKeyByEntryKey[luaIndex]
  if AlertHandle and AlertHandle.ControllerID == entryControllerID and AlertHandle.GroupKey == GroupKey then
    if AlertHandle.RegisterID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(AlertHandle.RegisterID)
    end
    self.ItemTimedAlertRedDotHandles[luaIndex] = nil
  end
  if WarnHandle and WarnHandle.ControllerID == entryControllerID and WarnHandle.GroupKey == GroupKey then
    if WarnHandle.RegisterID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(WarnHandle.RegisterID)
    end
    self.ItemTimedWarnRedDotHandles[luaIndex] = nil
  end
  if NormalHandle and NormalHandle.ControllerID == entryControllerID and NormalHandle.GroupKey == GroupKey then
    if NormalHandle.RegisterID then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(NormalHandle.RegisterID)
    end
    self.ItemTimedNormalRedDotHandles[luaIndex] = nil
  end
  local VisibleEntryByKey = GroupKey and self.VisibleTimedEntryByGroupKey and self.VisibleTimedEntryByGroupKey[GroupKey] or nil
  local VisibleEntry = VisibleEntryByKey and VisibleEntryByKey[luaIndex] or nil
  if VisibleEntry and VisibleEntry.EntryKey == luaIndex and VisibleEntry.ControllerID == entryControllerID and VisibleEntry.GroupKey == GroupKey then
    VisibleEntryByKey[luaIndex] = nil
    if not next(VisibleEntryByKey) then
      self.VisibleTimedEntryByGroupKey[GroupKey] = nil
    end
    self.GroupKeyByEntryKey[luaIndex] = nil
    self:_RequestTimedItemCountdownRefresh()
  end
end

function c_UMG_BagMainNew:RefreshTimedEntryControllerText(visibleEntry, widgetRegisterID, nodeStyle, timedText)
  if not widgetRegisterID then
    return
  end
  local TimedController = self.RedDotUIModule:GetControllerByWidgetRegisterId(widgetRegisterID, nodeStyle)
  if TimedController and (visibleEntry.LastTimedTextByNodeStyle[nodeStyle] ~= timedText or visibleEntry.LastTimedControllerByNodeStyle[nodeStyle] ~= TimedController) then
    TimedController:SetTimedCDText(timedText)
    visibleEntry.LastTimedTextByNodeStyle[nodeStyle] = timedText
    visibleEntry.LastTimedControllerByNodeStyle[nodeStyle] = TimedController
  end
end

function c_UMG_BagMainNew:RefreshVisibleTimedEntry(groupKey, currentTime)
  local VisibleEntryByKey = self.VisibleTimedEntryByGroupKey and self.VisibleTimedEntryByGroupKey[groupKey]
  local ItemData = self.TimedItemByGroupKey and self.TimedItemByGroupKey[groupKey]
  if not (VisibleEntryByKey and next(VisibleEntryByKey) and ItemData) or type(ItemData.expire_time) ~= "number" then
    return false
  end
  local RemainingTime = type(currentTime) == "number" and ItemData.expire_time - currentTime or nil
  local bHasRemainingTime = nil ~= RemainingTime and RemainingTime > self.TimedItemConfig.Zero
  local TimedText = bHasRemainingTime and self.BagShowSystem:FormatTimedItemRemainingTime(RemainingTime) or ""
  local TimedStyles = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle
  local bHasValidEntry = false
  for EntryKey, VisibleEntry in pairs(VisibleEntryByKey) do
    if self.GroupKeyByEntryKey[EntryKey] == groupKey and self.ItemControllerIDs[EntryKey] == VisibleEntry.ControllerID then
      bHasValidEntry = true
      VisibleEntry.LastTimedTextByNodeStyle = VisibleEntry.LastTimedTextByNodeStyle or {}
      VisibleEntry.LastTimedControllerByNodeStyle = VisibleEntry.LastTimedControllerByNodeStyle or {}
      self:RefreshTimedEntryControllerText(VisibleEntry, VisibleEntry.AlertWidgetRegisterID, TimedStyles.TimedItem_HighPriority, TimedText)
      self:RefreshTimedEntryControllerText(VisibleEntry, VisibleEntry.WarnWidgetRegisterID, TimedStyles.TimedItem_MediumPriority, TimedText)
      self:RefreshTimedEntryControllerText(VisibleEntry, VisibleEntry.NormalWidgetRegisterID, TimedStyles.TimedItem_LowPriority, TimedText)
    end
  end
  return bHasValidEntry and bHasRemainingTime
end

function c_UMG_BagMainNew:OnTimedItemRedDotWidgetCreateOver(widgetRegisterID, nodeStyle)
  if not self.bTimedItemPageVisible or not widgetRegisterID then
    return
  end
  local TimedStyles = _SP.DataManager.DataEnumTypeConfig.RedDotNodeStyle
  local WidgetRegisterIDField
  if nodeStyle == TimedStyles.TimedItem_HighPriority then
    WidgetRegisterIDField = "AlertWidgetRegisterID"
  elseif nodeStyle == TimedStyles.TimedItem_MediumPriority then
    WidgetRegisterIDField = "WarnWidgetRegisterID"
  elseif nodeStyle == TimedStyles.TimedItem_LowPriority then
    WidgetRegisterIDField = "NormalWidgetRegisterID"
  else
    return
  end
  for GroupKey, VisibleEntryByKey in pairs(self.VisibleTimedEntryByGroupKey or {}) do
    for EntryKey, VisibleEntry in pairs(VisibleEntryByKey) do
      local bIsCurrentEntry = self.GroupKeyByEntryKey[EntryKey] == GroupKey and self.ItemControllerIDs[EntryKey] == VisibleEntry.ControllerID
      if bIsCurrentEntry and VisibleEntry[WidgetRegisterIDField] == widgetRegisterID then
        self:_RequestTimedItemCountdownRefresh()
        return
      end
    end
  end
end

function c_UMG_BagMainNew:OnClickedBagItem(_, ItemData, LuaIndex)
  if not ItemData or self.SelectIndex == LuaIndex then
    return
  end
  self:SelectBagItem(LuaIndex, true, false)
end

function c_UMG_BagMainNew:SelectBagItem(LuaIndex, bPlayDetailSwitch, bFromRefresh)
  local ItemData = self.ItemDataList and self.ItemDataList[LuaIndex]
  if not ItemData then
    return false
  end
  local PreviousControllerID = self.ItemControllerIDs[self.SelectIndex]
  if PreviousControllerID then
    local PreviousController = self.ViewModel:GetWidgetLuaObjectByID(PreviousControllerID)
    if PreviousController then
      PreviousController:SetSelect(false)
    end
  end
  self.SelectIndex = LuaIndex
  self.SelectData = ItemData
  local CurrentControllerID = self.ItemControllerIDs[LuaIndex]
  if CurrentControllerID then
    local CurrentController = self.ViewModel:GetWidgetLuaObjectByID(CurrentControllerID)
    if CurrentController then
      CurrentController:SetSelect(true)
    end
  end
  self.WidgetBP.UniFallView_BagList:BP_SetSelectedItem(LuaIndex - 1)
  self:MarkCurrentItemRedDotRead()
  self:OpenRightItemDetail(ItemData, bPlayDetailSwitch)
  self.ParentSubModule:SetSwitcherParams({
    FilterType = self.BagShowSystem:OnGetMainFilterType(),
    CurSubIndex = self.BagShowSystem:OnGetCurSubIndex(),
    ItemID = ItemData.item_id
  })
  return true
end

function c_UMG_BagMainNew:MarkCurrentItemRedDotRead()
  if not (self.SelectIndex and self.RedDotUIModule) or not self.ItemDataList then
    return
  end
  local ItemData = self.ItemDataList[self.SelectIndex]
  if not ItemData then
    return
  end
  if 0 == ItemData.RedPointType then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_New, {
      ItemData.item_id
    })
  elseif 1 == ItemData.RedPointType then
    self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item, {
      ItemData.item_id
    })
  end
end

function c_UMG_BagMainNew:OnUpdateItemLock(NeedID, LockState)
  if not NeedID then
    return
  end
  for LuaIndex, ItemData in ipairs(self.ItemDataList or {}) do
    local EquipUID = ItemData.EquipmentData and ItemData.EquipmentData.UID
    local MotiveUID = ItemData.MotiveData and ItemData.MotiveData.UniqueID
    if EquipUID == NeedID or MotiveUID == NeedID then
      local EntryControllerID = self.ItemControllerIDs[LuaIndex]
      if EntryControllerID then
        local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
        local ItemWidget = EntryController and EntryController:GetNameSlotActiveWidget("Slot_CornerGroup")
        self:SetItemWidgetLockState(ItemWidget, LockState)
      end
      break
    end
  end
end

function c_UMG_BagMainNew:OnNeedTick(NowTime)
  local CurrentTime = NowTime
  if not CurrentTime then
    if not _SP.GameTimeClockSystem:IsServerTimeValid() then
      if self.Popup then
        self.Popup:OnSetIsTickTime(false)
      end
      self.IsTickingItemCD = false
      return
    end
    CurrentTime = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  end
  local bNeedTick = false
  for LuaIndex, EntryControllerID in pairs(self.ItemControllerIDs or {}) do
    local ItemData = self.ItemDataList and self.ItemDataList[LuaIndex]
    local CDTime = ItemData and ItemData.CDData and ItemData.CDData.CDTime
    local EntryController = EntryControllerID and self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
    local EntryWidget = EntryController and EntryController.WidgetBP
    if CDTime and CurrentTime < CDTime then
      bNeedTick = true
      if EntryWidget and EntryWidget.Panel_Mask and EntryWidget.Text_Mask_Cooling then
        EntryWidget.Panel_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        EntryWidget.Text_Mask_Cooling:SetText(CDTime - CurrentTime)
      end
    elseif EntryWidget and EntryWidget.Panel_Mask then
      EntryWidget.Panel_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if self.Popup then
    self.Popup:OnSetIsTickTime(bNeedTick)
  end
  self.IsTickingItemCD = bNeedTick
end

function c_UMG_BagMainNew:SetBaseEquipmentSlot()
  if not self.EquipmentSlotTable then
    local SubFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SubItemFilterTable)
    self.EquipmentSlotTable = {}
    for Index = 1, 5 do
      self.EquipmentSlotTable[Index] = SubFilterTable[Index]
    end
  end
  self.WidgetBP.TabSwitch.List_Tab:BP_SetListItems(_SP.SPUtil.CountTableNum(self.EquipmentSlotTable))
end

function c_UMG_BagMainNew:BindEvent_TabSwitch_List_Tab_BP_OnEntryInitialized(Index, Widget)
  if nil == Index or not Widget then
    return
  end
  local LuaIndex = Index + 1
  local SlotData = self.EquipmentSlotTable and self.EquipmentSlotTable[LuaIndex]
  if not SlotData then
    return
  end
  self:ReleaseSubTabEntry(LuaIndex)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  Widget:NativeSetPlayAnimation(false)
  Widget:NativeSetSelect(self.CurSubIndex == LuaIndex)
  Widget:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(SlotData.SubFilterName))
  if Widget.Txt_Title then
    Widget.Txt_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SlotData.SubFilterName))
  end
  self.SubTabClickHandles[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnSubTabClicked, LuaIndex)
end

function c_UMG_BagMainNew:BindEvent_TabSwitch_List_Tab_BP_OnEntryReleased(Index)
  if nil ~= Index then
    self:ReleaseSubTabEntry(Index + 1)
  end
end

function c_UMG_BagMainNew:OnSubTabClicked(_, LuaIndex)
  if self.CurSubIndex == LuaIndex or not self.EquipmentSlotTable then
    return
  end
  local bHadItems = self.ItemDataList ~= nil and #self.ItemDataList > 0
  local PreviousWidget = self.CurSubIndex and self.WidgetBP.TabSwitch.List_Tab:GetEntryWidgetFromItem(self.CurSubIndex - 1)
  if PreviousWidget then
    PreviousWidget:WBPSetSelect(false)
  end
  self.CurSubIndex = LuaIndex
  local CurrentWidget = self.WidgetBP.TabSwitch.List_Tab:GetEntryWidgetFromItem(LuaIndex - 1)
  if CurrentWidget then
    CurrentWidget:WBPSetSelect(true)
  end
  local SlotData = self.EquipmentSlotTable[LuaIndex]
  if SlotData then
    self.BagShowSystem:UpdateBaseEquipDataBySlot(SlotData.FilterValue)
  end
  self.WidgetBP.TabSwitch.List_Tab:BP_SetSelectedItem(LuaIndex - 1)
  self:RestoreContentNavigationAfterTabSwitch(bHadItems)
end

function c_UMG_BagMainNew:ReleaseSubTabEntry(LuaIndex)
  if self.SubTabClickHandles and self.SubTabClickHandles[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubTabClickHandles[LuaIndex])
    self.SubTabClickHandles[LuaIndex] = nil
  end
end

function c_UMG_BagMainNew:ClearSubTabEntries(bClearList)
  local IndexList = {}
  for LuaIndex in pairs(self.SubTabClickHandles or {}) do
    IndexList[#IndexList + 1] = LuaIndex
  end
  for _, LuaIndex in ipairs(IndexList) do
    self:ReleaseSubTabEntry(LuaIndex)
  end
  if bClearList and self.WidgetBP and self.WidgetBP.TabSwitch then
    self.WidgetBP.TabSwitch.List_Tab:ClearItems()
  end
end

function c_UMG_BagMainNew:RefreshBottomArea()
  if not self.BagShowSystem then
    return
  end
  local FilterType = self.BagShowSystem:OnGetCurFilterType()
  local MainFilterID = self.BagShowSystem:OnGetMainFilterType()
  local bFilterVisible = false
  local bFilterActive = false
  if FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Equip or FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.MainEquip then
    bFilterVisible = false
  elseif FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation then
    bFilterVisible = true
    local motiveFilter = self.BagShowSystem:OnGetMotiveFilterMap()
    bFilterActive = nil ~= motiveFilter
  else
    local FilterRuleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterRuleTable)
    for _, FilterRule in pairs(FilterRuleTable) do
      if FilterRule.FilterID == MainFilterID then
        bFilterVisible = true
        break
      end
    end
    local CurrentFilterRules = self.BagShowSystem:GetFilterRule(MainFilterID)
    bFilterActive = CurrentFilterRules and #CurrentFilterRules > 0 or false
  end
  local FilterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable, MainFilterID)
  if not FilterData then
    _SP.Logger.LogCfgError("C_ItemFilterTable", MainFilterID, nil, "c_UMG_BagMainNew:RefreshBottomArea FilterData is nil")
    return
  end
  local OptionList = {}
  for _, SortID in ipairs(FilterData.SortRule or {}) do
    local SortData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemSortRuleTable, SortID)
    if SortData and SortData.SortName then
      OptionList[#OptionList + 1] = {
        ID = SortID,
        Name = SortData.SortName
      }
    end
  end
  self.SortIndex, self.SortOrder = self.BagShowSystem:GetFilterByFilterType(MainFilterID)
  self.SortIndex = self.SortIndex or OptionList[1] and OptionList[1].ID or 0
  self.SortOrder = self.SortOrder or _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Ascending
  self:SetWidgetLuaBindingValue("Button_Short_Decompose_Visibility", 1 == FilterData.ShowDecompose and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  if not self.FilterGroupController then
    return
  end
  self.FilterGroupController:SetShowData({
    OptionList = OptionList,
    SelectedID = self.SortIndex,
    SortOrder = self.SortOrder,
    bShowFilter = bFilterVisible,
    bFilterActive = bFilterActive,
    bShowReverse = #OptionList > 0,
    OnClickFilter = function()
      self:OnFilterGroupClickFilter()
    end,
    OnFilterRuleChanged = function(Rule)
      self:OnFilterGroupRuleChanged(Rule)
    end
  })
end

function c_UMG_BagMainNew:OnFilterGroupClickFilter()
  if not self.BagShowSystem then
    return
  end
  local FilterType = self.BagShowSystem:OnGetCurFilterType()
  if FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Equip or FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.MainEquip then
    self.BagShowSystem:UpdateEquipFilter()
  elseif FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.ConsumMaterial then
    self.BagShowSystem:UpdateConsumMaterialFilter()
  elseif FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation then
    self.BagShowSystem:UpdateMotivationFilter()
  end
end

function c_UMG_BagMainNew:OnFilterGroupRuleChanged(Rule)
  if type(Rule) ~= "table" or not self.BagShowSystem then
    return
  end
  local SelectedID = Rule.SelectedID or self.SortIndex
  local SortOrder = Rule.SortOrder or self.SortOrder or _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Ascending
  self.SortIndex = SelectedID
  self.SortOrder = SortOrder
  local MainFilterID = self.BagShowSystem:OnGetMainFilterType()
  if Rule.SelectedIndex ~= nil then
    self.BagShowSystem:SetFilterSortRule(MainFilterID, SelectedID)
  else
    self.BagShowSystem:SetFilterSortOrderType(MainFilterID, SortOrder)
  end
  self.BagShowSystem:TrackDataReport_Bag_BagSortClick({
    sort_type = tostring(SortOrder),
    sort_content = tostring(SelectedID or "")
  })
end

function c_UMG_BagMainNew:BindEvent_Button_Short_Decompose_ButtonClickedEvent()
  if not self.BagShowSystem then
    return
  end
  local FilterID = self.BagShowSystem:OnGetMainFilterType()
  local FilterType = self.BagShowSystem:OnGetCurFilterType()
  local FilterTypeConfig = _SP.DataManager.DataEnumTypeConfig.FilterType
  local DecomposeTypeConfig = _SP.DataManager.DataEnumTypeConfig.EDecomposeType
  local SystemFunctionTypeConfig = _SP.SystemFunctionController.Config.SystemFunctionType
  local DecomposeType = DecomposeTypeConfig.Item
  local SystemFunctionType
  if FilterType == FilterTypeConfig.Motivation then
    DecomposeType = DecomposeTypeConfig.Motive
    SystemFunctionType = SystemFunctionTypeConfig.CharacterMotive
  elseif FilterType == FilterTypeConfig.Equip or FilterType == FilterTypeConfig.MainEquip then
    DecomposeType = DecomposeTypeConfig.Equip
    SystemFunctionType = SystemFunctionTypeConfig.CharacterEquipment
  end
  if SystemFunctionType and not _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType) then
    if self.Popup then
      self.Popup:ShowToastWidgetByID(1000012137)
    end
    return
  end
  self.BagShowSystem:TrackDataReport_Bag_BagDecomposeClick({})
  _SP.SystemFunctionController:SwitchMutexGroup("DecomposeUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "DecomposeUI", {
    DecomposeType = DecomposeType,
    BagFilterID = FilterID,
    FilterType = FilterType
  }, false)
end

function c_UMG_BagMainNew:OnSetCurrencyWidget()
  if not self.BagShowSystem or not self.CurrencyController then
    return
  end
  self.CurrencyController:SetFeatureKey(nil)
  local CurFilterType = self.BagShowSystem:OnGetCurFilterType()
  local ShowNumData = self.BagShowSystem:GetBagMaxCell(CurFilterType)
  if ShowNumData then
    self.CurrencyController:SetCurrencyInfoList({})
    local FilterData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable, CurFilterType)
    if not FilterData then
      self.CurrencyController:SetTag_SPNamedSlot_Custom1(nil)
      return
    end
    local Title = _SP.MultiLanguageManager:GetLanguageTransData(FilterData.ShowNum or 1010700057) or ""
    local CurrentText = tostring(ShowNumData.CurNum)
    if ShowNumData.CurNum >= ShowNumData.MaxCell then
      CurrentText = "<S_Warn24_O>" .. CurrentText .. "</>"
    end
    self.CurrencyController:SetTag_SPNamedSlot_Custom1("Text_Cell", Title .. " " .. CurrentText .. "/" .. tostring(ShowNumData.MaxCell))
    return
  end
  self.CurrencyController:SetTag_SPNamedSlot_Custom1(nil)
  local CurrencyTypeList = self.BagShowSystem:OnGetCurrencyType()
  local CurrencyInfoList = {}
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  for _, CurrencyType in ipairs(CurrencyTypeList or {}) do
    local ItemID = ItemTableReader and ItemTableReader:GetMoneyItemID(CurrencyType)
    if ItemID then
      CurrencyInfoList[#CurrencyInfoList + 1] = {ItemID = ItemID}
    end
  end
  self.CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_BagMainNew:InitRightItemDetail()
  self.SwitchIndex = 1
  self:SetWidgetLuaBindingValue("WidgetSwitcher_ItemOrMotive_ActiveWidgetIndex", 1)
  self:SetWidgetSwitcherVisible(self.WidgetBP.WidgetSwitcher_ItemOrMotive, 1)
  self.IsFirstShowDetail = false
  self.UMG_Common_ItemTooltip_Basic:ItemTooltip_Basic_Init(self.ParentSubModule, "ItemToolTip", "Bag")
  self.UMG_Common_ItemTooltip_Motive:ItemTooltip_Motive_Init(self.ParentSubModule, "MotiveCost", "Bag")
  self.UMG_Common_ItemTooltip_Equipment:ItemTooltip_Equipment_Init(self.ParentSubModule, "EquipCost", "Bag")
  self.UMG_Common_ItemTooltip_Equipment_Core:ItemTooltip_Equipment_Core_Init(self.ParentSubModule, "CoreEquipCost", "Bag")
  self.UMG_Common_ItemTooltip_Consumable:ItemTooltip_Consumable_Init(self.ParentSubModule, "ConsumableTCost", "Bag")
  self._BasicTimedItemDetail = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.UMG_Common_ItemTooltip_Basic.WidgetBP.TimedItem)
  self._ConsumableTimedItemDetail = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.UMG_Common_ItemTooltip_Consumable.WidgetBP.TimedItem)
  self:_BindTimedItemDetails()
end

function c_UMG_BagMainNew:UnInitRightItemDetail()
  self._BasicTimedItemDetail = nil
  self._ConsumableTimedItemDetail = nil
  self._ActiveTimedItemDetail = nil
  if self.UMG_Common_ItemTooltip_Basic then
    self.UMG_Common_ItemTooltip_Basic:ItemTooltip_Basic_UnInit()
    self.UMG_Common_ItemTooltip_Basic = nil
  end
  if self.UMG_Common_ItemTooltip_Motive then
    self.UMG_Common_ItemTooltip_Motive:ItemTooltip_Motive_UnInit()
    self.UMG_Common_ItemTooltip_Motive = nil
  end
  if self.UMG_Common_ItemTooltip_Equipment then
    self.UMG_Common_ItemTooltip_Equipment:ItemTooltip_Equipment_UnInit()
    self.UMG_Common_ItemTooltip_Equipment = nil
  end
  if self.UMG_Common_ItemTooltip_Equipment_Core then
    self.UMG_Common_ItemTooltip_Equipment_Core:ItemTooltip_Equipment_Core_UnInit()
    self.UMG_Common_ItemTooltip_Equipment_Core = nil
  end
  if self.UMG_Common_ItemTooltip_Consumable then
    self.UMG_Common_ItemTooltip_Consumable:ItemTooltip_Consumable_UnInit()
    self.UMG_Common_ItemTooltip_Consumable = nil
  end
  self.IsFirstShowDetail = nil
  self.SwitchIndex = nil
end

function c_UMG_BagMainNew:OpenRightItemDetail(ItemData, bShowDetail)
  if not ItemData then
    return
  end
  local ItemType = ItemData.ItemType
  local SwitchIndex = 0
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    SwitchIndex = 3
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Equipment then
    SwitchIndex = 1
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.MainEquipment then
    SwitchIndex = 2
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyAttr or ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyBuff or ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Satiety then
    SwitchIndex = 4
  end
  if self.SwitchIndex ~= SwitchIndex then
    self.SwitchIndex = SwitchIndex
    self:SetWidgetLuaBindingValue("WidgetSwitcher_ItemOrMotive_ActiveWidgetIndex", SwitchIndex)
    self:SetWidgetSwitcherVisible(self.WidgetBP.WidgetSwitcher_ItemOrMotive, SwitchIndex)
  end
  self.SelectData = ItemData
  if not self.IsFirstShowDetail then
    self.IsFirstShowDetail = true
    self:SetWidgetLuaBindingValue("WidgetSwitcher_ItemOrMotive_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:ShowRightDetail()
    return
  end
  if nil == bShowDetail then
    bShowDetail = true
  elseif not bShowDetail then
    self:SetWidgetLuaBindingValue("VerticalBox_Right_Visibility", UE.ESlateVisibility.Collapsed)
    self:ShowRightDetail()
  end
  self:AnimEnd(bShowDetail)
end

function c_UMG_BagMainNew:ShowRightDetail()
  if not self.SelectData then
    return
  end
  local ItemType = self.SelectData.ItemType
  self._ActiveTimedItemDetail = nil
  self:_BindTimedItemDetails()
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    self.UMG_Common_ItemTooltip_Motive:ShowItemToolTip(self.SelectData.MotiveData)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Equipment then
    self.UMG_Common_ItemTooltip_Equipment:ShowItemToolTip(self.SelectData.EquipmentData)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.MainEquipment then
    self.UMG_Common_ItemTooltip_Equipment_Core:ShowItemToolTip(self.SelectData.EquipmentData)
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyAttr or ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyBuff or ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Satiety then
    self._ActiveTimedItemDetail = self._ConsumableTimedItemDetail
    self.UMG_Common_ItemTooltip_Consumable:ShowItemToolTip(self.SelectData)
  else
    self._ActiveTimedItemDetail = self._BasicTimedItemDetail
    self.UMG_Common_ItemTooltip_Basic:ShowItemToolTip(self.SelectData)
  end
  self:UpdateRightAndBottomButtonVis()
  self:_RequestTimedItemCountdownRefresh()
end

function c_UMG_BagMainNew:_BindTimedItemDetails()
  if self._BasicTimedItemDetail then
    self._BasicTimedItemDetail:SetExternalCountdownDriver(self, self._OnTimedItemDetailRefreshRequested)
  end
  if self._ConsumableTimedItemDetail then
    self._ConsumableTimedItemDetail:SetExternalCountdownDriver(self, self._OnTimedItemDetailRefreshRequested)
  end
end

function c_UMG_BagMainNew:_OnTimedItemDetailRefreshRequested(Controller)
  if Controller == self._ActiveTimedItemDetail then
    self:_RequestTimedItemCountdownRefresh()
  end
end

function c_UMG_BagMainNew:_RequestTimedItemCountdownRefresh()
  if self.bTimedItemPageVisible and not self.IsRefreshingItemList and self.BagShowSystem then
    self.BagShowSystem:RequestTimedItemCountdownRefresh()
  end
end

function c_UMG_BagMainNew:_OnTimedItemCountdownRefresh(NowTime)
  if not self.bTimedItemPageVisible then
    return
  end
  local bNeedTick = false
  for GroupKey in pairs(self.VisibleTimedEntryByGroupKey or {}) do
    bNeedTick = self:RefreshVisibleTimedEntry(GroupKey, NowTime) or bNeedTick
  end
  bNeedTick = self._ActiveTimedItemDetail and self.SelectData and self._ActiveTimedItemDetail:RefreshTimedItemAtTime(NowTime) or bNeedTick
  self.BagShowSystem:SetTimedItemCountdownEnabled(bNeedTick)
end

function c_UMG_BagMainNew:AnimEnd(bShowDetail)
  if not self.WidgetBP.VerticalBox_Right:IsVisible() then
    self:SetWidgetLuaBindingValue("VerticalBox_Right_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("WidgetSwitcher_ItemOrMotive_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:PlayRightItemDetailAnimStart(bShowDetail)
end

function c_UMG_BagMainNew:PlayRightItemDetailAnimStart(bShowDetail)
  if bShowDetail then
    self:ShowRightDetail()
  end
  self:StopUserWidgetAnimation(self.WidgetBP, "ItemOrMotive_Switch")
  self:PlayUserWidgetAnimation_ReceiveEndByTimer({
    WidgetBP = self.WidgetBP,
    AnimationName = "ItemOrMotive_Switch",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward,
      RestoreState = false
    },
    LuaObject = self
  })
end

function c_UMG_BagMainNew:UpdateItemOrMotive(ItemData)
  self:OpenRightItemDetail(ItemData, false)
end

function c_UMG_BagMainNew:UpdateRightAndBottomButtonVis()
  local bVisible = false
  local ButtonTextID = 1690000052
  local FilterType = self.BagShowSystem:OnGetCurFilterType()
  if FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.MainEquip then
    bVisible = true
    ButtonTextID = 1011900007
  elseif FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation then
    bVisible = true
    ButtonTextID = 1010700070
  elseif self.SelectData then
    if self.SelectData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.SatietyAttr or self:_IsStaminaRestoreItem(self.SelectData.item_id) then
      bVisible = true
    elseif self.SelectData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.BookCollection and self.ItemTableReader then
      local ItemData = self.ItemTableReader:GetItemTableDataByID(self.SelectData.item_id)
      local UseEffectType = self.ItemTableReader:GetItemUseEffectTypeByID(self.SelectData.item_id)
      bVisible = ItemData and ItemData.Param and UseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.OpenBookUI and ItemData.Param[1] > 0
    end
    if not bVisible and self.ItemTableReader then
      local UseEffectType = self.ItemTableReader:GetItemUseEffectTypeByID(self.SelectData.item_id)
      local UseButtonEffectTypeSet = self.ParentSubModule.SubModuleConfig.UseButtonEffectTypeSet
      bVisible = nil ~= UseButtonEffectTypeSet and true == UseButtonEffectTypeSet[UseEffectType]
    end
  end
  self:SetWidgetLuaBindingValue("UMG_Common_Btn_Primary_Light_Visibility", bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.UMG_Common_Btn_Primary_Light:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(ButtonTextID))
end

function c_UMG_BagMainNew:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent()
  if not self.SelectData then
    return
  end
  local FilterType = self.BagShowSystem:OnGetCurFilterType()
  if not self:IsCanClickUseBtn(FilterType) then
    return
  end
  if FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.MainEquip then
    self:TrackDataReport_Bag_BagUpgradeClick("3", self.SelectData.item_id, self.SelectData.Rare or 0)
    _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {
      EquipmentUID = self.SelectData.EquipmentData.UID
    }, "Equipment")
  elseif FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation then
    local MotiveData = self.SelectData.MotiveData
    if not MotiveData then
      return
    end
    self:TrackDataReport_Bag_BagUpgradeClick("1", MotiveData.ItemID, MotiveData.Rare or 0)
    _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {
      MotiveUID = MotiveData.UniqueID
    }, "Motive")
  elseif FilterType ~= _SP.DataManager.DataEnumTypeConfig.FilterType.Equip then
    self:TrackDataReport_Bag_BagUpgradeClick("2", self.SelectData.item_id, self.SelectData.Rare or 0)
    self:UseItemEvent()
  end
end

function c_UMG_BagMainNew:IsCanClickUseBtn(FilterType)
  if not self.Popup then
    return false
  end
  if FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.MainEquip and not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.CharacterEquipment) then
    self.Popup:ShowToastWidgetByID(1000012137)
    return false
  end
  return true
end

function c_UMG_BagMainNew:TrackDataReport_Bag_BagUpgradeClick(ButtonName, ItemID, ItemQuality)
  self.BagShowSystem:TrackDataReport_Bag_BagUpgradeClick({
    button_name = ButtonName,
    item_id = ItemID,
    item_quality = ItemQuality
  })
end

function c_UMG_BagMainNew:CloseBackpack()
  if not self.ViewModel or not self.BagShowSystem then
    return
  end
  self.BagShowSystem.BagWidgetOpen = false
  self.BagShowSystem:OnLeaveBagWidget()
end

function c_UMG_BagMainNew:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseBackpack()
end

function c_UMG_BagMainNew:Button_Decompose_OnButtonClicked()
  self:BindEvent_Button_Short_Decompose_ButtonClickedEvent()
end

function c_UMG_BagMainNew:UseItemEvent()
  if not self.SelectData then
    return
  end
  local ItemUseData = {}
  for Key, Value in pairs(self.SelectData) do
    ItemUseData[Key] = "item_num" == Key and 1 or Value
  end
  local CDTime = self.SelectData.CDData and self.SelectData.CDData.CDTime
  if CDTime and CDTime > 0 then
    if not _SP.GameTimeClockSystem:IsServerTimeValid() then
      return
    end
    local RemainingTime = CDTime - _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
    if RemainingTime > 0 then
      self.Popup:ShowToastWidgetByID(1010700127, _SP.LocalizeUtil.LocalizeMark(0), self.SelectData.Name, RemainingTime)
      return
    end
  end
  local UseEffectType = self.ItemTableReader and self.ItemTableReader:GetItemUseEffectTypeByID(self.SelectData.item_id) or 0
  if UseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.SelectAward then
    self:TryPrepareSelectAwardItemUse(ItemUseData)
    return
  end
  if UseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.ShowCoreCollectionIcon then
    self:UseCoreCollectionIconItem(ItemUseData)
    return
  end
  if UseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.ConvertMonthCard then
    local bCanUse, MonthCardID, MonthCardModule = self:_CanUseMonthCardItem(ItemUseData.item_id)
    if nil == bCanUse then
      _SP.Logger.LogError(string.format("c_UMG_BagMainNew:UseItemEvent invalid month card item config, itemID: %s", tostring(ItemUseData.item_id)))
      return
    end
    if not bCanUse then
      self.Popup:ShowToastWidgetByID(MonthCardModule.SubModuleConfig.MonthCardItemUseToastID.DaysOverLimit)
      return
    end
    if MonthCardID and MonthCardModule then
      MonthCardModule:MarkMonthCardItemUse(MonthCardID)
      local bSent = self.BagShowSystem:UseItemByInstance(ItemUseData)
      if not bSent then
        MonthCardModule:CancelMonthCardItemUse(MonthCardID)
      end
      return
    end
  end
  if UseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.ConvertBattlePass then
    local bigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
    if nil ~= bigMonthCardModule then
      bigMonthCardModule:MarkBigMonthCardItemUse(ItemUseData.item_id)
      local bSent = self.BagShowSystem:UseItemByInstance(ItemUseData)
      if not bSent then
        bigMonthCardModule:CancelBigMonthCardItemUse(ItemUseData.item_id)
      end
      return
    end
  end
  if 0 == self.BagShowSystem:GetIsShowEffectByID(self.SelectData.item_id) then
    if self:_IsStaminaRestoreItem(ItemUseData.item_id) then
      _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
        StaminaType = self:_GetStaminaRestoreItemType(ItemUseData.item_id),
        BagEntry = true,
        ItemId = ItemUseData.item_id
      }, "StaminaExchangeUI")
      return
    end
    if ItemUseData.ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.BookCollection and self.ItemTableReader then
      local ItemData = self.ItemTableReader:GetItemTableDataByID(ItemUseData.item_id)
      local OpenCollectionParam = ItemData and ItemData.Param and ItemData.Param[1]
      if UseEffectType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.OpenBookUI and OpenCollectionParam and OpenCollectionParam > 0 then
        _SP.SystemFunctionController:SwitchGroupByUserOperation("BookCollectionContentUI", {
          ItemID = ItemUseData.item_id
        })
        self:MarkCurSelectItemRedDotRead(ItemUseData.item_id)
        return
      end
    end
    self.BagShowSystem:UseItemByInstance(ItemUseData)
    return
  end
  self.BagShowSystem:OpenItemUsePopup(self.SelectData)
end

function c_UMG_BagMainNew:_CanUseMonthCardItem(itemID)
  local itemConfig = self.ItemTableReader and self.ItemTableReader:GetItemTableDataByID(itemID)
  local monthCardID = itemConfig and itemConfig.Param and itemConfig.Param[1]
  if not monthCardID or monthCardID <= 0 then
    return nil, nil, nil
  end
  local monthCardConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MonthCardTable, monthCardID)
  local MonthCardModule = self:GetOtherSubModule("StoreModule")
  if not monthCardConfig or not MonthCardModule then
    return nil, monthCardID, MonthCardModule
  end
  local chargeDays = monthCardConfig.ChargeDays or 0
  local daysUpLimit = monthCardConfig.DaysUplimit or 0
  local remainDays = MonthCardModule:GetMonthCardTime(monthCardID)
  return chargeDays > 0 and daysUpLimit > 0 and daysUpLimit >= remainDays + chargeDays, monthCardID, MonthCardModule
end

function c_UMG_BagMainNew:TryPrepareSelectAwardItemUse(ItemUseData)
  local SelectGiftUI = self:GetOtherSubModule("SelectGiftUI")
  if not SelectGiftUI then
    if self.Popup then
      self.Popup:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.SelectAwardUnavailableToastID)
    end
    return nil
  end
  local Title
  local ItemData = self.PlayerDetailDataModule:GetItemDataByID(ItemUseData.item_id)
  if ItemData then
    Title = ItemData.Name
  end
  local TipText
  local ItemType = SelectGiftUI:GetSelectGiftChildItemType(ItemUseData.item_id)
  if ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard then
    TipText = 1010700187
  elseif ItemType == _SP.DataManager.DataEnumTypeConfig.ItemType.Motive then
    TipText = 1010700188
  end
  return SelectGiftUI:BuildSelectAwardUseParam(ItemUseData.item_id, Title, TipText, true)
end

function c_UMG_BagMainNew:UseCoreCollectionIconItem(ItemUseData)
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    return
  end
  if 0 == UrbanMemoryModule:GetTrackedCollectionInstanceID() then
    self:ExecuteCoreCollectionIconSearch(ItemUseData)
    return
  end
  local ItemName = ""
  local ItemUIInfo = self.ItemTableReader ~= nil and self.ItemTableReader:GetItemUIConfig(tonumber(ItemUseData.item_id)) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, tonumber(ItemUseData.item_id))
  if ItemUIInfo and ItemUIInfo.Name then
    ItemName = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(ItemUIInfo.Name)) or ""
  end
  local Content = string.gsub(_SP.MultiLanguageManager:GetLanguageTransData(1010700150) or "", "{0}", ItemName)
  self.Popup:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014) or "",
    content = Content,
    confirmCallBack = function()
      self:ExecuteCoreCollectionIconSearch(ItemUseData)
    end,
    cancelCallBack = function()
    end,
    luaObject = self
  })
end

function c_UMG_BagMainNew:ExecuteCoreCollectionIconSearch(ItemUseData)
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  local CollectionObjectModule = _SP.ModuleManager.CurrentModule:GetSubModule("CollectionObjectSystem")
  if not UrbanMemoryModule or not CollectionObjectModule then
    return
  end
  if self.OnItemUsedHandle then
    if UrbanMemoryModule:IsCoreCollectionIconSearchPending(self.PendingItemID, self.PendingFoundInstanceID) then
      return
    end
    self:ClearPendingCoreCollectionIconSearch()
  end
  local CoreCollectionItemID = -1
  local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
  if ItemTable and ItemTable[ItemUseData.item_id] and ItemTable[ItemUseData.item_id].Param then
    CoreCollectionItemID = ItemTable[ItemUseData.item_id].Param[1]
  end
  local FoundLocation, _, FoundInstanceID = CollectionObjectModule:GetNearestCoreCollectionLocation(CoreCollectionItemID)
  if not FoundLocation then
    local ItemName = ""
    local ItemUIInfo = self.ItemTableReader ~= nil and self.ItemTableReader:GetItemUIConfig(tonumber(ItemUseData.item_id)) or _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, tonumber(ItemUseData.item_id))
    if ItemUIInfo and ItemUIInfo.Name then
      ItemName = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(ItemUIInfo.Name)) or ""
    end
    self.Popup:OnOpenDialog({
      title = _SP.MultiLanguageManager:GetLanguageTransData(1000100014) or "",
      content = string.gsub(_SP.MultiLanguageManager:GetLanguageTransData(1010700151) or "", "{0}", ItemName),
      confirmCallBack = function()
      end,
      luaObject = self
    })
    return
  end
  local BagDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not BagDataSystem then
    return
  end
  if not UrbanMemoryModule:BeginCoreCollectionIconSearch(ItemUseData.item_id, FoundInstanceID) then
    return
  end
  self.PendingItemID = ItemUseData.item_id
  self.PendingFoundInstanceID = FoundInstanceID
  self.PendingTrackedID = UrbanMemoryModule:GetTrackedCollectionInstanceID()
  self.OnItemUsedHandle = BagDataSystem.OnBagItemUsedEvent:Register(self, self.OnBagItemUsedCallback)
  self.OnItemUseFailedHandle = BagDataSystem.OnBagItemUseFailedEvent:Register(self, self.OnBagItemUseFailedCallback)
  local IsSent = self.BagShowSystem:UseItemByInstance(ItemUseData)
  if not IsSent then
    UrbanMemoryModule:CancelCoreCollectionIconSearch(ItemUseData.item_id, FoundInstanceID)
    self:ClearPendingCoreCollectionIconSearch()
  end
end

function c_UMG_BagMainNew:OnBagItemUsedCallback(Msg)
  if not Msg or Msg.item_id ~= self.PendingItemID then
    return
  end
  local FoundInstanceID = self.PendingFoundInstanceID
  local TrackedID = self.PendingTrackedID
  self:ClearPendingCoreCollectionIconSearch()
  if 0 ~= Msg.result or (Msg.success or 0) <= 0 then
    return
  end
  local UrbanMemoryModule = _SP.ModuleManager.CurrentModule:GetSubModule("UrbanMemory")
  if not UrbanMemoryModule then
    return
  end
  if not UrbanMemoryModule:ResolveCoreCollectionIconSearchResponse(Msg, FoundInstanceID) then
    return
  end
  _SP.Logger.LogFormat("[UrbanMemory] c_UMG_BagMainNew:OnBagItemUsedCallback - Discovery confirmed, ItemID=%s, InstanceID=%s, NeedTrack=%s", tostring(Msg.item_id), tostring(FoundInstanceID), tostring(FoundInstanceID ~= TrackedID))
  if FoundInstanceID ~= TrackedID then
    UrbanMemoryModule:Send_CS_URBAN_MEMORY_SET_TRACK_REQ(FoundInstanceID)
  else
    UrbanMemoryModule:JumpToMapCoreCollectionByInstanceID(nil, FoundInstanceID)
  end
end

function c_UMG_BagMainNew:OnBagItemUseFailedCallback(Ret)
  if Ret and Ret.item_id == self.PendingItemID then
    self:ClearPendingCoreCollectionIconSearch()
  end
end

function c_UMG_BagMainNew:MarkCurSelectItemRedDotRead(ItemID)
  if ItemID and self.SelectData and ItemID == self.SelectData.item_id then
    self:MarkCurrentItemRedDotRead()
  end
end

function c_UMG_BagMainNew:_IsStaminaRestoreItem(ItemID)
  return self.StaminaExchangeModule and self.StaminaExchangeModule:GetStaminaTypeByItemID(ItemID, true) ~= nil or false
end

function c_UMG_BagMainNew:_GetStaminaRestoreItemType(ItemID)
  return self.StaminaExchangeModule and self.StaminaExchangeModule:GetStaminaTypeByItemID(ItemID, true)
end

function c_UMG_BagMainNew:SetWidgetSwitcherVisible(WidgetSwitcher, ActiveIndex)
  if not WidgetSwitcher then
    return
  end
  for Index = 0, WidgetSwitcher:GetChildrenCount() - 1 do
    local Child = WidgetSwitcher:GetChildAt(Index)
    if Child then
      Child:SetVisibility(Index == ActiveIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_BagMainNew:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and self.GameSettingSubModule and self.InputSystem then
    local CurrentCloseKey = tostring(self.GameSettingSubModule:GetPlayerMappingCurrentKey("CloseBackpack") or "")
    local ActionNameToLogicKeyMap = self.InputSystem:GetActionNameToLogicKeyMap()
    local CloseBackpackLogicKey = ActionNameToLogicKeyMap and ActionNameToLogicKeyMap.CloseBackpack
    if "" ~= CurrentCloseKey and "None" ~= CurrentCloseKey and UIInputEvent.InputLogicKey == CloseBackpackLogicKey or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_B then
      self:CloseBackpack()
      return true
    end
  end
  return false
end

return c_UMG_BagMainNew

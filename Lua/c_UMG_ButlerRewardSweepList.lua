local c_UMG_ButlerRewardSweepList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ButlerRewardSweepList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.WidgetBP.Panel_CharacterGuideBook:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetHandleMap = {}
  self.WidgetBPHandleList = {}
  self.WidgetBPTabHandleList = {}
  self.SlotClickHandleMap = {}
  self.DungeonRewardInitHandleMap = {}
  self.DungeonRewardReleasedHandleMap = {}
  self.ItemAwardClick = {}
  self.DungeonRewardShowItemHandleMap = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.TabIDList = {}
  self.TabInfoMap = {}
  self.CurSelectTabIndex = -1
  self.InitTabIndex = nil
  self.bIsTabLoadedFinish = false
  self.TabWidget = nil
  self.CurSweepLevelItemList = {}
  self.CurSweepDungeonItemList = {}
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Level.BP_OnEntryInitialized, self, self.OnEntryInitialized_Level)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Dungeon.BP_OnEntryInitialized, self, self.OnEntryInitialized_Dungeon)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Level.BP_OnEntryReleased, self, self.OnEntryReleased_Level)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Dungeon.BP_OnEntryReleased, self, self.OnEntryReleased_Dungeon)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Level.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Dungeon.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.RewardSystem = self:GetSubModuleSystem("ButlerRewardSystem")
  local Popup = self:GetOtherSubModule("Popup")
  if Popup then
    self.PopupModule = Popup
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  local butlerSystem = self.RewardSystem and self.RewardSystem:GetButlerSystem()
  if nil ~= butlerSystem and nil == self.DungeonSweepBindID then
    self.DungeonSweepBindID = butlerSystem:RegisterOnDungeonSweepDelegate(self, self.UpdateCurSlot)
  end
end

function c_UMG_ButlerRewardSweepList:OnUnInitialize()
  for _, Handle in pairs(self.WidgetBPHandleList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetBPHandleList = {}
  for _, Handle in pairs(self.WidgetBPTabHandleList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetBPTabHandleList = {}
  for _, Handle in pairs(self.WidgetHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetHandleMap = {}
  if self.RewardSystem ~= nil then
    local butlerSystem = self.RewardSystem:GetButlerSystem()
    if nil ~= butlerSystem and nil ~= self.DungeonSweepBindID then
      butlerSystem:UnRegisterOnDungeonSweepDelegate(self.DungeonSweepBindID)
      self.DungeonSweepBindID = nil
    end
  end
  self:ReleaseSweepSlotData()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_ButlerRewardSweepList:OnShow()
  self.bIsTabLoadedFinish = false
end

function c_UMG_ButlerRewardSweepList:OnHidden()
  for _, Handle in pairs(self.WidgetBPTabHandleList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetBPTabHandleList = {}
  self.TabWidget = nil
  for _, Handle in pairs(self.WidgetHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetHandleMap = {}
  self:ReleaseSweepSlotData()
end

function c_UMG_ButlerRewardSweepList:UpdateCurSlot(bSuccess, DungeonID, RemainCount, RewardList)
  if not bSuccess then
    return
  end
  if not self.RewardSystem then
    return
  end
  self.RewardSystem:RefreshSweepTabData()
  local TabID = self.TabIDList[self.CurSelectTabIndex]
  if not TabID then
    return
  end
  local ItemList = self.RewardSystem:GetSweepItemListByTabID(TabID)
  self:OnDungeonTabSelected(self.CurSelectTabIndex, ItemList, true)
end

function c_UMG_ButlerRewardSweepList:InitializeTab(Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_ButlerRewardSweepList:InitializeTab Widget is nil")
    return
  end
  for _, Handle in pairs(self.WidgetBPTabHandleList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetBPTabHandleList = {}
  for _, Handle in pairs(self.WidgetHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetHandleMap = {}
  self:RefreshTabData()
  self.TabWidget = Widget
  self.WidgetBPTabHandleList[#self.WidgetBPTabHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.BP_OnEntryInitialized, self, self.OnEntryInitialized_Tab)
  self.WidgetBPTabHandleList[#self.WidgetBPTabHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.BP_OnEntryReleased, self, self.OnEntryReleased_Tab)
  self.WidgetBPTabHandleList[#self.WidgetBPTabHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.BP_OnListInitFinished, self, self.OnTabInitFinished)
  local Temp = {}
  for _, ID in pairs(self.TabIDList) do
    table.insert(Temp, 0)
  end
  Widget:SetEntryList(Temp)
end

function c_UMG_ButlerRewardSweepList:RefreshTabData()
  self.TabIDList = self.RewardSystem:GetSweepTabIDList()
  self.TabInfoMap = self.RewardSystem:GetSweepTabInfoMap()
  if self.TabIDList[1] then
    self.InitTabIndex = 1
  else
    self.InitTabIndex = nil
    self.CurSelectTabIndex = -1
    self.CurSweepLevelItemList = {}
    self.CurSweepDungeonItemList = {}
  end
end

function c_UMG_ButlerRewardSweepList:OnTabInitFinished(DelegateID)
  self.bIsTabLoadedFinish = true
  if not self.InitTabIndex then
    return
  end
  local TabID = self.TabIDList[self.InitTabIndex]
  local ItemList = TabID and self.RewardSystem:GetSweepItemListByTabID(TabID)
  self:OnDungeonTabSelected(self.InitTabIndex, ItemList, true)
  self.InitTabIndex = nil
  _SP.UIManager:SwitchFocus(self.TabWidget)
end

function c_UMG_ButlerRewardSweepList:OnListInitFinished(DelegateID)
end

function c_UMG_ButlerRewardSweepList:OnDungeonTabSelected(TabIndex, ItemList, NotPlayAnimation)
  local PrevSelectedIndex = self.CurSelectTabIndex
  self.CurSelectTabIndex = TabIndex
  if self.bIsTabLoadedFinish and self.TabWidget then
    local PrevWidget = self.TabWidget:GetEntryWidgetFromItem(PrevSelectedIndex - 1)
    self:SetTabSelectedUI(PrevWidget, false, NotPlayAnimation)
    local CurWidget = self.TabWidget:GetEntryWidgetFromItem(self.CurSelectTabIndex - 1)
    self:SetTabSelectedUI(CurWidget, true, NotPlayAnimation)
    self.TabWidget:BP_SetSelectedItem(self.CurSelectTabIndex - 1)
  end
  local LevelItemList = {}
  local DungeonItemList = {}
  for _, Item in ipairs(ItemList or {}) do
    if Item.ListType == self.RewardSystem.SweepListType.Dungeon then
      DungeonItemList[#DungeonItemList + 1] = Item
    else
      LevelItemList[#LevelItemList + 1] = Item
    end
  end
  self.CurSweepLevelItemList = LevelItemList
  self.CurSweepDungeonItemList = DungeonItemList
  self.WidgetBP.Overlay_Level:SetVisibility(#LevelItemList > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Overlay_Dungeon:SetVisibility(#DungeonItemList > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:RefreshUniFallViewData()
end

function c_UMG_ButlerRewardSweepList:RefreshUniFallViewData()
  self:ReleaseSweepSlotData()
  self.WidgetBP.UniFallView_Level:BP_ResetItems(#self.CurSweepLevelItemList)
  self.WidgetBP.UniFallView_Dungeon:BP_ResetItems(#self.CurSweepDungeonItemList)
end

function c_UMG_ButlerRewardSweepList:ReleaseSweepSlotData()
  for _, HandleList in pairs(self.SlotClickHandleMap) do
    for _, Handle in pairs(HandleList) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
  end
  self.SlotClickHandleMap = {}
  for _, InitHandle in pairs(self.DungeonRewardInitHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(InitHandle)
  end
  self.DungeonRewardInitHandleMap = {}
  for _, ReleasedHandle in pairs(self.DungeonRewardReleasedHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ReleasedHandle)
  end
  self.DungeonRewardReleasedHandleMap = {}
  for _, RewardClickMap in pairs(self.ItemAwardClick) do
    for _, Handle in pairs(RewardClickMap) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
  end
  self.ItemAwardClick = {}
  for _, ItemShowMap in pairs(self.DungeonRewardShowItemHandleMap) do
    for _, Handle in pairs(ItemShowMap) do
      if nil ~= Handle then
        _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
      end
    end
  end
  self.DungeonRewardShowItemHandleMap = {}
end

function c_UMG_ButlerRewardSweepList:UnRegisterSlotClickHandles(Widget)
  local HandleList = self.SlotClickHandleMap[Widget]
  if HandleList then
    for _, Handle in pairs(HandleList) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
    self.SlotClickHandleMap[Widget] = nil
  end
end

function c_UMG_ButlerRewardSweepList:OnEntryInitialized_Tab(DelegateID, index, Widget)
  if not self.TabInfoMap then
    return
  end
  local TabIndex = index + 1
  if self.WidgetHandleMap[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WidgetHandleMap[index])
    self.WidgetHandleMap[index] = nil
  end
  self.WidgetHandleMap[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnButtonClicked_Tab, index)
  local TabID = self.TabIDList[TabIndex]
  local TabData = self.TabInfoMap[TabID]
  if not TabData then
    return
  end
  local TabConfig = TabData.DungeonTabConfig
  Widget.Text_NameSel:SetText(self:GetLanguageText(TabConfig.TabName))
  Widget.Text_NameNoSel:SetText(self:GetLanguageText(TabConfig.TabName))
  local TabDesc = self:GetLanguageText(TabConfig.TabDesc)
  if nil == TabDesc or "" == TabDesc then
    Widget.Text_DetailSel:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Text_DetailNoSel:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Text_DetailSel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Text_DetailNoSel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Text_DetailSel:SetText(TabDesc)
    Widget.Text_DetailNoSel:SetText(TabDesc)
  end
  self:SetTabSelectedUI(Widget, false, true)
end

function c_UMG_ButlerRewardSweepList:OnEntryReleased_Tab(DelegateID, index)
  if self.WidgetHandleMap[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WidgetHandleMap[index])
    self.WidgetHandleMap[index] = nil
  end
end

function c_UMG_ButlerRewardSweepList:SetTabSelectedUI(Widget, bIsSelected, NotPlayAnim)
  if not Widget then
    return
  end
  if bIsSelected then
    Widget.Panel_Sel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif NotPlayAnim then
    Widget.Panel_Sel:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  Widget:WBPSetSelect(bIsSelected)
end

function c_UMG_ButlerRewardSweepList:OnButtonClicked_Tab(DelegateID, index)
  local TabIndex = index + 1
  if TabIndex == self.CurSelectTabIndex then
    return
  end
  local TabID = self.TabIDList[TabIndex]
  if not TabID then
    return
  end
  local ItemList = self.RewardSystem:GetSweepItemListByTabID(TabID)
  self:OnDungeonTabSelected(TabIndex, ItemList)
end

function c_UMG_ButlerRewardSweepList:OnEntryInitialized_Level(DelegateID, index, Widget)
  local Item = self.CurSweepLevelItemList[index + 1]
  if not Item then
    return
  end
  self:InitLevelSlot(Widget, index, Item)
end

function c_UMG_ButlerRewardSweepList:OnEntryReleased_Level(DelegateID, index, Widget)
  self:UnRegisterSlotClickHandles(Widget)
end

function c_UMG_ButlerRewardSweepList:InitLevelSlot(Widget, _index, Item)
  if not Widget or not Item then
    return
  end
  Widget.Text_Name:SetText(self:GetLanguageText(Item.Name))
  Widget.Text_SecondaryName:SetText(self:GetLanguageText(Item.Desc))
  Widget.Text_Go:SetText(self:GetLanguageText(Item.GoText))
  if Widget.Ol_Lock and Widget.Text_Lock then
    Widget.Ol_Lock:SetVisibility(Item.IsLock and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.Text_Lock:SetText(self:GetLanguageText(Item.LockDesc))
  end
  if Widget.Ol_Disable then
    Widget.Ol_Disable:SetVisibility(UE.ESlateVisibility.Collapsed)
    if not Item.IsLock then
      Widget.Ol_Disable:SetVisibility(Item.IsDisable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
  if Widget.UMG_DetectiveGuideUI_Common_Power then
    Widget.UMG_DetectiveGuideUI_Common_Power:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if Item.Icon and Widget.ImgLevel then
    self.IconLoader:LoadIcon(Item.Icon, self, self.OnLoadSlotIcon, Widget, "ImgLevel")
  end
  if Item.ItemIcon and Widget.Img_Potential_Icon then
    self.IconLoader:LoadIcon(Item.ItemIcon, self, self.OnLoadSlotIcon, Widget, "Img_Potential_Icon")
  end
  self:UnRegisterSlotClickHandles(Widget)
  local HandleList = {}
  self.SlotClickHandleMap[Widget] = HandleList
  if Widget.Btn_Level then
    HandleList[#HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Level.OnClicked, self, self.OnButtonClicked_Slot, Item)
  end
  if Widget.UMG_Common_Btn_CircleL and Widget.UMG_Common_Btn_CircleL.Btn_ClickArea then
    HandleList[#HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Btn_CircleL.Btn_ClickArea.OnClicked, self, self.OpenRewardItemTip, Item.DungeonID)
  end
end

function c_UMG_ButlerRewardSweepList:OnEntryInitialized_Dungeon(DelegateID, index, Widget)
  local Item = self.CurSweepDungeonItemList[index + 1]
  if not Item then
    return
  end
  self:InitDungeonSlot(Widget, index, Item)
end

function c_UMG_ButlerRewardSweepList:OnEntryReleased_Dungeon(DelegateID, index, Widget)
  self:UnRegisterSlotClickHandles(Widget)
  local RewardClickMap = self.ItemAwardClick[index]
  if RewardClickMap then
    for _, Handle in pairs(RewardClickMap) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
    self.ItemAwardClick[index] = nil
  end
  local ItemShowMap = self.DungeonRewardShowItemHandleMap[index]
  if ItemShowMap then
    for _, Handle in pairs(ItemShowMap) do
      if nil ~= Handle then
        _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
      end
    end
    self.DungeonRewardShowItemHandleMap[index] = nil
  end
  if self.DungeonRewardInitHandleMap[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DungeonRewardInitHandleMap[index])
    self.DungeonRewardInitHandleMap[index] = nil
  end
  if self.DungeonRewardReleasedHandleMap[index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DungeonRewardReleasedHandleMap[index])
    self.DungeonRewardReleasedHandleMap[index] = nil
  end
end

function c_UMG_ButlerRewardSweepList:InitDungeonSlot(Widget, index, Item)
  if not Widget or not Item then
    return
  end
  Widget.Text_Name:SetText(self:GetLanguageText(Item.Name))
  Widget.Txt_Des:SetText(self:GetLanguageText(Item.Desc))
  Widget.Text_Go:SetText(self:GetLanguageText(Item.GoText))
  if Widget.Ol_Lock and Widget.Text_Lock then
    Widget.Ol_Lock:SetVisibility(Item.IsLock and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.Text_Lock:SetText(self:GetLanguageText(Item.LockDesc))
  end
  if Widget.Ol_Disable then
    Widget.Ol_Disable:SetVisibility(UE.ESlateVisibility.Collapsed)
    if not Item.IsLock then
      Widget.Ol_Disable:SetVisibility(Item.IsDisable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
  if Item.Icon and Widget.Img_Monster then
    self.IconLoader:LoadIcon(Item.Icon, self, self.OnLoadSlotIcon, Widget, "Img_Monster")
  end
  if Widget.List_Item then
    if self.DungeonRewardInitHandleMap[index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DungeonRewardInitHandleMap[index])
      self.DungeonRewardInitHandleMap[index] = nil
    end
    if self.DungeonRewardReleasedHandleMap[index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DungeonRewardReleasedHandleMap[index])
      self.DungeonRewardReleasedHandleMap[index] = nil
    end
    self.DungeonRewardInitHandleMap[index] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_Item.BP_OnEntryInitialized, self, self.OnDungeonRewardEntryInitialized, index, Item)
    self.DungeonRewardReleasedHandleMap[index] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.List_Item.BP_OnEntryReleased, self, self.OnDungeonRewardEntryReleased, index)
    Widget.List_Item:BP_ResetItems(#(Item.RewardShow or {}))
  end
  if Widget.Overlay_Num then
    Widget.Overlay_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:UnRegisterSlotClickHandles(Widget)
  local HandleList = {}
  self.SlotClickHandleMap[Widget] = HandleList
  if Widget.Btn_Click then
    HandleList[#HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnButtonClicked_Slot, Item)
  end
end

function c_UMG_ButlerRewardSweepList:OnDungeonRewardEntryInitialized(DelegateID, widgetIndex, widget, DungeonSlotIndex, Item)
  widgetIndex = widgetIndex + 1
  local RewardShow = Item and Item.RewardShow or {}
  local RewardID = RewardShow[widgetIndex]
  if not RewardID then
    return
  end
  local ShowHandle = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardID, "", _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  if ShowHandle then
    local ItemShowMap = self.DungeonRewardShowItemHandleMap[DungeonSlotIndex]
    if not ItemShowMap then
      ItemShowMap = {}
      self.DungeonRewardShowItemHandleMap[DungeonSlotIndex] = ItemShowMap
    end
    if ItemShowMap[widgetIndex] then
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(ItemShowMap[widgetIndex])
    end
    ItemShowMap[widgetIndex] = ShowHandle
  end
  if widget.WBPSetSelect then
    widget:WBPSetSelect(false)
  end
  if widget.Btn_ClickArea then
    local ItemClickMap = self.ItemAwardClick[DungeonSlotIndex]
    if not ItemClickMap then
      ItemClickMap = {}
      self.ItemAwardClick[DungeonSlotIndex] = ItemClickMap
    end
    if ItemClickMap[widgetIndex] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ItemClickMap[widgetIndex])
    end
    ItemClickMap[widgetIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Btn_ClickArea.OnClicked, self, self.OnClick_ItemRewards, widgetIndex, RewardShow)
  end
end

function c_UMG_ButlerRewardSweepList:OnDungeonRewardEntryReleased(_DelegateID, widgetIndex, _widget, DungeonSlotIndex)
  widgetIndex = widgetIndex + 1
  local ItemClickMap = self.ItemAwardClick and self.ItemAwardClick[DungeonSlotIndex]
  if ItemClickMap and ItemClickMap[widgetIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ItemClickMap[widgetIndex])
    ItemClickMap[widgetIndex] = nil
  end
  local ItemShowMap = self.DungeonRewardShowItemHandleMap and self.DungeonRewardShowItemHandleMap[DungeonSlotIndex]
  if ItemShowMap and ItemShowMap[widgetIndex] then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(ItemShowMap[widgetIndex])
    ItemShowMap[widgetIndex] = nil
  end
end

function c_UMG_ButlerRewardSweepList:OnClick_ItemRewards(delegateID, RewardIndex, RewardIDList)
  if not self.PopupSystem or not RewardIDList then
    return
  end
  local args = {
    ItemListIds = RewardIDList,
    CurClickIndex = RewardIndex or 1
  }
  self.PopupSystem:OnShowPropsTips(args, "ButlerReward_Sweep")
end

function c_UMG_ButlerRewardSweepList:OnButtonClicked_Slot(DelegateID, Item)
  if not Item then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  if Item.IsLock then
    if Item.FirstPassedMaxDifficultyDungeonID == nil then
      Popup:ShowToastWidgetByID(1925100249)
    else
      Popup:ShowToastWidgetByID(1925100250)
    end
    return
  end
  if Item.IsDisable then
    Popup:ShowToastWidgetByID(1925100250)
    return
  end
  if self.PopupModule and self.RewardSystem then
    self:_OpenSweepCountSelect(Item)
  end
end

function c_UMG_ButlerRewardSweepList:_OpenSweepCountSelect(Item)
  if not self.PopupModule then
    return
  end
  local maxCount = self.RewardSystem:GetSweepLeftCount()
  if maxCount < 1 then
    return
  end
  local FirstPassedMaxDifficultyDungeonID = Item.FirstPassedMaxDifficultyDungeonID
  local DungeonName = ""
  local DungeonGroupName = ""
  if FirstPassedMaxDifficultyDungeonID then
    local C_RepeatableDungeonsClientTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, FirstPassedMaxDifficultyDungeonID)
    if C_RepeatableDungeonsClientTableRow and C_RepeatableDungeonsClientTableRow.DungeonName then
      DungeonName = _SP.MultiLanguageManager:GetLanguageTransData(C_RepeatableDungeonsClientTableRow.DungeonName)
    end
    local GroupRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsGroupTable, Item.DungeonID)
    if GroupRow and GroupRow.DungeonGroupName then
      DungeonGroupName = _SP.MultiLanguageManager:GetLanguageTransData(GroupRow.DungeonGroupName)
    end
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:TryGetLocalizedText(1925100066)
  args.content = _SP.MultiLanguageManager:TryGetLocalizedText(1925100252, nil, string.format("%s-%s", DungeonName, DungeonGroupName))
  args.FunctionTipText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1925100131), maxCount)
  args.countConnectID = 1925100253
  args.subPopupType = self.PopupModule.SubPopupType.DescriptionCountSelect
  args.MaxCount = maxCount
  args.MinCount = 1
  args.dates = {DungeonID = FirstPassedMaxDifficultyDungeonID}
  
  function args.confirmCallBack(luaObject, dates)
    local dungeonID = dates and dates.DungeonID or Item.FirstPassedMaxDifficultyDungeonID
    local count = self:_GetCountSelectCount() or 1
    if self.RewardSystem then
      self.RewardSystem:RequestDungeonSweep(dungeonID, count)
    end
  end
  
  function args.cancelCallBack()
  end
  
  args.luaObject = self
  self.PopupModule:OnOpenDialog(args)
end

function c_UMG_ButlerRewardSweepList:_GetCountSelectCount()
  if not self.PopupModule then
    return nil
  end
  local viewModel = self.PopupModule:GetViewModel()
  local countSelectWidget = viewModel and viewModel:GetWidgetLuaObject("UMG_Popup_CountSelect")
  if countSelectWidget and countSelectWidget.count then
    return countSelectWidget.count
  end
  return nil
end

function c_UMG_ButlerRewardSweepList:OpenRewardItemTip(DelegateID, DungeonGroupID)
  if not DungeonGroupID then
    return
  end
  if not self.PopupSystem then
    _SP.Logger.LogWarn("c_UMG_ButlerRewardSweepList:OpenRewardItemTip : PopupSystem is nil")
    return
  end
  if not self.RewardSystem then
    _SP.Logger.LogWarn("c_UMG_ButlerRewardSweepList:OpenRewardItemTip : RewardSystem is nil")
    return
  end
  local RewardIDList = self.RewardSystem:GetRewardIDListByDungeonGroupID(DungeonGroupID)
  local args = {ItemListIds = RewardIDList, CurClickIndex = 1}
  self.PopupSystem:OnShowPropsTips(args, "DetectGuide_Dungeon")
end

function c_UMG_ButlerRewardSweepList:OnLoadSlotIcon(IconObject, ImgWidget, ImgWidgetIconName)
  if not (IconObject and ImgWidget) or not ImgWidget[ImgWidgetIconName] then
    return
  end
  ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
end

function c_UMG_ButlerRewardSweepList:GetLanguageText(TextOrID)
  if nil == TextOrID then
    return ""
  end
  if type(TextOrID) == "number" then
    return _SP.MultiLanguageManager:GetLanguageTransData(math.floor(TextOrID))
  end
  return TextOrID
end

return c_UMG_ButlerRewardSweepList

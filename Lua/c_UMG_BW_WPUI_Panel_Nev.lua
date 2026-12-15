local c_UMG_BW_WPUI_Panel_Nev = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_Panel_Nev:OnInitialize()
  self.BlessingBuildSystem = self:GetSubModuleSystem("BlessingBuild")
  self.WantedPosterUIDispatcherModule = self:GetOtherSubModule("WantedPosterUIDispatcher")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.BondTabList = self.WidgetBP.List_Tab
  self.BondTabListBindEvents = {}
  self.BondTabListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.BondTabList.BP_OnEntryInitialized, self, self.OnBondTabListInitialized)
  self.BondTabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.BondTabList.BP_OnEntryReleased, self, self.OnBondTabListReleased)
  self.BondTabListLoadedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.BondTabList.BP_OnListInitFinished, self, self.OnBondTabListLoaded)
  self.BlessingItemList = self.WidgetBP.List_Bless
  self.BlessingItemListBindEvents = {}
  self.BlessingItemListIcons = {}
  self.BlessingItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.BlessingItemList.BP_OnEntryInitialized, self, self.OnBlessingItemListInitialized)
  self.BlessingItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.BlessingItemList.BP_OnEntryReleased, self, self.OnBlessingItemListReleased)
  self.BondStageItemList = self.WidgetBP.UMG_BondPanel.UniFallView_BondStage
  self.BondStageItemListBindEvents = {}
  self.BondStageItemListIcons = {}
  self.BondStageItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.BondStageItemList.BP_OnEntryInitialized, self, self.OnBondStageItemListInitialized)
  self.BondStageItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.BondStageItemList.BP_OnEntryReleased, self, self.OnBondStageItemListReleased)
end

function c_UMG_BW_WPUI_Panel_Nev:OnUnInitialize()
  self:ClearBlessingItemListEvents()
  self:ClearBondTabListEvents()
  self:ClearBondStageItemListIcons()
  self:ClearBondStageItemListEvents()
  self:ReleaseUniFallViewHandles()
end

function c_UMG_BW_WPUI_Panel_Nev:OnShow()
  self.FirstLoad = true
  self:OnBondTabListLoaded()
  self:RefreshUI()
  self:OnInitNavigation()
end

function c_UMG_BW_WPUI_Panel_Nev:OnHidden()
  self:UnInitNavigation()
end

function c_UMG_BW_WPUI_Panel_Nev:OnBondTabListInitialized(DelegateID, Index, Widget)
  self:BindBondTabListEvent(Index, Widget)
  local TitleText = ""
  if Index <= 0 then
    TitleText = _SP.MultiLanguageManager:GetLanguageTransData(1910000115)
  else
    local BondBlessingData = self.BlessingBuildSystem:GetBondBlessingDataList(Index)
    TitleText = _SP.MultiLanguageManager:GetLanguageTransData(BondBlessingData.BondNameID)
  end
  Widget.SPTextBlock_Title:SetText(TitleText)
  Widget.SPTextBlock_Title_1:SetText(TitleText)
  Widget.Ol_InformationSelected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.CanvasPanel_hover:SetRenderOpacity(0)
  Widget.CanvasPanel_Pick:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_WPUI_Panel_Nev:OnBondTabListReleased(DelegateID, Index, Widget)
  self:ClearBondTabListEvent(Index)
end

function c_UMG_BW_WPUI_Panel_Nev:OnBondTabListLoaded()
  if self.FirstLoad then
    self:OnBondTabItemClicked(_, 0)
    self.FirstLoad = false
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnBlessingItemListInitialized(DelegateID, Index, Widget)
  self:BindBlessingItemListEvent(Index, Widget)
  local CurrSelectedBondBlessingData = self.BlessingBuildSystem:GetCurrSelectedBondBlessingData()
  local BlessingDataList = CurrSelectedBondBlessingData.BlessingDataList
  local BlessingData = BlessingDataList[Index + 1]
  Widget.SPTextBlock_BlessingTitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(BlessingData.NameID))
  Widget.SPRichTextBlock_ContenBigTips:SetText(BlessingData.DescText)
  Widget.ConstructBlessing_Icon.img_icon_bg_quality:SetColorAndOpacity(BlessingData.Color)
  Widget.Ol_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_BW_WPUI_Panel_Nev:OnBlessingItemListReleased(DelegateID, Index, Widget)
  self:ClearBlessingItemListEvent(Index)
end

function c_UMG_BW_WPUI_Panel_Nev:OnBondStageItemListInitialized(DelegateID, Index, Widget)
  local CurrSelectedBondBlessingData = self.BlessingBuildSystem:GetCurrSelectedBondBlessingData()
  if not CurrSelectedBondBlessingData then
    return
  end
  if CurrSelectedBondBlessingData.BondLevel >= Index + 1 then
    Widget.WidgetSwitcher_State:SetActiveWidgetIndex(1)
    Widget.Ol_NotUnlocked:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Ol_Unlock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if CurrSelectedBondBlessingData.BondPointStages then
      Widget.SPRichTextBlock_Number:SetText(CurrSelectedBondBlessingData.BondPointStages[Index + 1])
    end
  else
    Widget.WidgetSwitcher_State:SetActiveWidgetIndex(0)
    Widget.Ol_NotUnlocked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Ol_Unlock:SetVisibility(UE.ESlateVisibility.Collapsed)
    if CurrSelectedBondBlessingData.BondPointStages then
      Widget.SPRichTextBlock_Number:SetText(string.format("%d/%d", CurrSelectedBondBlessingData.BondPoint, CurrSelectedBondBlessingData.BondPointStages[Index + 1]))
    end
  end
  local BondStageDescList = self.WantedPosterUIDispatcherModule:GetBondStageDescList(CurrSelectedBondBlessingData.BondID, Index + 1)
  local Text = ""
  for index, Desc in pairs(BondStageDescList) do
    Text = Text .. Desc
    if index < #BondStageDescList then
      Text = Text .. "\n"
    end
  end
  local ConvertedRichText = _SP.RichTextUtil.TryRichTextConversation(Text)
  Widget.SPRich_Info:SetText(ConvertedRichText)
  self:BindBondStageItemListEvent(Index, Widget)
end

function c_UMG_BW_WPUI_Panel_Nev:OnBondStageItemListReleased(DelegateID, Index, Widget)
  if not Index then
    return
  end
  self:ClearBondStageItemListEvent(Index)
end

function c_UMG_BW_WPUI_Panel_Nev:RefreshUI()
  self:RefreshBondTabList()
  self.WidgetBP.SPTextBlock_Empty2:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1910000106))
end

function c_UMG_BW_WPUI_Panel_Nev:RefreshBondTabList()
  local BondBlessingDataList = self.BlessingBuildSystem:GetBondBlessingDataList()
  local BondAmount = _SP.SPUtil.CountTableNum(BondBlessingDataList) + 1
  if self.BondTabList:GetEntryListNum() ~= BondAmount then
    self.BondTabList:BP_SetListItems(BondAmount)
  else
    self.BondTabList:BP_ResetItems(BondAmount)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:RefreshBlessingItemList(BlessingAmount)
  if self.BlessingItemList:GetEntryListNum() ~= BlessingAmount then
    self.BlessingItemList:BP_SetListItems(BlessingAmount)
  else
    self.BlessingItemList:BP_ResetItems(BlessingAmount)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:ReleaseUniFallViewHandles()
  if self.BondTabListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondTabListInitHandle)
    self.BondTabListInitHandle = nil
  end
  if self.BondTabListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondTabListReleaseHandle)
    self.BondTabListReleaseHandle = nil
  end
  if self.BlessingItemListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BlessingItemListInitHandle)
    self.BlessingItemListInitHandle = nil
  end
  if self.BlessingItemListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BlessingItemListReleaseHandle)
    self.BlessingItemListReleaseHandle = nil
  end
  if self.BondStageItemListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondStageItemListInitHandle)
    self.BondStageItemListInitHandle = nil
  end
  if self.BondStageItemListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondStageItemListReleaseHandle)
    self.BondStageItemListReleaseHandle = nil
  end
  if self.BondTabListLoadedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BondTabListLoadedHandle)
    self.BondTabListLoadedHandle = nil
  end
end

function c_UMG_BW_WPUI_Panel_Nev:ClearBondStageItemListIcons()
  for _, BindID in pairs(self.BondStageItemListIcons) do
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BindID)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:GetFormattedTransText(TransID, ...)
  local SourceStr = _SP.MultiLanguageManager:GetLanguageTransData(TransID)
  if type(SourceStr) ~= "string" then
    return tostring(TransID)
  end
  local Args = {
    ...
  }
  if 0 == #Args then
    return SourceStr
  end
  return (string.gsub(SourceStr, "{(%d+)}", function(Key)
    local Val = Args[tonumber(Key) + 1]
    return nil ~= Val and tostring(Val) or "{" .. Key .. "}"
  end))
end

function c_UMG_BW_WPUI_Panel_Nev:RefreshBondDetail()
  local UMG_BondPanel = self.WidgetBP.UMG_BondPanel
  local CurrSelectedBondBlessingData = self.BlessingBuildSystem:GetCurrSelectedBondBlessingData()
  if CurrSelectedBondBlessingData then
    local BlessingAmount = _SP.SPUtil.CountTableNum(CurrSelectedBondBlessingData.BlessingIDList)
    local BondPointStages = CurrSelectedBondBlessingData.BondPointStages
    local StagesAmount = _SP.SPUtil.CountTableNum(BondPointStages)
    local ColorVisibility = CurrSelectedBondBlessingData.BondLevel > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    UMG_BondPanel.SPRich_BondName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CurrSelectedBondBlessingData.BondNameID))
    UMG_BondPanel.SPRich_BondPoint:SetText(self:GetFormattedTransText(1910000158, BlessingAmount))
    self.BondStageItemListIcons[#self.BondStageItemListIcons + 1] = _SP.UIManager.UIIconManager:SetImageByBondID(UMG_BondPanel.UMG_BondIcon.img_icon, CurrSelectedBondBlessingData.BondID)
    UMG_BondPanel.UMG_BondIcon.img_icon_bg_quality:SetColorAndOpacity(CurrSelectedBondBlessingData.BondColor)
    UMG_BondPanel.UMG_BondIcon.img_icon_bg_quality:SetVisibility(ColorVisibility)
    UMG_BondPanel.UMG_BondIcon.Fx_img_icon_bg_quality:SetColorAndOpacity(CurrSelectedBondBlessingData.BondColor)
    UMG_BondPanel.UMG_BondIcon.Fx_img_icon_bg_quality:SetVisibility(ColorVisibility)
    self.BondStageItemList:BP_ResetItems(StagesAmount)
  end
  UMG_BondPanel.SizeBox_BondTab:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_WPUI_Panel_Nev:ClearBondTabListEvents()
  for ItemIndex, _ in pairs(self.BondTabListBindEvents) do
    self:ClearBondTabListEvent(ItemIndex)
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_BW_WPUI_Panel_Nev:ClearBondTabListEvent(ItemIndex)
  if not ItemIndex then
    return
  end
  local BondTabListEvent = self.BondTabListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(BondTabListEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BondTabListEvent.OnBtnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BondTabListEvent.OnBtnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BondTabListEvent.OnBtnUnHovered)
  end
  self.BondTabListBindEvents[ItemIndex] = nil
end

function c_UMG_BW_WPUI_Panel_Nev:BindBondTabListEvent(ItemIndex, Widget)
  self:ClearBondTabListEvent(ItemIndex)
  if not self.BondTabListBindEvents[ItemIndex] then
    self.BondTabListBindEvents[ItemIndex] = {}
  end
  self.BondTabListBindEvents[ItemIndex] = {
    OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Btn.OnClicked, self, self.OnBondTabItemClicked, ItemIndex),
    OnBtnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Btn.OnHovered, self, self.OnBondTabItemHovered, ItemIndex),
    OnBtnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Btn.OnUnhovered, self, self.OnBondTabItemUnHovered, ItemIndex)
  }
  if ItemIndex > 0 then
    local BondBlessingData = self.BlessingBuildSystem:GetBondBlessingDataList(ItemIndex)
    if nil ~= BondBlessingData then
      local BondIconPath = BondBlessingData.BondIconPath
      self.IconLoader:LoadIcon(BondIconPath, self, self.OnLoadIconResource, ItemIndex)
    end
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnLoadIconResource(Image, Index)
  local Widget = self.BondTabList:GetEntryWidgetFromItem(Index + 1)
  if Image and Widget then
    Widget.Image_IconType:SetBrushFromTexture(Image)
    Widget.Image_IconType_1:SetBrushFromTexture(Image)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnBondTabItemClicked(DelegateID, ItemIndex)
  self.BlessingBuildSystem:SetBondTabSelectedState(ItemIndex)
  self:UpdateBondTabSelectedState()
  local ActiveIndex = 0
  if 0 == ItemIndex then
    local PlayerBlessingIDList = self.BlessingBuildSystem:GetPlayerBlessingInfo()
    local PlayerBlessingAmount = _SP.SPUtil.CountTableNum(PlayerBlessingIDList)
    self:RefreshBlessingItemList(PlayerBlessingAmount)
    self.WidgetBP.UMG_BondPanel.WidgetSwitcher_State:SetActiveWidgetIndex(0)
    ActiveIndex = PlayerBlessingAmount > 0 and 0 or 1
    self.WidgetBP.WidgetSwitcher_State:SetActiveWidgetIndex(ActiveIndex)
  else
    local BondBlessingData = self.BlessingBuildSystem:GetBondBlessingDataList(ItemIndex)
    if nil ~= BondBlessingData then
      local BlessingIDList = BondBlessingData.BlessingIDList
      local BlessingAmount = _SP.SPUtil.CountTableNum(BlessingIDList)
      self:RefreshBlessingItemList(BlessingAmount)
      ActiveIndex = BlessingAmount > 0 and 0 or 1
    end
    self.WidgetBP.UMG_BondPanel.WidgetSwitcher_State:SetActiveWidgetIndex(1)
    self.WidgetBP.WidgetSwitcher_State:SetActiveWidgetIndex(ActiveIndex)
    self:RefreshBondDetail()
  end
  if self.NavigationLists and self.NavigationLists[1][2] ~= ItemIndex + 1 then
    self.NavigationLists[1][2] = ItemIndex + 1
    self.NavigationLists[2][2] = 1
    self.NavigationLists[3][2] = 1
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnBondTabItemHovered(DelegateID, ItemIndex)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local BondTabItem = self.BondTabList:GetEntryWidgetFromItem(ItemIndex)
  if nil ~= BondTabItem then
    BondTabItem:PlayAnimation(BondTabItem.Hover)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnBondTabItemUnHovered(DelegateID, ItemIndex)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local BondTabItem = self.BondTabList:GetEntryWidgetFromItem(ItemIndex)
  if nil ~= BondTabItem then
    BondTabItem:PlayAnimation(BondTabItem.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:UpdateBondTabSelectedState()
  local PrevSelectedIndex, CurrSelectedIndex = self.BlessingBuildSystem:GetBondTabSelectedState()
  if PrevSelectedIndex == CurrSelectedIndex then
    return
  end
  local PrevSelectedTabItem = self.BondTabList:GetEntryWidgetFromItem(PrevSelectedIndex)
  local CurrSelectedTabItem = self.BondTabList:GetEntryWidgetFromItem(CurrSelectedIndex)
  if nil ~= PrevSelectedTabItem then
    PrevSelectedTabItem:PlayAnimation(PrevSelectedTabItem.Select_In, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
  if nil ~= CurrSelectedTabItem then
    CurrSelectedTabItem:PlayAnimation(CurrSelectedTabItem.Select_In, 0, 1, UE.EUMGSequencePlayMode.Forward)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:ClearBlessingItemListEvents()
  for ItemIndex, _ in pairs(self.BlessingItemListBindEvents) do
    self:ClearBlessingItemListEvent(ItemIndex)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:ClearBlessingItemListEvent(ItemIndex)
  local BlessingItemBindEvent = self.BlessingItemListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(BlessingItemBindEvent) > 0 then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingItemBindEvent.ItemMainIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingItemBindEvent.ItemSubIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingItemBindEvent.BondIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingItemBindEvent.BondIcon_1)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BlessingItemBindEvent.OnBtnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BlessingItemBindEvent.OnBtnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BlessingItemBindEvent.OnBtnUnHovered)
  end
  self.BlessingItemListBindEvents[ItemIndex] = nil
end

function c_UMG_BW_WPUI_Panel_Nev:BindBlessingItemListEvent(ItemIndex, Widget)
  self:ClearBlessingItemListEvent(ItemIndex)
  if not self.BlessingItemListBindEvents[ItemIndex] then
    self.BlessingItemListBindEvents[ItemIndex] = {}
  end
  local CurrSelectedBondBlessingData = self.BlessingBuildSystem:GetCurrSelectedBondBlessingData()
  local BlessingDataList = CurrSelectedBondBlessingData.BlessingDataList
  local BlessingData = BlessingDataList[ItemIndex + 1]
  self.BlessingItemListBindEvents[ItemIndex] = {
    OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnBlessingItemClicked, ItemIndex),
    OnBtnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnHovered, self, self.OnBlessingItemHovered, ItemIndex),
    OnBtnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnUnhovered, self, self.OnBlessingItemUnHovered, ItemIndex),
    ItemMainIcon = _SP.UIManager.UIIconManager:SetImageByBlessMainIconID(Widget.ConstructBlessing_Icon.img_icon, BlessingData.MainIconID),
    ItemSubIcon = _SP.UIManager.UIIconManager:SetImageByBlessSubIconID(Widget.ConstructBlessing_Icon.img_Effect, BlessingData.SubIconID),
    BondIcon = BlessingData.Blessing2BondInfo[1] and _SP.UIManager.UIIconManager:SetImageByBondID(Widget.Image_BondIcon, BlessingData.Blessing2BondInfo[1], true) or nil,
    BondIcon_1 = BlessingData.Blessing2BondInfo[2] and _SP.UIManager.UIIconManager:SetImageByBondID(Widget.Image_BondIcon_1, BlessingData.Blessing2BondInfo[2], true) or nil
  }
  Widget.Image_BondIcon:SetVisibility(self.BlessingItemListBindEvents[ItemIndex].BondIcon and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Image_BondIcon_1:SetVisibility(self.BlessingItemListBindEvents[ItemIndex].BondIcon_1 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_BW_WPUI_Panel_Nev:OnBlessingItemClicked(DelegateID, ItemIndex)
  local Widget = self.BlessingItemList:GetEntryWidgetFromItem(ItemIndex)
  local LastWidget = self.BlessingItemList:GetEntryWidgetFromItem(self.NavigationLists[2][2] - 1)
  self.NavigationLists[2][2] = ItemIndex + 1
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    LastWidget.Handle_Key:SetVisibility(UE.ESlateVisibility.Collapsed)
    local Params = self:GetHyParams()
    if Params then
      Widget.Handle_Key:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnBlessingItemHovered(DelegateID, ItemIndex)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local Widget = self.BlessingItemList:GetEntryWidgetFromItem(ItemIndex)
  if Widget then
    Widget:PlayAnimation(Widget.Hover)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnBlessingItemUnHovered(DelegateID, ItemIndex)
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  local Widget = self.BlessingItemList:GetEntryWidgetFromItem(ItemIndex)
  if Widget then
    Widget:PlayAnimation(Widget.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:ClearBondStageItemListEvents()
  for ItemIndex, _ in pairs(self.BondStageItemListBindEvents) do
    self:ClearBondStageItemListEvent(ItemIndex)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:ClearBondStageItemListEvent(ItemIndex)
  local BondStageItemListEvent = self.BondStageItemListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(BondStageItemListEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BondStageItemListEvent.OnHyperLinkClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BondStageItemListEvent.OnBtnClicked)
  end
  self.BondStageItemListBindEvents[ItemIndex] = nil
end

function c_UMG_BW_WPUI_Panel_Nev:BindBondStageItemListEvent(ItemIndex, Widget)
  self:ClearBondStageItemListEvent(ItemIndex)
  if not self.BondStageItemListBindEvents[ItemIndex] then
    self.BondStageItemListBindEvents[ItemIndex] = {}
  end
  self.BondStageItemListBindEvents[ItemIndex] = {
    OnHyperLinkClicked = _SP.DelegateEntry:RegisterCPPDelegate_String(Widget.SPRich_Info.OnHyperLinkClicked, self, self.OnBondStageItemHyperLinkClicked, ItemIndex),
    OnBtnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Detail.OnClicked, self, self.OnBondStageItemClicked, ItemIndex)
  }
end

function c_UMG_BW_WPUI_Panel_Nev:OnBondStageItemClicked(DelegateID, ItemIndex)
  local Widget = self.BondStageItemList:GetEntryWidgetFromItem(ItemIndex)
  local LastWidget = self.BondStageItemList:GetEntryWidgetFromItem(self.NavigationLists[3][2] - 1)
  self.NavigationLists[3][2] = ItemIndex + 1
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    LastWidget.Handle_Key:SetVisibility(UE.ESlateVisibility.Collapsed)
    local Params = self:GetHyParams()
    if Params then
      Widget.Handle_Key:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnBondStageItemHyperLinkClicked(DelegateID, HyperLinkContent, ItemIndex)
  local AnnotationId = tonumber(HyperLinkContent)
  if AnnotationId and AnnotationId > 0 then
    local Params = {}
    Params[#Params + 1] = {ID = AnnotationId}
    _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false, {
      "WantedPoster_ViewBuildEntry"
    })
  else
    local CurrSelectedBondBlessingData = self.BlessingBuildSystem:GetCurrSelectedBondBlessingData()
    local BondStageAffixList = CurrSelectedBondBlessingData.BondStageAffixList
    if _SP.SPUtil.CountTableNum(BondStageAffixList) > 0 then
      local CurrStage2AffixList = BondStageAffixList[ItemIndex + 1]
      if _SP.SPUtil.CountTableNum(CurrStage2AffixList) > 0 then
        local Params = {}
        for _, AffixID in pairs(CurrStage2AffixList) do
          Params[#Params + 1] = {ID = AffixID}
        end
        _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false, {
          "WantedPoster_ViewBuildEntry"
        })
      end
    end
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnInitNavigation()
  _SP.UIManager:ResetAllNavigation()
  _SP.UIManager:SetNextNavigationTo(self.BondTabList, 0)
  self.IsNavigationType = 1
  self.NavigationLists = {
    {
      self.BondTabList,
      1
    },
    {
      self.BlessingItemList,
      1
    },
    {
      self.BondStageItemList,
      1
    }
  }
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:AddOperation()
end

function c_UMG_BW_WPUI_Panel_Nev:UnInitNavigation()
  _SP.UIManager:ResetAllNavigation()
  for _, v in ipairs(self.NavigationLists) do
    local WidgetList = v[1]
    local PageType = v[2]
    local Widget = WidgetList:GetEntryWidgetFromItem(PageType - 1)
    if Widget then
      if Widget.CanvasPanel_Focus then
        Widget.CanvasPanel_Focus:SetRenderOpacity(0)
      elseif Widget.Ol_Focus then
        Widget.Ol_Focus:SetRenderOpacity(0)
        Widget.Handle_Key:SetVisibility(UE.ESlateVisibility.Collapsed)
      elseif Widget.CP_Focus then
        Widget.CP_Focus:SetRenderOpacity(0)
        Widget.Handle_Key:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
  self.HandleInputDeviceChanged = nil
  self.IsNavigationType = nil
  self.NavigationLists = nil
  self:RemoveOperation()
end

function c_UMG_BW_WPUI_Panel_Nev:OnInputDeviceChanged(DeviceType)
  if not self.NavigationLists then
    return
  end
  if 2 == DeviceType then
    local WidgetListInfo = self.NavigationLists[self.IsNavigationType]
    _SP.UIManager:ResetAllNavigation()
    _SP.UIManager:SetNextNavigationTo(WidgetListInfo[1], WidgetListInfo[2] - 1)
  elseif 1 ~= self.IsNavigationType then
    local WidgetListInfo = self.NavigationLists[self.IsNavigationType]
    local Widget = WidgetListInfo[1]:GetEntryWidgetFromItem(WidgetListInfo[2] - 1)
    Widget.Handle_Key:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      if 1 ~= self.IsNavigationType then
        self:OnEnterBEvent()
        return true
      end
      return false
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
      self:OnEnterAEvent()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
      if UIInputEvent.NavInputKey == _SP.UIManager.UIManagerConfig.UINavigationEvent.Left then
        self:OnMoveLeftEvent()
      elseif UIInputEvent.NavInputKey == _SP.UIManager.UIManagerConfig.UINavigationEvent.Right then
        self:OnMoveRightEvent()
      end
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View and 1 ~= self.IsNavigationType then
      local Params = self:GetHyParams()
      if Params then
        _SP.SystemFunctionController:SwitchDependentGroup("AnnotationPopup", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "OpenAnnotation", Params, false, {
          "WantedPoster_ViewBuildEntry"
        })
      end
    end
  end
  return false
end

function c_UMG_BW_WPUI_Panel_Nev:OnMoveRightEvent()
  if 1 == self.IsNavigationType then
    if self:GetBlessingItemNum() > 0 then
      self.IsNavigationType = 2
    elseif self:GetBondStageItemNum() > 0 then
      self.IsNavigationType = 3
    end
  elseif 2 == self.IsNavigationType then
    if self:GetBondStageItemNum() > 0 then
      local WidgetInfo = self.NavigationLists[self.IsNavigationType]
      local Widget = WidgetInfo[1]:GetEntryWidgetFromItem(WidgetInfo[2] - 1)
      Widget.Handle_Key:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.IsNavigationType = 3
    end
  else
    return
  end
  local WidgetListInfo = self.NavigationLists[self.IsNavigationType]
  _SP.UIManager:SetNextNavigationTo(WidgetListInfo[1], WidgetListInfo[2] - 1)
end

function c_UMG_BW_WPUI_Panel_Nev:OnMoveLeftEvent()
  if 1 ~= self.IsNavigationType then
    local WidgetInfo = self.NavigationLists[self.IsNavigationType]
    local Widget = WidgetInfo[1]:GetEntryWidgetFromItem(WidgetInfo[2] - 1)
    Widget.Handle_Key:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if 3 == self.IsNavigationType then
    if self:GetBlessingItemNum() > 0 then
      self.IsNavigationType = 2
    else
      self.IsNavigationType = 1
    end
  elseif 2 == self.IsNavigationType then
    self.IsNavigationType = 1
  else
    return
  end
  local WidgetListInfo = self.NavigationLists[self.IsNavigationType]
  _SP.UIManager:SetNextNavigationTo(WidgetListInfo[1], WidgetListInfo[2] - 1)
end

function c_UMG_BW_WPUI_Panel_Nev:OnEnterAEvent()
  if 1 == self.IsNavigationType then
    if self:GetBlessingItemNum() > 0 then
      self.IsNavigationType = 2
    elseif self:GetBondStageItemNum() > 0 then
      self.IsNavigationType = 3
    else
      return
    end
    local WidgetListInfo = self.NavigationLists[self.IsNavigationType]
    _SP.UIManager:SetNextNavigationTo(WidgetListInfo[1], WidgetListInfo[2] - 1)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnEnterBEvent()
  local WidgetInfo = self.NavigationLists[self.IsNavigationType]
  local Widget = WidgetInfo[1]:GetEntryWidgetFromItem(WidgetInfo[2] - 1)
  Widget.Handle_Key:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.IsNavigationType = 1
  local WidgetListInfo = self.NavigationLists[self.IsNavigationType]
  _SP.UIManager:SetNextNavigationTo(WidgetListInfo[1], WidgetListInfo[2] - 1)
end

function c_UMG_BW_WPUI_Panel_Nev:GetBlessingItemNum()
  local PageType = self.NavigationLists[1][2]
  if 1 == PageType then
    local PlayerBlessingIDList = self.BlessingBuildSystem:GetPlayerBlessingInfo()
    local PlayerBlessingAmount = _SP.SPUtil.CountTableNum(PlayerBlessingIDList)
    if PlayerBlessingAmount > 0 then
      return PlayerBlessingAmount
    end
  else
    local BondBlessingData = self.BlessingBuildSystem:GetBondBlessingDataList(PageType - 1)
    if nil ~= BondBlessingData then
      local BlessingIDList = BondBlessingData.BlessingIDList
      return _SP.SPUtil.CountTableNum(BlessingIDList)
    end
  end
  return 0
end

function c_UMG_BW_WPUI_Panel_Nev:GetBondStageItemNum()
  local CurrSelectedBondBlessingData = self.BlessingBuildSystem:GetCurrSelectedBondBlessingData()
  if CurrSelectedBondBlessingData then
    local BondPointStages = CurrSelectedBondBlessingData.BondPointStages
    return _SP.SPUtil.CountTableNum(BondPointStages)
  end
  return 0
end

function c_UMG_BW_WPUI_Panel_Nev:GetHyParams()
  if 2 == self.IsNavigationType then
    return nil
  end
  local PageType = self.NavigationLists[self.IsNavigationType][2]
  local Widget = self.NavigationLists[self.IsNavigationType][1]:GetEntryWidgetFromItem(PageType - 1)
  local CurrSelectedBondBlessingData = self.BlessingBuildSystem:GetCurrSelectedBondBlessingData()
  local BondStageAffixList = CurrSelectedBondBlessingData.BondStageAffixList
  if _SP.SPUtil.CountTableNum(BondStageAffixList) > 0 then
    local CurrStage2AffixList = BondStageAffixList[PageType]
    if _SP.SPUtil.CountTableNum(CurrStage2AffixList) > 0 then
      local Params = {}
      for _, AffixID in pairs(CurrStage2AffixList) do
        Params[#Params + 1] = {ID = AffixID}
      end
      return Params
    end
  end
  return nil
end

function c_UMG_BW_WPUI_Panel_Nev:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_WPUI_Panel_Nev:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1000012122}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_BW_WPUI_Panel_Nev:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_BW_WPUI_Panel_Nev

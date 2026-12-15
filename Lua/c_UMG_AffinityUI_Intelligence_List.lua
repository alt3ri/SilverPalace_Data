local c_UMG_AffinityUI_Intelligence_List = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_Intelligence_List:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UniFallView_Intelligence_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Intelligence_Item_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_Intelligence_Item_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Intelligence_Item_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.IntelligenceItemList = self.WidgetBP.UniFallView_Intelligence_Item
  self.DisplayLayoutList = {}
  self.BindRelationList = {}
  self.BindGiftList = {}
  self.GiftItemClickBinds = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.IntelligenceItemListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.IntelligenceItemList.BP_OnEntryInitialized, self, self.OnIntelligenceItemListInitialized)
  self.IntelligenceItemListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.IntelligenceItemList.BP_OnEntryReleased, self, self.OnIntelligenceItemListReleased)
  self.IntelligenceItemListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.IntelligenceItemList.BP_OnListInitFinished, self, self.OnIntelligenceItemListInitFinished)
  self.IntelligenceItemListBindEvents = {}
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.RealtySystemModule = self:GetOtherSubModule("RealtySystem")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.IntelRedDotRegIDs = {}
  self._ViewedIntelIDs = {}
  self._ReadCtxCharUID = 0
  self.SwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.OnSwitchCharacterShow)
end

function c_UMG_AffinityUI_Intelligence_List:_CaptureIntelReadCtx()
  self._ReadCtxCharUID = self.AffinityMainUI:GetCurrentCharacterUID() or 0
  self._ViewedIntelIDs = {}
end

function c_UMG_AffinityUI_Intelligence_List:_FlushIntelRead()
  local CharUID = self._ReadCtxCharUID
  local ReadIntelSet = {}
  if self.AffinityModule and type(CharUID) == "number" and CharUID > 0 then
    local AffinityData = self.AffinityModule:GetAffinityData(CharUID)
    local ReadIntelIDs = AffinityData and AffinityData.RedPointInfo and AffinityData.RedPointInfo.ReadIntelIDs or {}
    for _, ReadID in pairs(ReadIntelIDs) do
      ReadIntelSet[ReadID] = true
    end
  end
  local IntelIDs = {}
  for IntelID in pairs(self._ViewedIntelIDs) do
    if not ReadIntelSet[IntelID] then
      IntelIDs[#IntelIDs + 1] = IntelID
    end
  end
  self:_ResetIntelReadCtx()
  if self.AffinityModule and type(CharUID) == "number" and CharUID > 0 and #IntelIDs > 0 then
    self.AffinityModule:ReqReadIntel(CharUID, IntelIDs)
  end
end

function c_UMG_AffinityUI_Intelligence_List:_ResetIntelReadCtx()
  self._ReadCtxCharUID = 0
  self._ViewedIntelIDs = {}
end

function c_UMG_AffinityUI_Intelligence_List:OnUnInitialize()
  self:_FlushIntelRead()
  self:UnBindIntelligenceItemEvents()
  self:UnRegisterAllIntelRedDot()
  if self.IntelligenceItemListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.IntelligenceItemListInitHandle)
    self.IntelligenceItemListInitHandle = nil
  end
  if self.IntelligenceItemListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.IntelligenceItemListReleaseHandle)
    self.IntelligenceItemListReleaseHandle = nil
  end
  if self.IntelligenceItemListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.IntelligenceItemListInitFinishedHandle)
    self.IntelligenceItemListInitFinishedHandle = nil
  end
  if self.SwitchCharacterShowDeleID then
    self.AffinityMainUI:UnRegisterOnSwitchCharacterShow(self.SwitchCharacterShowDeleID)
    self.SwitchCharacterShowDeleID = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, v in pairs(self.BindRelationList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindRelationList = {}
  for _, v in pairs(self.BindGiftList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindGiftList = {}
  for _, v in pairs(self.GiftItemClickBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.GiftItemClickBinds = {}
end

function c_UMG_AffinityUI_Intelligence_List:OnShow()
  self:_CaptureIntelReadCtx()
  self:RefreshIntelligenceItemList()
  self.OnSelectInfoItemChangedDeleID = self.AffinityMainUI:RegisterOnSelectIntelligenceItem(self, self.OnChangeItemArrow)
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_AffinityUI_Intelligence_List:OnHidden()
  self:_FlushIntelRead()
  if self.OnSelectInfoItemChangedDeleID then
    self.AffinityMainUI:UnRegisterOnSelectIntelligenceItem(self.OnSelectInfoItemChangedDeleID)
    self.OnSelectInfoItemChangedDeleID = nil
  end
end

function c_UMG_AffinityUI_Intelligence_List:OnIntelligenceItemListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local LayoutType = self.DisplayLayoutList[ItemIndex]
  self:BindIntelligenceItemEvent(ItemIndex, Widget)
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrentAffinityCharacterDetailData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Intelligence_List:OnIntelligenceItemListInitialized CurrentAffinityCharacterDetailData is nil.")
    return
  end
  local AffinityIntelligenceData = CurrentAffinityCharacterDetailData.Intelligence[Index]
  if not AffinityIntelligenceData and 2 ~= LayoutType then
    _SP.Logger.LogError("c_UMG_AffinityUI_Intelligence_List:OnIntelligenceItemListInitialized AffinityIntelligenceData is nil.")
    return
  end
  local IsUnlocked = AffinityIntelligenceData and AffinityIntelligenceData.IsUnlocked or false
  if 0 == LayoutType then
    Widget.Image_Viewing:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.SPTextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(AffinityIntelligenceData.Title))
    Widget.WidgetSwitcher_Arrow:SetActiveWidgetIndex(1)
    Widget.WidgetSwitcher_Arrow:SetVisibility(IsUnlocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(IsUnlocked and 0 or 1)
    self:RegisterIntelRedDot(ItemIndex, Widget, AffinityIntelligenceData)
  elseif 1 == LayoutType then
    Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000116))
    self:RegisterIntelRedDot(ItemIndex, Widget, AffinityIntelligenceData)
    local IconPath = AffinityIntelligenceData.IconPath
    if IconPath and "" ~= IconPath then
      for _, v in pairs(self.BindRelationList) do
        _SP.DelegateEntry:UnRegisterCppDelegate(v)
      end
      self.BindRelationList[Index] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.UniFallView_Connection.BP_OnEntryInitialized, self, self.RefreshRelationList, AffinityIntelligenceData)
      Widget.UniFallView_Connection:BP_SetListItems(1)
    end
  elseif 2 == LayoutType then
    Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000022))
    local RecommendGiftList = CurrentAffinityCharacterDetailData.RecommendGiftList
    local ItemsLen = #RecommendGiftList
    for _, v in pairs(self.BindGiftList) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    for _, v in pairs(self.GiftItemClickBinds) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
    self.GiftItemClickBinds = {}
    self.BindGiftList[Index] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.UniFallView.BP_OnEntryInitialized, self, self.RefreshGiftList)
    Widget.UniFallView:BP_SetListItems(ItemsLen)
  elseif 3 == LayoutType then
    Widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(IsUnlocked and 0 or 1)
    Widget.SPTextBlock_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(AffinityIntelligenceData.Title))
    Widget.RishText_Deailt:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(AffinityIntelligenceData.Content)))
    self:RegisterIntelRedDot(ItemIndex, Widget, AffinityIntelligenceData)
  end
  if IsUnlocked and AffinityIntelligenceData and AffinityIntelligenceData.ID then
    self._ViewedIntelIDs[AffinityIntelligenceData.ID] = true
  end
end

function c_UMG_AffinityUI_Intelligence_List:OnIntelligenceItemListReleased(DelegateID, Index, Widget)
  self:UnBindIntelligenceItemEvent(Index + 1)
  self:UnRegisterIntelRedDot(Index + 1)
end

function c_UMG_AffinityUI_Intelligence_List:RegisterIntelRedDot(ItemIndex, Widget, AffinityIntelligenceData)
  self:UnRegisterIntelRedDot(ItemIndex)
  if not self.RedDotUIModule then
    return
  end
  local RedDotWidget = Widget and Widget.UMG_Common_RedDot
  local IntelID = AffinityIntelligenceData and AffinityIntelligenceData.ID
  if RedDotWidget and IntelID then
    self.IntelRedDotRegIDs[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_IntelItem, RedDotWidget, IntelID)
  end
end

function c_UMG_AffinityUI_Intelligence_List:UnRegisterIntelRedDot(ItemIndex)
  if self.RedDotUIModule and self.IntelRedDotRegIDs[ItemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.IntelRedDotRegIDs[ItemIndex])
    self.IntelRedDotRegIDs[ItemIndex] = nil
  end
end

function c_UMG_AffinityUI_Intelligence_List:UnRegisterAllIntelRedDot()
  if self.RedDotUIModule then
    for _, RegID in pairs(self.IntelRedDotRegIDs) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
    end
  end
  self.IntelRedDotRegIDs = {}
end

function c_UMG_AffinityUI_Intelligence_List:OnIntelligenceItemListInitFinished()
end

function c_UMG_AffinityUI_Intelligence_List:BindIntelligenceItemEvent(ItemIndex, Widget)
  self:UnBindIntelligenceItemEvent(ItemIndex)
  self.IntelligenceItemListBindEvents[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, self.OnIntelligenceItemClicked, ItemIndex)
  }
end

function c_UMG_AffinityUI_Intelligence_List:UnBindIntelligenceItemEvent(ItemIndex)
  local IntelligenceItemEvent = self.IntelligenceItemListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(IntelligenceItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(IntelligenceItemEvent.OnClicked)
  end
  self.IntelligenceItemListBindEvents[ItemIndex] = nil
end

function c_UMG_AffinityUI_Intelligence_List:UnBindIntelligenceItemEvents()
  for index, bindEvents in pairs(self.IntelligenceItemListBindEvents) do
    if _SP.SPUtil.CountTableNum(bindEvents) > 0 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bindEvents.OnClicked)
    end
  end
  self.IntelligenceItemListBindEvents = {}
end

function c_UMG_AffinityUI_Intelligence_List:OnIntelligenceItemClicked(DelegateID, ItemIndex)
  local _, CurrItemIndex = self.AffinityMainUI:GetSelectedIntelligenceItemIndex()
  local AffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if 1 == ItemIndex then
    self:OnGiftItemCustomViewOnClicked()
    return
  end
  local AffinityIntelligenceData = AffinityCharacterDetailData.Intelligence[ItemIndex - 1]
  local IsUnlocked = AffinityIntelligenceData and AffinityIntelligenceData.IsUnlocked or false
  local TrackIntelData = AffinityCharacterDetailData.Intelligence[ItemIndex - 1]
  local IntelRedDot = "0"
  if self.RedDotUIModule and TrackIntelData and TrackIntelData.ID and self.RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_IntelItem, TrackIntelData.ID) then
    IntelRedDot = "1"
  end
  self.AffinityMainUI:ReportMainClick("12", {
    is_unlock = IsUnlocked and "1" or "0",
    news_id = tostring(TrackIntelData and TrackIntelData.ID or ""),
    red_dot = IntelRedDot
  })
  if IsUnlocked then
    return
  end
  if CurrItemIndex ~= ItemIndex then
    if IsUnlocked then
      self.AffinityMainUI:SetSelectedIntelligenceItemIndex(ItemIndex)
    else
      self.AffinityMainUI:SetSelectedIntelligenceItemIndex(-1)
      local Popup = self:GetOtherSubModule("Popup")
      if Popup then
        Popup:ShowToastWidgetByID(1951000105, nil, AffinityIntelligenceData.Level)
      end
    end
  elseif IsUnlocked then
    local UMG_AffinityUI_Intelligence_Popup = self.ViewModel:GetWidgetLuaObject("UMG_AffinityUI_Intelligence_Popup")
    if UMG_AffinityUI_Intelligence_Popup.bIsShow then
      self.AffinityMainUI:SetSelectedIntelligenceItemIndex(-1)
    else
      self.AffinityMainUI:SetSelectedIntelligenceItemIndex(ItemIndex)
    end
  else
    local Popup = self:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1951000105, nil, AffinityIntelligenceData.Level)
    end
  end
end

function c_UMG_AffinityUI_Intelligence_List:RefreshIntelligenceItemList()
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local DisplayLayoutList = {2}
  local IntelligenceDisplayType = self.ParentSubModule.SubModuleConfig.IntelligenceDisplayType
  if not IntelligenceDisplayType then
    _SP.Logger.LogError("c_UMG_AffinityUI_Intelligence_List:RefreshIntelligenceItemList IntelligenceDisplayType is nil.")
    return
  end
  for index, info in ipairs(CurrentAffinityCharacterDetailData.Intelligence) do
    local DisplayType = IntelligenceDisplayType[info.IntelType] or 0
    if 3 == DisplayType and not info.IsUnlocked then
      DisplayType = 0
    end
    DisplayLayoutList[index + 1] = DisplayType
  end
  self.DisplayLayoutList = DisplayLayoutList
  self.IntelligenceItemList:SetEntryList(DisplayLayoutList)
end

function c_UMG_AffinityUI_Intelligence_List:OnSwitchCharacterShow()
  self:_FlushIntelRead()
  self:_CaptureIntelReadCtx()
  self:RefreshIntelligenceItemList()
  self.AffinityMainUI:SetSelectedIntelligenceItemIndex(-1)
  _SP.UIManager:SwitchFocus(self.WidgetBP, false)
end

function c_UMG_AffinityUI_Intelligence_List:OnChangeItemArrow()
  local PreIndex, CurIndex = self.AffinityMainUI:GetSelectedIntelligenceItemIndex()
  local PrevItem = self.IntelligenceItemList:GetEntryWidgetFromItem(PreIndex - 1)
  local CurrItem = self.IntelligenceItemList:GetEntryWidgetFromItem(CurIndex - 1)
  if PrevItem and PrevItem.Image_Viewing then
    PrevItem.Image_Viewing:SetVisibility(UE.ESlateVisibility.Collapsed)
    PrevItem.WidgetSwitcher_Arrow:SetActiveWidgetIndex(0)
  end
  if CurrItem and CurrItem.Image_Viewing then
    CurrItem.Image_Viewing:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    CurrItem.WidgetSwitcher_Arrow:SetActiveWidgetIndex(1)
  end
  if PrevItem and not CurrItem then
    local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
    if DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
      _SP.UIManager:SwitchFocus(PrevItem)
    end
  end
end

function c_UMG_AffinityUI_Intelligence_List:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  if not WidgetBp then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture, true)
end

function c_UMG_AffinityUI_Intelligence_List:RefreshRelationList(delegateID, itemIndex, itemWidget, AffinityIntelligenceData)
  if not AffinityIntelligenceData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Intelligence_List:OnIntelligenceItemListInitialized AffinityIntelligenceData is nil.")
    return
  end
  local IconPath = AffinityIntelligenceData.IconPath
  if IconPath then
    self.IconLoader:LoadIcon(IconPath, self, self.SetTextureAsset, itemWidget.Img_Avatar)
  end
  local IsUnlocked = AffinityIntelligenceData.IsUnlocked or false
  if IsUnlocked then
    itemWidget.Sw_State:SetActiveWidgetIndex(1)
    local Title = AffinityIntelligenceData.Title
    if Title then
      itemWidget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Title))
    end
    local Content = AffinityIntelligenceData.Content
    if Content then
      itemWidget.Text_Info:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(Content)))
    end
  else
    itemWidget.Sw_State:SetActiveWidgetIndex(0)
    itemWidget.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000170))
    itemWidget.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000171))
  end
end

function c_UMG_AffinityUI_Intelligence_List:RefreshGiftList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local RecommendGiftList = CurrentAffinityCharacterDetailData.RecommendGiftList
  local GiftInfo = RecommendGiftList[IndexNum]
  if GiftInfo then
    local ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, GiftInfo)
    if nil == ItemInfo then
      _SP.Logger.LogCfgError("C_ItemUITable", GiftInfo, nil, "RefreshGiftList: ItemInfo == nil, ItemID=%s", tostring(GiftInfo))
      return
    end
    local RarePath = _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemInfo.Rare)
    self.IconLoader:LoadIcon(RarePath, self, self.SetTextureAsset, itemWidget.ItemContent.Img_Bg_Quality)
    local ItemIcon = ItemInfo.Icon
    itemWidget.ItemContent.Img_Item:SetVisibility(UE.ESlateVisibility.Visible)
    self.IconLoader:LoadIcon(ItemIcon, self, self.SetTextureAsset, itemWidget.ItemContent.Img_Item)
    itemWidget.ItemContent.Overlay_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
    if itemWidget.Slot_Marked then
      itemWidget.Slot_Marked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      itemWidget.Slot_Marked:SetActiveByTag("FavorabilityLove")
    end
  end
  if self.GiftItemClickBinds[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GiftItemClickBinds[IndexNum])
  end
  self.GiftItemClickBinds[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_ClickArea.OnClicked, self, self._OnGiftItemClicked, IndexNum)
end

function c_UMG_AffinityUI_Intelligence_List:_OnGiftItemClicked(DelegateID, ItemIndex)
  local CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local RecommendGiftList = CurrDetailData and CurrDetailData.RecommendGiftList
  local GiftItemID = RecommendGiftList and RecommendGiftList[ItemIndex]
  self.AffinityMainUI:ReportMainClick("14", {
    resource_id = tostring(GiftItemID or "")
  })
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel : Popup is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local args = {
    ItemListIds = {GiftItemID},
    CurClickIndex = 1
  }
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_AffinityUI_Intelligence_List:OnGiftItemCustomViewOnClicked()
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrentAffinityCharacterDetailData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Intelligence_List>>>OnGiftItemCustomViewOnClicked : CurrentAffinityCharacterDetailData is nil ItemIndex:%s", ItemIndex)
    return
  end
  local InputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if InputDeviceType ~= UE.EHardwareDevicePrimaryType.Gamepad then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Intelligence_List>>>OnGiftItemCustomViewOnClicked : \229\189\147\229\137\141\232\190\147\229\133\165\232\174\190\229\164\135\233\157\158\230\137\139\230\159\132")
    return
  end
  local RewardItemIDs = CurrentAffinityCharacterDetailData.RecommendGiftList
  if not RewardItemIDs then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Intelligence_List>>>OnGiftItemCustomViewOnClicked : RewardItemIDs\228\184\186nil")
    return
  end
  if _SP.SPUtil.CountTableNum(RewardItemIDs) <= 0 then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Intelligence_List>>>OnGiftItemCustomViewOnClicked : RewardItemIDs\233\149\191\229\186\166\226\137\1640, RewardIndex:%s", RewardIndex)
  end
  local Args = {ItemListIds = RewardItemIDs, isShowJumpLocked = false}
  self.PopupModule = self:GetOtherSubModule("Popup")
  if self.PopupModule then
    self.PopupModule:OnShowPropsTips(Args, "AffinityMainUI")
  else
    _SP.Logger.LogWarn("c_UMG_AffinityUI_Intelligence_List>>>OnGiftItemCustomViewOnClicked : PopupModule\228\184\186nil")
  end
end

return c_UMG_AffinityUI_Intelligence_List

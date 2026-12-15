local c_UMG_AffinityUI_InformationDisplay_List_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function CountAffinityReadDebugIDs(IDSet)
  local Count = 0
  for _ in pairs(IDSet or {}) do
    Count = Count + 1
  end
  return Count
end

local function FormatAffinityReadDebugIDSet(IDSet)
  local IDs = {}
  for ID in pairs(IDSet or {}) do
    IDs[#IDs + 1] = tostring(ID)
  end
  table.sort(IDs)
  return table.concat(IDs, ",")
end

local function FormatAffinityReadDebugIDList(IDList)
  local IDs = {}
  for _, ID in ipairs(IDList or {}) do
    IDs[#IDs + 1] = tostring(ID)
  end
  table.sort(IDs)
  return table.concat(IDs, ",")
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnInitialize()
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self._ViewedIntelIDs = {}
  self._ReadCtxCharUID = 0
  self.InformationDisplayList = self.WidgetBP.CustomView_Realtion
  self.InformationDisplayListBindEvents = {}
  self:InitListHandle()
  self.ItemKeyOrderList = {
    "BloodType",
    "Preference",
    "Interests",
    "Description",
    "Identity"
  }
  self.InfoDisplayLayoutList = {
    1,
    1,
    1,
    1,
    0
  }
  self.InformationDisplayLayoutList = {}
  self.DisplayLayoutList = {}
  self.BindGiftList = {}
  self.GiftItemClickBinds = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.LabelIconPathList = self.ParentSubModule.SubModuleConfig.LabelIconPathList
  self.OnSwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.OnSwitchCharacterShow)
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnUnInitialize()
  self:_FlushIntelRead("OnUnInitialize")
  self:_CleanIntelRedDotIndicator()
  self:UnInitListHandle()
  self:ClearIconLoader()
  if self.OnSwitchCharacterShowDeleID then
    self.AffinityMainUI:UnRegisterOnSwitchCharacterShow(self.OnSwitchCharacterShowDeleID)
    self.OnSwitchCharacterShowDeleID = nil
  end
  for _, v in pairs(self.BindGiftList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindGiftList = {}
  for _, v in pairs(self.GiftItemClickBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.GiftItemClickBinds = {}
  if self.GiftItemClickBindsByGamepad then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GiftItemClickBindsByGamepad)
    self.GiftItemClickBindsByGamepad = nil
  end
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnShow()
  self:_CaptureIntelReadCtx()
  self:RefreshList()
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:FlushReadOnPageLeave(Reason)
  self:_FlushIntelRead(Reason or "MainPageSwitch")
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnHidden()
  self:FlushReadOnPageLeave("OnHidden")
  self:_CleanIntelRedDotIndicator()
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnSwitchCharacterShow()
  self:_FlushIntelRead("CharacterSwitch")
  self:_CaptureIntelReadCtx()
  self:RefreshList()
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:_CaptureIntelReadCtx()
  self._ReadCtxCharUID = self.AffinityMainUI:GetCurrentCharacterUID() or 0
  self._ViewedIntelIDs = {}
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:_FlushIntelRead(Reason)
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
  local DisplayedEntryWidgets = self.InformationDisplayList and self.InformationDisplayList:GetDisplayedEntryWidgets() or {}
  local DisplayedEntryCount = 0
  for _ in pairs(DisplayedEntryWidgets) do
    DisplayedEntryCount = DisplayedEntryCount + 1
  end
  local TotalItemCount = self.InformationDisplayList and self.InformationDisplayList:GetListItems() or -1
  local bWillRequest = self.AffinityModule and type(CharUID) == "number" and CharUID > 0 and #IntelIDs > 0
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Intel Flush Reason=%s CharUID=%s DisplayedEntryCount=%s TotalItemCount=%s ViewedCount=%s ViewedIDs=%s AuthoritativeReadCount=%s AuthoritativeReadIDs=%s RequestCount=%s RequestIDs=%s WillRequest=%s", tostring(Reason), tostring(CharUID), tostring(DisplayedEntryCount), tostring(TotalItemCount), tostring(CountAffinityReadDebugIDs(self._ViewedIntelIDs)), FormatAffinityReadDebugIDSet(self._ViewedIntelIDs), tostring(CountAffinityReadDebugIDs(ReadIntelSet)), FormatAffinityReadDebugIDSet(ReadIntelSet), tostring(#IntelIDs), FormatAffinityReadDebugIDList(IntelIDs), tostring(bWillRequest))
  self:_ResetIntelReadCtx()
  if bWillRequest then
    self.AffinityModule:ReqReadIntel(CharUID, IntelIDs)
  end
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:_ResetIntelReadCtx()
  self._ReadCtxCharUID = 0
  self._ViewedIntelIDs = {}
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:RefreshList()
  self:_CleanIntelRedDotIndicator()
  self.CurrDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local PrevPageIndex, CurrPageIndex = self.AffinityMainUI:GetCurrentPageIndex()
  local InfoList = {}
  if 3 == CurrPageIndex then
    self:RefreshIntelligenceItemList()
    InfoList = self.InformationDisplayLayoutList
  else
    InfoList = self.InfoDisplayLayoutList
  end
  self:UnInitListHandle()
  self.InformationDisplayList:ClearItems()
  self:InitListHandle()
  self.CurInfoList = InfoList
  self.InformationDisplayList:SetEntryList(InfoList)
  self:_UpdateIntelRedDotIndicator(3 == CurrPageIndex)
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:_GetIntelRedDotIndicatorController()
  if not self.ViewModel or not self.ViewModel.GetWidgetLuaObjectByUserWidget then
    return nil
  end
  local IndicatorWidget = self.WidgetBP and self.WidgetBP.UMG_RedDotIndicator_Vertical
  if not IndicatorWidget then
    return nil
  end
  return self.ViewModel:GetWidgetLuaObjectByUserWidget(IndicatorWidget)
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:_CleanIntelRedDotIndicator()
  local Controller = self:_GetIntelRedDotIndicatorController()
  if Controller and Controller.CleanRedDot then
    Controller:CleanRedDot()
  end
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:_UpdateIntelRedDotIndicator(bShowIntelligence)
  local Controller = self:_GetIntelRedDotIndicatorController()
  if not (Controller and Controller.AddEntryRedDotInfo) or not Controller.UpdateRedDot then
    return
  end
  if not bShowIntelligence then
    return
  end
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_IntelItem
  if not RedDotType then
    return
  end
  local IntelligenceList = self.CurrDetailData and self.CurrDetailData.Intelligence or {}
  for Index, IntelData in ipairs(IntelligenceList) do
    local IntelID = IntelData and IntelData.ID
    if type(IntelID) == "number" and IntelID > 0 then
      Controller:AddEntryRedDotInfo(RedDotType, Index, IntelID)
    end
  end
  Controller:UpdateRedDot()
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:InitListHandle()
  self.InformationDisplayListInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.InformationDisplayList.BP_OnEntryInitialized, self, self.OnInformationDisplayListInitialized)
  self.InformationDisplayListReleaseHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.InformationDisplayList.BP_OnEntryReleased, self, self.OnInformationDisplayListReleased)
  self.InformationDisplayListFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.InformationDisplayList.BP_OnListInitFinished, self, self.OnInformationDisplayListFinished)
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:UnInitListHandle()
  if self.InformationDisplayListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InformationDisplayListInitHandle)
    self.InformationDisplayListInitHandle = nil
  end
  if self.InformationDisplayListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InformationDisplayListReleaseHandle)
    self.InformationDisplayListReleaseHandle = nil
  end
  if self.InformationDisplayListFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.InformationDisplayListFinishedHandle)
    self.InformationDisplayListFinishedHandle = nil
  end
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:ClearIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnInformationDisplayListInitialized(DelegateID, Index, Widget)
  local _, CurrPageIndex = self.AffinityMainUI:GetCurrentPageIndex()
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Intel EntryRoute Index=%s CurrentPage=%s Route=%s", tostring(Index), tostring(CurrPageIndex), tostring(1 == CurrPageIndex and "InfoDisplay" or "Intelligence"))
  if 1 == CurrPageIndex then
    self:OnPlayListInitialized(DelegateID, Index, Widget)
  else
    self:OnIntelligenceItemListInitialized(DelegateID, Index, Widget)
  end
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnPlayListInitialized(DelegateID, Index, Widget)
  local DataKey, LayoutType = self.ItemKeyOrderList[Index + 1], self.InfoDisplayLayoutList[Index + 1]
  local DisplayData = self.CurrDetailData and self.CurrDetailData[DataKey] or nil
  if not DisplayData or 0 == DisplayData then
    self.InformationDisplayList:SetItemIsVisible(Index, false)
    return
  end
  self.InformationDisplayList:SetItemIsVisible(Index, true)
  local DisplayType = self.ParentSubModule.SubModuleConfig.DataKeyTransMap[DataKey]
  if DisplayType then
    Widget.SPTextBlock_Type:SetText(_SP.MultiLanguageManager:GetLanguageTransData(DisplayType))
  end
  local DisplayText = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(DisplayData))
  if 0 == LayoutType then
    Widget.Ol_ItemList:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_Relation:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Text_Relation_Detail:SetText(DisplayText)
  elseif 1 == LayoutType and Widget.SPTextBlock_Info then
    Widget.SPTextBlock_Info:SetText(DisplayText)
  end
  self:BindInformationDisplayListEvent(Index + 1, Widget)
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnInformationDisplayListReleased(DelegateID, Index, Widget)
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnInformationDisplayListFinished()
  local AffinityUIMainUI = self.ViewModel:GetWidgetLuaObject("UMG_AffinityUI_MainUI")
  if not AffinityUIMainUI then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_InformationDisplay_List_V2:OnInformationDisplayListFinished AffinityUIMainUI is nil!")
    return
  end
  local len = self.CurInfoList and #self.CurInfoList or 0
  for i = 1, len do
    local Index = i
    local Widget = self.InformationDisplayList:GetEntryWidgetFromItem(Index - 1)
    if Widget then
      _SP.UIManager:AddSelfFocusObserverView(AffinityUIMainUI.WidgetBP.UMG_CharacterShow_Tab, Widget)
    else
      _SP.Logger.LogWarn("c_UMG_AffinityUI_InformationDisplay_List_V2:OnInformationDisplayListFinished Widget is nil! Index=" .. tostring(Index))
    end
  end
  _SP.Logger.LogFormat("c_UMG_AffinityUI_InformationDisplay_List_V2:OnInformationDisplayListFinished WidgetNum=%s", tostring(len))
  local IsScrollable = self.InformationDisplayList:IsScrollable()
  AffinityUIMainUI:SetScrollableContextId(IsScrollable)
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnLoadLabelIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromMaterial(Image)
  end
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:BindInformationDisplayListEvent(ItemIndex, Widget)
  self.InformationDisplayListBindEvents[ItemIndex] = {}
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:RefreshIntelligenceItemList()
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local DisplayLayoutList = {2}
  self.InformationDisplayLayoutList = {0}
  local IntelligenceDisplayType = self.ParentSubModule.SubModuleConfig.IntelligenceDisplayType
  if not IntelligenceDisplayType then
    _SP.Logger.LogError("c_UMG_AffinityUI_Intelligence_List:RefreshIntelligenceItemList IntelligenceDisplayType is nil.")
    return
  end
  for index, info in ipairs(CurrentAffinityCharacterDetailData.Intelligence) do
    local DisplayType = IntelligenceDisplayType[info.IntelType] or 3
    DisplayLayoutList[index + 1] = DisplayType
    self.InformationDisplayLayoutList[#self.InformationDisplayLayoutList + 1] = 0
  end
  self.DisplayLayoutList = DisplayLayoutList
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:OnIntelligenceItemListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local LayoutType = self.DisplayLayoutList[ItemIndex]
  local bItemVisible = self.InformationDisplayList:BP_IsItemVisible(Index)
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrentAffinityCharacterDetailData then
    _SP.Logger.LogError("c_UMG_AffinityUI_Intelligence_List:OnIntelligenceItemListInitialized CurrentAffinityCharacterDetailData is nil.")
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] Intel EntryInit Index=%s ItemIndex=%s LayoutType=%s CharUID=%s DataValid=false IsVisible=%s QueueAdded=false", tostring(Index), tostring(ItemIndex), tostring(LayoutType), tostring(self._ReadCtxCharUID), tostring(bItemVisible))
    return
  end
  local AffinityIntelligenceData = CurrentAffinityCharacterDetailData.Intelligence[Index]
  if not AffinityIntelligenceData and 2 ~= LayoutType then
    _SP.Logger.LogError("c_UMG_AffinityUI_Intelligence_List:OnIntelligenceItemListInitialized AffinityIntelligenceData is nil.")
    _SP.Logger.LogFormat("[AffinityRead-DEBUG] Intel EntryInit Index=%s ItemIndex=%s LayoutType=%s CharUID=%s DataValid=false IsVisible=%s QueueAdded=false", tostring(Index), tostring(ItemIndex), tostring(LayoutType), tostring(self._ReadCtxCharUID), tostring(bItemVisible))
    return
  end
  if 1 == LayoutType then
    Widget.Ol_ItemList:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Text_Relation_Detail:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_Relation:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.SPTextBlock_Type:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000116))
    local IconPath = AffinityIntelligenceData.IconPath
    local IsUnlocked = AffinityIntelligenceData.IsUnlocked or false
    if IsUnlocked then
      Widget.Panel_UnLock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Panel_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
      if IconPath and "" ~= IconPath then
        self.IconLoader:LoadIcon(IconPath, self, self.SetTextureAsset, Widget.Item.ItemContent.Img_Item)
      end
      Widget.Item.ItemContent.Overlay_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Item.ItemContent.Img_Bg_Quality:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Item.Btn_ClickArea:SetIsEnabled(false)
      local Name = AffinityIntelligenceData.Title
      Widget.Text_RoleName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Name))
      local Content = AffinityIntelligenceData.Content
      Widget.Text_RoleRelation:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Content))
    else
      Widget.Panel_UnLock:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Panel_Lock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local Level = AffinityIntelligenceData.Level
      local UnlockText = _SP.MultiLanguageManager:TryGetLocalizedText(1951000136, false, Level)
      Widget.Text_Lock:SetText(UnlockText)
    end
  elseif 2 == LayoutType then
    Widget.Panel_Relation:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Text_Relation_Detail:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Ol_ItemList:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.SPTextBlock_Type:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000022))
    local RecommendGiftList = CurrentAffinityCharacterDetailData.RecommendGiftList
    local ItemsLen = #RecommendGiftList
    for _, v in pairs(self.BindGiftList) do
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
    for _, v in pairs(self.GiftItemClickBinds) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
    self.GiftItemClickBinds = {}
    self.BindGiftList[Index] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.UniFallView_Item.BP_OnEntryInitialized, self, self.RefreshGiftList)
    Widget.UniFallView_Item:BP_SetListItems(ItemsLen)
    _SP.UIManager:SetNavigationContextId(Widget, 1, false, false, false, false, false)
    if self.GiftItemClickBindsByGamepad then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GiftItemClickBindsByGamepad)
      self.GiftItemClickBindsByGamepad = nil
    end
    self.GiftItemClickBindsByGamepad = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.ItemDetailBtn_OnlyGamepad.OnClicked, self, self._OnGiftItemClickedByGamepad)
    Widget.InputPrompt_Check:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001025))
  elseif 3 == LayoutType then
    Widget.Ol_ItemList:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_Relation:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Text_Relation_Detail:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.SPTextBlock_Type:SetText(_SP.MultiLanguageManager:GetLanguageTransData(AffinityIntelligenceData.Title))
    local IsUnlocked = AffinityIntelligenceData.IsUnlocked or false
    if IsUnlocked then
      Widget.Text_Relation_Detail:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(AffinityIntelligenceData.Content)))
    else
      local Level = AffinityIntelligenceData.Level
      local UnlockText = _SP.MultiLanguageManager:TryGetLocalizedText(1951000136, false, Level)
      Widget.Text_Relation_Detail:SetText(UnlockText)
    end
  end
  local bQueueAdded = bItemVisible and AffinityIntelligenceData and AffinityIntelligenceData.IsUnlocked and AffinityIntelligenceData.ID
  if bQueueAdded then
    self._ViewedIntelIDs[AffinityIntelligenceData.ID] = true
  end
  _SP.Logger.LogFormat("[AffinityRead-DEBUG] Intel EntryInit Index=%s ItemIndex=%s LayoutType=%s CharUID=%s IntelID=%s IsUnlocked=%s IsVisible=%s QueueAdded=%s ViewedUniqueCount=%s", tostring(Index), tostring(ItemIndex), tostring(LayoutType), tostring(self._ReadCtxCharUID), tostring(AffinityIntelligenceData and AffinityIntelligenceData.ID), tostring(AffinityIntelligenceData and AffinityIntelligenceData.IsUnlocked or false), tostring(bItemVisible), tostring(bQueueAdded), tostring(CountAffinityReadDebugIDs(self._ViewedIntelIDs)))
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  if not WidgetBp then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture, true)
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:RefreshGiftList(delegateID, itemIndex, itemWidget)
  local IndexNum = itemIndex + 1
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local RecommendGiftList = CurrentAffinityCharacterDetailData.RecommendGiftList
  local GiftInfo = RecommendGiftList[IndexNum]
  local Widget = itemWidget.Item
  if GiftInfo then
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, GiftInfo, nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Consumables, true)
  end
  if self.GiftItemClickBinds[IndexNum] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.GiftItemClickBinds[IndexNum])
  end
  self.GiftItemClickBinds[IndexNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self._OnGiftItemClicked, IndexNum)
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:_OnGiftItemClicked(DelegateID, ItemIndex)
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
  local args = {ItemListIds = RecommendGiftList, CurClickIndex = ItemIndex}
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_AffinityUI_InformationDisplay_List_V2:_OnGiftItemClickedByGamepad(DelegateID)
  local ItemIndex = 1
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
  local args = {ItemListIds = RecommendGiftList, CurClickIndex = ItemIndex}
  self.PopupSystem:OnShowPropsTips(args)
end

return c_UMG_AffinityUI_InformationDisplay_List_V2

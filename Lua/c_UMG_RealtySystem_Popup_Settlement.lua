local c_UMG_RealtySystem_Popup_Settlement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Popup_Settlement:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_BattleResults_Title_Victory_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_CollectPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.PatrolOverview = self:GetSubModuleSystem("PatrolOverview")
  if not self.PatrolOverview then
    _SP.Logger.LogError("c_UMG_RealtySystem_Popup_Settlement:OnInitialize PatrolOverview is nil!")
    return
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_Popup_Settlement:OnInitialize PopupModule is nil!")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_Popup_Settlement:OnInitialize PlayerDetailDataModule is nil!")
    return
  end
  self.HouseModule = self:GetOtherSubModule("House")
  if not self.HouseModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_Popup_Settlement:OnInitialize HouseModule is nil!")
    return
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_Text_Title_Text", self.ParentSubModule.SubModuleConfig.TextID_PatrolReportTitle)
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text", self.ParentSubModule.SubModuleConfig.TextID_PatrolReportTitle)
  self:SetWidgetLuaBindingLocalizedText("Btn_2_Text_Info_Text", self.ParentSubModule.SubModuleConfig.TextID_PatrolReportCloseGamepad)
  self:SetWidgetLuaBindingLocalizedText("Btn_1_Text_Info_Text", self.ParentSubModule.SubModuleConfig.TextID_PatrolReportAgain)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PatrolEntryStateMap = {}
  self.PatrolRewardEntryStateMap = {}
  self.PatrolAvatarEntryStateMap = {}
  self.EntryRenderVersion = 0
  self.TabPatrolHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnPatrolEntryInitialized)
  self.TabPatrolReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.OnPatrolEntryReleased)
  self.TabPatrolInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView.BP_OnListInitFinished, self, self.OnPatrolEntryInitFinished)
  self._CollectPromptInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_CollectPrompt.BP_OnEntryInitialized, self, self.OnCollectPromptEntryInitialized)
  self._CollectPromptReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_CollectPrompt.BP_OnEntryReleased, self, self.OnCollectPromptEntryReleased)
end

function c_UMG_RealtySystem_Popup_Settlement:_NextEntryRenderVersion()
  self.EntryRenderVersion = (self.EntryRenderVersion or 0) + 1
  return self.EntryRenderVersion
end

function c_UMG_RealtySystem_Popup_Settlement:_CleanupPatrolRewardEntry(Widget)
  if not Widget then
    return
  end
  local StateMap = self.PatrolRewardEntryStateMap
  local State = StateMap and StateMap[Widget] or nil
  if not State then
    return
  end
  StateMap[Widget] = nil
  if State.ClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(State.ClickHandle)
  end
  if Widget then
    Widget:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_RealtySystem_Popup_Settlement:_CleanupPatrolAvatarEntry(Widget)
  if not Widget then
    return
  end
  local StateMap = self.PatrolAvatarEntryStateMap
  local State = StateMap and StateMap[Widget] or nil
  if not State then
    return
  end
  StateMap[Widget] = nil
  if Widget and Widget.Icon_Avatar then
    Widget.Icon_Avatar:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_RealtySystem_Popup_Settlement:_CleanupPatrolEntry(Widget)
  if not Widget then
    return
  end
  local StateMap = self.PatrolEntryStateMap
  local State = StateMap and StateMap[Widget] or nil
  if not State then
    return
  end
  StateMap[Widget] = nil
  local RewardWidgetList = {}
  for RewardWidget, RewardState in pairs(self.PatrolRewardEntryStateMap or {}) do
    if RewardState.ParentWidget == Widget then
      RewardWidgetList[#RewardWidgetList + 1] = RewardWidget
    end
  end
  for _, RewardWidget in ipairs(RewardWidgetList) do
    self:_CleanupPatrolRewardEntry(RewardWidget)
  end
  local AvatarWidgetList = {}
  for AvatarWidget, AvatarState in pairs(self.PatrolAvatarEntryStateMap or {}) do
    if AvatarState.ParentWidget == Widget then
      AvatarWidgetList[#AvatarWidgetList + 1] = AvatarWidget
    end
  end
  for _, AvatarWidget in ipairs(AvatarWidgetList) do
    self:_CleanupPatrolAvatarEntry(AvatarWidget)
  end
  local DelegateHandleList = {
    State.RewardInitHandle,
    State.RewardReleaseHandle,
    State.AvatarInitHandle,
    State.AvatarReleaseHandle
  }
  for _, Handle in pairs(DelegateHandleList) do
    if Handle then
      _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
    end
  end
end

function c_UMG_RealtySystem_Popup_Settlement:_CleanupAllEntryStates()
  local PatrolWidgetList = {}
  for Widget in pairs(self.PatrolEntryStateMap or {}) do
    PatrolWidgetList[#PatrolWidgetList + 1] = Widget
  end
  for _, Widget in ipairs(PatrolWidgetList) do
    self:_CleanupPatrolEntry(Widget)
  end
  local RewardWidgetList = {}
  for Widget in pairs(self.PatrolRewardEntryStateMap or {}) do
    RewardWidgetList[#RewardWidgetList + 1] = Widget
  end
  for _, Widget in ipairs(RewardWidgetList) do
    self:_CleanupPatrolRewardEntry(Widget)
  end
  local AvatarWidgetList = {}
  for Widget in pairs(self.PatrolAvatarEntryStateMap or {}) do
    AvatarWidgetList[#AvatarWidgetList + 1] = Widget
  end
  for _, Widget in ipairs(AvatarWidgetList) do
    self:_CleanupPatrolAvatarEntry(Widget)
  end
end

function c_UMG_RealtySystem_Popup_Settlement:OnUnInitialize()
  self:_CleanupAllEntryStates()
  self.PatrolEntryStateMap = nil
  self.PatrolRewardEntryStateMap = nil
  self.PatrolAvatarEntryStateMap = nil
  self.PatrolOverview = nil
  self.PopupModule = nil
  self.PlayerDetailDataModule = nil
  self.HouseModule = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.TabPatrolHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabPatrolHandle)
    self.TabPatrolHandle = nil
  end
  if self.TabPatrolReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabPatrolReleasedHandle)
    self.TabPatrolReleasedHandle = nil
  end
  if self.TabPatrolInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabPatrolInitFinishedHandle)
    self.TabPatrolInitFinishedHandle = nil
  end
  if self._CollectPromptInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._CollectPromptInitHandle)
    self._CollectPromptInitHandle = nil
  end
  if self._CollectPromptReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._CollectPromptReleasedHandle)
    self._CollectPromptReleasedHandle = nil
  end
  self.UnlockHouseIDListSnapshot = nil
end

function c_UMG_RealtySystem_Popup_Settlement:OnShow()
  _SP.Logger.LogFormat("c_UMG_RealtySystem_Popup_Settlement OnShow")
  self.PatrolOverviewUIDataList = self.PatrolOverview:GetPatrolSettlementUIDataList()
  if #self.PatrolOverviewUIDataList > 0 then
    self.WidgetBinding.UniFallView_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    _SP.UIManager:DisableInput("c_UMG_RealtySystem_Popup_Settlement")
    self.WidgetBP.UniFallView:BP_SetListItems(#self.PatrolOverviewUIDataList)
  else
    self.WidgetBinding.UniFallView_Visibility = UE.ESlateVisibility.Hidden
  end
  self.UnlockHouseIDListSnapshot = self.PatrolOverview:GetUnlockHouseIDListConst()
  if #self.UnlockHouseIDListSnapshot > 0 then
    self.WidgetBinding.UniFallView_CollectPrompt_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBP.UniFallView_CollectPrompt:BP_SetListItems(#self.UnlockHouseIDListSnapshot)
  else
    self.WidgetBinding.UniFallView_CollectPrompt_Visibility = UE.ESlateVisibility.Hidden
  end
end

function c_UMG_RealtySystem_Popup_Settlement:OnHidden()
  _SP.Logger.LogFormat("c_UMG_RealtySystem_Popup_Settlement OnHidden")
  _SP.UIManager:EnableInput("c_UMG_RealtySystem_Popup_Settlement")
end

function c_UMG_RealtySystem_Popup_Settlement:GetShopAddressSub(HouseID)
  local ShopAddressSub
  local C_HouseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
  if C_HouseTableRow then
    if C_HouseTableRow.ShopAddressSub then
      ShopAddressSub = C_HouseTableRow.ShopAddressSub
    else
      _SP.Logger.LogCfgError("C_HouseTable", HouseID, "ShopAddressSub", "c_UMG_RealtySystem_Popup_Settlement:GetShopAddressSub: C_HouseTableRow.ShopAddressSub is nil! HouseID:%s", HouseID)
    end
  else
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:GetShopAddressSub: C_HouseTableRow is nil! HouseID:%s", HouseID)
  end
  return ShopAddressSub
end

function c_UMG_RealtySystem_Popup_Settlement:GetHeadIconPath(CharacterInstID)
  local HeadIconPath
  local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server
  local CharacterBaseData = self.PlayerDetailDataModule:GetCharacterData(CharacterInstID, CharacterDataSource)
  if not CharacterBaseData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:GetHeadIconPath CharacterBaseData is nil CharacterInstID:%s", CharacterInstID)
    return HeadIconPath
  end
  HeadIconPath = self.PlayerDetailDataModule:GetCharacterHeadIcon(CharacterInstID)
  return HeadIconPath
end

function c_UMG_RealtySystem_Popup_Settlement:OnPatrolEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnPatrolEntryInitialized Widget is nil!")
    return
  end
  Widget.UMG_InputPrompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001025))
  self:_CleanupPatrolEntry(Widget)
  local PatrolOverviewUIData = self.PatrolOverviewUIDataList[Index]
  if not PatrolOverviewUIData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnPatrolEntryInitialized PatrolOverviewUIData is nil! Index:%s", Index)
    return
  end
  local RenderVersion = self:_NextEntryRenderVersion()
  local EntryState = {DataIndex = Index, RenderVersion = RenderVersion}
  self.PatrolEntryStateMap[Widget] = EntryState
  local HouseName = self.HouseModule:GetHouseBusinessName(PatrolOverviewUIData.HouseID)
  if HouseName then
    Widget.Text_Name:SetText(HouseName)
  end
  local ItemListLen = #PatrolOverviewUIData.PatrolRawardItemList + #PatrolOverviewUIData.ExtraPatrolRawardItemList
  if ItemListLen > 0 then
    Widget.UniFallView_Item:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    EntryState.RewardInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryInitialized, self, self.OnPatrolRewardEntryInitialized, Widget, RenderVersion)
    EntryState.RewardReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryReleased, self, self.OnPatrolRewardEntryReleased, Widget, RenderVersion)
    Widget.UniFallView_Item:BP_SetListItems(ItemListLen)
  else
    Widget.UniFallView_Item:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  if #PatrolOverviewUIData.HouseDispatchInfo.DispatchedCharacterList > 0 then
    Widget.UniFallView_Avatar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    EntryState.AvatarInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Avatar.BP_OnEntryInitialized, self, self.OnAvatarEntryInitialized, Widget, RenderVersion)
    EntryState.AvatarReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Avatar.BP_OnEntryReleased, self, self.OnAvatarEntryReleased, Widget, RenderVersion)
    Widget.UniFallView_Avatar:BP_SetListItems(#PatrolOverviewUIData.HouseDispatchInfo.DispatchedCharacterList)
  else
    Widget.UniFallView_Avatar:SetVisibility(UE.ESlateVisibility.Hidden)
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnPatrolEntryInitialized #PatrolOverviewUIData.HouseDispatchInfo.DispatchedCharacterList < 0!")
  end
end

function c_UMG_RealtySystem_Popup_Settlement:OnPatrolEntryReleased(DelegateID, Index, Widget)
  self:_CleanupPatrolEntry(Widget)
end

function c_UMG_RealtySystem_Popup_Settlement:OnPatrolEntryInitFinished()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true, true, true)
  _SP.UIManager:EnableInput("c_UMG_RealtySystem_Popup_Settlement")
end

function c_UMG_RealtySystem_Popup_Settlement:OnPatrolRewardEntryInitialized(DelegateID, Index, Widget, ParentWidget, ParentRenderVersion)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnPatrolRewardEntryInitialized Widget is nil!")
    return
  end
  local ParentState = self.PatrolEntryStateMap and self.PatrolEntryStateMap[ParentWidget] or nil
  if not ParentState or ParentState.RenderVersion ~= ParentRenderVersion then
    return
  end
  self:_CleanupPatrolRewardEntry(Widget)
  local ParentIndex = ParentState.DataIndex
  local PatrolOverviewUIData = self.PatrolOverviewUIDataList[ParentIndex]
  if not PatrolOverviewUIData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnPatrolRewardEntryInitialized PatrolOverviewUIData is nil! ParentIndex:%s", ParentIndex)
    return
  end
  local RawardLen = #PatrolOverviewUIData.PatrolRawardItemList
  local ExtraRawardLen = Index - RawardLen
  if not PatrolOverviewUIData.PatrolRawardItemList[Index] and not PatrolOverviewUIData.ExtraPatrolRawardItemList[ExtraRawardLen] then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnPatrolRewardEntryInitialized Index Error! Index: %s", Index)
    return
  end
  local IsExtraRaward = false
  local RawardItem
  if PatrolOverviewUIData.PatrolRawardItemList[Index] then
    RawardItem = PatrolOverviewUIData.PatrolRawardItemList[Index]
  elseif PatrolOverviewUIData.ExtraPatrolRawardItemList[ExtraRawardLen] then
    RawardItem = PatrolOverviewUIData.ExtraPatrolRawardItemList[ExtraRawardLen]
    IsExtraRaward = true
  end
  if not RawardItem then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnPatrolRewardEntryInitialized RawardItem is nil! Index:%s", Index)
    return
  end
  if not RawardItem.item_id or not RawardItem.count then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnPatrolRewardEntryInitialized not RawardItem.item_id or not RawardItem.count! Index: %s", Index)
    return
  end
  local ItemListIds = {}
  for i = 1, #PatrolOverviewUIData.PatrolRawardItemList do
    local PatrolRawardItem = PatrolOverviewUIData.PatrolRawardItemList[i]
    if PatrolRawardItem and PatrolRawardItem.item_id then
      table.insert(ItemListIds, PatrolRawardItem.item_id)
    end
  end
  for i = 1, #PatrolOverviewUIData.ExtraPatrolRawardItemList do
    local ExtraPatrolRawardItem = PatrolOverviewUIData.ExtraPatrolRawardItemList[i]
    if ExtraPatrolRawardItem and ExtraPatrolRawardItem.item_id then
      table.insert(ItemListIds, ExtraPatrolRawardItem.item_id)
    end
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RawardItem.item_id, RawardItem.count, nil, true)
  if RawardItem.IsFragment and RawardItem.FragHouseID and self.HouseModule:IsFragmentFull(RawardItem.FragHouseID) then
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_CornerTag:SetActiveByTag("TextTag")
    local CornerTagWidget = Widget.Slot_CornerTag:GetActiveChildWidget()
    if CornerTagWidget then
      CornerTagWidget.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.FragmentFull))
      CornerTagWidget.Img_Bg:SetColorAndOpacity(CornerTagWidget.ImgBgColor[3])
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnPatrolRewardEntryInitialized CornerTagWidget is nil!")
    end
  elseif IsExtraRaward then
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_CornerTag:SetActiveByTag("TextTag")
    local CornerTagWidget = Widget.Slot_CornerTag:GetActiveChildWidget()
    if CornerTagWidget then
      CornerTagWidget.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ExtraTag))
      CornerTagWidget.Img_Bg:SetColorAndOpacity(CornerTagWidget.ImgBgColor[1])
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnPatrolRewardEntryInitialized CornerTagWidget is nil!")
    end
  else
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  local RewardState = {
    ParentWidget = ParentWidget,
    ParentRenderVersion = ParentRenderVersion,
    ItemIndex = Index,
    ItemListIds = ItemListIds
  }
  self.PatrolRewardEntryStateMap[Widget] = RewardState
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  RewardState.ClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabPatrolItemBtnClicked, Widget, ParentRenderVersion)
end

function c_UMG_RealtySystem_Popup_Settlement:OnPatrolRewardEntryReleased(DelegateID, Index, Widget, ParentWidget, ParentRenderVersion)
  local State = self.PatrolRewardEntryStateMap and self.PatrolRewardEntryStateMap[Widget] or nil
  if State and State.ParentWidget == ParentWidget and State.ParentRenderVersion == ParentRenderVersion then
    self:_CleanupPatrolRewardEntry(Widget)
  end
end

function c_UMG_RealtySystem_Popup_Settlement:OnTabPatrolItemBtnClicked(DelegateID, Widget, ParentRenderVersion)
  local State = self.PatrolRewardEntryStateMap and self.PatrolRewardEntryStateMap[Widget] or nil
  if not State or State.ParentRenderVersion ~= ParentRenderVersion then
    return
  end
  local ParentState = self.PatrolEntryStateMap and self.PatrolEntryStateMap[State.ParentWidget] or nil
  if not ParentState or ParentState.RenderVersion ~= ParentRenderVersion then
    return
  end
  self.PopupModule:OnShowPropsTips({
    ItemListIds = State.ItemListIds,
    CurClickIndex = State.ItemIndex
  }, "c_UMG_RealtySystem_Popup_Settlement")
end

function c_UMG_RealtySystem_Popup_Settlement:OnAvatarEntryInitialized(DelegateID, Index, Widget, ParentWidget, ParentRenderVersion)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnAvatarEntryInitialized Widget is nil!")
    return
  end
  local ParentState = self.PatrolEntryStateMap and self.PatrolEntryStateMap[ParentWidget] or nil
  if not ParentState or ParentState.RenderVersion ~= ParentRenderVersion then
    return
  end
  self:_CleanupPatrolAvatarEntry(Widget)
  Widget.Icon_Avatar:SetVisibility(UE.ESlateVisibility.Hidden)
  local ParentIndex = ParentState.DataIndex
  local PatrolOverviewUIData = self.PatrolOverviewUIDataList[ParentIndex]
  if not PatrolOverviewUIData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnAvatarEntryInitialized PatrolOverviewUIData is nil! ParentIndex:%s", ParentIndex)
    return
  end
  local HouseDispatchInfo = PatrolOverviewUIData.HouseDispatchInfo
  if not HouseDispatchInfo then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnAvatarEntryInitialized HouseDispatchInfo is nil! ParentIndex:%s", ParentIndex)
    return
  end
  local DispatchedCharacterList = HouseDispatchInfo.DispatchedCharacterList
  if not DispatchedCharacterList then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnAvatarEntryInitialized DispatchedCharacterList is nil! Index:%s", Index)
    return
  end
  local CharacterInstID = DispatchedCharacterList[Index]
  if not CharacterInstID then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnAvatarEntryInitialized CharacterInstID is nil! Index:%s", Index)
    return
  end
  local HeadIconPath = self:GetHeadIconPath(CharacterInstID)
  local RenderVersion = self:_NextEntryRenderVersion()
  self.PatrolAvatarEntryStateMap[Widget] = {
    ParentWidget = ParentWidget,
    ParentRenderVersion = ParentRenderVersion,
    CharacterInstID = CharacterInstID,
    HeadIconPath = HeadIconPath,
    RenderVersion = RenderVersion
  }
  if HeadIconPath then
    self.IconLoader:LoadIcon(HeadIconPath, self, self.SetAvatarTextureAsset, Widget, CharacterInstID, HeadIconPath, RenderVersion)
  end
end

function c_UMG_RealtySystem_Popup_Settlement:OnAvatarEntryReleased(DelegateID, Index, Widget, ParentWidget, ParentRenderVersion)
  local State = self.PatrolAvatarEntryStateMap and self.PatrolAvatarEntryStateMap[Widget] or nil
  if State and State.ParentWidget == ParentWidget and State.ParentRenderVersion == ParentRenderVersion then
    self:_CleanupPatrolAvatarEntry(Widget)
  end
end

function c_UMG_RealtySystem_Popup_Settlement:OnCollectPromptEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnCollectPromptEntryInitialized Widget is nil!")
    return
  end
  local UnlockHouseIDList = self.UnlockHouseIDListSnapshot
  if not UnlockHouseIDList or not UnlockHouseIDList[Index] then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_Popup_Settlement:OnCollectPromptEntryInitialized UnlockHouseID is nil! Index:%s", Index)
    return
  end
  local HouseID = UnlockHouseIDList[Index]
  Widget.Text_Tios:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.TextID_DiscoverHouse))
  Widget.Text_Name:SetText(self.HouseModule:GetHouseBusinessName(HouseID))
  self.IconLoader:LoadIcon(self.HouseModule:GetHouseInformImagePath(HouseID), self, self.SetTextureAsset, Widget.Img_Intel)
end

function c_UMG_RealtySystem_Popup_Settlement:OnCollectPromptEntryReleased(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_Popup_Settlement:SetAvatarTextureAsset(Texture, Widget, CharacterInstID, HeadIconPath, RenderVersion)
  if not Texture or not Widget then
    return
  end
  local State = self.PatrolAvatarEntryStateMap and self.PatrolAvatarEntryStateMap[Widget] or nil
  if not State or State.RenderVersion ~= RenderVersion or State.CharacterInstID ~= CharacterInstID or State.HeadIconPath ~= HeadIconPath then
    return
  end
  local ParentState = self.PatrolEntryStateMap and self.PatrolEntryStateMap[State.ParentWidget] or nil
  if not ParentState or ParentState.RenderVersion ~= State.ParentRenderVersion then
    return
  end
  Widget.Icon_Avatar:SetBrushFromTexture(Texture)
  Widget.Icon_Avatar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_Popup_Settlement:SetTextureAsset(Texture, WidgetBp)
  if not Texture then
    return
  end
  WidgetBp:SetBrushFromTexture(Texture)
  WidgetBp:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_Popup_Settlement:BindEvent_Btn_2_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_RealtySystem_Popup_Settlement:BindEvent_Btn_1_ButtonClickedEvent()
  if self.HouseModule:Req_ReDispatchFromSnapshot() then
    self.ParentSubModule:OpenCommonPopup(self.ParentSubModule.SubModuleConfig.ECommonPopupType.PatrolBegun)
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

return c_UMG_RealtySystem_Popup_Settlement

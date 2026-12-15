local c_UMG_AffinityUI_AwardList_Item = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_AwardList_Item:OnInitialize()
  self.AwardItemCustomView = self.WidgetBP.CustomView_Award
  self.AwardItemListHandles = {}
  self.AwardItemListBindEvents = {}
  self.LayoutList = {}
  self.AffinityMainUI = self:GetSubModuleSystem("AffinityMainUI")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.AffinityModule = self:GetOtherSubModule("Affinity")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RewardRedDotRegIDs = {}
  self.Stage2RichText = self.ParentSubModule.SubModuleConfig.Stage2RichText
  self:InitListHandle()
end

function c_UMG_AffinityUI_AwardList_Item:OnUnInitialize()
  self:UnInitListHandle()
  self:UnRegisterAllRewardRedDot()
end

function c_UMG_AffinityUI_AwardList_Item:OnShow()
  if self.AffinityModule then
    self.OnRecvClaimRewardResultHandle = self.AffinityModule:RegisterOnRecvClaimRewardResult(self, self.RefreshAwardItemCustomView)
  else
    _SP.Logger.LogError("c_UMG_AffinityUI_AwardList_Item:OnShow AffinityModule is nil.")
  end
  self.OnSwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.RefreshAwardItemCustomView)
  self:RefreshAwardItemCustomView()
end

function c_UMG_AffinityUI_AwardList_Item:OnHidden()
  if self.AffinityModule and self.OnRecvClaimRewardResultHandle then
    self.AffinityModule:UnRegisterOnRecvClaimRewardResult(self.OnRecvClaimRewardResultHandle)
    self.OnRecvClaimRewardResultHandle = nil
  end
  if self.OnSwitchCharacterShowDeleID then
    self.AffinityMainUI:UnRegisterOnSwitchCharacterShow(self.OnSwitchCharacterShowDeleID)
    self.OnSwitchCharacterShowDeleID = nil
  end
  for key, value in pairs(self.AwardItemListHandles) do
    self:UnInitAwardItemListHandle(key)
  end
  self.AwardItemListHandles = {}
  self.AwardItemListBindEvents = {}
  self:UnRegisterAllRewardRedDot()
end

function c_UMG_AffinityUI_AwardList_Item:RefreshAwardItemCustomView()
  self.AwardItemCustomView:BP_ScrollItemIntoTop(0)
  self.LayoutList = {}
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  for i, Info in pairs(CurrentAffinityCharacterDetailData.Rewards) do
    self.LayoutList[#self.LayoutList + 1] = 0
  end
  self.AwardItemCustomView:SetEntryList(self.LayoutList)
  self:OnAwardItemCustomViewInitFinished()
  _SP.UIManager:SwitchFocus(self.WidgetBP)
end

function c_UMG_AffinityUI_AwardList_Item:InitListHandle()
  self.AwardItemCustomViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AwardItemCustomView.BP_OnEntryInitialized, self, self.OnAwardItemCustomViewInitialized)
  self.AwardItemCustomViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AwardItemCustomView.BP_OnEntryReleased, self, self.OnAwardItemCustomViewReleased)
  self.AreaItemListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.AwardItemCustomView.BP_OnListInitFinished, self, self.OnAwardItemCustomViewInitFinished)
end

function c_UMG_AffinityUI_AwardList_Item:UnInitListHandle()
  if self.AwardItemCustomViewInitHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AwardItemCustomViewInitHandle)
    self.AwardItemCustomViewInitHandle = nil
  end
  if nil ~= self.AwardItemCustomViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AwardItemCustomViewReleaseHandle)
    self.AwardItemCustomViewReleaseHandle = nil
  end
  if nil ~= self.AreaItemListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AreaItemListInitFinishedHandle)
    self.AreaItemListInitFinishedHandle = nil
  end
end

function c_UMG_AffinityUI_AwardList_Item:InitAwardItemListHandle(ItemIndex, Widget)
  self:UnInitAwardItemListHandle(ItemIndex)
  self.AwardItemListHandles[ItemIndex] = {
    InitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UMG_SubModule_AffinityUI_RewardsDisplay_Item.UniFallView_Award.BP_OnEntryInitialized, self, self.OnAwardItemListInitialized, ItemIndex),
    ReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UMG_SubModule_AffinityUI_RewardsDisplay_Item.UniFallView_Award.BP_OnEntryReleased, self, self.OnAwardItemListReleased, ItemIndex),
    OnCustomViewClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Select.OnClicked, self, self.OnAwardItemCustomViewOnClicked, ItemIndex),
    OnRewardsDisplayClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_SubModule_AffinityUI_RewardsDisplay_Item.Btn_ClickArea.OnClicked, self, self.OnAwardItemCustomViewOnClicked, ItemIndex, 1)
  }
end

function c_UMG_AffinityUI_AwardList_Item:UnInitAwardItemListHandle(ItemIndex)
  local AwardItemListHandle = self.AwardItemListHandles[ItemIndex]
  if _SP.SPUtil.CountTableNum(AwardItemListHandle) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(AwardItemListHandle.InitHandle)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(AwardItemListHandle.ReleaseHandle)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(AwardItemListHandle.OnCustomViewClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(AwardItemListHandle.OnRewardsDisplayClicked)
    if self.AwardItemListHandles[ItemIndex].TextInitHandle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(AwardItemListHandle.TextInitHandle)
    end
  end
  self.AwardItemListHandles[ItemIndex] = nil
  local AwardItemListBindHandle = self.AwardItemListBindEvents[ItemIndex]
  if AwardItemListBindHandle then
    for key, value in pairs(AwardItemListBindHandle) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(value.OnClicked)
    end
  end
end

function c_UMG_AffinityUI_AwardList_Item:OnAwardItemCustomViewInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local RewardWidget = Widget.UMG_SubModule_AffinityUI_RewardsDisplay_Item
  self:InitAwardItemListHandle(ItemIndex, Widget)
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  Widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(0)
  local AffinityRewardData = CurrentAffinityCharacterDetailData.Rewards[ItemIndex]
  if AffinityRewardData then
    if AffinityRewardData.IsUnlocked then
      Widget.WidgetSwitcher_Bg:SetActiveWidgetIndex(1)
    end
    local LevelText = string.format("%s<img id=\"%s\"/>%s%s", _SP.MultiLanguageManager:GetLanguageTransData(1951000102), self.Stage2RichText[AffinityRewardData.Stage], _SP.MultiLanguageManager:GetLanguageTransData(1000012134), AffinityRewardData.Level)
    RewardWidget.Txt_Des:SetText(LevelText)
    RewardWidget.UniFallView_Award:BP_ResetItems(3)
    if #AffinityRewardData.UnlockFunctions > 0 then
      self.AwardItemListHandles[ItemIndex].TextInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Text.BP_OnEntryInitialized, self, self.OnUnlockFunctionInitialized, ItemIndex)
      Widget.UniFallView_Text:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.UniFallView_Text:BP_ResetItems(_SP.SPUtil.CountTableNum(AffinityRewardData.UnlockFunctions))
    else
      Widget.UniFallView_Text:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_AffinityUI_AwardList_Item:OnAwardItemCustomViewReleased(DelegateID, Index, Widget)
  self:UnInitAwardItemListHandle(Index + 1)
end

function c_UMG_AffinityUI_AwardList_Item:OnAwardItemCustomViewInitFinished()
  local LatestScrollRewardIndex = self.AffinityMainUI:GetLatestScrollRewardIndex()
  self.AwardItemCustomView:BP_ScrollItemIntoTop(math.max(0, LatestScrollRewardIndex - 1))
end

function c_UMG_AffinityUI_AwardList_Item:OnAwardItemCustomViewOnClicked(DelegateID, ItemIndex, RewardIndex)
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrentAffinityCharacterDetailData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item>>>OnAwardItemCustomViewOnClicked : CurrentAffinityCharacterDetailData is nil ItemIndex:%s", ItemIndex)
    return
  end
  local AffinityRewardData = CurrentAffinityCharacterDetailData.Rewards[ItemIndex]
  local InputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if InputDeviceType ~= UE.EHardwareDevicePrimaryType.Gamepad then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item>>>OnAwardItemCustomViewOnClicked : \229\189\147\229\137\141\232\190\147\229\133\165\232\174\190\229\164\135\233\157\158\230\137\139\230\159\132")
    return
  end
  if not AffinityRewardData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item>>>OnAwardItemCustomViewOnClicked : AffinityRewardData\228\184\186nil")
    return
  end
  if AffinityRewardData.CanClaim and not RewardIndex then
    self.AffinityMainUI:TryClaimAffinityReward(CurrentAffinityCharacterDetailData.UniqueID)
  else
    RewardIndex = RewardIndex or -1
    local RewardItems, RewardItemIDs = AffinityRewardData.RewardItems, {}
    if not RewardItems[RewardIndex] then
      return
    end
    for i, itemData in pairs(RewardItems) do
      RewardItemIDs[i] = itemData.ItemID
    end
    if _SP.SPUtil.CountTableNum(RewardItemIDs) <= 0 then
      _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item>>>OnAwardItemCustomViewOnClicked : RewardItemIDs\233\149\191\229\186\166\226\137\1640, RewardIndex:%s", RewardIndex)
    end
    local Args = {
      ItemListIds = RewardItemIDs,
      CurClickIndex = RewardIndex,
      isShowJumpLocked = false
    }
    if self.PopupModule then
      self.PopupModule:OnShowPropsTips(Args, "AffinityMainUI")
    else
      _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item>>>OnAwardItemCustomViewOnClicked : PopupModule\228\184\186nil")
    end
  end
end

function c_UMG_AffinityUI_AwardList_Item:OnAwardItemListInitialized(DelegateID, Index, Widget, LevelIndex)
  local ItemIndex = Index + 1
  self:BindAwardItemListEvent(ItemIndex, Widget, LevelIndex)
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local AffinityRewardData = CurrentAffinityCharacterDetailData.Rewards[LevelIndex]
  if AffinityRewardData then
    local RewardItem = AffinityRewardData.RewardItems[ItemIndex]
    if RewardItem then
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardItem.ItemID, RewardItem.ItemCount, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
      local state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
      if AffinityRewardData.CanClaim then
        state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.WaitToReceive
      elseif AffinityRewardData.IsClaimed then
        state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
      end
      _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, state)
      self:RegisterRewardItemRedDot(LevelIndex, ItemIndex, Widget, AffinityRewardData.ID)
    else
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, -1)
      Widget.Slot_Empty:SetActiveByTag("EmptyPlaceholder")
      Widget.Btn_ClickArea:SetIsEnabled(false)
      self:UnRegisterRewardItemRedDot(LevelIndex, ItemIndex)
    end
  end
end

function c_UMG_AffinityUI_AwardList_Item:RegisterRewardItemRedDot(LevelIndex, ItemIndex, Widget, RewardID)
  self:UnRegisterRewardItemRedDot(LevelIndex, ItemIndex)
  if not self.RedDotUIModule then
    return
  end
  local RedDotWidget = Widget and Widget.RedDot
  if RedDotWidget and RewardID then
    self.RewardRedDotRegIDs[LevelIndex] = self.RewardRedDotRegIDs[LevelIndex] or {}
    self.RewardRedDotRegIDs[LevelIndex][ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_RewardItem, RedDotWidget, RewardID)
  end
end

function c_UMG_AffinityUI_AwardList_Item:UnRegisterRewardItemRedDot(LevelIndex, ItemIndex)
  local Level = self.RewardRedDotRegIDs[LevelIndex]
  if self.RedDotUIModule and Level and Level[ItemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(Level[ItemIndex])
    Level[ItemIndex] = nil
  end
end

function c_UMG_AffinityUI_AwardList_Item:UnRegisterAllRewardRedDot()
  if self.RedDotUIModule then
    for _, Level in pairs(self.RewardRedDotRegIDs) do
      for _, RegID in pairs(Level) do
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
      end
    end
  end
  self.RewardRedDotRegIDs = {}
end

function c_UMG_AffinityUI_AwardList_Item:OnAwardItemListReleased(DelegateID, Index, Widget, LevelIndex)
  self:UnBindAwardItemListEvent(Index + 1, LevelIndex)
  self:UnRegisterRewardItemRedDot(LevelIndex, Index + 1)
end

function c_UMG_AffinityUI_AwardList_Item:BindAwardItemListEvent(ItemIndex, Widget, LevelIndex)
  self:UnBindAwardItemListEvent(ItemIndex, LevelIndex)
  self.AwardItemListBindEvents[LevelIndex][ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnAwardItemClicked, ItemIndex, LevelIndex)
  }
end

function c_UMG_AffinityUI_AwardList_Item:UnBindAwardItemListEvent(ItemIndex, LevelIndex)
  local ParentEvents = self.AwardItemListBindEvents[LevelIndex]
  if ParentEvents then
    local AwardItemListBindEvent = ParentEvents[ItemIndex]
    if _SP.SPUtil.CountTableNum(AwardItemListBindEvent) > 0 then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(AwardItemListBindEvent.OnClicked)
    end
  end
  if not self.AwardItemListBindEvents[LevelIndex] then
    self.AwardItemListBindEvents[LevelIndex] = {}
  end
end

function c_UMG_AffinityUI_AwardList_Item:OnAwardItemClicked(DelegateID, ItemIndex, LevelIndex)
  if not self.PopupModule then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item : PopupModule is nil")
    return
  end
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrentAffinityCharacterDetailData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item : CurrentAffinityCharacterDetailData is nil")
    return
  end
  local AffinityRewardData = CurrentAffinityCharacterDetailData.Rewards[LevelIndex]
  if AffinityRewardData then
    local RewardItems = AffinityRewardData.RewardItems
    local ResourceID = RewardItems and RewardItems[ItemIndex] and tostring(RewardItems[ItemIndex].ItemID or "") or tostring(AffinityRewardData.ID or "")
    local RewardRedDot = "0"
    if self.RedDotUIModule and AffinityRewardData.ID and self.RedDotUIModule:IsRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_RewardItem, AffinityRewardData.ID) then
      RewardRedDot = "1"
    end
    self.AffinityMainUI:ReportMainClick("11", {
      is_unlock = AffinityRewardData.IsUnlocked and "1" or "0",
      resource_id = ResourceID,
      red_dot = RewardRedDot
    })
    if AffinityRewardData.CanClaim then
      self.AffinityMainUI:TryClaimAffinityReward(CurrentAffinityCharacterDetailData.UniqueID)
    else
      local RewardItems, RewardItemIDs = AffinityRewardData.RewardItems, {}
      if not RewardItems[ItemIndex] then
        return
      end
      for i, itemData in pairs(RewardItems) do
        RewardItemIDs[i] = itemData.ItemID
      end
      local Args = {
        ItemListIds = RewardItemIDs,
        CurClickIndex = ItemIndex,
        isShowJumpLocked = false
      }
      self.PopupModule:OnShowPropsTips(Args, "AffinityMainUI")
    end
  end
end

function c_UMG_AffinityUI_AwardList_Item:OnUnlockFunctionInitialized(delegateID, index, widget, levelIndex)
  index = index + 1
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrentAffinityCharacterDetailData or not CurrentAffinityCharacterDetailData.Rewards then
    _SP.Logger.LogError("c_UMG_AffinityUI_AwardList_Item:OnUnlockFunctionInitialized CurrentAffinityCharacterDetailData is nil.")
    return
  end
  local AffinityRewardData = CurrentAffinityCharacterDetailData.Rewards[levelIndex]
  if not AffinityRewardData or not AffinityRewardData.UnlockFunctions then
    _SP.Logger.LogError("c_UMG_AffinityUI_AwardList_Item:OnUnlockFunctionInitialized AffinityRewardData is nil.")
    return
  end
  if AffinityRewardData.UnlockFunctions[index] then
    widget.SPRichTextBlock_UnlockDescription:SetText(_SP.MultiLanguageManager:GetLanguageTransData(AffinityRewardData.UnlockFunctions[index]))
  end
end

function c_UMG_AffinityUI_AwardList_Item:GetFormattedTransText(TransID, ...)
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

return c_UMG_AffinityUI_AwardList_Item

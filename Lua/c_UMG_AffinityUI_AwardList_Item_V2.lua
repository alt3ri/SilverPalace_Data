local c_UMG_AffinityUI_AwardList_Item_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_AwardList_Item_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UniFallView_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.AwardItemCustomView = self.WidgetBP.UniFallView_Reward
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

function c_UMG_AffinityUI_AwardList_Item_V2:OnUnInitialize()
  self:UnInitListHandle()
  self:UnRegisterAllRewardRedDot()
  self:_CleanRewardRedDotIndicator()
end

function c_UMG_AffinityUI_AwardList_Item_V2:OnShow()
  if self.AffinityModule then
    self.OnRecvClaimRewardResultHandle = self.AffinityModule:RegisterOnRecvClaimRewardResult(self, self.RefreshAwardItemCustomView)
  else
    _SP.Logger.LogError("c_UMG_AffinityUI_AwardList_Item_V2:OnShow AffinityModule is nil.")
  end
  self.OnSwitchCharacterShowDeleID = self.AffinityMainUI:RegisterOnSwitchCharacterShow(self, self.RefreshAwardItemCustomView)
  self:RefreshAwardItemCustomView()
end

function c_UMG_AffinityUI_AwardList_Item_V2:OnHidden()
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
  self:_CleanRewardRedDotIndicator()
end

function c_UMG_AffinityUI_AwardList_Item_V2:RefreshAwardItemCustomView()
  self:_CleanRewardRedDotIndicator()
  self.AwardItemCustomView:BP_ScrollItemIntoTop(0)
  self.LayoutList = {}
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  for i, Info in pairs(CurrentAffinityCharacterDetailData.Rewards) do
    self.LayoutList[#self.LayoutList + 1] = 0
  end
  self.AwardItemCustomView:BP_SetListItems(#self.LayoutList)
  self:OnAwardItemCustomViewInitFinished()
  self:_UpdateRewardRedDotIndicator()
end

function c_UMG_AffinityUI_AwardList_Item_V2:InitListHandle()
  self.AwardItemCustomViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AwardItemCustomView.BP_OnEntryInitialized, self, self.OnAwardItemCustomViewInitialized)
  self.AwardItemCustomViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AwardItemCustomView.BP_OnEntryReleased, self, self.OnAwardItemCustomViewReleased)
  self.AreaItemListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.AwardItemCustomView.BP_OnListInitFinished, self, self.OnAwardItemCustomViewInitFinished)
end

function c_UMG_AffinityUI_AwardList_Item_V2:UnInitListHandle()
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

function c_UMG_AffinityUI_AwardList_Item_V2:InitAwardItemListHandle(ItemIndex, Widget)
  self:UnInitAwardItemListHandle(ItemIndex)
  self.AwardItemListHandles[ItemIndex] = {
    InitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryInitialized, self, self.OnAwardItemListInitialized, ItemIndex),
    ReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryReleased, self, self.OnAwardItemListReleased, ItemIndex)
  }
end

function c_UMG_AffinityUI_AwardList_Item_V2:UnInitAwardItemListHandle(ItemIndex)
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

function c_UMG_AffinityUI_AwardList_Item_V2:OnAwardItemCustomViewInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  self:InitAwardItemListHandle(ItemIndex, Widget)
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local AffinityRewardData = CurrentAffinityCharacterDetailData.Rewards[ItemIndex]
  if AffinityRewardData then
    if AffinityRewardData.IsUnlocked then
    end
    local LevelNum = string.format(AffinityRewardData.Level)
    Widget.Text_LevelNum:SetText(LevelNum)
    local RewardNum = #AffinityRewardData.RewardItems
    Widget.UniFallView_Item:BP_ResetItems(RewardNum)
    if #AffinityRewardData.UnlockFunctions > 0 then
      self.AwardItemListHandles[ItemIndex].TextInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Detail.BP_OnEntryInitialized, self, self.OnUnlockFunctionInitialized, ItemIndex)
      Widget.Panel_Lock:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.UniFallView_Detail:BP_ResetItems(_SP.SPUtil.CountTableNum(AffinityRewardData.UnlockFunctions))
    else
      Widget.Panel_Lock:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  Widget.Text_Content:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000193))
  Widget.Text_Level:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1951000228))
end

function c_UMG_AffinityUI_AwardList_Item_V2:OnAwardItemCustomViewReleased(DelegateID, Index, Widget)
  self:UnInitAwardItemListHandle(Index + 1)
end

function c_UMG_AffinityUI_AwardList_Item_V2:OnAwardItemCustomViewInitFinished()
  local LatestScrollRewardIndex = self.AffinityMainUI:GetLatestScrollRewardIndex()
  self.AwardItemCustomView:BP_ScrollItemIntoTop(math.max(0, LatestScrollRewardIndex - 1))
  self.AwardItemCustomView:BP_SetSelectedItem(math.max(0, LatestScrollRewardIndex - 1))
end

function c_UMG_AffinityUI_AwardList_Item_V2:OnAwardItemCustomViewOnClicked(DelegateID, ItemIndex, RewardIndex)
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrentAffinityCharacterDetailData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2>>>OnAwardItemCustomViewOnClicked : CurrentAffinityCharacterDetailData is nil ItemIndex:%s", ItemIndex)
    return
  end
  local AffinityRewardData = CurrentAffinityCharacterDetailData.Rewards[ItemIndex]
  local InputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if InputDeviceType ~= UE.EHardwareDevicePrimaryType.Gamepad then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2>>>OnAwardItemCustomViewOnClicked : \229\189\147\229\137\141\232\190\147\229\133\165\232\174\190\229\164\135\233\157\158\230\137\139\230\159\132")
    return
  end
  if not AffinityRewardData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2>>>OnAwardItemCustomViewOnClicked : AffinityRewardData\228\184\186nil")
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
      _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2>>>OnAwardItemCustomViewOnClicked : RewardItemIDs\233\149\191\229\186\166\226\137\1640, RewardIndex:%s", RewardIndex)
    end
    local Args = {
      ItemListIds = RewardItemIDs,
      CurClickIndex = RewardIndex,
      isShowJumpLocked = false
    }
    if self.PopupModule then
      self.PopupModule:OnShowPropsTips(Args, "AffinityMainUI")
    else
      _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2>>>OnAwardItemCustomViewOnClicked : PopupModule\228\184\186nil")
    end
  end
end

function c_UMG_AffinityUI_AwardList_Item_V2:OnAwardItemListInitialized(DelegateID, Index, Widget, LevelIndex)
  local ItemIndex = Index + 1
  self:BindAwardItemListEvent(ItemIndex, Widget, LevelIndex)
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  local AffinityRewardData = CurrentAffinityCharacterDetailData.Rewards[LevelIndex]
  if AffinityRewardData then
    local RewardItem = AffinityRewardData.RewardItems[ItemIndex]
    if RewardItem then
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget.Item, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardItem.ItemID, RewardItem.ItemCount, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
      local state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
      if AffinityRewardData.CanClaim then
        state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.WaitToReceive
      elseif AffinityRewardData.IsClaimed then
        state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
      end
      _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget.Item, state)
      self:RegisterRewardItemRedDot(LevelIndex, ItemIndex, Widget.Item, AffinityRewardData.ID)
    else
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget.Item, -1)
      self:UnRegisterRewardItemRedDot(LevelIndex, ItemIndex)
    end
  end
end

function c_UMG_AffinityUI_AwardList_Item_V2:RegisterRewardItemRedDot(LevelIndex, ItemIndex, Widget, RewardID)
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

function c_UMG_AffinityUI_AwardList_Item_V2:UnRegisterRewardItemRedDot(LevelIndex, ItemIndex)
  local Level = self.RewardRedDotRegIDs[LevelIndex]
  if self.RedDotUIModule and Level and Level[ItemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(Level[ItemIndex])
    Level[ItemIndex] = nil
  end
end

function c_UMG_AffinityUI_AwardList_Item_V2:UnRegisterAllRewardRedDot()
  if self.RedDotUIModule then
    for _, Level in pairs(self.RewardRedDotRegIDs) do
      for _, RegID in pairs(Level) do
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegID)
      end
    end
  end
  self.RewardRedDotRegIDs = {}
end

function c_UMG_AffinityUI_AwardList_Item_V2:_GetRewardRedDotIndicatorController()
  if not self.ViewModel or not self.ViewModel.GetWidgetLuaObjectByUserWidget then
    return nil
  end
  local IndicatorWidget = self.WidgetBP and self.WidgetBP.UMG_RedDotIndicator_Vertical
  if not IndicatorWidget then
    return nil
  end
  return self.ViewModel:GetWidgetLuaObjectByUserWidget(IndicatorWidget)
end

function c_UMG_AffinityUI_AwardList_Item_V2:_CleanRewardRedDotIndicator()
  local Controller = self:_GetRewardRedDotIndicatorController()
  if Controller and Controller.CleanRedDot then
    Controller:CleanRedDot()
  end
end

function c_UMG_AffinityUI_AwardList_Item_V2:_UpdateRewardRedDotIndicator()
  local Controller = self:_GetRewardRedDotIndicatorController()
  if not (Controller and Controller.AddEntryRedDotInfo) or not Controller.UpdateRedDot then
    return
  end
  local RedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Affinity_RewardItem
  if not RedDotType then
    return
  end
  local DetailData = self.AffinityMainUI and self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  for Index, RewardData in ipairs(DetailData and DetailData.Rewards or {}) do
    local RewardID = RewardData and RewardData.ID
    if type(RewardID) == "number" and RewardID > 0 then
      Controller:AddEntryRedDotInfo(RedDotType, Index - 1, RewardID)
    end
  end
  Controller:UpdateRedDot()
end

function c_UMG_AffinityUI_AwardList_Item_V2:OnAwardItemListReleased(DelegateID, Index, Widget, LevelIndex)
  self:UnBindAwardItemListEvent(Index + 1, LevelIndex)
  self:UnRegisterRewardItemRedDot(LevelIndex, Index + 1)
end

function c_UMG_AffinityUI_AwardList_Item_V2:BindAwardItemListEvent(ItemIndex, Widget, LevelIndex)
  self:UnBindAwardItemListEvent(ItemIndex, LevelIndex)
  self.AwardItemListBindEvents[LevelIndex][ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Item.Btn_ClickArea.OnClicked, self, self.OnAwardItemClicked, ItemIndex, LevelIndex)
  }
end

function c_UMG_AffinityUI_AwardList_Item_V2:UnBindAwardItemListEvent(ItemIndex, LevelIndex)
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

function c_UMG_AffinityUI_AwardList_Item_V2:OnAwardItemClicked(DelegateID, ItemIndex, LevelIndex)
  if not self.PopupModule then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2 : PopupModule is nil")
    return
  end
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrentAffinityCharacterDetailData then
    _SP.Logger.LogWarn("c_UMG_AffinityUI_AwardList_Item_V2 : CurrentAffinityCharacterDetailData is nil")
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

function c_UMG_AffinityUI_AwardList_Item_V2:OnUnlockFunctionInitialized(delegateID, index, widget, levelIndex)
  index = index + 1
  local CurrentAffinityCharacterDetailData = self.AffinityMainUI:GetCurrentAffinityCharacterDetailData()
  if not CurrentAffinityCharacterDetailData or not CurrentAffinityCharacterDetailData.Rewards then
    _SP.Logger.LogError("c_UMG_AffinityUI_AwardList_Item_V2:OnUnlockFunctionInitialized CurrentAffinityCharacterDetailData is nil.")
    return
  end
  local AffinityRewardData = CurrentAffinityCharacterDetailData.Rewards[levelIndex]
  if not AffinityRewardData or not AffinityRewardData.UnlockFunctions then
    _SP.Logger.LogError("c_UMG_AffinityUI_AwardList_Item_V2:OnUnlockFunctionInitialized AffinityRewardData is nil.")
    return
  end
  if AffinityRewardData.UnlockFunctions[index] then
    widget.Text_Detail:SetText(_SP.MultiLanguageManager:GetLanguageTransData(AffinityRewardData.UnlockFunctions[index]))
  end
end

function c_UMG_AffinityUI_AwardList_Item_V2:GetFormattedTransText(TransID, ...)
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

return c_UMG_AffinityUI_AwardList_Item_V2

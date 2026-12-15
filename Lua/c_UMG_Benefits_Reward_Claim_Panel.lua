local c_UMG_Benefits_Reward_Claim_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Benefits_Reward_Claim_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_SidePopup_R_Top_1_TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.RewardSystem = self:GetSubModuleSystem("ButlerRewardSystem")
  if self.RewardSystem == nil then
    _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel:OnInitialize RewardSystem is nil")
  end
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if nil == self.ItemTableReader then
    _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel:OnInitialize ItemTableReader is nil")
  end
  local Popup = self:GetOtherSubModule("Popup")
  if nil ~= Popup then
    self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  end
  self.ButlerSubModule = self:GetOtherSubModule("HomesteadButler")
  if nil == self.ButlerSubModule then
    _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel:OnInitialize ButlerSubModule is nil")
  end
  self.RewardEntryUIMap = {}
  self.ButtonBinds = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_Benefits_Reward_Claim_Panel:OnUnInitialize()
  self:_ReleaseIconLoader()
  self:ClearAllEntryUIMap()
  self:_ClearButtonDelegates()
end

function c_UMG_Benefits_Reward_Claim_Panel:OnShow()
  self:_TryInitButlerDelegateForward()
  self.Timer_RefreshCountdown = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_RefreshCountdown:Bind(self, self.RefreshAllEntryCountdown)
  self:SetWidgetLuaBindingValue("UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingLocalizedText("UMG_SidePopup_R_Top_1_TextBlock_Name_Text", 1925100006)
  self:RefreshPanelData()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.Timer_RefreshCountdown:Reset()
  self.Timer_RefreshCountdown:Start(true, 1)
end

function c_UMG_Benefits_Reward_Claim_Panel:OnHidden()
  self:ClearAllEntryUIMap()
  self:_ClearButtonDelegates()
end

function c_UMG_Benefits_Reward_Claim_Panel:_ClearButtonDelegates()
  for Index, BindInfo in pairs(self.ButtonBinds or {}) do
    if BindInfo.OnClicked then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindInfo.OnClicked)
    end
    self.ButtonBinds[Index] = nil
  end
  if nil ~= self.RewardSystem then
    local butlerSystem = self.RewardSystem:GetButlerSystem()
    if nil ~= butlerSystem and nil ~= self.DungeonSweepBindID then
      butlerSystem:UnRegisterOnDungeonSweepDelegate(self.DungeonSweepBindID)
      self.DungeonSweepBindID = nil
    end
  end
  if nil ~= self.ButlerSubModule and nil ~= self.ClaimPeriodicBindID then
    self.ButlerSubModule:UnRegisterOnHouseButlerPendingDelegate(self.ClaimPeriodicBindID)
    self.ClaimPeriodicBindID = nil
  end
  if nil ~= self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if nil ~= self.Timer_RefreshCountdown then
    self.Timer_RefreshCountdown:Reset()
    self.Timer_RefreshCountdown:UnBind()
    self.Timer_RefreshCountdown = nil
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:OnCoreTick(DeltaTime)
  if self.Timer_RefreshCountdown ~= nil then
    self.Timer_RefreshCountdown:TickEvent(DeltaTime)
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:_ReleaseIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:LoadChildWidgetImage(ImagePath, Widget)
  if self.IconLoader and ImagePath and Widget then
    self.IconLoader:LoadIcon(ImagePath, self, self.OnLoadIcon, Widget)
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:OnLoadIcon(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:_TryInitButlerDelegateForward()
  local butlerSystem = self.RewardSystem and self.RewardSystem:GetButlerSystem()
  if nil ~= butlerSystem and nil == self.DungeonSweepBindID then
    self.DungeonSweepBindID = butlerSystem:RegisterOnDungeonSweepDelegate(self, self.OnDungeonSweepCallback)
  end
  if nil ~= self.ButlerSubModule and nil == self.ClaimPeriodicBindID then
    self.ClaimPeriodicBindID = self.ButlerSubModule:RegisterOnHouseButlerPendingDelegate(self, self.OnClaimPeriodicCallback)
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:OnBtnClickClicked(DelegateID, LuaIndex)
  if self.RewardSystem ~= nil then
    local Popup = self:GetOtherSubModule("Popup")
    local bTabUnlock = self.RewardSystem:GetTabStateByIndex(LuaIndex)
    if 3 ~= LuaIndex and not bTabUnlock and Popup and Popup.ShowToastWidgetByID then
      local EntryUIDataList = self.RewardSystem:GetRewardEntryUIDataList()
      local UIData = EntryUIDataList[LuaIndex]
      if nil == UIData then
        _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel:OnBtnClickClicked UIData is nil, LuaIndex:%s", tostring(LuaIndex))
        return
      end
      Popup:ShowToastWidgetByID(1010600063, nil, _SP.MultiLanguageManager:GetLanguageTransData(UIData.Title))
      return
    end
    if 1 == LuaIndex then
      self.RewardSystem:OpenWeeklyDetailsWidget()
    elseif 2 == LuaIndex then
      self.RewardSystem:OpenSweepListWidget()
    elseif 3 == LuaIndex then
      self:OnRewardItemClicked(nil, 3, 0)
    end
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:RefreshPanelData()
  self:ClearAllEntryUIMap()
  local EntryUIDataList = {}
  if self.RewardSystem ~= nil then
    EntryUIDataList = self.RewardSystem:GetRewardEntryUIDataList()
  end
  self.WidgetBP.List_Reward:BP_ResetItems(#EntryUIDataList)
end

function c_UMG_Benefits_Reward_Claim_Panel:BindEvent_List_Reward_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if nil == Index or nil == Widget then
    _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel:BindEvent_List_Reward_BP_OnEntryInitialized Index or Widget is nil")
    return
  end
  if nil == self.RewardSystem then
    _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel:BindEvent_List_Reward_BP_OnEntryInitialized RewardSystem is nil")
    return
  end
  local LuaIndex = Index + 1
  local EntryUIDataList = {}
  EntryUIDataList = self.RewardSystem:GetRewardEntryUIDataList()
  local UIData = EntryUIDataList[LuaIndex]
  if nil == UIData then
    _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel:BindEvent_List_Reward_BP_OnEntryInitialized UIData is nil, LuaIndex:%s", tostring(LuaIndex))
    return
  end
  if UIData.bHide then
    Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local OldEntryInfo = self.RewardEntryUIMap and self.RewardEntryUIMap[LuaIndex]
  if nil ~= OldEntryInfo then
    self:ReleaseEntryInnerListDelegates(OldEntryInfo)
    self:ReleaseEntryShowItemLoads(OldEntryInfo)
    self:ReleaseEntryBackgroundLoad(OldEntryInfo)
    self:ReleaseRewardLItemDelegates(OldEntryInfo)
  end
  local EntryInfo = {
    Widget = Widget,
    RewardItemList = {},
    ShowItemHandleList = {},
    BackgroundLoadHandle = nil,
    InnerListInitHandle = nil,
    InnerListReleasedHandle = nil
  }
  self.RewardEntryUIMap[LuaIndex] = EntryInfo
  Widget.Btn_Next:WBPSetDisableNotHit(true)
  if nil ~= Widget.Text_Title then
    Widget.Text_Title:SetText(_SP.MultiLanguageManager:GetLanguageTransData(UIData.Title))
  end
  if nil ~= Widget.Text_Deailt then
    Widget.Text_Deailt:SetText(_SP.MultiLanguageManager:GetLanguageTransData(UIData.RewardDes))
  end
  if nil ~= Widget.Img_Picture and UIData.Background and UIData.Background ~= "" then
    self:LoadChildWidgetImage(UIData.Background, Widget.Img_Picture)
  end
  local EntryState = 3 == LuaIndex and 1 or 0
  if nil ~= Widget.Sw_State then
    Widget.Sw_State:SetActiveWidgetIndex(EntryState)
  end
  self:RefreshEntryRemainingCount(LuaIndex, Widget)
  if 3 == LuaIndex then
    self:InitEntryRewardList(LuaIndex, Widget)
    Widget.Sw_State:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    Widget.Btn_Next:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    local bTabUnlock = self.RewardSystem:GetTabStateByIndex(LuaIndex)
    Widget.Btn_Next:SetVisibility(bTabUnlock and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.Img_Lock:SetVisibility(bTabUnlock and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if not self.ButtonBinds[LuaIndex] and Widget.Btn_Cilck then
    self.ButtonBinds[LuaIndex] = {
      OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Cilck.OnClicked, self, self.OnBtnClickClicked, LuaIndex)
    }
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:BindEvent_List_Reward_BP_OnEntryReleased(Index, Widget, EntryControllerID)
  if nil == Index then
    return
  end
  local LuaIndex = Index + 1
  local EntryInfo = self.RewardEntryUIMap and self.RewardEntryUIMap[LuaIndex]
  if nil == EntryInfo then
    return
  end
  self:ReleaseEntryInnerListDelegates(EntryInfo)
  self:ReleaseEntryShowItemLoads(EntryInfo)
  self:ReleaseEntryBackgroundLoad(EntryInfo)
  self:ReleaseRewardLItemDelegates(EntryInfo)
  self.RewardEntryUIMap[LuaIndex] = nil
end

function c_UMG_Benefits_Reward_Claim_Panel:BindEvent_List_Reward_BP_OnListInitFinished()
end

function c_UMG_Benefits_Reward_Claim_Panel:OnLoadEntryBackground(Texture, ImgWidget)
  if nil ~= Texture and nil ~= ImgWidget then
    ImgWidget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:RefreshEntryRemainingCount(LuaIndex, Widget)
  if nil == Widget or nil == Widget.UMG_Common_Remaining_Count or nil == self.RewardSystem then
    return
  end
  if 3 == LuaIndex then
    Widget.UMG_Common_Remaining_Count:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local RemainingCount = 0
  if 1 == LuaIndex then
    RemainingCount = self.RewardSystem:GetWeeklyLeftCount()
  elseif 2 == LuaIndex then
    RemainingCount = self.RewardSystem:GetSweepLeftCount()
  end
  local bTabUnlock = self.RewardSystem:GetTabStateByIndex(LuaIndex)
  Widget.UMG_Common_Remaining_Count:SetVisibility(bTabUnlock and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if nil ~= Widget.UMG_Common_Remaining_Count.Sw_Bg then
    Widget.UMG_Common_Remaining_Count.Sw_Bg:SetActiveWidgetIndex(RemainingCount > 0 and 0 or 1)
  end
  if nil ~= Widget.UMG_Common_Remaining_Count.Text_Count then
    Widget.UMG_Common_Remaining_Count.Text_Count:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1925100131), RemainingCount))
  end
  if nil ~= Widget.Img_Mask then
    Widget.Img_Mask:SetVisibility(bTabUnlock and RemainingCount > 0 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:RefreshAllEntryRemainingCount()
  if self.RewardEntryUIMap == nil then
    return
  end
  for LuaIndex, EntryInfo in pairs(self.RewardEntryUIMap) do
    self:RefreshEntryRemainingCount(LuaIndex, EntryInfo.Widget)
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:ReleaseEntryInnerListDelegates(EntryInfo)
  if nil == EntryInfo then
    return
  end
  if nil ~= EntryInfo.InnerListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(EntryInfo.InnerListInitHandle)
    EntryInfo.InnerListInitHandle = nil
  end
  if nil ~= EntryInfo.InnerListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(EntryInfo.InnerListReleasedHandle)
    EntryInfo.InnerListReleasedHandle = nil
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:ReleaseEntryShowItemLoads(EntryInfo)
  if nil == EntryInfo or nil == EntryInfo.ShowItemHandleList then
    return
  end
  for _, Handle in ipairs(EntryInfo.ShowItemHandleList) do
    if nil ~= Handle then
      _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
    end
  end
  EntryInfo.ShowItemHandleList = {}
end

function c_UMG_Benefits_Reward_Claim_Panel:ReleaseEntryBackgroundLoad(EntryInfo)
  if nil == EntryInfo or nil == EntryInfo.BackgroundLoadHandle then
    return
  end
  EntryInfo.BackgroundLoadHandle = nil
end

function c_UMG_Benefits_Reward_Claim_Panel:ReleaseRewardLItemDelegates(EntryInfo)
  if nil == EntryInfo or nil == EntryInfo.ItemClickHandle then
    return
  end
  for _, Handle in ipairs(EntryInfo.ItemClickHandle) do
    if nil ~= Handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
      Handle = nil
    end
  end
  EntryInfo.ItemClickHandle = {}
end

function c_UMG_Benefits_Reward_Claim_Panel:ClearAllEntryUIMap()
  if self.RewardEntryUIMap == nil then
    return
  end
  for _, EntryInfo in pairs(self.RewardEntryUIMap) do
    self:ReleaseEntryInnerListDelegates(EntryInfo)
    self:ReleaseEntryShowItemLoads(EntryInfo)
    self:ReleaseEntryBackgroundLoad(EntryInfo)
    self:ReleaseRewardLItemDelegates(EntryInfo)
  end
  self.RewardEntryUIMap = {}
end

function c_UMG_Benefits_Reward_Claim_Panel:InitEntryRewardList(LuaIndex, Widget)
  local EntryInfo = self.RewardEntryUIMap and self.RewardEntryUIMap[LuaIndex]
  if nil == EntryInfo then
    return
  end
  local RewardItemList = {}
  if nil ~= self.RewardSystem then
    RewardItemList = self.RewardSystem:GetRewardItemList() or {}
  end
  EntryInfo.RewardItemList = RewardItemList
  local InnerList = Widget.UniFallView_Reward
  if nil ~= InnerList and nil ~= InnerList.BP_ResetItems then
    EntryInfo.InnerListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(InnerList.BP_OnEntryInitialized, self, self.OnRewardItemEntryInitialized, LuaIndex)
    EntryInfo.InnerListReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(InnerList.BP_OnEntryReleased, self, self.OnRewardItemEntryReleased, LuaIndex)
    InnerList:BP_ResetItems(#RewardItemList)
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:OnRewardItemEntryInitialized(DelegateID, ItemIndex, Widget, LuaIndex)
  local EntryInfo = self.RewardEntryUIMap and self.RewardEntryUIMap[LuaIndex]
  if nil == EntryInfo or nil == Widget or nil == Widget.Item or nil == Widget.Item.ItemContent then
    _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel:OnRewardItemEntryInitialized EntryInfo or Widget is nil, LuaIndex:%s", tostring(LuaIndex))
    return
  end
  local RewardItem = EntryInfo.RewardItemList[ItemIndex + 1]
  if nil == RewardItem then
    _SP.Logger.LogWarn("c_UMG_Benefits_Reward_Claim_Panel:OnRewardItemEntryInitialized RewardItem is nil, ItemIndex:%s", tostring(ItemIndex + 1))
    return
  end
  local ItemID, ItemCount, ItemLimit = self:GetRewardItemDisplayData(RewardItem)
  local ItemContent = Widget.Item.ItemContent
  if RewardItem.RewardType == _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType.GainItem then
    local ShowHandle = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget.Item, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemID, tostring(ItemCount), nil, true)
    if nil ~= ShowHandle then
      EntryInfo.ShowItemHandleList[ItemIndex + 1] = ShowHandle
    end
  else
    local itemData = self.ItemTableReader and self.ItemTableReader:GetItemInfoById(ItemID)
    local ItemBG = "/Game/UI/Common/Atlas/Icon/Item_L/T_ItemLarge_GeneralBook_11201001.T_ItemLarge_GeneralBook_11201001"
    local ItemIcon = "/Game/UI/Common/Atlas/Icon/Item_L/T_ItemLarge_GeneralBook_11201002.T_ItemLarge_GeneralBook_11201002"
    if itemData and ItemContent.Img_Bg_Quality and ItemContent.Img_Item and ItemContent.Txt_Num then
      self:LoadChildWidgetImage(ItemIcon, ItemContent.Img_Item)
      ItemContent.Txt_Num:SetText(ItemCount)
    end
  end
  if ItemContent.Txt_Num then
    ItemContent.Txt_Num:SetVisibility(RewardItem.bSkillLocked and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if RewardItem.bSkillLocked then
    Widget.Item.Slot_State:SetActiveByTag("Mask")
    Widget.Item.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Item.Slot_CornerTag:SetActiveByTag("Lock")
    Widget.Item.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if nil ~= Widget.Text_Num then
      Widget.Text_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1880000100))
    end
  else
    Widget.Item.Slot_CornerTag:SetActiveByTag("RefreshingTime")
    if nil ~= Widget.Text_Num then
      Widget.Text_Num:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1925100248) .. tostring(ItemLimit))
    end
  end
  local RemainingTime
  if nil ~= self.RewardSystem then
    RemainingTime = self.RewardSystem:GetRewardItemRemainingTime(RewardItem)
  end
  self:SetRewardItemCountdown(Widget, RemainingTime, ItemCount, ItemLimit, not RewardItem.bSkillLocked)
  if Widget.Item.Btn_ClickArea then
    EntryInfo.ItemClickHandle = EntryInfo.ItemClickHandle or {}
    EntryInfo.ItemClickHandle[ItemIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Item.Btn_ClickArea.OnClicked, self, self.OnRewardItemClicked, LuaIndex, ItemIndex)
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:GetRewardItemDisplayData(rewardItem)
  local RewardTypeConfig = _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType
  local ItemID = 0
  local ItemCount = 0
  local ItemLimit = 0
  if nil == rewardItem then
    return ItemID, ItemCount, ItemLimit
  end
  if rewardItem.RewardType == RewardTypeConfig.GainItem then
    local FirstGainItem = rewardItem.GainItems
    if type(FirstGainItem) == "table" then
      if nil == FirstGainItem.item_id and nil ~= FirstGainItem[1] then
        FirstGainItem = FirstGainItem[1]
      end
      ItemID = FirstGainItem.item_id or FirstGainItem.ItemID or 0
      ItemCount = FirstGainItem.count or FirstGainItem.ItemNum or 0
    end
  elseif rewardItem.RewardType == RewardTypeConfig.ButlerAffinity then
    ItemID = 11201001
    ItemCount = tonumber(rewardItem.AffinityExp) or 0
  elseif rewardItem.RewardType == RewardTypeConfig.ButlerExp then
    ItemID = 11201002
    ItemCount = tonumber(rewardItem.CharExp) or 0
  end
  ItemLimit = rewardItem.Limit or 0
  return ItemID, ItemCount, ItemLimit
end

function c_UMG_Benefits_Reward_Claim_Panel:OnClick_ItemRewards(delegateID, RewardIndex, RewardIDList)
  if not self.PopupSystem or not RewardIDList then
    return
  end
  local args = {
    ItemListIds = RewardIDList,
    CurClickIndex = RewardIndex or 1
  }
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_Benefits_Reward_Claim_Panel:OnRewardItemClicked(delegateID, LuaIndex, ItemIndex)
  local EntryInfo = self.RewardEntryUIMap and self.RewardEntryUIMap[LuaIndex]
  if nil == EntryInfo or nil == self.RewardSystem then
    return
  end
  if type(EntryInfo.RewardItemList) ~= "table" then
    return
  end
  for i, RewardItem in ipairs(EntryInfo.RewardItemList) do
    if self.RewardSystem:HasClaimableReward(RewardItem) then
      self.RewardSystem:RequestClaimAllReward(self.RewardSystem:GetCurrentHouseId())
      return
    end
  end
  local ItemIDList = self:BuildRewardItemIDList(EntryInfo.RewardItemList)
  if nil == ItemIDList then
    return
  end
  self:OnClick_ItemRewards(delegateID, 1, ItemIDList)
end

function c_UMG_Benefits_Reward_Claim_Panel:BuildRewardItemIDList(RewardItemList)
  if nil == RewardItemList then
    return nil
  end
  local ItemIDList = {}
  local RewardTypeConfig = _SP.DataManager.DataEnumTypeConfig.HouseButlerSkillEffectType
  for Index, RewardItem in ipairs(RewardItemList) do
    if RewardItem.RewardType == RewardTypeConfig.GainItem then
      local ItemID = self:GetRewardItemDisplayData(RewardItem)
      ItemIDList[#ItemIDList + 1] = ItemID
    end
  end
  if 0 == #ItemIDList then
    return nil
  end
  return ItemIDList
end

function c_UMG_Benefits_Reward_Claim_Panel:OnRewardItemEntryReleased(DelegateID, ItemIndex, Widget, LuaIndex)
  local EntryInfo = self.RewardEntryUIMap and self.RewardEntryUIMap[LuaIndex]
  if nil == EntryInfo then
    return
  end
  local Handle = EntryInfo.ShowItemHandleList and EntryInfo.ShowItemHandleList[ItemIndex + 1]
  if nil ~= Handle then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
    EntryInfo.ShowItemHandleList[ItemIndex + 1] = nil
  end
  local ClickHandle = EntryInfo.ItemClickHandle and EntryInfo.ItemClickHandle[ItemIndex + 1]
  if nil ~= ClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ClickHandle)
    EntryInfo.ItemClickHandle[ItemIndex + 1] = nil
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:RefreshAllEntryCountdown()
  if self.RewardEntryUIMap == nil then
    return
  end
  for _, EntryInfo in pairs(self.RewardEntryUIMap) do
    self:RefreshEntryCountdown(EntryInfo)
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:RefreshEntryCountdown(EntryInfo)
  if nil == EntryInfo or nil == EntryInfo.Widget or nil == EntryInfo.RewardItemList then
    return
  end
  local InnerList = EntryInfo.Widget.UniFallView_Reward
  if nil == InnerList or nil == self.RewardSystem then
    return
  end
  for ItemIndex, RewardItem in ipairs(EntryInfo.RewardItemList) do
    local RemainingTime = self.RewardSystem:GetRewardItemRemainingTime(RewardItem)
    local _, ItemCount, ItemLimit = self:GetRewardItemDisplayData(RewardItem)
    local ItemWidget = InnerList:GetEntryWidgetFromItem(ItemIndex - 1)
    local bUnlock = not RewardItem.bSkillLocked
    if nil ~= ItemWidget then
      self:SetRewardItemCountdown(ItemWidget, RemainingTime, ItemCount, ItemLimit, bUnlock)
    end
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:SetRewardItemCountdown(Widget, RemainingTime, ItemCount, ItemLimit, bUnlock)
  if nil == Widget or nil == Widget.Item then
    return
  end
  local SlateColor = UE.FSlateColor()
  local colorIndex = 1
  if bUnlock and nil ~= ItemLimit and ItemLimit > 0 and nil ~= ItemCount and ItemLimit <= ItemCount then
    colorIndex = 2
  end
  if Widget.TextColor then
    SlateColor.SpecifiedColor = Widget.TextColor[colorIndex]
    Widget.Text_Num:SetColorAndOpacity(SlateColor)
  end
  local Item = Widget.Item
  local ActiveTag = Item.Slot_CornerTag:GetActiveTag()
  if bUnlock and "RefreshingTime" == ActiveTag then
    local bHasCountdown = nil ~= RemainingTime and RemainingTime > 0
    Item.Slot_CornerTag:SetVisibility(bHasCountdown and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    if bHasCountdown then
      local TimeWidget = Item.Slot_CornerTag:GetActiveChildWidget()
      if TimeWidget and TimeWidget.Text_Time then
        TimeWidget.Text_Time:SetText(_SP.GameTimeClockSystem:GetRemainingTimeShowStringByRestTime(RemainingTime, 5))
      end
    end
  end
  local StateActiveTag = Item.Slot_State:GetActiveTag()
  if bUnlock then
    if type(ItemCount) == "number" and ItemCount > 0 then
      if "Received" ~= StateActiveTag then
        Item.Slot_State:SetActiveByTag("Received")
        Item.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        local ReceivedWidget = Item.Slot_State:GetActiveChildWidget()
        if ReceivedWidget then
          ReceivedWidget:WBPSetState(1)
        end
      elseif not Item.Slot_State:IsVisible() then
        Item.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    else
      Item.Slot_State:SetActiveByTag("None")
    end
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:BindEvent_UMG_SidePopup_R_Top_1_Btn_Close_ButtonClickedEvent()
  if self.RewardSystem ~= nil then
    self.RewardSystem:TryExitSystem()
  end
end

function c_UMG_Benefits_Reward_Claim_Panel:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_SidePopup_R_Top_1_Btn_Close_ButtonClickedEvent()
  return true
end

function c_UMG_Benefits_Reward_Claim_Panel:OnClaimPeriodicCallback(HouseId)
  self:RefreshPanelData()
end

function c_UMG_Benefits_Reward_Claim_Panel:OnDungeonSweepCallback(...)
  self:RefreshAllEntryRemainingCount()
  self:RefreshAllEntryCountdown()
end

return c_UMG_Benefits_Reward_Claim_Panel

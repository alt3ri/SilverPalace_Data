local c_UMG_GachaUI_DrawRewards_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GachaUI_DrawRewards_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_Left_Switcher_Title_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Popup_Top_Left_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Left_Text_Clarify_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Left_Text_Clarify_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.GachaModule = self.ParentSubModule:GetOtherSubModule("Gacha")
  if not self.GachaModule then
    _SP.Logger.LogError("c_UMG_GachaUI_DrawRewards_Popup:OnInitialize GachaModule is nil")
    return
  end
  self.GachaUISystem = self.ParentSubModule:GetGachaUISystem()
  if not self.GachaUISystem then
    _SP.Logger.LogError("c_UMG_GachaUI_DrawRewards_Popup:OnInitialize GachaUISystem is nil!")
    return
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogError("c_UMG_GachaUI_DrawRewards_Popup:OnInitialize PopupModule is nil!")
    return
  end
  self.WidgetBinding.UMG_Popup_Top_Left_Switcher_Title_ActiveWidgetIndex = 0
  self.WidgetBinding.UMG_Popup_Top_Left_Text_Clarify_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_Left_TextBlock_Title_Text", 1971000023)
  self.TabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
  self.TabReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_List.BP_OnEntryReleased, self, self.OnTabEntryReleased)
  self.TabClickBind = {}
  self.OnGachaRebateClaimDelegateHandle = self.GachaModule:RegisterOnGachaRebateClaimDelegate(self, self.OnGachaRebateClaimDelegate)
  self.TabRewardInitHandle = {}
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogError("c_UMG_GachaUI_DrawRewards_Popup:OnInitialize RedDotUIModule is nil")
  end
  self.TabRedDotRegIDList = {}
  self.TabRewardClickBind = {}
  self.TabRewardClickBindGamePad = {}
end

function c_UMG_GachaUI_DrawRewards_Popup:OnUnInitialize()
  if self.TabInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabInitHandle)
    self.TabInitHandle = nil
  end
  if self.TabReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabReleasedHandle)
    self.TabReleasedHandle = nil
  end
  self.RedDotUIModule = nil
  self.TabRedDotRegIDList = nil
  self.TabClickBind = nil
  self.GachaModule:UnRegisterOnGachaRebateClaimDelegate(self.OnGachaRebateClaimDelegateHandle)
  self.OnGachaRebateClaimDelegateHandle = nil
  self.GachaModule = nil
  self.PopupModule = nil
  self.TabRewardInitHandle = nil
  self.TabRewardClickBind = nil
  self.TabRewardClickBindGamePad = nil
end

function c_UMG_GachaUI_DrawRewards_Popup:OnShow()
  self.CurPoolID = self.GachaUISystem:GetCurrentPoolID()
  if not self.CurPoolID then
    return
  end
  self.PoolData = self.GachaModule:GetGachaPoolData(self.CurPoolID)
  if not self.PoolData then
    return
  end
  local Name = self.GachaUISystem:GetName(self.PoolData.PoolID)
  self:SetWidgetLuaBindingLocalizedText("RichText_Title_Text", 1971000025, nil, _SP.MultiLanguageManager:GetLanguageTransData(Name), self.PoolData.AccumulateDrawCount)
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_Left_Text_Clarify_Text", 1971000024, nil, _SP.MultiLanguageManager:GetLanguageTransData(Name))
  self:RefList()
end

function c_UMG_GachaUI_DrawRewards_Popup:RefList()
  self.PoolData = self.GachaModule:GetGachaPoolData(self.CurPoolID)
  if not self.PoolData then
    return
  end
  self.RebateTierList = self.GachaModule:GetRebateTierList(self.CurPoolID) or {}
  if #self.RebateTierList <= 0 then
    _SP.Logger.LogWarn("c_UMG_GachaUI_DrawRewards_Popup:RefList #self.RebateTierList <= 0! CurPoolID: %s", tostring(self.CurPoolID))
    return
  end
  table.sort(self.RebateTierList, function(a, b)
    local curDraw = self.PoolData.AccumulateDrawCount
    local claimedDraw = self.PoolData.TakeRebateMaxDraws
    
    local function getSortInfo(cfg)
      local needDraw = cfg.CountTrigger
      if needDraw <= curDraw and needDraw > claimedDraw then
        return 1, needDraw
      elseif needDraw > curDraw then
        return 2, needDraw
      else
        return 3, needDraw
      end
    end
    
    local w1, n1 = getSortInfo(a)
    local w2, n2 = getSortInfo(b)
    if w1 ~= w2 then
      return w1 < w2
    end
    return n1 < n2
  end)
  self.WidgetBP.UniFallView_List:ScrollToTop()
  self.WidgetBP.UniFallView_List:BP_ResetItems(#self.RebateTierList)
end

function c_UMG_GachaUI_DrawRewards_Popup:OnHidden()
  self.CurPoolID = nil
  self.PoolData = nil
  self.RebateTierList = nil
  for k, v in pairs(self.TabClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for k, v in pairs(self.TabRewardInitHandle) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  if self.RedDotUIModule then
    for k, v in pairs(self.TabRedDotRegIDList) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(v)
      self.TabRedDotRegIDList[k] = nil
    end
  end
  for k, v in pairs(self.TabRewardClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    self.TabRewardClickBind[k] = nil
  end
  for k, v in pairs(self.TabRewardClickBindGamePad) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
    self.TabRewardClickBindGamePad[k] = nil
  end
end

function c_UMG_GachaUI_DrawRewards_Popup:OnTabEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_GachaUI_DrawRewards_Popup:OnTabEntryInitialized Widget is nil!")
    return
  end
  if not self.RebateTierList[Index] then
    _SP.Logger.LogWarn("c_UMG_GachaUI_DrawRewards_Popup:OnTabEntryInitialized Index Error! Index: %s", tostring(Index))
    return
  end
  local RebateTier = self.RebateTierList[Index]
  Widget.Text_DrawCount:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1971000026))
  Widget.Txt_Identity:SetText(tostring(RebateTier.CountTrigger))
  Widget.Btn_Get.Text_Info:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1971000029))
  Widget.Btn_Get.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  Widget.Input_Prompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001025))
  local IsReceived = false
  if self.PoolData:IsRebateTierReached(RebateTier.CountTrigger) then
    if self.PoolData:IsRebateTierClaimed(RebateTier.CountTrigger) then
      Widget.Img_Bg_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Btn_Get:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Text_NoAchieved:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1971000028))
      Widget.Text_NoAchieved:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      IsReceived = true
      _SP.UIManager:SetNavigationContextId(Widget, 2, false)
    else
      Widget.Img_Bg_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Btn_Get:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if self.TabClickBind[Index] then
        _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind[Index])
        self.TabClickBind[Index] = nil
      end
      self.TabClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Get.Btn_ClickArea.OnClicked, self, self.OnTabClick)
      Widget.Text_NoAchieved:SetVisibility(UE.ESlateVisibility.Collapsed)
      _SP.UIManager:SetNavigationContextId(Widget, 1, false)
    end
  else
    Widget.Img_Bg_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Btn_Get:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Text_NoAchieved:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1971000030))
    Widget.Text_NoAchieved:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    _SP.UIManager:SetNavigationContextId(Widget, 2, false)
  end
  if self.TabRewardInitHandle[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabRewardInitHandle[Index])
    self.TabRewardInitHandle[Index] = nil
  end
  if #RebateTier.Rewards > 0 then
    local ItemListIds = {}
    for i = 1, #RebateTier.Rewards do
      local TempRawardItem = RebateTier.Rewards[i]
      if TempRawardItem and TempRawardItem.ItemID then
        table.insert(ItemListIds, TempRawardItem.ItemID)
      end
    end
    if self.TabRewardClickBindGamePad[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabRewardClickBindGamePad[Index])
    end
    self.TabRewardClickBindGamePad[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.GamePadReawardTip_Btn_ClickArea.OnClicked, self, self.OnRewardBtnClicked, 1, ItemListIds)
    self.TabRewardInitHandle[Index] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Single.BP_OnEntryInitialized, self, self.OnTabRewardEntryInitialized, RebateTier.Rewards, IsReceived, ItemListIds, Index)
    Widget.UniFallView_Single:BP_SetListItems(#RebateTier.Rewards)
  end
  if self.RedDotUIModule then
    if self.TabRedDotRegIDList[Index] then
      _SP.DelegateEntry:UnRegisterRedDotWidgetByRegisterID(self.TabRedDotRegIDList[Index])
      self.TabRedDotRegIDList[Index] = nil
    end
    self.TabRedDotRegIDList[Index] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Gacha_Rebate_Item, Widget.Btn_Get.UMG_Common_RedDot, RebateTier.RedDotDynamicId)
  end
end

function c_UMG_GachaUI_DrawRewards_Popup:OnTabEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.TabClickBind and self.TabClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabClickBind[Index])
    self.TabClickBind[Index] = nil
  end
  if self.RedDotUIModule and self.TabRedDotRegIDList[Index] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TabRedDotRegIDList[Index])
    self.TabRedDotRegIDList[Index] = nil
  end
end

function c_UMG_GachaUI_DrawRewards_Popup:OnTabRewardEntryInitialized(DelegateID, Index, Widget, Rewards, IsReceived, ItemListIds, ParentIndex)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_GachaUI_DrawRewards_Popup:OnTabRewardEntryInitialized Widget is nil!")
    return
  end
  if not Rewards or not Rewards[Index] then
    return
  end
  if not ItemListIds or not ItemListIds[Index] then
    return
  end
  local RewardItem = Rewards[Index]
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardItem.ItemID, RewardItem.ItemCount, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  local state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  if IsReceived then
    state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
  else
    state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.WaitToReceive
  end
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, state)
  local TabRewardClickBindIndex = ParentIndex * 10 + Index
  if self.TabRewardClickBind[TabRewardClickBindIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabRewardClickBind[TabRewardClickBindIndex])
  end
  self.TabRewardClickBind[TabRewardClickBindIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnRewardBtnClicked, Index, ItemListIds)
end

function c_UMG_GachaUI_DrawRewards_Popup:OnTabClick(DelegateID)
  if not self.CurPoolID then
    return
  end
  if not self.PoolData then
    return
  end
  local MaxClaimableRebateCount = self.PoolData:GetMaxClaimableRebateCount()
  if 0 ~= MaxClaimableRebateCount then
    self.GachaModule:TryReqRebateClaim(self.CurPoolID, MaxClaimableRebateCount)
  else
    _SP.Logger.LogWarn("c_UMG_GachaUI_DrawRewards_Popup:OnTabClick MaxClaimableRebateCount == 0! self.CurPoolID %s", tostring(self.CurPoolID))
  end
end

function c_UMG_GachaUI_DrawRewards_Popup:OnRewardBtnClicked(DelegateID, Index, ItemListIds)
  self.PopupModule:OnShowPropsTips({ItemListIds = ItemListIds, CurClickIndex = Index}, "c_UMG_GachaUI_DrawRewards_Popup")
end

function c_UMG_GachaUI_DrawRewards_Popup:BindEvent_UMG_Popup_Top_Left_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget("UMG_GachaUI_DrawRewards_Popup")
end

function c_UMG_GachaUI_DrawRewards_Popup:OnGachaRebateClaimDelegate()
  self:RefList()
end

return c_UMG_GachaUI_DrawRewards_Popup

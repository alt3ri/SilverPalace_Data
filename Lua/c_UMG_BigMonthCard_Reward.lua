local c_UMG_BigMonthCard_Reward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local FreeItemNameList = {"NormalItem"}
local HighItemNameList = {
  "HighRankItem_1",
  "HighRankItem_2"
}
local AwardKeyList = {
  "FreeAwardList",
  "ChargeAwardList"
}
local AwardCountKeyList = {
  "FreeAwardCount",
  "ChargeAwardCount"
}
local FreeItemPanelNameList = {
  "Panel_NormalFocus"
}
local HighItemPanelNameList = {
  "Panel_HighRank_1",
  "Panel_HighRank_2"
}
local FreeItemFocusShowList = {
  "Img_NormalFocusShadow"
}
local HighItemFocusShowList = {
  "Img_HighRankFocusShadow_1",
  "Img_HighRankFocusShadow_2"
}

function c_UMG_BigMonthCard_Reward:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Lock_HighRank_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Lock_HighRank_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Lock_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_BgNormal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BgTen_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighRankItem_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_HighRankFocusShadow_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_HighRank_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighRankItem_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_HighRankFocusShadow_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_HighRank_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    NormalItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_NormalFocusShadow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self:GetSubModuleSystem("System")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self.bIsHighValue = false
  self.HighValueEntryIndex = nil
end

function c_UMG_BigMonthCard_Reward:OnUnInitialize()
  self:UnRegisterDelegateEvents()
  self.bIsHighValue = false
  self.HighValueEntryIndex = nil
end

function c_UMG_BigMonthCard_Reward:OnShow()
end

function c_UMG_BigMonthCard_Reward:OnHidden()
  self.bIsHighValue = false
  self.HighValueEntryIndex = nil
end

function c_UMG_BigMonthCard_Reward:OnLevelRewardClicked(DelegateID, ItemID, ItemIndex)
  local Args = {
    ItemListIds = {ItemID},
    CurClickIndex = 1,
    isShowJumpLocked = false
  }
  if self.PopupModule then
    self.PopupModule:OnShowPropsTips(Args, "BigMonthCardUI")
  end
end

function c_UMG_BigMonthCard_Reward:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
  if not self.UISystem then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Reward UISystem is nil LevelRewardIndex = %s", EntryIndex + 1)
    return
  end
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_Reward:OnEntryWidgetInitialized RefreshEntryWidget EntryIndex:%s bIsHighValue:%s", tostring(EntryIndex), tostring(self.bIsHighValue))
  self:RefreshEntryWidget(EntryIndex, EntryWidget)
  self:RegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Reward:OnEntryWidgetReleased(EntryIndex, EntryWidget)
  self:UnRegisterDelegateEvents()
  self.bIsHighValue = false
  self.HighValueEntryIndex = nil
end

function c_UMG_BigMonthCard_Reward:RegisterDelegateEvents()
  if self.BigMonthCardModule then
    if not self.OnBigMonthCardLevelAwardStatusChangeBindID then
      self.OnBigMonthCardLevelAwardStatusChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardLevelAwardStatusChangeDelegate(self, self.OnBigMonthCardLevelAwardStatusChange)
    end
    if not self.OnBigMonthCardLevelChangeBindID then
      self.OnBigMonthCardLevelChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardLevelChangeDelegate(self, self.OnBigMonthCardLevelChange)
    end
    if not self.OnBigMonthCardGradeChangeBindID then
      self.OnBigMonthCardGradeChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardGradeChangeDelegate(self, self.OnBigMonthCardGradeChange)
    end
  end
end

function c_UMG_BigMonthCard_Reward:UnRegisterDelegateEvents()
  if self.BigMonthCardModule then
    if self.OnBigMonthCardLevelAwardStatusChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardLevelAwardStatusChangeDelegate(self.OnBigMonthCardLevelAwardStatusChangeBindID)
      self.OnBigMonthCardLevelAwardStatusChangeBindID = nil
    end
    if self.OnBigMonthCardLevelChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardLevelChangeDelegate(self.OnBigMonthCardLevelChangeBindID)
      self.OnBigMonthCardLevelChangeBindID = nil
    end
    if self.OnBigMonthCardGradeChangeBindID then
      self.BigMonthCardModule:UnRegisterBigMonthCardGradeChangeDelegate(self.OnBigMonthCardGradeChangeBindID)
      self.OnBigMonthCardGradeChangeBindID = nil
    end
  end
end

function c_UMG_BigMonthCard_Reward:OnBigMonthCardLevelAwardStatusChange()
  local EntryWidgetIndex = self.bIsHighValue and self.HighValueEntryIndex or self.EntryWidgetIndex
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_Reward:OnBigMonthCardLevelAwardStatusChange RefreshEntryWidget EntryWidgetIndex:%s bIsHighValue:%s HighValueEntryIndex:%s EntryWidgetIndex:%s", tostring(EntryWidgetIndex), tostring(self.bIsHighValue), tostring(self.HighValueEntryIndex), tostring(self.EntryWidgetIndex))
  self:RefreshEntryWidget(EntryWidgetIndex, nil, self.bIsHighValue)
end

function c_UMG_BigMonthCard_Reward:OnBigMonthCardLevelChange()
  local EntryWidgetIndex = self.bIsHighValue and self.HighValueEntryIndex or self.EntryWidgetIndex
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_Reward:OnBigMonthCardLevelChange RefreshEntryWidget EntryWidgetIndex:%s bIsHighValue:%s HighValueEntryIndex:%s EntryWidgetIndex:%s", tostring(EntryWidgetIndex), tostring(self.bIsHighValue), tostring(self.HighValueEntryIndex), tostring(self.EntryWidgetIndex))
  self:RefreshEntryWidget(EntryWidgetIndex, nil, self.bIsHighValue)
end

function c_UMG_BigMonthCard_Reward:OnBigMonthCardGradeChange()
  local EntryWidgetIndex = self.bIsHighValue and self.HighValueEntryIndex or self.EntryWidgetIndex
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_Reward:OnBigMonthCardGradeChange RefreshEntryWidget EntryWidgetIndex:%s bIsHighValue:%s HighValueEntryIndex:%s EntryWidgetIndex:%s", tostring(EntryWidgetIndex), tostring(self.bIsHighValue), tostring(self.HighValueEntryIndex), tostring(self.EntryWidgetIndex))
  self:RefreshEntryWidget(EntryWidgetIndex, nil, self.bIsHighValue)
end

function c_UMG_BigMonthCard_Reward:RefreshEntryWidget(EntryIndex, EntryWidget, bIsHighValue)
  _SP.Logger.LogFormat("c_UMG_BigMonthCard_Reward:RefreshEntryWidget EntryIndex:%s bIsHighValue:%s", tostring(EntryIndex), tostring(bIsHighValue))
  if not EntryIndex then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Reward:RefreshEntryWidget EntryIndex is nil")
    return
  end
  local ItemIndex = EntryIndex + 1
  local BigMonthCardInfo, Reward, BigMonthCardLevelData = self.UISystem:GetBigMonthCardInfo(), nil, self.UISystem:GetBigMonthCardLevelData()
  BigMonthCardInfo = BigMonthCardInfo or {}
  BigMonthCardLevelData = BigMonthCardLevelData or {}
  local Rewards = BigMonthCardInfo.rewards or {}
  Reward = Rewards[ItemIndex]
  if Reward then
    local LevelData = BigMonthCardLevelData[Reward.level] or {}
    local ItemNameMap = {FreeItemNameList, HighItemNameList}
    local ItemPanelNameMap = {FreeItemPanelNameList, HighItemPanelNameList}
    local ItemFocusShowNameMap = {FreeItemFocusShowList, HighItemFocusShowList}
    for _, slot in pairs(Reward.slots) do
      local RewardState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
      if slot.unlocked and not slot.claimed then
        RewardState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.WaitToReceive
      elseif slot.unlocked and slot.claimed then
        RewardState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
      end
      local RewardGrade = slot.reward_grade + 1
      local ItemNameList = ItemNameMap[RewardGrade] or {}
      local ItemPanelNameList = ItemPanelNameMap[RewardGrade] or {}
      local ItemFocusShowNameList = ItemFocusShowNameMap[RewardGrade] or {}
      local AwardKey = AwardKeyList[RewardGrade] or ""
      local AwardList = LevelData[AwardKey] or {}
      local AwardCountKey = AwardCountKeyList[RewardGrade] or ""
      local AwardCountList = LevelData[AwardCountKey] or {}
      for i, widgetName in pairs(ItemNameList) do
        local ItemWidgetBP = self.WidgetBP[widgetName]
        if ItemWidgetBP then
          local ItemPanelName, ItemFocusShowName = ItemPanelNameList[i], ItemFocusShowNameList[i]
          local ItemPanelVisVMBinding, ItemFocusShowVisVMBinding
          local ItemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(ItemWidgetBP)
          if ItemPanelName then
            ItemPanelVisVMBinding = string.format("%s_Visibility", ItemPanelName)
          end
          if ItemFocusShowName then
            ItemFocusShowVisVMBinding = string.format("%s_Visibility", ItemFocusShowName)
          end
          if ItemController then
            local AwardID, AwardCount = AwardList[i], AwardCountList[i]
            local bIsValidAward = AwardID and AwardCount
            if bIsValidAward then
              ItemController:SetItemID(AwardID, AwardCount)
              ItemController:BindClickedEvent_Btn_ClickArea(self, self.OnRewardItemClicked, AwardList, i, RewardState, Reward.level)
              ItemWidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
              _SP.UIManager.UIItemBPManager:SetItemSpecialState(ItemWidgetBP, RewardState)
              if slot.unlocked then
                ItemController:SetTag_Slot_CornerTag("None")
              else
                ItemController:SetTag_Slot_CornerTag("BigMonthCardLock")
              end
            end
            if ItemPanelVisVMBinding then
              self:SetWidgetLuaBindingValue(ItemPanelVisVMBinding, bIsValidAward and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
            end
            if ItemFocusShowVisVMBinding then
              local bIsWaitToReceive = bIsValidAward and RewardState == _SP.UIManager.UIManagerConfig.CommonItemSpecialState.WaitToReceive
              self:SetWidgetLuaBindingValue(ItemFocusShowVisVMBinding, bIsWaitToReceive and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
            end
          end
        end
      end
    end
    self:SetWidgetLuaBindingValue("Text_Level_Text", string.format("%02d", Reward.level))
  end
  self:SetWidgetLuaBindingValue("Img_BgNormal_Visibility", bIsHighValue and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Img_BgTen_Visibility", bIsHighValue and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  self.bIsHighValue = bIsHighValue
  if bIsHighValue then
    self:RegisterDelegateEvents()
    self.HighValueEntryIndex = EntryIndex
  end
end

function c_UMG_BigMonthCard_Reward:OnRewardItemClicked(LevelRewardIDList, RewardIndex, RewardState, RewardLevel)
  if RewardState ~= _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Forbidden then
    if RewardState ~= _SP.UIManager.UIManagerConfig.CommonItemSpecialState.WaitToReceive then
      local Args = {
        ItemListIds = LevelRewardIDList,
        CurClickIndex = RewardIndex,
        isShowJumpLocked = false
      }
      if self.PopupModule then
        self.PopupModule:OnShowPropsTips(Args, "BigMonthCardUI")
      end
    else
      self.UISystem:ReqBigMonthCardReceiveAward(RewardLevel)
    end
  end
end

return c_UMG_BigMonthCard_Reward

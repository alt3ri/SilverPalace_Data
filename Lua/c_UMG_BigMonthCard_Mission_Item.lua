local c_UMG_BigMonthCard_Mission_Item = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_BigMonthCard_Mission_Item:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Detail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Go_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Go_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Go_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Get_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Get_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SizeBox_Get_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MissionNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Complete_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.UISystem = self:GetSubModuleSystem("System")
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.BigMonthCardEventID = nil
  self.BigMonthCardEventInfo = nil
  self:InitBaseInfo()
  self.ItemRedDotRegisterID = nil
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
end

function c_UMG_BigMonthCard_Mission_Item:OnUnInitialize()
  self:UnRegisterDelegateEvents()
  self:UnRegisterRedDot()
  self.RedDotUIModule = nil
  self.BigMonthCardEventID = nil
end

function c_UMG_BigMonthCard_Mission_Item:OnShow()
  self.WidgetBP:PlayAnimation(self.WidgetBP.List_In)
end

function c_UMG_BigMonthCard_Mission_Item:OnHidden()
end

function c_UMG_BigMonthCard_Mission_Item:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
  self:RefreshEntryWidget(EntryIndex, EntryWidget)
  self:RegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Mission_Item:OnEntryWidgetReleased(EntryIndex, EntryWidget)
  self.BigMonthCardEventID = nil
  self:UnRegisterDelegateEvents()
end

function c_UMG_BigMonthCard_Mission_Item:OnRewardIconClicked(ItemID)
  local Args = {
    ItemListIds = {ItemID},
    CurClickIndex = 1,
    isShowJumpLocked = false
  }
  if self.PopupModule then
    self.PopupModule:OnShowPropsTips(Args, "BigMonthCardUI")
  end
end

function c_UMG_BigMonthCard_Mission_Item:InitBaseInfo()
  self:InitTransText()
  self.ExpItemID = self.UISystem:GetExpItemID()
end

function c_UMG_BigMonthCard_Mission_Item:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("Btn_Go_WBPText", 1880000108)
  self:SetWidgetLuaBindingLocalizedText("Text_Detail_Text", 1011400006)
  self:SetWidgetLuaBindingLocalizedText("Btn_Get_WBPText", 1880000186)
  self:SetWidgetLuaBindingLocalizedText("Btn_Go_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_Get_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", 1000001025)
end

function c_UMG_BigMonthCard_Mission_Item:RegisterDelegateEvents()
  if self.BigMonthCardModule and not self.OnBigMonthCardEventExpAwardStatusChangeBindID then
    self.OnBigMonthCardEventExpAwardStatusChangeBindID = self.BigMonthCardModule:RegisterBigMonthCardEventExpAwardStatusChangeDelegate(self, self.OnBigMonthCardEventExpAwardStatusChange, true)
  end
end

function c_UMG_BigMonthCard_Mission_Item:UnRegisterDelegateEvents()
  if self.BigMonthCardModule and self.OnBigMonthCardEventExpAwardStatusChangeBindID then
    self.BigMonthCardModule:UnRegisterBigMonthCardEventExpAwardStatusChangeDelegate(self.OnBigMonthCardEventExpAwardStatusChangeBindID)
    self.OnBigMonthCardEventExpAwardStatusChangeBindID = nil
  end
end

function c_UMG_BigMonthCard_Mission_Item:OnBigMonthCardEventExpAwardStatusChange(bInPlaceUpdate)
  self:RefreshEntryWidget(nil, nil, bInPlaceUpdate)
end

function c_UMG_BigMonthCard_Mission_Item:RefreshEntryWidget(EntryIndex, EntryWidget, bInPlaceUpdate)
  EntryIndex = EntryIndex or self.EntryWidgetIndex
  local ItemIndex = EntryIndex + 1
  local BigMonthCardEventInfo, BigMonthCardEvent
  local CurrMissionTabIndex = self.UISystem:GetCurrMissionTabIndex()
  BigMonthCardEventInfo = self.UISystem:GetBigMonthCardEventInfo(CurrMissionTabIndex) or {}
  self.BigMonthCardEventInfo = BigMonthCardEventInfo
  if bInPlaceUpdate then
    BigMonthCardEvent = self.UISystem:GetBigMonthCardEventByEventID(CurrMissionTabIndex, self.BigMonthCardEventID)
  else
    BigMonthCardEvent = (BigMonthCardEventInfo or {})[ItemIndex]
  end
  if BigMonthCardEvent then
    local MissionProgress = string.format("%s/%s", math.min(BigMonthCardEvent.progress, BigMonthCardEvent.cfg.need_count), BigMonthCardEvent.cfg.need_count)
    local bCanClaim = BigMonthCardEvent.progress >= BigMonthCardEvent.cfg.need_count and not BigMonthCardEvent.claimed
    local bCanGoTo = BigMonthCardEvent.progress < BigMonthCardEvent.cfg.need_count and not BigMonthCardEvent.claimed and BigMonthCardEvent.cfg.jump_id ~= nil and BigMonthCardEvent.cfg.jump_id > 0
    local bShowInProgress = BigMonthCardEvent.progress < BigMonthCardEvent.cfg.need_count and not BigMonthCardEvent.claimed and (0 == BigMonthCardEvent.cfg.jump_id or BigMonthCardEvent.cfg.jump_id == nil)
    local GetBtnVis = bCanClaim and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    local GoToBtnVis = bCanGoTo and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    local TextDetailVis = (bShowInProgress or BigMonthCardEvent.claimed) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    local CompleteVis = BigMonthCardEvent.claimed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
    local ItemState = BigMonthCardEvent.claimed and _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received or _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
    if BigMonthCardEvent.cfg and BigMonthCardEvent.cfg.trans_id then
      self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", BigMonthCardEvent.cfg.trans_id)
    else
      self:SetWidgetLuaBindingValue("Text_Title_Text", "")
    end
    self:SetWidgetLuaBindingValue("Text_MissionNum_Text", MissionProgress)
    self:SetWidgetLuaBindingValue("SizeBox_Get_Visibility", GetBtnVis)
    self:SetWidgetLuaBindingValue("SizeBox_Go_Visibility", GoToBtnVis)
    self:SetWidgetLuaBindingValue("Text_Detail_Visibility", TextDetailVis)
    self:SetWidgetLuaBindingValue("Img_Complete_Visibility", CompleteVis)
    local TextDetailID = BigMonthCardEvent.claimed and 1030000208 or 1011400006
    self:SetWidgetLuaBindingLocalizedText("Text_Detail_Text", TextDetailID)
    local Item = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Item)
    if Item then
      local ItemID = self.ExpItemID and self.ExpItemID or 60400003
      Item:SetItemID(ItemID, BigMonthCardEvent.cfg.add_exp)
      Item:BindClickedEvent_Btn_ClickArea(self, self.OnRewardIconClicked, ItemID)
      _SP.UIManager:SetNavigationContextId(Item.WidgetBP, 1, false)
      _SP.UIManager.UIItemBPManager:SetItemSpecialState(self.WidgetBP.Item, ItemState)
    end
    self.BigMonthCardEventID = BigMonthCardEvent.cfg.id
    self:RegisterRedDot()
    self:SetWidgetLuaBindingValue("UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMonthCard_Mission_Item:BindEvent_Btn_Get_ButtonClickedEvent()
  local EventID, BigMonthCardEvent
  if self.BigMonthCardEventID then
    EventID = self.BigMonthCardEventID
  end
  if self.EntryWidgetIndex then
    BigMonthCardEvent = (self.BigMonthCardEventInfo or {})[self.EntryWidgetIndex + 1]
  end
  if not EventID and BigMonthCardEvent then
    EventID = BigMonthCardEvent.cfg.id
  end
  if not EventID then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Item:BindEvent_Btn_Get_ButtonClickedEvent EventID is nil, EntryWidgetIndex is %s, self.BigMonthCardEventID is %s", self.EntryWidgetIndex, self.BigMonthCardEventID)
    return
  end
  _SP.Logger.Log("c_UMG_BigMonthCard_Mission_Item:BindEvent_Btn_Get_ButtonClickedEvent EventID is %s, self.EntryWidgetIndex:%s", EventID, self.EntryWidgetIndex)
  self.UISystem:ReqBigMonthCardReceiveEventExp(EventID)
end

function c_UMG_BigMonthCard_Mission_Item:BindEvent_Btn_Go_ButtonClickedEvent()
  local BigMonthCardEvent
  local CurrMissionTabIndex = self.UISystem:GetCurrMissionTabIndex()
  if self.BigMonthCardEventID then
    BigMonthCardEvent = self.UISystem:GetBigMonthCardEventByEventID(CurrMissionTabIndex, self.BigMonthCardEventID)
  elseif self.EntryWidgetIndex then
    BigMonthCardEvent = (self.BigMonthCardEventInfo or {})[self.EntryWidgetIndex + 1]
  end
  if not BigMonthCardEvent then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_Mission_Item:BindEvent_Btn_Go_ButtonClickedEvent BigMonthCardEvent is nil, EntryWidgetIndex is %s", self.EntryWidgetIndex)
    return
  end
  local JumpID = BigMonthCardEvent.cfg.jump_id
  if JumpID then
    _SP.SystemFunctionController:ExecuteSystemJump(JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
  end
end

function c_UMG_BigMonthCard_Mission_Item:RegisterRedDot()
  self:UnRegisterRedDot()
  if not self.RedDotUIModule then
    return
  end
  if self.EntryWidgetIndex == nil then
    return
  end
  local redDotType = self:GetRedDotType()
  if nil == redDotType then
    return
  end
  local BigMonthCardEvent = (self.BigMonthCardEventInfo or {})[self.EntryWidgetIndex + 1]
  if not BigMonthCardEvent then
    return
  end
  self.ItemRedDotRegisterID = self.RedDotUIModule:RegisterRedDotWidget(redDotType, self.WidgetBP.Btn_Get.UMG_Common_RedDot, BigMonthCardEvent.cfg.id)
  local bCanClaim = BigMonthCardEvent.progress >= BigMonthCardEvent.cfg.need_count and not BigMonthCardEvent.claimed
  if self.BigMonthCardModule and self.BigMonthCardModule:GetBigMonthCardIsMaxLevel() then
    bCanClaim = false
  end
  self.RedDotUIModule:SetRedDotActive(redDotType, BigMonthCardEvent.cfg.id, bCanClaim, "BigMonthCardEventClaim")
end

function c_UMG_BigMonthCard_Mission_Item:GetRedDotType()
  local CurrMissionTabIndex = self.UISystem:GetCurrMissionTabIndex()
  if nil == CurrMissionTabIndex then
    return nil
  end
  local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local redDotType
  if CurrMissionTabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Daily then
    redDotType = RedDotClientConfigType.BigMonthCard_TabEvent_DailyItem
  elseif CurrMissionTabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Weekly then
    redDotType = RedDotClientConfigType.BigMonthCard_TabEvent_WeekItem
  elseif CurrMissionTabIndex == _SP.DataManager.DataEnumTypeConfig.BigMonthCardEventPeriod.Period then
    redDotType = RedDotClientConfigType.BigMonthCard_TabEvent_PeriodItem
  end
  return redDotType
end

function c_UMG_BigMonthCard_Mission_Item:UnRegisterRedDot()
  if not self.RedDotUIModule then
    return
  end
  if self.ItemRedDotRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ItemRedDotRegisterID)
    self.ItemRedDotRegisterID = nil
  end
end

return c_UMG_BigMonthCard_Mission_Item

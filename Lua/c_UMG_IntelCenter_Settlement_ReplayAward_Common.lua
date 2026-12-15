local c_UMG_IntelCenter_Settlement_ReplayAward_Common = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementStepControllerBase")

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ClaimPrompt_Refresh_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Add_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_Reduce_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Reduce_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClaimPrompt_Refresh_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_BG_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  local config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local loc_ids = config and config.LocIDs or {}
  self:SetWidgetLuaBindingLocalizedText("ClaimPrompt_Refresh_SPTxt_TitleItem_Text", loc_ids.Settlement_ReplayAwardTitle)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Add_Txt_Key_Text", 1000001008)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Reduce_Txt_Key_Text", 1000001007)
  self:SetWidgetLuaBindingLocalizedText("ClaimPrompt_Refresh_InputPrompt_Txt_Key_Text", 1000001025)
  self._preview_list = {}
  self._replay_award_state_bind_id = nil
  self._bound_replay_award_step = nil
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:OnUnInitialize()
  self:_UnbindReplayAwardStep()
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:OnShow()
  local step = self:GetSettlementStep()
  self:_BindReplayAwardStep(step)
  self:RefreshReplayAward()
  local countBgIndex = step and step:GetReplayAwardCountBgIndex() or 0
  self:SetWidgetLuaBindingValue("Switcher_BG_ActiveWidgetIndex", countBgIndex)
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:OnSettlementStepChanged(settlement_step, previous_step)
  if self.bIsShow then
    self:_BindReplayAwardStep(settlement_step)
    self:RefreshReplayAward()
  end
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:RefreshReplayAward()
  local step = self:GetSettlementStep()
  if nil == step or not step:HasStepFunction("GetReplayAwardCount") then
    return
  end
  local min_count = step:GetReplayAwardMinCount()
  local max_count = step:GetReplayAwardMaxCount()
  local current_count = step:GetReplayAwardCount()
  self:SetWidgetLuaBindingValue("Text_Count_Text", tostring(current_count))
  local show_adjust = min_count ~= max_count
  self:SetWidgetLuaBindingValue("Overlay_Add_Visibility", show_adjust and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Overlay_Reduce_Visibility", show_adjust and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self._preview_list = step:GetReplayAwardPreviewList()
  local config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local loc_id_table = config and config.LocIDTable or {}
  local description_loc_id = #self._preview_list > 0 and loc_id_table.Hint_Complete or loc_id_table.Hint_Incomplete
  if nil ~= tonumber(description_loc_id) and tonumber(description_loc_id) > 0 then
    self:SetWidgetLuaBindingLocalizedText("Text_Description_Text", tonumber(description_loc_id))
  else
    self:SetWidgetLuaBindingValue("Text_Description_Text", "")
  end
  if nil ~= self.WidgetBP.UniFallView_RewardPreview then
    self.WidgetBP.UniFallView_RewardPreview:BP_ResetItems(#self._preview_list)
  end
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:BindEvent_Btn_Add_ButtonClickedEvent()
  local step = self:GetSettlementStep()
  if nil ~= step and not step:IsRequesting() then
    step:IncreaseReplayAwardCount()
    self:RefreshReplayAward()
  end
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:BindEvent_Btn_Reduce_ButtonClickedEvent()
  local step = self:GetSettlementStep()
  if nil ~= step and not step:IsRequesting() then
    step:DecreaseReplayAwardCount()
    self:RefreshReplayAward()
  end
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:BindEvent_UniFallView_RewardPreview_BP_OnEntryInitialized(index, widget, entry_widget_controller_id)
  local reward = self._preview_list[index + 1]
  if nil == reward then
    return
  end
  local item_id = reward.ItemID or reward.item_id or reward.ID
  local num = reward.Num or reward.count or reward.ItemCount
  if nil == item_id then
    _SP.Logger.LogWarn("[SettlementReplayAward] preview item ID missing, index=%s", tostring(index))
    return
  end
  local item_controller = self.ViewModel:GetWidgetLuaObjectByID(entry_widget_controller_id)
  if nil == item_controller then
    _SP.Logger.LogWarn("[SettlementReplayAward] common item controller missing, index=%s, controller_id=%s", tostring(index), tostring(entry_widget_controller_id))
    return
  end
  item_controller:InitView()
  item_controller:SetItemID(item_id, num)
  item_controller:BindClickedEvent_Btn_ClickArea(self, self._OnPreviewItemClicked, index + 1)
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:BindEvent_UniFallView_RewardPreview_BP_OnEntryReleased(index, widget, entry_widget_controller_id)
  local item_controller = self.ViewModel:GetWidgetLuaObjectByID(entry_widget_controller_id)
  if nil ~= item_controller then
    item_controller:UnBindClickedEvent_Btn_ClickArea()
  end
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:BindEvent_UniFallView_RewardPreview_BP_OnListInitFinished()
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:_OnPreviewItemClicked(lua_index)
  local item_id_list = {}
  for _, reward in ipairs(self._preview_list) do
    item_id_list[#item_id_list + 1] = reward.ItemID or reward.item_id or reward.ID
  end
  local popup = self:GetOtherSubModule("Popup")
  if nil == popup then
    _SP.Logger.LogWarn("[SettlementReplayAward] Popup submodule missing")
    return
  end
  popup:OnShowPropsTips({ItemListIds = item_id_list, CurClickIndex = lua_index}, "IntelCenterSettlementUI")
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:_BindReplayAwardStep(step)
  self:_UnbindReplayAwardStep()
  if nil ~= step and step:HasStepFunction("RegisterReplayAwardStateChangedDelegate") then
    self._bound_replay_award_step = step
    self._replay_award_state_bind_id = step:RegisterReplayAwardStateChangedDelegate(self, self._OnReplayAwardStateChanged)
  end
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:_UnbindReplayAwardStep()
  if self._bound_replay_award_step ~= nil and nil ~= self._replay_award_state_bind_id then
    self._bound_replay_award_step:UnRegisterReplayAwardStateChangedDelegate(self._replay_award_state_bind_id)
  end
  self._bound_replay_award_step = nil
  self._replay_award_state_bind_id = nil
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:_OnReplayAwardStateChanged()
  self:RefreshReplayAward()
end

function c_UMG_IntelCenter_Settlement_ReplayAward_Common:OnHidden()
  self:_UnbindReplayAwardStep()
end

return c_UMG_IntelCenter_Settlement_ReplayAward_Common

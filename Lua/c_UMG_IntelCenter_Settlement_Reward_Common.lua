local c_UMG_IntelCenter_Settlement_Reward_Common = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementStepControllerBase")

function c_UMG_IntelCenter_Settlement_Reward_Common:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClaimPrompt_Settlement_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClaimPrompt_Settlement_SPTxt_TitleItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClaimPrompt_Settlement_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClaimPrompt_Settlement_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClaimPrompt_Settlement_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_ObtainItems_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  local config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local loc_ids = config and config.LocIDs or {}
  self:SetWidgetLuaBindingLocalizedText("ClaimPrompt_Settlement_SPTxt_TitleItem_Text", loc_ids.Settlement_ReplayAwardTitle)
  self:SetWidgetLuaBindingLocalizedText("ClaimPrompt_Settlement_InputPrompt_Txt_Key_Text", 1000001025)
  self._reward_list = {}
end

function c_UMG_IntelCenter_Settlement_Reward_Common:OnShow()
  local step = self:GetSettlementStep()
  self._reward_list = nil ~= step and step:GetSettlementRewardList() or {}
  local list = self.WidgetBP.List_ObtainItems or self.WidgetBP.UniFallView_Reward
  if nil ~= list then
    list:BP_ResetItems(#self._reward_list)
    list:BP_SetListItems(#self._reward_list)
  end
end

function c_UMG_IntelCenter_Settlement_Reward_Common:_InitializeRewardItem(index, entry_widget_controller_id)
  local reward = self._reward_list[index + 1]
  if nil == reward then
    return
  end
  local item_id = reward.ItemID or reward.item_id or reward.ID
  local num = reward.Num or reward.count or reward.ItemCount
  if nil == item_id then
    _SP.Logger.LogWarn("[SettlementReward] item ID missing, index=%s", tostring(index))
    return
  end
  local item_controller = self.ViewModel:GetWidgetLuaObjectByID(entry_widget_controller_id)
  if nil == item_controller then
    _SP.Logger.LogWarn("[SettlementReward] common item controller missing, index=%s, controller_id=%s", tostring(index), tostring(entry_widget_controller_id))
    return
  end
  item_controller:InitView()
  item_controller:SetItemID(item_id, num)
  item_controller:BindClickedEvent_Btn_ClickArea(self, self._OnRewardItemClicked, index + 1)
  local badge_type = self.ParentSubModule.SubModuleConfig.SettlementRewardBadgeType
  if reward.BadgeType == badge_type.FirstClear then
    item_controller:SetTag_Slot_CornerTag("TextTag", "FirstClear")
  end
end

function c_UMG_IntelCenter_Settlement_Reward_Common:BindEvent_List_ObtainItems_BP_OnEntryInitialized(index, widget, entry_widget_controller_id)
  self:_InitializeRewardItem(index, entry_widget_controller_id)
end

function c_UMG_IntelCenter_Settlement_Reward_Common:BindEvent_List_ObtainItems_BP_OnEntryReleased(index, widget, entry_widget_controller_id)
  self:_UnbindRewardItem(entry_widget_controller_id)
end

function c_UMG_IntelCenter_Settlement_Reward_Common:BindEvent_List_ObtainItems_BP_OnListInitFinished()
end

function c_UMG_IntelCenter_Settlement_Reward_Common:BindEvent_UniFallView_Reward_BP_OnEntryInitialized(index, widget, entry_widget_controller_id)
  self:_InitializeRewardItem(index, entry_widget_controller_id)
end

function c_UMG_IntelCenter_Settlement_Reward_Common:BindEvent_UniFallView_Reward_BP_OnEntryReleased(index, widget, entry_widget_controller_id)
  self:_UnbindRewardItem(entry_widget_controller_id)
end

function c_UMG_IntelCenter_Settlement_Reward_Common:BindEvent_UniFallView_Reward_BP_OnListInitFinished()
end

function c_UMG_IntelCenter_Settlement_Reward_Common:_UnbindRewardItem(entry_widget_controller_id)
  local item_controller = self.ViewModel:GetWidgetLuaObjectByID(entry_widget_controller_id)
  if nil ~= item_controller then
    item_controller:UnBindClickedEvent_Btn_ClickArea()
  end
end

function c_UMG_IntelCenter_Settlement_Reward_Common:_OnRewardItemClicked(lua_index)
  local item_id_list = {}
  for _, reward in ipairs(self._reward_list) do
    item_id_list[#item_id_list + 1] = reward.ItemID or reward.item_id or reward.ID
  end
  local popup = self:GetOtherSubModule("Popup")
  if nil == popup then
    _SP.Logger.LogWarn("[SettlementReward] Popup submodule missing")
    return
  end
  popup:OnShowPropsTips({ItemListIds = item_id_list, CurClickIndex = lua_index}, "IntelCenterSettlementUI")
end

function c_UMG_IntelCenter_Settlement_Reward_Common:OnHidden()
end

return c_UMG_IntelCenter_Settlement_Reward_Common

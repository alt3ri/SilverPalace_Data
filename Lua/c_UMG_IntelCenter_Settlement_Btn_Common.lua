local c_UMG_IntelCenter_Settlement_Btn_Common = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_SettlementUI/SettlementStep/IntelSettlementStepControllerBase")

function c_UMG_IntelCenter_Settlement_Btn_Common:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VB_Btn_Currency_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrencyCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Currency_Light_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Currency_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Currency_Light_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self._replay_award_state_bind_id = nil
  self._bound_replay_award_step = nil
end

function c_UMG_IntelCenter_Settlement_Btn_Common:OnUnInitialize()
  self:_UnbindReplayAwardStep()
end

function c_UMG_IntelCenter_Settlement_Btn_Common:OnShow()
  local loc_ids = self.ParentSubModule.SubModuleConfig.LocIDs
  self:SetWidgetLuaBindingLocalizedText("Btn_Dark_1_Key_Console_Txt_Key_Text", loc_ids.Settlement_ButtonDark1InputKey)
  self:SetWidgetLuaBindingLocalizedText("Btn_Dark_2_Key_Console_Txt_Key_Text", loc_ids.Settlement_ButtonDark2InputKey)
  self:SetWidgetLuaBindingLocalizedText("Btn_Currency_Light_Key_Console_Txt_Key_Text", loc_ids.Settlement_ButtonLight1InputKey)
  self:_BindReplayAwardStep(self:GetSettlementStep())
  self:RefreshButtons()
end

function c_UMG_IntelCenter_Settlement_Btn_Common:OnSettlementStepChanged(settlement_step, previous_step)
  if self.bIsShow then
    self:_BindReplayAwardStep(settlement_step)
    self:RefreshButtons()
  end
end

function c_UMG_IntelCenter_Settlement_Btn_Common:RefreshButtons()
  local step = self:GetSettlementStep()
  if nil == step then
    return
  end
  local binding_name_list = {
    [1] = {
      Name = "Dark_1",
      Visibility = "Btn_Dark_1_Visibility",
      Text = "Btn_Dark_1_Text_Info_Text"
    },
    [2] = {
      Name = "Dark_2",
      Visibility = "Btn_Dark_2_Visibility",
      Text = "Btn_Dark_2_Text_Info_Text"
    },
    [3] = {
      Name = "Light_1",
      Visibility = "VB_Btn_Currency_Light_Visibility",
      Text = "Btn_Currency_Light_Text_Info_Text"
    }
  }
  for index, binding_names in ipairs(binding_name_list) do
    local button_name = binding_names.Name
    local is_visible = step:IsButtonVisible(button_name)
    self:SetWidgetLuaBindingValue(binding_names.Visibility, is_visible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    local loc_id = step:GetButtonText(button_name)
    if is_visible and nil ~= tonumber(loc_id) and tonumber(loc_id) > 0 then
      self:SetWidgetLuaBindingLocalizedText(binding_names.Text, tonumber(loc_id))
    end
  end
  local show_cost = step:HasStepFunction("GetReplayAwardCostNum") and step:IsButtonVisible("Light_1")
  self:SetWidgetLuaBindingValue("CurrencyCost_Visibility", show_cost and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if show_cost then
    local cost_item_id = step:GetReplayAwardCostItemID()
    if nil == cost_item_id then
      _SP.Logger.LogWarn("[SettlementReplayAward] cost item ID is unavailable")
    end
    local is_sufficient = step:IsReplayAwardCurrencySufficient()
    local config = self.ParentSubModule.SubModuleConfig
    local cost_loc_id = is_sufficient and config.LocIDs.Settlement_StaminaCostSufficient or config.LocIDs.Settlement_StaminaCostInsufficient
    if nil ~= tonumber(cost_loc_id) and tonumber(cost_loc_id) > 0 then
      self:SetWidgetLuaBindingLocalizedText("CurrencyCost_Text_Cost_Text", tonumber(cost_loc_id), nil, config.StaminaCostRichTextIconID, step:GetReplayAwardCostNum())
    else
      _SP.Logger.LogWarn("[SettlementReplayAward] stamina cost localization is unavailable")
      self:SetWidgetLuaBindingValue("CurrencyCost_Text_Cost_Text", tostring(step:GetReplayAwardCostNum()))
    end
  end
  local is_requesting = step:HasStepFunction("IsRequesting") and step:IsRequesting()
  self:_SetButtonEnabled(self.WidgetBP.Btn_Dark_1.Btn_ClickArea, not is_requesting)
  self:_SetButtonEnabled(self.WidgetBP.Btn_Dark_2.Btn_ClickArea, not is_requesting)
  self:_SetButtonEnabled(self.WidgetBP.Btn_Currency_Light.Btn_ClickArea, not is_requesting)
end

function c_UMG_IntelCenter_Settlement_Btn_Common:_SetButtonEnabled(widget, is_enabled)
  if nil ~= widget and nil ~= widget.SetIsEnabled then
    widget:SetIsEnabled(is_enabled)
  end
end

function c_UMG_IntelCenter_Settlement_Btn_Common:_BindReplayAwardStep(step)
  self:_UnbindReplayAwardStep()
  if nil ~= step then
    self._bound_replay_award_step = step
    if step:HasStepFunction("RegisterReplayAwardStateChangedDelegate") then
      self._replay_award_state_bind_id = step:RegisterReplayAwardStateChangedDelegate(self, self._OnReplayAwardStateChanged)
    end
    if step:HasStepFunction("RegisterReplayAwardCostNumChangedDelegate") then
      step:RegisterReplayAwardCostNumChangedDelegate(self, self._OnReplayAwardCostNumChanged)
    end
  end
end

function c_UMG_IntelCenter_Settlement_Btn_Common:_UnbindReplayAwardStep()
  if self._bound_replay_award_step ~= nil and nil ~= self._replay_award_state_bind_id then
    self._bound_replay_award_step:UnRegisterReplayAwardStateChangedDelegate(self._replay_award_state_bind_id)
    if self._bound_replay_award_step:HasStepFunction("UnRegisterReplayAwardCostNumChangedDelegate") then
      self._bound_replay_award_step:UnRegisterReplayAwardCostNumChangedDelegate()
    end
  end
  self._bound_replay_award_step = nil
  self._replay_award_state_bind_id = nil
end

function c_UMG_IntelCenter_Settlement_Btn_Common:_OnReplayAwardStateChanged()
  self:RefreshButtons()
end

function c_UMG_IntelCenter_Settlement_Btn_Common:_OnReplayAwardCostNumChanged()
  if self._bound_replay_award_step and not self._bound_replay_award_step:CanClaimReplayAward() then
    return
  end
  self:RefreshButtons()
end

function c_UMG_IntelCenter_Settlement_Btn_Common:_OnButtonClicked(button_name)
  local step = self:GetSettlementStep()
  if nil ~= step then
    step:OnButtonClicked(button_name)
    self:RefreshButtons()
  end
end

function c_UMG_IntelCenter_Settlement_Btn_Common:BindEvent_Btn_Dark_1_ButtonClickedEvent()
  self:_OnButtonClicked("Dark_1")
end

function c_UMG_IntelCenter_Settlement_Btn_Common:BindEvent_Btn_Dark_2_ButtonClickedEvent()
  self:_OnButtonClicked("Dark_2")
end

function c_UMG_IntelCenter_Settlement_Btn_Common:BindEvent_Btn_Currency_Light_ButtonClickedEvent()
  self:_OnButtonClicked("Light_1")
end

function c_UMG_IntelCenter_Settlement_Btn_Common:BindEvent_CurrencyCost_Text_Cost_OnHyperLinkClicked()
  local controller = _SP.SystemFunctionController
  local stamina_type = _SP.DataManager.DataEnumTypeConfig.StaminaType
  if nil == controller or nil == controller.SwitchGroupByUserOperation or nil == stamina_type or nil == stamina_type.IntelCenter then
    _SP.Logger.LogWarn("[SettlementReplayAward] stamina exchange entry is unavailable")
    return
  end
  controller:SwitchGroupByUserOperation("CommonStamina", {
    StaminaType = stamina_type.IntelCenter
  }, "StaminaExchangeUI")
end

function c_UMG_IntelCenter_Settlement_Btn_Common:OnHidden()
  self:_UnbindReplayAwardStep()
end

return c_UMG_IntelCenter_Settlement_Btn_Common

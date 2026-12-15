local c_UMG_Popup_CountSelect = _SP.MakeClass("Module/CommonSubModule/SubModule_Popup/Controller/c_UMG_Popup_SubPopupBase")

function c_UMG_Popup_CountSelect:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Sweep_Count_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ChangeQuantity_ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ChangeQuantity_TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ChangeQuantity_TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:OnInitialize_Base()
end

function c_UMG_Popup_CountSelect:OnUnInitialize()
  self:OnUnInitialize_Base()
end

function c_UMG_Popup_CountSelect:OnShow()
  self:OnShow_Base()
  self:SetWidgetLuaBindingValue("UMG_Common_ChangeQuantity_TextNum1_Text", 1)
  self:SetWidgetLuaBindingValue("UMG_Common_ChangeQuantity_TextBlock_MaxNum_Text", self.maxCount)
  self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Text_Limit_Text", self.params.FunctionTipText or "")
  self:SetWidgetLuaBindingValue("UMG_Common_Function_Tip_Visibility", self.params.FunctionTipText and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local slider_widget = self.WidgetBP.UMG_Common_ChangeQuantity.Slider_ChangeCount
  _SP.UIUtil.InitSlider(slider_widget, self.maxCount, self.minCount, 1)
  _SP.UIUtil.ChangeSliderValue(slider_widget, self.count)
  self:_UpdateNum()
  self:_UpdateBtnState()
end

function c_UMG_Popup_CountSelect:OnHidden()
  self:OnHidden_Base()
end

function c_UMG_Popup_CountSelect:InitData(args, bUpdate)
  self:InitData_Base(args, bUpdate)
  self:ExtraParam(args)
end

function c_UMG_Popup_CountSelect:ExtraParam(Params)
  Params = Params or {}
  local params = Params.SwitcherHandle and Params.ActiveParams.CommonDialog or Params
  self.params = params or {}
  self.countConnectID = params.countConnectID or 0
  self.minCount = math.max(1, tonumber(params.MinCount) or 1)
  self.maxCount = math.max(self.minCount, tonumber(params.MaxCount) or self.minCount)
  self.count = math.min(self.minCount, self.maxCount)
end

function c_UMG_Popup_CountSelect:_UpdateNum()
  self:SetWidgetLuaBindingLocalizedText("Sweep_Count_Text_Num_Text", self.countConnectID, nil, self.count)
end

function c_UMG_Popup_CountSelect:_UpdateBtnState()
  local slider_widget = self.WidgetBP.UMG_Common_ChangeQuantity.Slider_ChangeCount
  local slider_value = slider_widget:GetValue()
  self.WidgetBP.UMG_Common_ChangeQuantity.Button_Reduce:WBPSetDisable(slider_value <= self.minCount)
  self.WidgetBP.UMG_Common_ChangeQuantity.Button_Add:WBPSetDisable(slider_value >= self.maxCount)
  self.WidgetBP.UMG_Common_ChangeQuantity.Button_Max:WBPSetDisable(slider_value >= self.maxCount)
  self.WidgetBP.UMG_Common_Function_Tip:WBPSetState(slider_value > 0 and 0 or 1)
end

function c_UMG_Popup_CountSelect:UpdateSliderValue(bAdd)
  if self.maxCount <= self.minCount then
    return
  end
  local slider_widget = self.WidgetBP.UMG_Common_ChangeQuantity.Slider_ChangeCount
  local value = math.floor(slider_widget:GetValue())
  if bAdd then
    self.count = math.min(value + 1, self.maxCount)
  else
    self.count = math.max(value - 1, self.minCount)
  end
  _SP.UIUtil.ChangeSliderValue(slider_widget, self.count)
end

function c_UMG_Popup_CountSelect:BindEvent_UMG_Common_ChangeQuantity_Slider_ChangeCount_OnValueChanged()
  local slider_widget = self.WidgetBP.UMG_Common_ChangeQuantity.Slider_ChangeCount
  self:SetWidgetLuaBindingValue("UMG_Common_ChangeQuantity_ProgressBar_ChangeCount_Percent", slider_widget:GetNormalizedValue())
  self.count = math.floor(slider_widget:GetValue() + 0.5)
  self.count = math.min(math.max(self.minCount, self.count), self.maxCount)
  self:_UpdateNum()
  self:_UpdateBtnState()
end

function c_UMG_Popup_CountSelect:BindEvent_UMG_Common_ChangeQuantity_Button_Max_ButtonClickedEvent()
  _SP.UIUtil.ChangeSliderValue(self.WidgetBP.UMG_Common_ChangeQuantity.Slider_ChangeCount, self.maxCount)
end

function c_UMG_Popup_CountSelect:BindEvent_UMG_Common_ChangeQuantity_Button_Reduce_ButtonClickedEvent()
  self:UpdateSliderValue(false)
end

function c_UMG_Popup_CountSelect:BindEvent_UMG_Common_ChangeQuantity_Button_Add_ButtonClickedEvent()
  self:UpdateSliderValue(true)
end

function c_UMG_Popup_CountSelect:BindEvent_UMG_Popup_Top_Decision_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
end

return c_UMG_Popup_CountSelect

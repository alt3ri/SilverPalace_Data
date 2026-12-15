local c_UMG_Common_ChangeQuantity = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_ChangeQuantity:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Reduce_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Add_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Max_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.Delegate_ChangeValue = _SP.DeclarationUtil.LuaDelegate()
  self.CurCount = 0
  self.MaxCount = 100
  self.MinCount = 1
  self.CurPercent = 0
  self.bMouseCapture = false
  if self.WidgetBP.Button_Max.Feiqi then
    self.WidgetBP.Button_Max.Feiqi:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.BindSliderMouseCaptureEnd = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Slider_ChangeCount.OnMouseCaptureEnd, self, self.BindEvent_ExchangeCountShow_OnMouseCaptureEnd)
end

function c_UMG_Common_ChangeQuantity:OnUnInitialize()
  self.Delegate_ChangeValue:UnBind()
  if self.BindSliderMouseCaptureEnd then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindSliderMouseCaptureEnd)
  end
  self.bMouseCapture = false
end

function c_UMG_Common_ChangeQuantity:OnShow()
end

function c_UMG_Common_ChangeQuantity:OnHidden()
end

function c_UMG_Common_ChangeQuantity:SetParams(Params, bNotNotifyChange)
  local MinCount = Params.MinCount or 1
  local MaxCount = Params.MaxCount or 100
  if MinCount > MaxCount or MinCount < 0 or MaxCount <= 0 then
    _SP.Logger.LogError("c_UMG_Common_ChangeQuantity:SetParams Params is Error")
    return
  end
  self.MinCount = MinCount
  self.MaxCount = MaxCount
  self:SetWidgetLuaBindingValue("TextBlock_MaxNum_Text", self.MaxCount)
  self:SetWidgetLuaBindingValue("TextNum1_Text", self.MinCount)
  self.CurCount = Params.CurCount or self.MinCount
  self.CurPercent = self:CountToPercent(self.CurCount)
  if true == bNotNotifyChange then
    _SP.UIUtil.ChangeSliderValueWithoutNotifyChange(self.WidgetBP.Slider_ChangeCount, self.CurPercent)
  else
    _SP.UIUtil.ChangeSliderValue(self.WidgetBP.Slider_ChangeCount, self.CurPercent)
  end
  self:OnSliderChangeCount(self.CurPercent)
end

function c_UMG_Common_ChangeQuantity:BindChangeValueEvent(LuaObject, CallBack, ...)
  if self.Delegate_ChangeValue then
    self.Delegate_ChangeValue:Bind(LuaObject, CallBack, ...)
  else
    _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity:BindChangeValueEvent Delegate_ChangeValue is nil")
  end
end

function c_UMG_Common_ChangeQuantity:UnBindChangeValueEvent()
  if self.Delegate_ChangeValue then
    self.Delegate_ChangeValue:UnBind()
  else
    _SP.Logger.LogWarn("c_UMG_Common_ChangeQuantity:UnBindChangeValueEvent Delegate_ChangeValue is nil")
  end
end

function c_UMG_Common_ChangeQuantity:BindEvent_Button_Reduce_ButtonClickedEvent()
  local Percent = self:CountToPercent(self.CurCount - 1)
  _SP.UIUtil.ChangeSliderValue(self.WidgetBP.Slider_ChangeCount, Percent)
  self:OnSliderChangeCount(Percent)
end

function c_UMG_Common_ChangeQuantity:BindEvent_Button_Add_ButtonClickedEvent()
  local Percent = self:CountToPercent(self.CurCount + 1)
  _SP.UIUtil.ChangeSliderValue(self.WidgetBP.Slider_ChangeCount, Percent)
  self:OnSliderChangeCount(Percent)
end

function c_UMG_Common_ChangeQuantity:BindEvent_Button_Max_ButtonClickedEvent()
  if self.CurCount >= self.MaxCount then
    return
  end
  _SP.UIUtil.ChangeSliderValueWithoutNotifyChange(self.WidgetBP.Slider_ChangeCount, 1)
  self:OnSliderChangeCount(1)
end

function c_UMG_Common_ChangeQuantity:BindEvent_Slider_ChangeCount_OnValueChanged(Percent)
  if self.bMouseCapture then
    self:OnSliderChangeCount(Percent)
  end
end

function c_UMG_Common_ChangeQuantity:OnSliderChangeCount(Percent)
  self:SetWidgetLuaBindingValue("ProgressBar_ChangeCount_Percent", Percent)
  self.CurPercent = Percent
  self.CurCount = self:PercentToCount(Percent)
  self:SetWidgetLuaBindingValue("Button_Reduce_Btn_ClickArea_bIsEnabled", self.CurCount > self.MinCount)
  self.WidgetBP.Button_Reduce:WBPSetDisable(self.CurCount <= self.MinCount)
  self:SetWidgetLuaBindingValue("Button_Add_Btn_ClickArea_bIsEnabled", self.CurCount < self.MaxCount)
  self.WidgetBP.Button_Add:WBPSetDisable(self.CurCount >= self.MaxCount)
  self:SetWidgetLuaBindingValue("Button_Max_Btn_ClickArea_bIsEnabled", self.CurCount < self.MaxCount)
  self.WidgetBP.Button_Max:WBPSetDisable(self.CurCount >= self.MaxCount)
  if self.Delegate_ChangeValue then
    self.Delegate_ChangeValue:ExecuteIfBind(self.CurCount)
  end
end

function c_UMG_Common_ChangeQuantity:BindEvent_Slider_ChangeCount_OnMouseCaptureBegin()
  self.bMouseCapture = true
end

function c_UMG_Common_ChangeQuantity:BindEvent_ExchangeCountShow_OnMouseCaptureEnd()
  self.bMouseCapture = false
  local Percent = self:CountToPercent(self.CurCount)
  _SP.UIUtil.ChangeSliderValue(self.WidgetBP.Slider_ChangeCount, Percent)
  self:OnSliderChangeCount(Percent)
end

function c_UMG_Common_ChangeQuantity:CountToPercent(Count)
  Count = math.min(math.max(self.MinCount, Count), self.MaxCount)
  if self.MaxCount == self.MinCount then
    return 1
  end
  return (Count - self.MinCount) / (self.MaxCount - self.MinCount)
end

function c_UMG_Common_ChangeQuantity:PercentToCount(Percent)
  Percent = math.max(0, math.min(Percent, 1))
  if self.MaxCount == self.MinCount then
    return self.MinCount
  end
  return math.floor(Percent * (self.MaxCount - self.MinCount) + 0.5) + self.MinCount
end

return c_UMG_Common_ChangeQuantity

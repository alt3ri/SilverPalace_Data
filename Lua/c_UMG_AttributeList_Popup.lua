local c_UMG_AttributeList_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AttributeList_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Close_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RTB_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_ShortcutKey_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RTB_Scrolling_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RTB_Scrolling_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RTB_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RTB_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingValue("Btn_Close_ActiveWidgetIndex", 0)
  self:SetWidgetLuaBindingValue("RTB_Scrolling_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("RTB_Scrolling_Text", 1910000177)
  self:SetWidgetLuaBindingValue("RTB_Close_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("RTB_Close_Text", 1080100011)
  self.IsNeedScrollBar = false
  self.BindScrollBarChanged = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ScrollBox_List.OnScrollBarVisibilityChanged, self, self.OnScrollBarVisibilityChanged)
end

function c_UMG_AttributeList_Popup:OnScrollBarVisibilityChanged()
  local TempVal = self.WidgetBP.ScrollBox_List:GetViewFraction()
  self.IsNeedScrollBar = 1 ~= TempVal
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1 == TempVal and 0 or 1, true)
end

function c_UMG_AttributeList_Popup:OnUnInitialize()
  if self.BindScrollBarChanged then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindScrollBarChanged)
    self.BindScrollBarChanged = nil
  end
  self.IsNeedScrollBar = nil
end

function c_UMG_AttributeList_Popup:OnShow()
  self.WidgetBP.ScrollBox_List:ScrollToStart()
end

function c_UMG_AttributeList_Popup:OnHidden()
end

function c_UMG_AttributeList_Popup:Common_In_OnAnimationEnd()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, self.IsNeedScrollBar and 1 or 0, true)
end

function c_UMG_AttributeList_Popup:UpdateDeviceView(DeviceType)
  if 2 == DeviceType then
    self:SetWidgetLuaBindingValue("Overlay_ShortcutKey_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("Button_Close_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Overlay_ShortcutKey_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Button_Close_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_AttributeList_Popup:OpenAttributeDetail(Title, Content)
  self:SetWidgetLuaBindingValue("Text_Title_Text", Title)
  self:SetWidgetLuaBindingValue("RTB_Content_Text", Content)
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_AttributeList_Popup:Close_Btn_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_AttributeList_Popup:BindEvent_Button_Empty_OnClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_AttributeList_Popup:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
end

return c_UMG_AttributeList_Popup
